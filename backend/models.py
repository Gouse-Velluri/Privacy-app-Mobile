from datetime import datetime, timezone
import uuid
from flask_login import UserMixin
from .extensions import db


def utcnow():
    return datetime.now(timezone.utc)


def gen_uuid():
    return str(uuid.uuid4())


class User(UserMixin, db.Model):
    __tablename__ = "users"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    email = db.Column(db.String(255), unique=True, nullable=False, index=True)
    password_hash = db.Column(db.String(255), nullable=False)
    role = db.Column(db.String(32), nullable=False, default="user")  # 'user' | 'researcher' | 'admin'
    is_active = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)
    updated_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow, onupdate=utcnow)

    profile = db.relationship("UserProfile", backref="user", uselist=False, cascade="all, delete-orphan")
    consents = db.relationship("ConsentRecord", backref="user", lazy="dynamic", cascade="all, delete-orphan")
    assessments = db.relationship("Assessment", backref="user", lazy="dynamic", cascade="all, delete-orphan")
    sessions = db.relationship("DeviceSession", backref="user", lazy="dynamic", cascade="all, delete-orphan")
    notification_pref = db.relationship(
        "NotificationPreference", backref="user", uselist=False, cascade="all, delete-orphan"
    )


class UserProfile(db.Model):
    __tablename__ = "user_profiles"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    display_name = db.Column(db.String(120), nullable=False)
    age_group = db.Column(db.String(32), nullable=True)
    primary_mobile_os = db.Column(db.String(32), nullable=True)  # Android | iOS
    privacy_awareness_level = db.Column(db.String(32), nullable=True)
    updated_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow, onupdate=utcnow)


class ConsentRecord(db.Model):
    __tablename__ = "consent_records"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    consent_version = db.Column(db.String(32), nullable=False, default="1.0")
    assessment_collection_consented = db.Column(db.Boolean, nullable=False, default=False)
    ml_processing_consented = db.Column(db.Boolean, nullable=False, default=False)
    research_anonymized_sharing = db.Column(db.Boolean, nullable=False, default=False)
    push_notifications_consented = db.Column(db.Boolean, nullable=False, default=False)
    withdrawn_at = db.Column(db.DateTime(timezone=True), nullable=True)
    granted_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)
    updated_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow, onupdate=utcnow)


class Questionnaire(db.Model):
    __tablename__ = "questionnaires"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    code = db.Column(db.String(64), unique=True, nullable=False)
    title = db.Column(db.String(255), nullable=False)
    description = db.Column(db.Text, nullable=True)
    is_active = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)

    versions = db.relationship("QuestionnaireVersion", backref="questionnaire", lazy="dynamic", cascade="all, delete-orphan")


class QuestionnaireVersion(db.Model):
    __tablename__ = "questionnaire_versions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    questionnaire_id = db.Column(db.String(36), db.ForeignKey("questionnaires.id", ondelete="CASCADE"), nullable=False)
    version_tag = db.Column(db.String(32), nullable=False)
    is_published = db.Column(db.Boolean, nullable=False, default=True)
    notes = db.Column(db.Text, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)

    questions = db.relationship(
        "Question", backref="questionnaire_version", lazy="dynamic", order_by="Question.display_order", cascade="all, delete-orphan"
    )


class Question(db.Model):
    __tablename__ = "questions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    version_id = db.Column(
        db.String(36), db.ForeignKey("questionnaire_versions.id", ondelete="CASCADE"), nullable=False, index=True
    )
    question_code = db.Column(db.String(64), nullable=False)  # e.g., PS_1, PV_1, PR_1
    construct = db.Column(db.String(64), nullable=False)  # PS, PV, RE, SE, RC, eWOM, PR, PPR, AS, OA
    section = db.Column(db.String(32), nullable=False)  # 'pmt' | 'app_context'
    prompt_text = db.Column(db.Text, nullable=False)
    response_type = db.Column(db.String(32), nullable=False, default="likert")  # likert | integer | categorical
    scale_min = db.Column(db.Integer, nullable=True, default=1)
    scale_max = db.Column(db.Integer, nullable=True, default=7)
    scale_labels_json = db.Column(db.JSON, nullable=True)
    reverse_coded = db.Column(db.Boolean, nullable=False, default=False)
    is_supplementary = db.Column(db.Boolean, nullable=False, default=True)
    is_required = db.Column(db.Boolean, nullable=False, default=True)
    display_order = db.Column(db.Integer, nullable=False, default=0)


class Assessment(db.Model):
    __tablename__ = "assessments"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    questionnaire_version_id = db.Column(
        db.String(36), db.ForeignKey("questionnaire_versions.id"), nullable=False
    )
    app_name_label = db.Column(db.String(120), nullable=True)
    app_category = db.Column(db.String(64), nullable=True)
    submission_token = db.Column(db.String(128), unique=True, nullable=True)  # prevents duplicate submissions
    status = db.Column(db.String(32), nullable=False, default="submitted")  # draft | submitted | predicted
    construct_scores_json = db.Column(db.JSON, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)
    submitted_at = db.Column(db.DateTime(timezone=True), nullable=True)

    responses = db.relationship("AssessmentResponse", backref="assessment", lazy="dynamic", cascade="all, delete-orphan")
    predictions = db.relationship("Prediction", backref="assessment", lazy="dynamic", cascade="all, delete-orphan")


class AssessmentResponse(db.Model):
    __tablename__ = "assessment_responses"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    assessment_id = db.Column(
        db.String(36), db.ForeignKey("assessments.id", ondelete="CASCADE"), nullable=False, index=True
    )
    question_id = db.Column(db.String(36), db.ForeignKey("questions.id"), nullable=False)
    question_code = db.Column(db.String(64), nullable=False)
    raw_value = db.Column(db.String(128), nullable=False)
    scored_value = db.Column(db.Float, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)


