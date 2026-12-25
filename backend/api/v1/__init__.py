from flask import Blueprint

from .auth import auth_bp
from .predictions import predictions_bp
from .privacy import privacy_bp
from .questionnaire import questionnaire_bp
from .recommendations import recommendations_bp
from .reports import reports_bp

api_v1_bp = Blueprint("api_v1", __name__, url_prefix="/api/v1")

api_v1_bp.register_blueprint(auth_bp)
api_v1_bp.register_blueprint(questionnaire_bp)
api_v1_bp.register_blueprint(predictions_bp)
api_v1_bp.register_blueprint(recommendations_bp)
api_v1_bp.register_blueprint(reports_bp)
api_v1_bp.register_blueprint(privacy_bp)
