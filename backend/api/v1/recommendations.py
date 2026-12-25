from datetime import datetime, timezone
from flask import Blueprint, jsonify, request
from flask_jwt_extended import get_jwt_identity, jwt_required

from ...extensions import db
from ...models import Recommendation, UserAction

recommendations_bp = Blueprint("recommendations", __name__, url_prefix="/recommendations")


@recommendations_bp.get("")
@jwt_required()
def list_recommendations():
    user_id = get_jwt_identity()
    prediction_id = request.args.get("prediction_id")

    query = Recommendation.query.filter_by(user_id=user_id)
    if prediction_id:
        query = query.filter_by(prediction_id=prediction_id)

    recs = query.order_by(Recommendation.created_at.desc()).all()
    total = len(recs)
    completed = sum(1 for r in recs if r.is_completed)

    return jsonify(
        {
            "summary": {
                "total": total,
                "completed": completed,
                "pending": total - completed,
                "note": "Completion status reflects self-reported user actions, not automated OS inspection.",
            },
            "recommendations": [
                {
                    "id": r.id,
                    "prediction_id": r.prediction_id,
                    "title": r.title,
                    "reason": r.reason,
                    "suggested_action": r.suggested_action,
                    "priority": r.priority,
                    "category": r.category,
                    "is_completed": r.is_completed,
                    "completed_at": r.completed_at.isoformat() if r.completed_at else None,
                    "created_at": r.created_at.isoformat(),
                }
                for r in recs
            ],
        }
    )


@recommendations_bp.patch("/<rec_id>/complete")
@jwt_required()
def toggle_recommendation_complete(rec_id):
    user_id = get_jwt_identity()
    rec = Recommendation.query.filter_by(id=rec_id, user_id=user_id).first()
    if not rec:
        return jsonify({"error": "Recommendation not found."}), 404

    data = request.get_json(silent=True) or {}
    completed = bool(data.get("is_completed", True))
    rec.is_completed = completed
    rec.completed_at = datetime.now(timezone.utc) if completed else None

    if completed:
        db.session.add(
            UserAction(
                user_id=user_id,
                recommendation_id=rec.id,
                action_type="self_reported_completion",
                notes=data.get("notes", ""),
                is_self_reported=True,
            )
        )

    db.session.commit()
    return jsonify(
        {
            "id": rec.id,
            "is_completed": rec.is_completed,
            "completed_at": rec.completed_at.isoformat() if rec.completed_at else None,
        }
    )
