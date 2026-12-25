import os
import joblib
import pandas as pd

from ..extensions import db
from ..models import ModelRegistry, ModelVersion
from .dataset import FEATURE_COLUMNS, generate_demo_dataset
from .pipeline import ALGORITHM_CATALOG, train_and_evaluate_all
from .recommender import generate_recommendations
from .shap_explainer import explain_single_prediction


def ensure_models_trained(artifact_dir: str, is_demo: bool = True) -> ModelVersion:
    """Ensure at least one active ModelVersion exists; train demo models if empty."""
    active = ModelVersion.query.filter_by(is_active=True).first()
    if active and os.path.exists(active.artifact_path):
        return active

    df = generate_demo_dataset(n_samples=987, seed=42)
    report = train_and_evaluate_all(
        df=df,
        artifact_dir=artifact_dir,
        version_tag="demo-v1.0.0",
        seed=42,
        is_demo_data=is_demo,
    )
    return persist_training_report(report)


def persist_training_report(report: dict) -> ModelVersion:
    """Save all 7 trained models to ModelRegistry / ModelVersion and activate the best one."""
    # Deactivate existing active models
    ModelVersion.query.update({"is_active": False})

    recommended_key = report["recommended_algorithm"]
    activated_version = None

    for algo_key, model_info in report["models"].items():
        reg = ModelRegistry.query.filter_by(algorithm_key=algo_key).first()
        if not reg:
            meta = ALGORITHM_CATALOG[algo_key]
            reg = ModelRegistry(
                algorithm_key=algo_key,
                display_name=meta["display_name"],
                description=meta["description"],
            )
            db.session.add(reg)
            db.session.flush()

        is_best = algo_key == recommended_key
        mv = ModelVersion(
            registry_id=reg.id,
            version_tag=report["version_tag"],
            artifact_path=model_info["artifact_path"],
            is_active=is_best,
            is_demo_data=report["is_demo_data"],
            metrics_json={
                **model_info["metrics"],
                "cv_roc_auc": model_info["cv_roc_auc"],
                "best_params": model_info["best_params"],
            },
            global_shap_json=model_info["global_shap"],
            feature_names_json=FEATURE_COLUMNS,
        )
        db.session.add(mv)
        if is_best:
            activated_version = mv

    db.session.commit()
    return activated_version


def run_prediction_for_scores(construct_scores: dict, artifact_dir: str, model_version_id: str = None) -> dict:
    """Run real model inference + real SHAP explanation + recommendations."""
    if model_version_id:
        mv = ModelVersion.query.get(model_version_id)
    else:
        mv = ModelVersion.query.filter_by(is_active=True).first()

    if not mv or not os.path.exists(mv.artifact_path):
        mv = ensure_models_trained(artifact_dir)

    bundle = joblib.load(mv.artifact_path)
    pipeline = bundle["pipeline"]

    row = {col: construct_scores[col] for col in FEATURE_COLUMNS}
    input_df = pd.DataFrame([row])

    prob_protective = float(pipeline.predict_proba(input_df)[0, 1])
    pred_label = int(prob_protective >= 0.5)
    pred_class_name = "Protective Behavior" if pred_label == 1 else "Non-Protective Behavior"
    confidence = prob_protective if pred_label == 1 else (1.0 - prob_protective)

    shap_result = explain_single_prediction(bundle, input_df)
    recs = generate_recommendations(construct_scores, pred_label, shap_result["contributions"])

    return {
        "model_version": mv,
        "predicted_label": pred_label,
        "predicted_class_name": pred_class_name,
        "probability_protective": round(prob_protective, 4),
        "confidence_score": round(confidence, 4),
        "is_demo_model": mv.is_demo_data,
        "explanation": shap_result,
        "recommendations": recs,
    }
