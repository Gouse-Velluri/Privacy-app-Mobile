import os
import joblib
import numpy as np
import pandas as pd
from lightgbm import LGBMClassifier
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import RandomForestClassifier
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    average_precision_score,
    brier_score_loss,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
    roc_auc_score,
)
from sklearn.model_selection import GridSearchCV, StratifiedKFold, train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.svm import SVC
from sklearn.tree import DecisionTreeClassifier
from xgboost import XGBClassifier

from .dataset import CATEGORICAL_FEATURES, FEATURE_COLUMNS, NUMERIC_FEATURES, TARGET_COLUMN
from .shap_explainer import compute_global_shap

ALGORITHM_CATALOG = {
    "logistic_regression": {
        "display_name": "Logistic Regression",
        "description": "Interpretable linear baseline with L2 regularization.",
    },
    "decision_tree": {
        "display_name": "Decision Tree",
        "description": "Single non-linear decision tree classifier.",
    },
    "random_forest": {
        "display_name": "Random Forest",
        "description": "Bagged ensemble of decision trees.",
    },
    "knn": {
        "display_name": "K-Nearest Neighbors",
        "description": "Instance-based distance classifier.",
    },
    "svm": {
        "display_name": "Support Vector Machine",
        "description": "RBF-kernel margin classifier with Platt probability calibration.",
    },
    "xgboost": {
        "display_name": "XGBoost",
        "description": "Regularized gradient-boosted decision trees.",
    },
    "lightgbm": {
        "display_name": "LightGBM",
        "description": "Histogram-based gradient boosting for fast tabular inference.",
    },
}


def build_preprocessor() -> ColumnTransformer:
    numeric_transformer = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", StandardScaler()),
        ]
    )
    categorical_transformer = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="most_frequent")),
            ("onehot", OneHotEncoder(handle_unknown="ignore", sparse_output=False)),
        ]
    )
    return ColumnTransformer(
        transformers=[
            ("num", numeric_transformer, NUMERIC_FEATURES),
            ("cat", categorical_transformer, CATEGORICAL_FEATURES),
        ]
    )


def _get_estimator_and_grid(algo_key: str, seed: int, scale_pos_weight: float):
    if algo_key == "logistic_regression":
        return (
            LogisticRegression(max_iter=1000, class_weight="balanced", random_state=seed),
            {"clf__C": [0.1, 1.0, 10.0]},
        )
    if algo_key == "decision_tree":
        return (
            DecisionTreeClassifier(class_weight="balanced", random_state=seed),
            {"clf__max_depth": [3, 5, 8, None], "clf__min_samples_leaf": [2, 5, 10]},
        )
    if algo_key == "random_forest":
        return (
            RandomForestClassifier(class_weight="balanced", random_state=seed, n_jobs=-1),
            {"clf__n_estimators": [100, 200], "clf__max_depth": [6, 10, None]},
        )
    if algo_key == "knn":
        return (
            KNeighborsClassifier(),
            {"clf__n_neighbors": [5, 9, 15], "clf__weights": ["uniform", "distance"]},
        )
    if algo_key == "svm":
        return (
            SVC(probability=True, class_weight="balanced", random_state=seed),
            {"clf__C": [0.5, 1.0, 2.0], "clf__kernel": ["rbf", "linear"]},
        )
    if algo_key == "xgboost":
        return (
            XGBClassifier(
                random_state=seed,
                eval_metric="logloss",
                scale_pos_weight=scale_pos_weight,
                n_jobs=-1,
            ),
            {"clf__n_estimators": [100, 180], "clf__max_depth": [3, 5], "clf__learning_rate": [0.05, 0.1]},
        )
    if algo_key == "lightgbm":
        return (
            LGBMClassifier(
                random_state=seed,
                class_weight="balanced",
                verbose=-1,
                n_jobs=-1,
            ),
            {"clf__n_estimators": [100, 180], "clf__max_depth": [4, 6], "clf__learning_rate": [0.05, 0.1]},
        )
    raise ValueError(f"Unknown algorithm key: {algo_key}")


