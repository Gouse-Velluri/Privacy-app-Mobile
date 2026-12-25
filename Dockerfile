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

# Initialize DB schema & seed once, then launch Gunicorn on hosting platform's assigned $PORT
CMD ["sh", "-c", "python -c 'from backend.app import create_app; create_app()' && exec gunicorn --bind 0.0.0.0:${PORT:-8080} --workers 2 --threads 4 --timeout 120 --access-logfile - --error-logfile - backend.wsgi:app"]
