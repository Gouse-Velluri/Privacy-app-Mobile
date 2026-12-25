import numpy as np
import pandas as pd
import shap

from .dataset import CATEGORICAL_FEATURES, FEATURE_COLUMNS, FEATURE_DISPLAY_NAMES, NUMERIC_FEATURES


def _get_transformed_feature_names(preprocessor) -> list[str]:
    names = list(NUMERIC_FEATURES)
    cat_ohe = preprocessor.named_transformers_["cat"].named_steps["onehot"]
    for cat_name in cat_ohe.get_feature_names_out(CATEGORICAL_FEATURES):
        names.append(str(cat_name))
    return names


def _extract_positive_class_shap(raw_shap, expected_value) -> tuple[np.ndarray, float]:
    """Normalize SHAP output across TreeExplainer, LinearExplainer, and KernelExplainer."""
    if isinstance(raw_shap, list):
        # Binary list [class_0, class_1]
        arr = np.asarray(raw_shap[1], dtype=float)
        base = float(expected_value[1]) if isinstance(expected_value, (list, np.ndarray)) else float(expected_value)
        return arr, base

    arr = np.asarray(raw_shap, dtype=float)
    if arr.ndim == 3 and arr.shape[2] == 2:
        arr = arr[:, :, 1]
        base = (
            float(expected_value[1])
            if isinstance(expected_value, (list, np.ndarray)) and len(expected_value) > 1
            else float(np.asarray(expected_value).ravel()[0])
        )
        return arr, base

    if isinstance(expected_value, (list, np.ndarray)):
        ev = np.asarray(expected_value).ravel()
        base = float(ev[1]) if len(ev) > 1 else float(ev[0])
    else:
        base = float(expected_value)
    return arr, base


def _aggregate_by_construct(shap_row: np.ndarray, transformed_names: list[str]) -> dict[str, float]:
    agg = {col: 0.0 for col in FEATURE_COLUMNS}
    for name, val in zip(transformed_names, shap_row):
        if name in agg:
            agg[name] += float(val)
        elif name.startswith("AS_"):
            agg["AS"] += float(val)
    return agg


def _compute_shap_matrix(pipeline, X_bg: pd.DataFrame, X_eval: pd.DataFrame):
    preprocessor = pipeline.named_steps["preprocessor"]
    clf = pipeline.named_steps["clf"]
    X_bg_t = preprocessor.transform(X_bg)
    X_eval_t = preprocessor.transform(X_eval)
    transformed_names = _get_transformed_feature_names(preprocessor)

    clf_name = clf.__class__.__name__.lower()
    if any(k in clf_name for k in ["tree", "forest", "xgb", "lgbm"]):
        explainer = shap.TreeExplainer(clf)
        raw_shap = explainer.shap_values(X_eval_t)
        shap_mat, base_val = _extract_positive_class_shap(raw_shap, explainer.expected_value)
    elif "logistic" in clf_name:
        explainer = shap.LinearExplainer(clf, X_bg_t)
        raw_shap = explainer.shap_values(X_eval_t)
        shap_mat, base_val = _extract_positive_class_shap(raw_shap, explainer.expected_value)
    else:
        # KernelExplainer on small background summary for KNN / SVM
        bg_summary = X_bg_t[: min(25, len(X_bg_t))]
        explainer = shap.KernelExplainer(lambda x: clf.predict_proba(x)[:, 1], bg_summary)
        raw_shap = explainer.shap_values(X_eval_t, nsamples=60, silent=True)
        shap_mat, base_val = _extract_positive_class_shap(raw_shap, explainer.expected_value)

    if shap_mat.ndim == 1:
        shap_mat = shap_mat.reshape(1, -1)

    return shap_mat, base_val, transformed_names


def compute_global_shap(pipeline, X_train: pd.DataFrame, X_test: pd.DataFrame) -> list[dict]:
    """Compute global mean(|SHAP|) importance across a test sample."""
    X_eval = X_test.iloc[: min(60, len(X_test))].copy()
    X_bg = X_train.iloc[: min(40, len(X_train))].copy()

    shap_mat, _, transformed_names = _compute_shap_matrix(pipeline, X_bg, X_eval)

    construct_totals = {col: [] for col in FEATURE_COLUMNS}
    for row in shap_mat:
        agg = _aggregate_by_construct(row, transformed_names)
        for col, v in agg.items():
            construct_totals[col].append(abs(v))

    summary = []
    for col in FEATURE_COLUMNS:
        mean_abs = float(np.mean(construct_totals[col])) if construct_totals[col] else 0.0
        summary.append(
            {
                "feature": col,
                "label": FEATURE_DISPLAY_NAMES.get(col, col),
                "mean_abs_shap": round(mean_abs, 5),
            }
        )
    summary.sort(key=lambda x: x["mean_abs_shap"], reverse=True)
    return summary


def explain_single_prediction(artifact_bundle: dict, input_df: pd.DataFrame) -> dict:
    """
    Compute exact local SHAP contributions for a single user assessment using
    the actual selected model and actual user input.
    """
    pipeline = artifact_bundle["pipeline"]
    bg_df = artifact_bundle["background_sample"]

    shap_mat, base_val, transformed_names = _compute_shap_matrix(pipeline, bg_df, input_df)
    agg = _aggregate_by_construct(shap_mat[0], transformed_names)

    row_dict = input_df.iloc[0].to_dict()
    contributions = []
    for col in FEATURE_COLUMNS:
        val = agg[col]
        contributions.append(
            {
                "feature": col,
                "label": FEATURE_DISPLAY_NAMES.get(col, col),
                "input_value": str(row_dict.get(col, "")),
                "shap_value": round(float(val), 5),
                "abs_shap": round(abs(float(val)), 5),
                "direction": "protective" if val >= 0 else "non_protective",
            }
        )

    contributions.sort(key=lambda x: x["abs_shap"], reverse=True)
    top_pos = [c for c in contributions if c["shap_value"] > 0][:2]
    top_neg = [c for c in contributions if c["shap_value"] < 0][:2]

    parts = []
    if top_pos:
        pos_str = ", ".join(f"{c['label']} (+{c['shap_value']:.3f})" for c in top_pos)
        parts.append(f"Factors pushing toward protective behavior: {pos_str}.")
    if top_neg:
        neg_str = ", ".join(f"{c['label']} ({c['shap_value']:.3f})" for c in top_neg)
        parts.append(f"Factors pulling toward non-protective behavior: {neg_str}.")

    return {
        "base_value": round(float(base_val), 5),
        "contributions": contributions,
        "summary_text": " ".join(parts) if parts else "Balanced feature contributions around the model baseline.",
        "disclaimer": (
            "SHAP contributions describe how each feature influenced this model's output relative to the "
            "training baseline; they do not represent a proven causal relationship."
        ),
    }
