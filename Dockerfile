FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    FLASK_ENV=production \
    PORT=8080

WORKDIR /app

# System dependencies for LightGBM / XGBoost / psycopg2
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgomp1 \
    libpq-dev \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY backend/requirements.txt /app/backend/requirements.txt
RUN pip install --no-cache-dir -r /app/backend/requirements.txt

COPY backend /app/backend

RUN mkdir -p /app/backend/ml_artifacts /app/backend/uploads

EXPOSE 8080

# Initialize DB schema, seed, and ensure active ML model exists once before launching Gunicorn
CMD ["sh", "-c", "python -c 'from backend.app import create_app; from backend.ml.service import ensure_models_trained; app = create_app(); app.app_context().push(); ensure_models_trained(app.config[\"MODEL_STORAGE_DIR\"])' && exec gunicorn --bind 0.0.0.0:${PORT:-8080} --workers 1 --threads 4 --timeout 120 --access-logfile - --error-logfile - backend.wsgi:app"]
