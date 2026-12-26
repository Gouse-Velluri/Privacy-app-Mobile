from collections import defaultdict
from datetime import datetime, timezone
from flask import Blueprint, jsonify, request
from flask_jwt_extended import get_jwt_identity, jwt_required

from ...extensions import db
from ...models import (
    Assessment,
    AssessmentResponse,
    AuditLog,
    ConsentRecord,
    Prediction,
    Question,
    Questionnaire,
    QuestionnaireVersion,
)

questionnaire_bp = Blueprint("questionnaire", __name__)


def _get_active_version():
    q = Questionnaire.query.filter_by(is_active=True).first()
    if not q:
        return None, None
    qv = (
        QuestionnaireVersion.query.filter_by(questionnaire_id=q.id, is_published=True)
        .order_by(QuestionnaireVersion.created_at.desc())
        .first()
    )
    return q, qv


@questionnaire_bp.get("/questionnaire")
@jwt_required()
def get_questionnaire():
    q, qv = _get_active_version()
    if not q or not qv:
        return jsonify({"error": "No active questionnaire configured."}), 404

    questions = (
        Question.query.filter_by(version_id=qv.id)
        .order_by(Question.display_order.asc())
        .all()
    )
    return jsonify(
        {
            "questionnaire_id": q.id,
            "code": q.code,
            "title": q.title,
            "description": q.description,
            "version_id": qv.id,
            "version_tag": qv.version_tag,
            "questions": [
                {
                    "id": item.id,
                    "question_code": item.question_code,
                    "construct": item.construct,
                    "section": item.section,
                    "prompt_text": item.prompt_text,
                    "response_type": item.response_type,
                    "scale_min": item.scale_min,
                    "scale_max": item.scale_max,
                    "scale_labels": item.scale_labels_json,
                    "reverse_coded": item.reverse_coded,
                    "is_supplementary": item.is_supplementary,
                    "is_required": item.is_required,
                    "display_order": item.display_order,
                }
                for item in questions
            ],
        }
    )


@questionnaire_bp.get("/questionnaire/schema")
@jwt_required()
def get_questionnaire_schema():
    _, qv = _get_active_version()
    if not qv:
        return jsonify({"error": "No active questionnaire version."}), 404
    questions = Question.query.filter_by(version_id=qv.id).order_by(Question.display_order.asc()).all()
    constructs = defaultdict(list)
    for item in questions:
        constructs[item.construct].append(
            {
                "question_code": item.question_code,
                "section": item.section,
                "response_type": item.response_type,
                "scale_min": item.scale_min,
                "scale_max": item.scale_max,
                "reverse_coded": item.reverse_coded,
                "is_supplementary": item.is_supplementary,
            }
        )
    return jsonify(
        {
            "version_id": qv.id,
            "version_tag": qv.version_tag,
            "constructs": dict(constructs),
        }
    )


