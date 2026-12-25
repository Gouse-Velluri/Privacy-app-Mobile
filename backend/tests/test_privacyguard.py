import os
import sys
import tempfile
import pytest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")))

from backend.app import create_app
from backend.config import TestConfig
from backend.ml.dataset import generate_demo_dataset, validate_dataset_df
from backend.ml.pipeline import ALGORITHM_CATALOG, train_and_evaluate_all


@pytest.fixture
def app():
    with tempfile.TemporaryDirectory() as tmpdir:
        class LocalTestConfig(TestConfig):
            MODEL_STORAGE_DIR = tmpdir
            UPLOAD_FOLDER = tmpdir

        application = create_app(LocalTestConfig)
        yield application


@pytest.fixture
def client(app):
    return app.test_client()


def test_health(client):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.get_json()["status"] == "alive"

    live = client.get("/health/live")
    assert live.status_code == 200
    assert live.get_json()["status"] == "alive"

    ready = client.get("/health/ready")
    assert ready.status_code == 200
    assert ready.get_json()["database_ready"] is True

    v1 = client.get("/api/v1/health")
    assert v1.status_code == 200
    assert v1.get_json()["api_version"] == "v1"
    assert v1.get_json()["database_ready"] is True


def test_seven_models_and_shap_pipeline():
    df = generate_demo_dataset(n_samples=160, seed=42)
    validation = validate_dataset_df(df)
    assert validation["valid"] is True
    assert validation["rows"] == 160

    with tempfile.TemporaryDirectory() as tmpdir:
        report = train_and_evaluate_all(df=df, artifact_dir=tmpdir, version_tag="test-v1", seed=42, is_demo_data=True)
        assert set(report["models"].keys()) == set(ALGORITHM_CATALOG.keys())
        assert report["recommended_algorithm"] in ALGORITHM_CATALOG
        for key, info in report["models"].items():
            assert os.path.exists(info["artifact_path"])
            assert 0.0 <= info["metrics"]["roc_auc"] <= 1.0
            assert len(info["global_shap"]) == 10


def test_end_to_end_auth_consent_assessment_prediction_shap_pdf_delete(client):
    # 1. Register user A
    reg = client.post(
        "/api/v1/auth/register",
        json={"email": "alice@example.com", "password": "Password123!", "display_name": "Alice"},
    )
    assert reg.status_code == 201
    token_a = reg.get_json()["access_token"]
    headers_a = {"Authorization": f"Bearer {token_a}"}

    # 2. Assessment blocked without consent
    no_consent = client.post("/api/v1/assessments", headers=headers_a, json={"answers": {"PS_1": 6}})
    assert no_consent.status_code == 403

    # 3. Grant consent
    c_res = client.patch(
        "/api/v1/privacy/consent",
        headers=headers_a,
        json={"assessment_collection_consented": True, "ml_processing_consented": True},
    )
    assert c_res.status_code == 200

    # 4. Fetch questionnaire
    q_res = client.get("/api/v1/questionnaire", headers=headers_a)
    assert q_res.status_code == 200
    questions = q_res.get_json()["questions"]
    assert len(questions) == 15

    answers = {}
    for q in questions:
        if q["response_type"] == "categorical":
            answers[q["question_code"]] = "high"
        elif q["response_type"] == "integer":
            answers[q["question_code"]] = 7
        else:
            answers[q["question_code"]] = 6

    # 5. Submit assessment + duplicate prevention
    sub_payload = {
        "app_name_label": "FinVault",
        "app_category": "Finance",
        "submission_token": "unique-token-123",
        "answers": answers,
    }
    a_res = client.post("/api/v1/assessments", headers=headers_a, json=sub_payload)
    assert a_res.status_code == 201
    assessment_id = a_res.get_json()["assessment_id"]
    # Reverse-coded RC_2_REV (raw 6 -> 2) averaged with RC_1 (6) => RC = 4.0
    assert a_res.get_json()["construct_scores"]["RC"] == 4.0

    dup_res = client.post("/api/v1/assessments", headers=headers_a, json=sub_payload)
    assert dup_res.status_code == 409

    # 6. Run prediction + SHAP + recommendations
    p_res = client.post("/api/v1/predictions", headers=headers_a, json={"assessment_id": assessment_id})
    assert p_res.status_code == 201
    pred_data = p_res.get_json()
    pred_id = pred_data["id"]
    assert len(pred_data["explanation"]["contributions"]) == 10
    assert len(pred_data["recommendations"]) >= 3

    # 7. Ownership protection: User B cannot access User A's prediction
    reg_b = client.post(
        "/api/v1/auth/register",
        json={"email": "bob@example.com", "password": "Password123!", "display_name": "Bob"},
    )
    headers_b = {"Authorization": f"Bearer {reg_b.get_json()['access_token']}"}
    assert client.get(f"/api/v1/predictions/{pred_id}", headers=headers_b).status_code == 404

    # 8. Complete recommendation & export PDF
    rec_id = pred_data["recommendations"][0]["id"]
    assert client.patch(f"/api/v1/recommendations/{rec_id}/complete", headers=headers_a, json={"is_completed": True}).status_code == 200
    pdf_res = client.get(f"/api/v1/reports/{pred_id}/pdf", headers=headers_a)
    assert pdf_res.status_code == 200
    assert pdf_res.data.startswith(b"%PDF")

    # 9. Data export & account deletion
    exp_res = client.post("/api/v1/privacy/export", headers=headers_a)
    assert exp_res.status_code == 200
    assert len(exp_res.get_json()["assessments"]) == 1

    del_res = client.delete("/api/v1/privacy/account", headers=headers_a)
    assert del_res.status_code == 200


def test_admin_authorization(client):
    # Unauthenticated redirect to admin login
    res = client.get("/admin/")
    assert res.status_code == 302
    assert "/admin/login" in res.headers["Location"]
