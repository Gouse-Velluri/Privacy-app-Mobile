from datetime import datetime, timezone
from flask import Blueprint, jsonify, request
from flask_jwt_extended import (
    create_access_token,
    create_refresh_token,
    get_jwt,
    get_jwt_identity,
    jwt_required,
)

from ...extensions import bcrypt, db, limiter
from ...models import (
    AuditLog,
    ConsentRecord,
    DeviceSession,
    NotificationPreference,
    User,
    UserProfile,
)

auth_bp = Blueprint("auth", __name__, url_prefix="/auth")


def _log_audit(actor_id, action, target_type=None, target_id=None, details=None):
    db.session.add(
        AuditLog(
            actor_user_id=actor_id,
            action=action,
            target_type=target_type,
            target_id=target_id,
            details_json=details or {},
            ip_address=request.remote_addr,
        )
    )


@auth_bp.post("/register")
@limiter.limit("10 per minute")
def register():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""
    display_name = (data.get("display_name") or "").strip()

    if not email or "@" not in email:
        return jsonify({"error": "A valid email address is required."}), 400
    if len(password) < 8:
        return jsonify({"error": "Password must be at least 8 characters long."}), 400
    if not display_name:
        return jsonify({"error": "Display name is required."}), 400
    if User.query.filter_by(email=email).first():
        return jsonify({"error": "An account with this email already exists."}), 409

    user = User(
        email=email,
        password_hash=bcrypt.generate_password_hash(password).decode("utf-8"),
        role="user",
    )
    db.session.add(user)
    db.session.flush()

    profile = UserProfile(
        user_id=user.id,
        display_name=display_name,
        age_group=data.get("age_group"),
        primary_mobile_os=data.get("primary_mobile_os", "Android"),
    )
    consent = ConsentRecord(
        user_id=user.id,
        consent_version="1.0",
        assessment_collection_consented=bool(data.get("assessment_collection_consented", False)),
        ml_processing_consented=bool(data.get("ml_processing_consented", False)),
        research_anonymized_sharing=bool(data.get("research_anonymized_sharing", False)),
        push_notifications_consented=bool(data.get("push_notifications_consented", False)),
    )
    notif = NotificationPreference(user_id=user.id)

    db.session.add_all([profile, consent, notif])
    _log_audit(user.id, "user_registered", "user", user.id)
    db.session.commit()

    access_token = create_access_token(identity=user.id, additional_claims={"role": user.role})
    refresh_token = create_refresh_token(identity=user.id)

    return (
        jsonify(
            {
                "message": "Registration successful.",
                "access_token": access_token,
                "refresh_token": refresh_token,
                "user": {
                    "id": user.id,
                    "email": user.email,
                    "role": user.role,
                    "display_name": profile.display_name,
                },
            }
        ),
        201,
    )


@auth_bp.post("/login")
@limiter.limit("15 per minute")
def login():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""

    user = User.query.filter_by(email=email).first()
    if not user or not user.is_active or not bcrypt.check_password_hash(user.password_hash, password):
        return jsonify({"error": "Invalid email or password."}), 401

    access_token = create_access_token(identity=user.id, additional_claims={"role": user.role})
    refresh_token = create_refresh_token(identity=user.id)

    _log_audit(user.id, "user_logged_in", "user", user.id)
    db.session.commit()

    return jsonify(
        {
            "access_token": access_token,
            "refresh_token": refresh_token,
            "user": {
                "id": user.id,
                "email": user.email,
                "role": user.role,
                "display_name": user.profile.display_name if user.profile else user.email,
            },
        }
    )


@auth_bp.post("/refresh")
@jwt_required(refresh=True)
def refresh():
    user_id = get_jwt_identity()
    user = User.query.get(user_id)
    if not user or not user.is_active:
        return jsonify({"error": "Account unavailable."}), 401

    new_access = create_access_token(identity=user.id, additional_claims={"role": user.role})
    return jsonify({"access_token": new_access})