@questionnaire_bp.post("/assessments")
@jwt_required()
def submit_assessment():
    user_id = get_jwt_identity()

    # Enforce explicit consent before collecting assessment data
    consent = (
        ConsentRecord.query.filter_by(user_id=user_id)
        .order_by(ConsentRecord.updated_at.desc())
        .first()
    )
    if not consent or not consent.assessment_collection_consented or not consent.ml_processing_consented:
        return jsonify({"error": "Explicit consent for assessment collection and ML processing is required."}), 403

    data = request.get_json(silent=True) or {}
    submission_token = data.get("submission_token")
    if submission_token and Assessment.query.filter_by(submission_token=submission_token).first():
        return jsonify({"error": "Duplicate submission detected."}), 409

    _, qv = _get_active_version()
    if not qv:
        return jsonify({"error": "No active questionnaire version."}), 404

    answers = data.get("answers") or {}
    if not isinstance(answers, dict) or not answers:
        return jsonify({"error": "Assessment answers map is required."}), 400

    questions = Question.query.filter_by(version_id=qv.id).all()
    q_by_code = {item.question_code: item for item in questions}

    # Validate required questions
    missing = [item.question_code for item in questions if item.is_required and item.question_code not in answers]
    if missing:
        return jsonify({"error": f"Missing required answers: {', '.join(missing)}"}), 400

    assessment = Assessment(
        user_id=user_id,
        questionnaire_version_id=qv.id,
        app_name_label=(data.get("app_name_label") or "Evaluated Mobile App").strip()[:120],
        app_category=(data.get("app_category") or "General").strip()[:64],
        submission_token=submission_token,
        status="submitted",
        submitted_at=datetime.now(timezone.utc),
    )
    db.session.add(assessment)
    db.session.flush()

    construct_buckets = defaultdict(list)
    categorical_scores = {}

    for code, raw_val in answers.items():
        q_item = q_by_code.get(code)
        if not q_item:
            continue

        scored_val = None
        if q_item.response_type in ("likert", "integer"):
            try:
                num = float(raw_val)
            except (TypeError, ValueError):
                return jsonify({"error": f"Invalid numeric answer for {code}."}), 400
            if q_item.scale_min is not None and num < q_item.scale_min:
                return jsonify({"error": f"Answer for {code} below minimum ({q_item.scale_min})."}), 400
            if q_item.scale_max is not None and num > q_item.scale_max:
                return jsonify({"error": f"Answer for {code} above maximum ({q_item.scale_max})."}), 400

            if q_item.reverse_coded and q_item.scale_min is not None and q_item.scale_max is not None:
                scored_val = float(q_item.scale_max + q_item.scale_min - num)
            else:
                scored_val = num
            construct_buckets[q_item.construct].append(scored_val)
        else:
            val_str = str(raw_val).strip().lower()
            valid_choices = {"low", "medium", "high", "critical"}
            if val_str not in valid_choices:
                return jsonify({"error": f"Invalid category for {code}. Must be one of {sorted(valid_choices)}."}), 400
            categorical_scores[q_item.construct] = val_str

        db.session.add(
            AssessmentResponse(
                assessment_id=assessment.id,
                question_id=q_item.id,
                question_code=code,
                raw_value=str(raw_val),
                scored_value=scored_val,
            )
        )

    construct_scores = {
        construct: round(sum(vals) / len(vals), 4)
        for construct, vals in construct_buckets.items()
        if vals
    }
    construct_scores.update(categorical_scores)
    assessment.construct_scores_json = construct_scores

    db.session.add(
        AuditLog(
            actor_user_id=user_id,
            action="assessment_submitted",
            target_type="assessment",
            target_id=assessment.id,
            ip_address=request.remote_addr,
        )
    )
    db.session.commit()

    return (
        jsonify(
            {
                "assessment_id": assessment.id,
                "questionnaire_version_id": qv.id,
                "app_name_label": assessment.app_name_label,
                "app_category": assessment.app_category,
                "construct_scores": construct_scores,
                "status": assessment.status,
                "submitted_at": assessment.submitted_at.isoformat(),
            }
        ),
        201,
    )


@questionnaire_bp.get("/assessments/history")
@jwt_required()
def get_assessment_history():
    user_id = get_jwt_identity()
    assessments = (
        Assessment.query.filter_by(user_id=user_id)
        .order_by(Assessment.created_at.desc())
        .all()
    )
    items = []
    for a in assessments:
        latest_pred = a.predictions.order_by(Prediction.created_at.desc()).first()
        items.append(
            {
                "id": a.id,
                "app_name_label": a.app_name_label,
                "app_category": a.app_category,
                "status": a.status,
                "construct_scores": a.construct_scores_json,
                "created_at": a.created_at.isoformat(),
                "prediction": {
                    "id": latest_pred.id,
                    "predicted_class_name": latest_pred.predicted_class_name,
                    "probability_protective": latest_pred.probability_protective,
                    "confidence_score": latest_pred.confidence_score,
                }
                if latest_pred
                else None,
            }
        )
    return jsonify({"assessments": items})


@questionnaire_bp.get("/assessments/<assessment_id>")
@jwt_required()
def get_assessment_detail(assessment_id):
    user_id = get_jwt_identity()
    a = Assessment.query.filter_by(id=assessment_id, user_id=user_id).first()
    if not a:
        return jsonify({"error": "Assessment not found."}), 404

    responses = AssessmentResponse.query.filter_by(assessment_id=a.id).all()
    latest_pred = a.predictions.order_by(Prediction.created_at.desc()).first()

    return jsonify(
        {
            "id": a.id,
            "app_name_label": a.app_name_label,
            "app_category": a.app_category,
            "status": a.status,
            "construct_scores": a.construct_scores_json,
            "created_at": a.created_at.isoformat(),
            "responses": [
                {
                    "question_code": r.question_code,
                    "raw_value": r.raw_value,
                    "scored_value": r.scored_value,
                }
                for r in responses
            ],
            "prediction_id": latest_pred.id if latest_pred else None,
        }
    )


@questionnaire_bp.delete("/assessments/<assessment_id>")
@jwt_required()
def delete_assessment(assessment_id):
    user_id = get_jwt_identity()
    a = Assessment.query.filter_by(id=assessment_id, user_id=user_id).first()
    if not a:
        return jsonify({"error": "Assessment not found."}), 404
    db.session.delete(a)
    db.session.commit()
    return jsonify({"message": "Assessment deleted."})
