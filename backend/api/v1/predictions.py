from flask import Blueprint, current_app, jsonify, request
from flask_jwt_extended import get_jwt_identity, jwt_required

from ...extensions import db
from ...ml.service import run_prediction_for_scores
from ...models import (
    Assessment,
    AuditLog,
    ConsentRecord,
    Prediction,
    PredictionExplanation,
    Recommendation,
)

predictions_bp = Blueprint("predictions", __name__, url_prefix="/predictions")


@predictions_bp.post("")
@jwt_required()
def create_prediction():
    user_id = get_jwt_identity()
    consent = (
        ConsentRecord.query.filter_by(user_id=user_id)
        .order_by(ConsentRecord.updated_at.desc())
        .first()
    )
    if not consent or not consent.ml_processing_consented:
        return jsonify({"error": "Explicit ML processing consent is required."}), 403

    data = request.get_json(silent=True) or {}
    assessment_id = data.get("assessment_id")
    if not assessment_id:
        return jsonify({"error": "assessment_id is required."}), 400

    assessment = Assessment.query.filter_by(id=assessment_id, user_id=user_id).first()
    if not assessment:
        return jsonify({"error": "Assessment not found."}), 404

    result = run_prediction_for_scores(
        construct_scores=assessment.construct_scores_json,
        artifact_dir=current_app.config["MODEL_STORAGE_DIR"],
        model_version_id=data.get("model_version_id"),
    )

    mv = result["model_version"]
    pred = Prediction(
        assessment_id=assessment.id,
        user_id=user_id,
        model_version_id=mv.id,
        predicted_label=result["predicted_label"],
        predicted_class_name=result["predicted_class_name"],
        probability_protective=result["probability_protective"],
        confidence_score=result["confidence_score"],
        is_demo_model=result["is_demo_model"],
    )
    db.session.add(pred)
    db.session.flush()

    exp_data = result["explanation"]
    exp = PredictionExplanation(
        prediction_id=pred.id,
        base_value=exp_data["base_value"],
        shap_values_json=exp_data["contributions"],
        summary_text=exp_data["summary_text"],
        disclaimer=exp_data["disclaimer"],
    )
    db.session.add(exp)

    rec_models = []
    for r in result["recommendations"]:
        rec = Recommendation(
            prediction_id=pred.id,
            user_id=user_id,
            title=r["title"],
            reason=r["reason"],
            suggested_action=r["suggested_action"],
            priority=r["priority"],
            category=r["category"],
        )
        db.session.add(rec)
        rec_models.append(rec)

    assessment.status = "predicted"
    db.session.add(
        AuditLog(
            actor_user_id=user_id,
            action="prediction_generated",
            target_type="prediction",
            target_id=pred.id,
            details_json={"model_version_id": mv.id},
            ip_address=request.remote_addr,
        )
    )
    db.session.commit()

    return (
        jsonify(
            {
                "id": pred.id,
                "assessment_id": assessment.id,
                "model_algorithm": mv.registry.display_name if mv.registry else "ML Model",
                "model_version_tag": mv.version_tag,
                "is_demo_model": pred.is_demo_model,
                "predicted_label": pred.predicted_label,
                "predicted_class_name": pred.predicted_class_name,
                "probability_protective": pred.probability_protective,
                "confidence_score": pred.confidence_score,
                "created_at": pred.created_at.isoformat(),
                "explanation": {
                    "base_value": exp.base_value,
                    "contributions": exp.shap_values_json,
                    "summary_text": exp.summary_text,
                    "disclaimer": exp.disclaimer,
                },
                "recommendations": [
                    {
                        "id": rec.id,
                        "title": rec.title,
                        "reason": rec.reason,
                        "suggested_action": rec.suggested_action,
                        "priority": rec.priority,
                        "category": rec.category,
                        "is_completed": rec.is_completed,
                    }
                    for rec in rec_models
                ],
            }
        ),
        201,
    )


@predictions_bp.get("/<prediction_id>")
@jwt_required()
def get_prediction(prediction_id):
    user_id = get_jwt_identity()
    pred = Prediction.query.filter_by(id=prediction_id, user_id=user_id).first()
    if not pred:
        return jsonify({"error": "Prediction not found."}), 404

    mv = pred.model_version
    return jsonify(
        {
            "id": pred.id,
            "assessment_id": pred.assessment_id,
            "model_algorithm": mv.registry.display_name if mv and mv.registry else "ML Model",
            "model_version_tag": mv.version_tag if mv else "",
            "is_demo_model": pred.is_demo_model,
            "predicted_label": pred.predicted_label,
            "predicted_class_name": pred.predicted_class_name,
            "probability_protective": pred.probability_protective,
            "confidence_score": pred.confidence_score,
            "created_at": pred.created_at.isoformat(),
        }
    )


@predictions_bp.get("/<prediction_id>/explanation")
@jwt_required()
def get_prediction_explanation(prediction_id):
    user_id = get_jwt_identity()
    pred = Prediction.query.filter_by(id=prediction_id, user_id=user_id).first()
    if not pred:
        return jsonify({"error": "Prediction not found."}), 404

    exp = pred.explanations.first()
    if not exp:
        return jsonify({"error": "Explanation not found."}), 404

    return jsonify(
        {
            "prediction_id": pred.id,
            "base_value": exp.base_value,
            "contributions": exp.shap_values_json,
            "summary_text": exp.summary_text,
            "disclaimer": exp.disclaimer,
            "global_shap": pred.model_version.global_shap_json if pred.model_version else [],
        }
    )


@predictions_bp.get("/models/performance")
@jwt_required()
def get_models_performance():
    from ...ml.service import ensure_models_trained
    from ...models import ModelRegistry, ModelVersion

    if not ModelVersion.query.filter_by(is_active=True).first():
        ensure_models_trained(current_app.config["MODEL_STORAGE_DIR"])

    registries = ModelRegistry.query.all()
    models_out = []
    for reg in registries:
        mv = reg.versions.order_by(ModelVersion.trained_at.desc()).first()
        if mv:
            models_out.append(
                {
                    "algorithm_key": reg.algorithm_key,
                    "display_name": reg.display_name,
                    "version_tag": mv.version_tag,
                    "is_active": mv.is_active,
                    "is_demo_data": mv.is_demo_data,
                    "metrics": mv.metrics_json,
                    "global_shap": mv.global_shap_json,
                }
            )
    models_out.sort(key=lambda m: (m["metrics"] or {}).get("roc_auc", 0), reverse=True)
    return jsonify({"models": models_out})