@auth_bp.post("/logout")
@jwt_required()
def logout():
    jwt_data = get_jwt()
    user_id = get_jwt_identity()
    jti = jwt_data.get("jti")
    if jti and not DeviceSession.query.filter_by(jti=jti).first():
        db.session.add(DeviceSession(user_id=user_id, jti=jti, is_revoked=True))
    _log_audit(user_id, "user_logged_out", "user", user_id)
    db.session.commit()
    return jsonify({"message": "Logged out successfully."})


@auth_bp.get("/me")
@jwt_required()
def get_me():
    user_id = get_jwt_identity()
    user = User.query.get_or_404(user_id)
    pref = user.notification_pref
    return jsonify(
        {
            "id": user.id,
            "email": user.email,
            "role": user.role,
            "profile": {
                "display_name": user.profile.display_name if user.profile else "",
                "age_group": user.profile.age_group if user.profile else None,
                "primary_mobile_os": user.profile.primary_mobile_os if user.profile else "Android",
                "privacy_awareness_level": user.profile.privacy_awareness_level if user.profile else None,
            },
            "notifications": {
                "weekly_reminder_enabled": pref.weekly_reminder_enabled if pref else False,
                "recommendation_nudges_enabled": pref.recommendation_nudges_enabled if pref else False,
                "preferred_day": pref.preferred_day if pref else "Sunday",
                "preferred_hour": pref.preferred_hour if pref else 10,
            },
        }
    )


@auth_bp.patch("/me")
@jwt_required()
def update_me():
    user_id = get_jwt_identity()
    user = User.query.get_or_404(user_id)
    data = request.get_json(silent=True) or {}

    if user.profile:
        if "display_name" in data and str(data["display_name"]).strip():
            user.profile.display_name = str(data["display_name"]).strip()
        if "age_group" in data:
            user.profile.age_group = data["age_group"]
        if "primary_mobile_os" in data:
            user.profile.primary_mobile_os = data["primary_mobile_os"]
        if "privacy_awareness_level" in data:
            user.profile.privacy_awareness_level = data["privacy_awareness_level"]

    if "notifications" in data and user.notification_pref:
        n = data["notifications"]
        consent = ConsentRecord.query.filter_by(user_id=user.id).order_by(ConsentRecord.updated_at.desc()).first()
        if "weekly_reminder_enabled" in n:
            if n["weekly_reminder_enabled"] and (not consent or not consent.push_notifications_consented):
                return jsonify({"error": "Explicit push notification consent is required before enabling reminders."}), 403
            user.notification_pref.weekly_reminder_enabled = bool(n["weekly_reminder_enabled"])
        if "recommendation_nudges_enabled" in n:
            user.notification_pref.recommendation_nudges_enabled = bool(n["recommendation_nudges_enabled"])
        if "preferred_day" in n:
            user.notification_pref.preferred_day = str(n["preferred_day"])
        if "preferred_hour" in n:
            user.notification_pref.preferred_hour = int(n["preferred_hour"])

    user.updated_at = datetime.now(timezone.utc)
    db.session.commit()
    return jsonify({"message": "Profile updated."})


@auth_bp.post("/forgot-password")
@limiter.limit("10 per minute")
def forgot_password():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()
    if not email or "@" not in email:
        return jsonify({"error": "A valid email address is required."}), 400
    # Never leak whether an email exists
    return jsonify({"message": "If an account exists for this email, password reset instructions have been sent."})


@auth_bp.post("/change-password")
@jwt_required()
def change_password():
    user_id = get_jwt_identity()
    user = User.query.get_or_404(user_id)
    data = request.get_json(silent=True) or {}
    current_pw = data.get("current_password") or ""
    new_pw = data.get("new_password") or ""
    if not bcrypt.check_password_hash(user.password_hash, current_pw):
        return jsonify({"error": "Current password is incorrect."}), 401
    if len(new_pw) < 8:
        return jsonify({"error": "New password must be at least 8 characters long."}), 400
    user.password_hash = bcrypt.generate_password_hash(new_pw).decode("utf-8")
    db.session.commit()
    return jsonify({"message": "Password updated successfully."})
