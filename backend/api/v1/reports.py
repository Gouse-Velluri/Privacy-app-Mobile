import io
from flask import Blueprint, jsonify, send_file
from flask_jwt_extended import get_jwt_identity, jwt_required
from reportlab.lib import colors
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

from ...models import Prediction

reports_bp = Blueprint("reports", __name__, url_prefix="/reports")


@reports_bp.get("/<prediction_id>/pdf")
@jwt_required()
def download_prediction_pdf(prediction_id):
    user_id = get_jwt_identity()
    pred = Prediction.query.filter_by(id=prediction_id, user_id=user_id).first()
    if not pred:
        return jsonify({"error": "Prediction not found."}), 404

    exp = pred.explanations.first()
    recs = pred.recommendations.all()
    assessment = pred.assessment

    buffer = io.BytesIO()
    doc = SimpleDocTemplate(buffer, pagesize=letter, title="PrivacyGuard AI Assessment Report")
    styles = getSampleStyleSheet()
    elements = []

    elements.append(Paragraph("<b>PrivacyGuard AI — Privacy Assessment Report</b>", styles["Title"]))
    elements.append(Spacer(1, 8))
    elements.append(
        Paragraph(
            f"<b>Evaluated App:</b> {assessment.app_name_label or 'Mobile App'} "
            f"({assessment.app_category or 'General'})<br/>"
            f"<b>Predicted Outcome:</b> {pred.predicted_class_name}<br/>"
            f"<b>Probability (Protective):</b> {pred.probability_protective * 100:.1f}% "
            f"(Confidence: {pred.confidence_score * 100:.1f}%)<br/>"
            f"<b>Model Version:</b> {pred.model_version.version_tag if pred.model_version else 'N/A'}"
            f"{' [DEMONSTRATION MODE]' if pred.is_demo_model else ''}",
            styles["Normal"],
        )
    )
    elements.append(Spacer(1, 14))

    if exp:
        elements.append(Paragraph("<b>Explainable AI (SHAP) Feature Contributions</b>", styles["Heading2"]))
        elements.append(Paragraph(exp.summary_text, styles["Normal"]))
        elements.append(Spacer(1, 6))

        table_data = [["Feature", "Input", "SHAP Contribution", "Direction"]]
        for c in exp.shap_values_json[:10]:
            table_data.append(
                [
                    c["label"],
                    str(c["input_value"]),
                    f"{c['shap_value']:+.4f}",
                    "Protective" if c["direction"] == "protective" else "Non-Protective",
                ]
            )
        t = Table(table_data, colWidths=[200, 65, 110, 105])
        t.setStyle(
            TableStyle(
                [
                    ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1D1D26")),
                    ("TEXTCOLOR", (0, 0), (-1, 0), colors.HexColor("#E5E7EB")),
                    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#30303A")),
                    ("FONTSIZE", (0, 0), (-1, -1), 9),
                ]
            )
        )
        elements.append(t)
        elements.append(Spacer(1, 8))
        elements.append(Paragraph(f"<i>{exp.disclaimer}</i>", styles["Normal"]))
        elements.append(Spacer(1, 14))

    if recs:
        elements.append(Paragraph("<b>Personalized Recommendations</b>", styles["Heading2"]))
        for r in recs:
            status = "Completed" if r.is_completed else "Pending"
            elements.append(
                Paragraph(
                    f"<b>[{r.priority.upper()}] {r.title}</b> ({status})<br/>"
                    f"Reason: {r.reason}<br/>Action: {r.suggested_action}",
                    styles["Normal"],
                )
            )
            elements.append(Spacer(1, 6))

    doc.build(elements)
    buffer.seek(0)
    return send_file(
        buffer,
        mimetype="application/pdf",
        as_attachment=True,
        download_name=f"privacyguard_report_{pred.id[:8]}.pdf",
    )
