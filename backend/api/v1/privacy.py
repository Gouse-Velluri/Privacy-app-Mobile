from datetime import datetime, timezone
from flask import Blueprint, jsonify, request
from flask_jwt_extended import get_jwt_identity, jwt_required

from ...extensions import db
from ...models import (
    Assessment,
    AuditLog,
    ConsentRecord,
    Prediction,
    Recommendation,
    User,
    UserAction,
)

privacy_bp = Blueprint("privacy", __name__, url_prefix="/privacy")


@privacy_bp.get("/consent")
@jwt_required()
def get_consent():
    user_id = get_jwt_identity()
    consent = (
        ConsentRecord.query.filter_by(user_id=user_id)
        .order_by(ConsentRecord.updated_at.desc())
        .first()
    )
    if not consent:
        consent = ConsentRecord(user_id=user_id)
        db.session.add(consent)
        db.session.commit()

    return jsonify(
        {
            "consent_version": consent.consent_version,
            "assessment_collection_consented": consent.assessment_collection_consented,
            "ml_processing_consented": consent.ml_processing_consented,
            "research_anonymized_sharing": consent.research_anonymized_sharing,
            "push_notifications_consented": consent.push_notifications_consented,
            "withdrawn_at": consent.withdrawn_at.isoformat() if consent.withdrawn_at else None,
            "updated_at": consent.updated_at.isoformat(),
        }
    )


@privacy_bp.patch("/consent")
@jwt_required()
def update_consent():
    user_id = get_jwt_identity()
    data = request.get_json(silent=True) or {}

    consent = (
        ConsentRecord.query.filter_by(user_id=user_id)
        .order_by(ConsentRecord.updated_at.desc())
        .first()
    )
    if not consent:
        consent = ConsentRecord(user_id=user_id)
        db.session.add(consent)

    for field in [
        "assessment_collection_consented",
        "ml_processing_consented",
        "research_anonymized_sharing",
        "push_notifications_consented",
    ]:
        if field in data:
            setattr(consent, field, bool(data[field]))

    if not consent.assessment_collection_consented or not consent.ml_processing_consented:
        consent.withdrawn_at = datetime.now(timezone.utc)
    else:
        consent.withdrawn_at = None

    db.session.add(
        AuditLog(
            actor_user_id=user_id,
            action="consent_updated",
            target_type="consent_record",
            target_id=consent.id,
            details_json=data,
            ip_address=request.remote_addr,
        )
    )
    db.session.commit()

    return jsonify(
        {
            "message": "Consent preferences updated.",
            "assessment_collection_consented": consent.assessment_collection_consented,
            "ml_processing_consented": consent.ml_processing_consented,
            "research_anonymized_sharing": consent.research_anonymized_sharing,
            "push_notifications_consented": consent.push_notifications_consented,
            "withdrawn_at": consent.withdrawn_at.isoformat() if consent.withdrawn_at else None,
        }
    )


@privacy_bp.post("/export")
@jwt_required()
def export_user_data():
    user_id = get_jwt_identity()
    user = User.query.get_or_404(user_id)

    assessments = Assessment.query.filter_by(user_id=user_id).all()
    predictions = Prediction.query.filter_by(user_id=user_id).all()
    recs = Recommendation.query.filter_by(user_id=user_id).all()
    actions = UserAction.query.filter_by(user_id=user_id).all()
    consents = ConsentRecord.query.filter_by(user_id=user_id).all()

    db.session.add(
        AuditLog(
            actor_user_id=user_id,
            action="user_data_exported",
            target_type="user",
            target_id=user_id,
            ip_address=request.remote_addr,
        )
    )
    db.session.commit()

    return jsonify(
        {
            "exported_at": datetime.now(timezone.utc).isoformat(),
            "user": {
                "id": user.id,
                "email": user.email,
                "display_name": user.profile.display_name if user.profile else "",
            },
            "consents": [
                {
                    "version": c.consent_version,
                    "assessment_collection_consented": c.assessment_collection_consented,
                    "ml_processing_consented": c.ml_processing_consented,
                    "research_anonymized_sharing": c.research_anonymized_sharing,
                    "push_notifications_consented": c.push_notifications_consented,
                    "updated_at": c.updated_at.isoformat(),
                }
                for c in consents
            ],
            "assessments": [
                {
                    "id": a.id,
                    "app_name_label": a.app_name_label,
                    "construct_scores": a.construct_scores_json,
                    "created_at": a.created_at.isoformat(),
                }
                for a in assessments
            ],
            "predictions": [
                {
                    "id": p.id,
                    "predicted_class_name": p.predicted_class_name,
                    "probability_protective": p.probability_protective,
                    "created_at": p.created_at.isoformat(),
                }
                for p in predictions
            ],
            "recommendations": [
                {
                    "id": r.id,
                    "title": r.title,
                    "is_completed": r.is_completed,
                }
                for r in recs
            ],
            "actions_count": len(actions),
        }
    )


@privacy_bp.delete("/account")
@jwt_required()
def delete_account():
    user_id = get_jwt_identity()
    user = User.query.get_or_404(user_id)

    db.session.add(
        AuditLog(
            actor_user_id=user_id,
            action="user_account_deleted",
            target_type="user",
            target_id=user_id,
            ip_address=request.remote_addr,
        )
    )
    db.session.delete(user)
    db.session.commit()
    return jsonify({"message": "Account and all associated personal data have been permanently deleted."})
