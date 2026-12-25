import json
import logging
import os
import uuid
from datetime import datetime, timezone
from flask import Flask, g, jsonify, request
from sqlalchemy import text

from .admin.routes import admin_bp
from .api.v1 import api_v1_bp
from .config import Config, ProductionConfig
from .extensions import bcrypt, cors, csrf, db, jwt, limiter, login_manager, migrate
from .models import DeviceSession, ModelVersion, User
from .seed import seed_database


def _configure_logging(app: Flask) -> None:
    handler = logging.StreamHandler()
    handler.setLevel(logging.INFO)
    app.logger.handlers = [handler]
    app.logger.setLevel(logging.INFO)


def create_app(config_class=None):
    if config_class is None:
        config_class = ProductionConfig if os.environ.get("FLASK_ENV") == "production" else Config

    app = Flask(__name__, static_folder="static", template_folder="templates")
    app.config.from_object(config_class)
    _configure_logging(app)

    os.makedirs(app.config["MODEL_STORAGE_DIR"], exist_ok=True)
    os.makedirs(app.config["UPLOAD_FOLDER"], exist_ok=True)

    db.init_app(app)
    migrate.init_app(app, db)
    bcrypt.init_app(app)
    jwt.init_app(app)
    login_manager.init_app(app)
    login_manager.login_view = "admin.login"
    cors.init_app(app, resources={r"/api/*": {"origins": "*"}})
    csrf.init_app(app)
    limiter.init_app(app)

    # Exempt stateless JWT REST API blueprints (including nested blueprints) from CSRF
    from .api.v1.auth import auth_bp
    from .api.v1.predictions import predictions_bp
    from .api.v1.privacy import privacy_bp
    from .api.v1.questionnaire import questionnaire_bp
    from .api.v1.recommendations import recommendations_bp
    from .api.v1.reports import reports_bp

    for bp in (
        api_v1_bp,
        auth_bp,
        questionnaire_bp,
        predictions_bp,
        recommendations_bp,
        reports_bp,
        privacy_bp,
    ):
        csrf.exempt(bp)

    app.register_blueprint(api_v1_bp)
    app.register_blueprint(admin_bp)

    @login_manager.user_loader
    def load_user(user_id):
        return User.query.get(user_id)

    @jwt.token_in_blocklist_loader
    def check_if_token_revoked(jwt_header, jwt_payload):
        jti = jwt_payload.get("jti")
        session = DeviceSession.query.filter_by(jti=jti).first()
        return session is not None and session.is_revoked

    @app.get("/")
    @app.get("/app")
    def mobile_prototype():
        import json
        from flask import render_template
        manifest_path = os.path.join(app.static_folder, "stitch_screens", "manifest.json")
        screens = []
        if os.path.exists(manifest_path):
            with open(manifest_path, "r", encoding="utf-8") as f:
                screens = json.load(f)
        return render_template("prototype.html", screens=screens)

    @app.get("/download/apk")
    def download_apk():
        from flask import redirect, send_file
        if os.environ.get("FLASK_ENV") == "production":
            return redirect(
                "https://github.com/Gouse-Velluri/Privacy-app-Mobile/raw/main/backend/static/downloads/PrivacyGuardAI.apk",
                code=302,
            )
        candidates = [
            os.path.join(app.static_folder, "downloads", "PrivacyGuardAI.apk"),
            os.path.abspath(
                os.path.join(app.root_path, "..", "mobile", "build", "app", "outputs", "flutter-apk", "app-release.apk")
            ),
        ]
        apk_path = next((p for p in candidates if os.path.exists(p)), None)
        if not apk_path:
            return jsonify({"error": "Android APK has not been built yet."}), 404
        return send_file(
            apk_path,
            mimetype="application/vnd.android.package-archive",
            as_attachment=True,
            download_name="PrivacyGuardAI.apk",
        )

    @app.before_request
    def assign_request_id():
        g.request_id = request.headers.get("X-Request-ID") or str(uuid.uuid4())

    @app.after_request
    def attach_request_id_and_log(response):
        req_id = getattr(g, "request_id", None)
        if req_id:
            response.headers["X-Request-ID"] = req_id
        if response.status_code >= 400:
            app.logger.warning(
                json.dumps(
                    {
                        "event": "http_error",
                        "request_id": req_id,
                        "method": request.method,
                        "path": request.path,
                        "status": response.status_code,
                    }
                )
            )
        return response

    @app.get("/health")
    @app.get("/health/live")
    def health_live():
        return jsonify(
            {
                "status": "alive",
                "service": "PrivacyGuard AI Backend",
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
        )

    @app.get("/health/ready")
    def health_ready():
        db_ready = False
        try:
            db.session.execute(text("SELECT 1"))
            db_ready = True
        except Exception as exc:
            app.logger.error(json.dumps({"event": "db_readiness_failed", "error": str(exc)}))

        active_model = None
        try:
            active_model = ModelVersion.query.filter_by(is_active=True).first()
        except Exception:
            active_model = None

        status_code = 200 if db_ready else 503
        return (
            jsonify(
                {
                    "status": "ready" if db_ready else "not_ready",
                    "database_ready": db_ready,
                    "model_available": active_model is not None,
                    "model_version": active_model.version_tag if active_model else None,
                    "timestamp": datetime.now(timezone.utc).isoformat(),
                }
            ),
            status_code,
        )

    @app.get("/api/v1/health")
    def api_v1_health():
        db_ready = False
        try:
            db.session.execute(text("SELECT 1"))
            db_ready = True
        except Exception:
            db_ready = False

        active_model = None
        try:
            active_model = ModelVersion.query.filter_by(is_active=True).first()
        except Exception:
            active_model = None

        return (
            jsonify(
                {
                    "status": "ok" if db_ready else "degraded",
                    "api_version": "v1",
                    "database_ready": db_ready,
                    "model_available": active_model is not None,
                    "model_version": active_model.version_tag if active_model else None,
                    "demo_mode": app.config["DEMO_MODE"],
                    "timestamp": datetime.now(timezone.utc).isoformat(),
                }
            ),
            200 if db_ready else 503,
        )

    @app.errorhandler(404)
    def not_found(e):
        return jsonify({"error": "Resource not found."}), 404

    @app.errorhandler(500)
    def server_error(e):
        return jsonify({"error": "Internal server error."}), 500

    with app.app_context():
        if db.engine.dialect.name == "postgresql":
            with db.engine.begin() as conn:
                conn.execute(text("SELECT pg_advisory_lock(892026)"))
                try:
                    db.create_all()
                    seed_database()
                finally:
                    conn.execute(text("SELECT pg_advisory_unlock(892026)"))
        else:
            db.create_all()
            seed_database()

    return app


if __name__ == "__main__":
    application = create_app()
    application.run(host="0.0.0.0", port=5000, debug=True)
