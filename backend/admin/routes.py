from functools import wraps
import io
import pandas as pd
from flask import Blueprint, current_app, flash, redirect, render_template, request, url_for
from flask_login import current_user, login_required, login_user, logout_user

from ..extensions import bcrypt, db
from ..ml.dataset import validate_dataset_df
from ..ml.pipeline import train_and_evaluate_all
from ..ml.service import ensure_models_trained, persist_training_report
from ..models import (
    Assessment,
    AuditLog,
    ConsentRecord,
    ModelRegistry,
    ModelVersion,
    Prediction,
    Question,
    Questionnaire,
    QuestionnaireVersion,
    User,
)

admin_bp = Blueprint("admin", __name__, url_prefix="/admin")


def admin_required(f):
    @wraps(f)
    @login_required
    def decorated(*args, **kwargs):
        if current_user.role not in ("admin", "researcher"):
            flash("Administrator or researcher privileges required.", "danger")
            return redirect(url_for("admin.login"))
        return f(*args, **kwargs)

    return decorated


@admin_bp.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        email = (request.form.get("email") or "").strip().lower()
        password = request.form.get("password") or ""
        user = User.query.filter_by(email=email).first()
        if (
            user
            and user.is_active
            and user.role in ("admin", "researcher")
            and bcrypt.check_password_hash(user.password_hash, password)
        ):
            login_user(user)
            db.session.add(
                AuditLog(
                    actor_user_id=user.id,
                    action="admin_logged_in",
                    target_type="user",
                    target_id=user.id,
                    ip_address=request.remote_addr,
                )
            )
            db.session.commit()
            return redirect(url_for("admin.dashboard"))
        flash("Invalid administrator credentials.", "danger")
    return render_template("admin/login.html")


@admin_bp.post("/logout")
@login_required
def logout():
    logout_user()
    return redirect(url_for("admin.login"))


@admin_bp.get("/")
@admin_required
def dashboard():
    total_users = User.query.count()
    total_assessments = Assessment.query.count()
    total_predictions = Prediction.query.count()
    protective_count = Prediction.query.filter_by(predicted_label=1).count()
    non_protective_count = Prediction.query.filter_by(predicted_label=0).count()

    active_model = ModelVersion.query.filter_by(is_active=True).first()
    if not active_model:
        active_model = ensure_models_trained(current_app.config["MODEL_STORAGE_DIR"])

    return render_template(
        "admin/dashboard.html",
        total_users=total_users,
        total_assessments=total_assessments,
        total_predictions=total_predictions,
        protective_count=protective_count,
        non_protective_count=non_protective_count,
        active_model=active_model,
    )


@admin_bp.route("/ml-lab", methods=["GET", "POST"])
@admin_required
def ml_lab():
    if request.method == "POST":
        action = request.form.get("action")
        if action == "train_demo":
            from ..ml.dataset import generate_demo_dataset

            df = generate_demo_dataset(n_samples=987, seed=42)
            report = train_and_evaluate_all(
                df=df,
                artifact_dir=current_app.config["MODEL_STORAGE_DIR"],
                version_tag=f"demo-v1.{ModelVersion.query.count() + 1}",
                seed=42,
                is_demo_data=True,
            )
            persist_training_report(report)
            flash("7-model demonstration pipeline trained and best model activated.", "success")
            return redirect(url_for("admin.ml_lab"))

        elif action == "upload_csv":
            file = request.files.get("dataset_file")
            if not file or not file.filename.endswith(".csv"):
                flash("Please upload a valid .csv dataset file.", "danger")
                return redirect(url_for("admin.ml_lab"))
            df = pd.read_csv(io.BytesIO(file.read()))
            validation = validate_dataset_df(df)
            if not validation["valid"]:
                flash(f"Dataset validation failed: {'; '.join(validation['errors'])}", "danger")
                return redirect(url_for("admin.ml_lab"))

            report = train_and_evaluate_all(
                df=df,
                artifact_dir=current_app.config["MODEL_STORAGE_DIR"],
                version_tag=f"research-v1.{ModelVersion.query.count() + 1}",
                seed=42,
                is_demo_data=False,
            )
            persist_training_report(report)
            flash(f"Uploaded dataset ({validation['rows']} rows) validated and all 7 models trained!", "success")
            return redirect(url_for("admin.ml_lab"))

    # Get latest version per algorithm
    registries = ModelRegistry.query.all()
    latest_models = []
    for reg in registries:
        mv = reg.versions.order_by(ModelVersion.trained_at.desc()).first()
        if mv:
            latest_models.append((reg, mv))

    active_model = ModelVersion.query.filter_by(is_active=True).first()
    return render_template("admin/ml_lab.html", latest_models=latest_models, active_model=active_model)


@admin_bp.post("/models/<version_id>/activate")
@admin_required
def activate_model(version_id):
    mv = ModelVersion.query.get_or_404(version_id)
    ModelVersion.query.update({"is_active": False})
    mv.is_active = True
    db.session.add(
        AuditLog(
            actor_user_id=current_user.id,
            action="model_activated",
            target_type="model_version",
            target_id=mv.id,
            details_json={"version_tag": mv.version_tag},
        )
    )
    db.session.commit()
    flash(f"Activated {mv.registry.display_name} ({mv.version_tag}).", "success")
    return redirect(url_for("admin.ml_lab"))


@admin_bp.get("/questionnaire")
@admin_required
def questionnaire_view():
    q = Questionnaire.query.filter_by(is_active=True).first()
    qv = (
        QuestionnaireVersion.query.filter_by(questionnaire_id=q.id)
        .order_by(QuestionnaireVersion.created_at.desc())
        .first()
        if q
        else None
    )
    questions = Question.query.filter_by(version_id=qv.id).order_by(Question.display_order).all() if qv else []
    return render_template("admin/questionnaire.html", questionnaire=q, version=qv, questions=questions)


@admin_bp.get("/users")
@admin_required
def users_view():
    users = User.query.order_by(User.created_at.desc()).all()
    consents = {
        u.id: ConsentRecord.query.filter_by(user_id=u.id).order_by(ConsentRecord.updated_at.desc()).first()
        for u in users
    }
    return render_template("admin/users.html", users=users, consents=consents)


@admin_bp.post("/users/<user_id>/delete")
@admin_required
def delete_user(user_id):
    user = User.query.get_or_404(user_id)
    if user.id == current_user.id:
        flash("Cannot delete the currently logged-in administrator.", "warning")
        return redirect(url_for("admin.users_view"))
    db.session.add(
        AuditLog(
            actor_user_id=current_user.id,
            action="admin_deleted_user",
            target_type="user",
            target_id=user.id,
        )
    )
    db.session.delete(user)
    db.session.commit()
    flash("User and associated data permanently deleted.", "success")
    return redirect(url_for("admin.users_view"))


@admin_bp.get("/audit-logs")
@admin_required
def audit_logs_view():
    logs = AuditLog.query.order_by(AuditLog.created_at.desc()).limit(100).all()
    return render_template("admin/audit_logs.html", logs=logs)