def train_and_evaluate_all(
    df: pd.DataFrame,
    artifact_dir: str,
    version_tag: str = "v1.0.0",
    seed: int = 42,
    is_demo_data: bool = True,
) -> dict:
    """
    Unified leakage-safe training, hyperparameter tuning, evaluation, and
    SHAP global importance computation for all 7 algorithms.
    """
    os.makedirs(artifact_dir, exist_ok=True)

    X = df[FEATURE_COLUMNS].copy()
    y = df[TARGET_COLUMN].astype(int).values

    # Class imbalance analysis
    pos_count = int((y == 1).sum())
    neg_count = int((y == 0).sum())
    scale_pos_weight = float(neg_count / max(pos_count, 1))
    imbalance_info = {
        "positive_protective": pos_count,
        "negative_non_protective": neg_count,
        "positive_ratio": round(pos_count / len(y), 4),
        "scale_pos_weight": round(scale_pos_weight, 4),
    }

    # Stratified train/test split (80/20)
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.20, stratify=y, random_state=seed
    )

    cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=seed)
    results = {}
    best_algo = None
    best_score = -1.0

    for algo_key, meta in ALGORITHM_CATALOG.items():
        estimator, param_grid = _get_estimator_and_grid(algo_key, seed, scale_pos_weight)
        pipeline = Pipeline(steps=[("preprocessor", build_preprocessor()), ("clf", estimator)])

        search = GridSearchCV(
            pipeline,
            param_grid=param_grid,
            cv=cv,
            scoring="roc_auc",
            n_jobs=-1,
            refit=True,
        )
        search.fit(X_train, y_train)
        best_pipe = search.best_estimator_

        y_pred = best_pipe.predict(X_test)
        y_prob = best_pipe.predict_proba(X_test)[:, 1]

        acc = float(accuracy_score(y_test, y_pred))
        prec = float(precision_score(y_test, y_pred, zero_division=0))
        rec = float(recall_score(y_test, y_pred, zero_division=0))
        f1 = float(f1_score(y_test, y_pred, zero_division=0))
        roc_auc = float(roc_auc_score(y_test, y_prob))
        pr_auc = float(average_precision_score(y_test, y_prob))
        brier = float(brier_score_loss(y_test, y_prob))
        cm = confusion_matrix(y_test, y_pred).tolist()
        cls_rep = classification_report(y_test, y_pred, output_dict=True, zero_division=0)

        # Global SHAP on test sample
        global_shap = compute_global_shap(best_pipe, X_train, X_test)

        # Persist artifact bundle (pipeline + background sample for KernelExplainer fallback)
        artifact_filename = f"{algo_key}_{version_tag}.joblib"
        artifact_path = os.path.join(artifact_dir, artifact_filename)
        joblib.dump(
            {
                "pipeline": best_pipe,
                "algorithm_key": algo_key,
                "version_tag": version_tag,
                "feature_columns": FEATURE_COLUMNS,
                "background_sample": X_train.sample(min(50, len(X_train)), random_state=seed),
                "is_demo_data": is_demo_data,
            },
            artifact_path,
        )

        # Composite selection metric: ROC-AUC (60%) + F1 (40%) rather than accuracy alone
        selection_score = 0.6 * roc_auc + 0.4 * f1
        if selection_score > best_score:
            best_score = selection_score
            best_algo = algo_key

        results[algo_key] = {
            "algorithm_key": algo_key,
            "display_name": meta["display_name"],
            "artifact_path": artifact_path,
            "best_params": search.best_params_,
            "cv_roc_auc": round(float(search.best_score_), 4),
            "metrics": {
                "accuracy": round(acc, 4),
                "precision": round(prec, 4),
                "recall": round(rec, 4),
                "f1_score": round(f1, 4),
                "roc_auc": round(roc_auc, 4),
                "pr_auc": round(pr_auc, 4),
                "brier_score": round(brier, 4),
                "selection_score": round(selection_score, 4),
                "confusion_matrix": cm,
                "classification_report": cls_rep,
            },
            "global_shap": global_shap,
        }

    return {
        "version_tag": version_tag,
        "seed": seed,
        "is_demo_data": is_demo_data,
        "n_rows": int(len(df)),
        "imbalance": imbalance_info,
        "recommended_algorithm": best_algo,
        "paper_reference_note": (
            "Paper reference values (XGBoost AUC=0.809, Random Forest Accuracy=0.758, F1=0.813) "
            "are research benchmarks only; current metrics reflect the active dataset."
        ),
        "models": results,
    }
