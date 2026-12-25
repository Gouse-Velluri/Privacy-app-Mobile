# PrivacyGuard AI

**Predicting Users' Privacy Protection Behavior in Mobile Applications: An Empirical Study Using Machine Learning and Explainable AI**

> *"Understand Your Privacy. Take Control."* — Electric Lavender (`#A855F7`) × Jet Black (`#050507`) × Metallic Silver (`#C0C0C0`)

---

## Architecture Overview

1. **Animated Brand Identity**: `mobile/assets/animations/privacyguard_logo.gif` & `backend/static/img/privacyguard_logo.gif`
2. **Backend (`backend/`)**:
   - Python Flask + Blueprints + SQLAlchemy (17-table schema, SQLite dev / PostgreSQL-ready)
   - JWT REST API v1 (`/api/v1/auth/*`, `/questionnaire*`, `/assessments*`, `/predictions*`, `/recommendations*`, `/reports/*/pdf`, `/privacy/*`)
   - 7-Algorithm ML Pipeline (`Logistic Regression`, `Decision Tree`, `Random Forest`, `KNN`, `SVM`, `XGBoost`, `LightGBM`) with stratified CV, hyperparameter tuning, class-imbalance handling, and `joblib` persistence
   - Real SHAP Explainable AI (`TreeExplainer`, `LinearExplainer`, `KernelExplainer`) + non-causal disclaimer
   - Flask-Login Researcher/Admin Dashboard (`/admin/`) with Plotly analytics & CSV dataset upload
3. **Mobile App (`mobile/`)**:
   - Flutter + Riverpod + `go_router` + `dio` + `flutter_secure_storage`
   - Complete 28-screen user journey wired to the REST API

---

## Running the Backend

```powershell
cd backend
python -m pytest tests/test_privacyguard.py -v
python -m flask --app backend.wsgi run --host 0.0.0.0 --port 5000
```

- **Health Check**: `http://localhost:5000/health`
- **Admin Portal**: `http://localhost:5000/admin/login`
  - Default Admin: `admin@privacyguard.ai` / `Admin@PrivacyGuard2026!`
  - Default Demo User: `demo@privacyguard.ai` / `Demo@PrivacyGuard2026!`

---

## Running the Flutter Mobile App

1. Install Flutter SDK (`>=3.3.0`) and Android Studio / Xcode.
2. Run:
   ```bash
   cd mobile
   flutter pub get
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
   ```
3. **Android Release Build**: `flutter build apk --release`
4. **iOS Release Build** (macOS + Xcode): `flutter build ios --release`

---

## Known Limitations & Research Disclaimers

- **Demonstration Mode**: Because the original anonymized 987-respondent survey dataset and verbatim survey instrument are not bundled in this repository, the backend runs in **Demonstration Mode** using a clearly labeled synthetic dataset (`DEMO_MODE=true`) and configurable supplementary PMT/App-Context items.
- **SHAP Interpretation**: SHAP contributions describe how the ML model weighted each input relative to its training baseline and do not establish causal proof.
- **Flutter SDK**: Flutter CLI was not installed in the build environment, so Flutter compilation was not executed locally.
