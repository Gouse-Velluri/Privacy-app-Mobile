# PrivacyGuard AI — Production Cloud Deployment & APK Build Guide

## 1. Why Local IP Builds Fail Away From Your PC
Hardcoding `http://10.171.176.89:5000/api/v1` ties the APK to your laptop's temporary Wi-Fi IP. Whenever your PC sleeps, changes Wi-Fi, or the phone switches to 4G/5G mobile data, the APK times out.

The production architecture deploys the Flask + Gunicorn backend to **Google Cloud Run (`asia-south1`, Mumbai)** backed by **Managed PostgreSQL (Cloud SQL / Neon / Supabase)**, and injects the HTTPS URL at build time via `--dart-define=API_BASE_URL=...`.

---

## 2. Deploy Backend to Google Cloud Run (`asia-south1`)
*(Requires `gcloud` CLI authenticated to your GCP project with Cloud Run, Artifact Registry, Secret Manager, and Cloud SQL enabled.)*

```bash
# 1. Authenticate & set region
gcloud auth login
gcloud config set project YOUR_GCP_PROJECT_ID
gcloud config set run/region asia-south1

# 2. Create Artifact Registry repo & build container
gcloud artifacts repositories create privacyguard --repository-format=docker --location=asia-south1
gcloud builds submit --tag asia-south1-docker.pkg.dev/YOUR_GCP_PROJECT_ID/privacyguard/api:latest .

# 3. Store secrets in Secret Manager (never bake into image or APK)
printf "%s" "YOUR_STRONG_SECRET_KEY" | gcloud secrets create privacyguard-secret-key --data-file=-
printf "%s" "YOUR_STRONG_JWT_SECRET" | gcloud secrets create privacyguard-jwt-secret --data-file=-
printf "%s" "postgresql://USER:PASS@HOST:5432/privacyguard?sslmode=require" | gcloud secrets create privacyguard-database-url --data-file=-

# 4. Deploy to Cloud Run (Mumbai)
gcloud run deploy privacyguard-ai-api \
  --image asia-south1-docker.pkg.dev/YOUR_GCP_PROJECT_ID/privacyguard/api:latest \
  --region asia-south1 \
  --platform managed \
  --allow-unauthenticated \
  --port 8080 \
  --memory 2Gi \
  --cpu 2 \
  --set-env-vars FLASK_ENV=production,DEMO_MODE=true \
  --set-secrets SECRET_KEY=privacyguard-secret-key:latest,JWT_SECRET_KEY=privacyguard-jwt-secret:latest,DATABASE_URL=privacyguard-database-url:latest
```

### Verify Cloud Health Endpoints
- `GET https://YOUR_CLOUD_RUN_URL/health/live`
- `GET https://YOUR_CLOUD_RUN_URL/health/ready`
- `GET https://YOUR_CLOUD_RUN_URL/api/v1/health`

---

## 3. Build Two Separate APKs (Development vs Production)

### Production APK (Works on 4G/5G Mobile Data & Any Wi-Fi, PC Switched Off)
```powershell
cd C:\pg_build
C:\src\flutter\bin\flutter.bat build apk --release `
  --dart-define=APP_ENV=production `
  --dart-define=API_BASE_URL=https://YOUR_CLOUD_RUN_URL/api/v1
```
*(Production validation in `AppConfig.validate()` rejects empty URLs, HTTP, `localhost`, `127.0.0.1`, `10.x.x.x`, and `192.168.x.x`.)*

### Development APK (Local PC Testing Only)
```powershell
cd C:\pg_build
C:\src\flutter\bin\flutter.bat build apk --debug `
  --dart-define=APP_ENV=development `
  --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:5000/api/v1
```