class ModelRegistry(db.Model):
    __tablename__ = "model_registry"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    algorithm_key = db.Column(db.String(64), unique=True, nullable=False)  # logistic_regression, xgboost, lightgbm, etc.
    display_name = db.Column(db.String(120), nullable=False)
    description = db.Column(db.Text, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)

    versions = db.relationship("ModelVersion", backref="registry", lazy="dynamic", cascade="all, delete-orphan")


class ModelVersion(db.Model):
    __tablename__ = "model_versions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    registry_id = db.Column(db.String(36), db.ForeignKey("model_registry.id", ondelete="CASCADE"), nullable=False)
    version_tag = db.Column(db.String(64), nullable=False)
    artifact_path = db.Column(db.String(512), nullable=False)
    is_active = db.Column(db.Boolean, nullable=False, default=False, index=True)
    is_demo_data = db.Column(db.Boolean, nullable=False, default=True)
    metrics_json = db.Column(db.JSON, nullable=False)
    global_shap_json = db.Column(db.JSON, nullable=True)
    feature_names_json = db.Column(db.JSON, nullable=False)
    trained_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)


class Prediction(db.Model):
    __tablename__ = "predictions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    assessment_id = db.Column(
        db.String(36), db.ForeignKey("assessments.id", ondelete="CASCADE"), nullable=False, index=True
    )
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    model_version_id = db.Column(db.String(36), db.ForeignKey("model_versions.id"), nullable=False)
    predicted_label = db.Column(db.Integer, nullable=False)  # 1 = Protective, 0 = Non-Protective
    predicted_class_name = db.Column(db.String(64), nullable=False)
    probability_protective = db.Column(db.Float, nullable=False)
    confidence_score = db.Column(db.Float, nullable=False)
    is_demo_model = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)

    model_version = db.relationship("ModelVersion")
    explanations = db.relationship(
        "PredictionExplanation", backref="prediction", lazy="dynamic", cascade="all, delete-orphan"
    )
    recommendations = db.relationship(
        "Recommendation", backref="prediction", lazy="dynamic", cascade="all, delete-orphan"
    )


class PredictionExplanation(db.Model):
    __tablename__ = "prediction_explanations"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    prediction_id = db.Column(
        db.String(36), db.ForeignKey("predictions.id", ondelete="CASCADE"), nullable=False, index=True
    )
    base_value = db.Column(db.Float, nullable=False)
    shap_values_json = db.Column(db.JSON, nullable=False)  # list of {feature, label, value, shap_value, direction}
    summary_text = db.Column(db.Text, nullable=False)
    disclaimer = db.Column(
        db.Text,
        nullable=False,
        default="SHAP values describe how each feature contributed to this model's prediction; they do not establish causal proof.",
    )
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)


class Recommendation(db.Model):
    __tablename__ = "recommendations"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    prediction_id = db.Column(
        db.String(36), db.ForeignKey("predictions.id", ondelete="CASCADE"), nullable=False, index=True
    )
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    title = db.Column(db.String(255), nullable=False)
    reason = db.Column(db.Text, nullable=False)
    suggested_action = db.Column(db.Text, nullable=False)
    priority = db.Column(db.String(32), nullable=False, default="medium")  # high | medium | low
    category = db.Column(db.String(64), nullable=False)  # permissions | policy | authentication | settings | awareness
    is_completed = db.Column(db.Boolean, nullable=False, default=False)
    completed_at = db.Column(db.DateTime(timezone=True), nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)

    actions = db.relationship("UserAction", backref="recommendation", lazy="dynamic", cascade="all, delete-orphan")


class UserAction(db.Model):
    __tablename__ = "user_actions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    recommendation_id = db.Column(
        db.String(36), db.ForeignKey("recommendations.id", ondelete="SET NULL"), nullable=True
    )
    action_type = db.Column(db.String(64), nullable=False)  # self_reported_completion | checklist_item
    notes = db.Column(db.Text, nullable=True)
    is_self_reported = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)


class DeviceSession(db.Model):
    __tablename__ = "device_sessions"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    jti = db.Column(db.String(128), unique=True, nullable=False, index=True)
    device_name = db.Column(db.String(120), nullable=True)
    platform = db.Column(db.String(32), nullable=True)
    is_revoked = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)
    expires_at = db.Column(db.DateTime(timezone=True), nullable=True)


class NotificationPreference(db.Model):
    __tablename__ = "notification_preferences"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    user_id = db.Column(db.String(36), db.ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    weekly_reminder_enabled = db.Column(db.Boolean, nullable=False, default=False)
    recommendation_nudges_enabled = db.Column(db.Boolean, nullable=False, default=False)
    preferred_day = db.Column(db.String(16), nullable=False, default="Sunday")
    preferred_hour = db.Column(db.Integer, nullable=False, default=10)
    updated_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow, onupdate=utcnow)


class AuditLog(db.Model):
    __tablename__ = "audit_logs"

    id = db.Column(db.String(36), primary_key=True, default=gen_uuid)
    actor_user_id = db.Column(db.String(36), nullable=True, index=True)
    action = db.Column(db.String(120), nullable=False)
    target_type = db.Column(db.String(64), nullable=True)
    target_id = db.Column(db.String(64), nullable=True)
    details_json = db.Column(db.JSON, nullable=True)
    ip_address = db.Column(db.String(64), nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), nullable=False, default=utcnow)
