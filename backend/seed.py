from .extensions import bcrypt, db
from .models import (
    ConsentRecord,
    NotificationPreference,
    Question,
    Questionnaire,
    QuestionnaireVersion,
    User,
    UserProfile,
)

DEFAULT_QUESTIONS = [
    # --- PMT Section ---
    {
        "question_code": "PS_1",
        "construct": "PS",
        "section": "pmt",
        "prompt_text": "Unauthorized access to my mobile app data could lead to serious personal or financial harm.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 1,
    },
    {
        "question_code": "PS_2",
        "construct": "PS",
        "section": "pmt",
        "prompt_text": "Misuse of my location, contacts, or behavioral data by mobile apps is a severe privacy threat.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 2,
    },
    {
        "question_code": "PV_1",
        "construct": "PV",
        "section": "pmt",
        "prompt_text": "I feel my personal information is vulnerable to unnecessary collection when using mobile apps.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 3,
    },
    {
        "question_code": "PV_2",
        "construct": "PV",
        "section": "pmt",
        "prompt_text": "It is likely that mobile apps I install share data with third-party trackers without my full awareness.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 4,
    },
    {
        "question_code": "RE_1",
        "construct": "RE",
        "section": "pmt",
        "prompt_text": "Reviewing and restricting app permissions effectively reduces my mobile privacy exposure.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 5,
    },
    {
        "question_code": "RE_2",
        "construct": "RE",
        "section": "pmt",
        "prompt_text": "Adjusting in-app privacy settings and using strong authentication meaningfully protects my data.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 6,
    },
    {
        "question_code": "SE_1",
        "construct": "SE",
        "section": "pmt",
        "prompt_text": "I feel confident locating and modifying privacy and permission settings on my mobile device.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 7,
    },
    {
        "question_code": "SE_2",
        "construct": "SE",
        "section": "pmt",
        "prompt_text": "I can independently evaluate whether an app's data requests are reasonable before granting access.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 8,
    },
    {
        "question_code": "RC_1",
        "construct": "RC",
        "section": "pmt",
        "prompt_text": "Configuring privacy controls and reading app policies takes too much time and effort.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 9,
    },
    {
        "question_code": "RC_2_REV",
        "construct": "RC",
        "section": "pmt",
        "prompt_text": "Protecting my privacy on mobile apps is easy and does not inconvenience my daily app usage.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": True,  # reverse-coded into Response Cost (8 - raw)
        "is_supplementary": True,
        "display_order": 10,
    },
    # --- Application Context Section ---
    {
        "question_code": "EWOM_1",
        "construct": "eWOM",
        "section": "app_context",
        "prompt_text": "Reviews and user discussions about this app indicate strong trust and positive privacy reputation.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 11,
    },
    {
        "question_code": "PR_1",
        "construct": "PR",
        "section": "app_context",
        "prompt_text": "How many sensitive permissions does this app request (e.g., Location, Contacts, Camera, Mic, Storage)?",
        "response_type": "integer",
        "scale_min": 0,
        "scale_max": 12,
        "scale_labels_json": {"0": "None", "12": "12+ permissions"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 12,
    },
    {
        "question_code": "PPR_1",
        "construct": "PPR",
        "section": "app_context",
        "prompt_text": "This app's privacy policy is clear, concise, and easy to understand.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Very Unclear", "4": "Moderate", "7": "Very Clear"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 13,
    },
    {
        "question_code": "AS_1",
        "construct": "AS",
        "section": "app_context",
        "prompt_text": "What is the sensitivity level of the personal data handled by this application?",
        "response_type": "categorical",
        "scale_min": 1,
        "scale_max": 4,
        "scale_labels_json": {
            "low": "Low (Utility / Offline Tools)",
            "medium": "Medium (Social / Media)",
            "high": "High (Location / Identity)",
            "critical": "Critical (Banking / Health / Biometric)",
        },
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 14,
    },
    {
        "question_code": "OA_1",
        "construct": "OA",
        "section": "app_context",
        "prompt_text": "The app developer provides transparent data-deletion controls and regular security updates.",
        "response_type": "likert",
        "scale_min": 1,
        "scale_max": 7,
        "scale_labels_json": {"1": "Strongly Disagree", "4": "Neutral", "7": "Strongly Agree"},
        "reverse_coded": False,
        "is_supplementary": True,
        "display_order": 15,
    },
]


def seed_database():
    # 1. Seed default Admin & Demo User
    admin = User.query.filter_by(email="admin@privacyguard.ai").first()
    if not admin:
        admin = User(
            email="admin@privacyguard.ai",
            password_hash=bcrypt.generate_password_hash("Admin@PrivacyGuard2026!").decode("utf-8"),
            role="admin",
        )
        db.session.add(admin)
        db.session.flush()
        db.session.add(UserProfile(user_id=admin.id, display_name="Lead Researcher", primary_mobile_os="Android"))

    demo = User.query.filter_by(email="demo@privacyguard.ai").first()
    if not demo:
        demo = User(
            email="demo@privacyguard.ai",
            password_hash=bcrypt.generate_password_hash("Demo@PrivacyGuard2026!").decode("utf-8"),
            role="user",
        )
        db.session.add(demo)
        db.session.flush()
        db.session.add(UserProfile(user_id=demo.id, display_name="Alex Rivera", primary_mobile_os="Android"))
        db.session.add(
            ConsentRecord(
                user_id=demo.id,
                consent_version="1.0",
                assessment_collection_consented=True,
                ml_processing_consented=True,
                research_anonymized_sharing=False,
                push_notifications_consented=False,
            )
        )
        db.session.add(NotificationPreference(user_id=demo.id))

    # 2. Seed Questionnaire & Version
    q = Questionnaire.query.filter_by(code="PMT_APP_SURVEY").first()
    if not q:
        q = Questionnaire(
            code="PMT_APP_SURVEY",
            title="PrivacyGuard AI — PMT & App Context Assessment",
            description=(
                "Configurable Protection Motivation Theory (PS, PV, RE, SE, RC) and Application Context "
                "(eWOM, PR, PPR, AS, OA) assessment instrument. Items marked supplementary represent "
                "operationalized research constructs where the original verbatim survey file is not bundled."
            ),
            is_active=True,
        )
        db.session.add(q)
        db.session.flush()

        qv = QuestionnaireVersion(
            questionnaire_id=q.id,
            version_tag="1.0.0-supplementary",
            is_published=True,
            notes="Initial configurable PMT + App Context instrument with reverse-coding support.",
        )
        db.session.add(qv)
        db.session.flush()

        for item in DEFAULT_QUESTIONS:
            db.session.add(Question(version_id=qv.id, **item))

    db.session.commit()
