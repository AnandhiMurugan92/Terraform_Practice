FROM python:3.12-slim

# Python runtime settings
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV APP_ENV=qa

WORKDIR /app

# Create non-root user
RUN groupadd --system appgroup \
    && useradd --system --gid appgroup appuser

# Copy dependency file first for better Docker caching
COPY app/requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# Copy Python source code
COPY app/ .

# Set ownership
RUN chown -R appuser:appgroup /app

# Run container as non-root user
USER appuser

# Gunicorn application port
EXPOSE 8000

# Container health check
HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=10s \
    --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Start Flask application using Gunicorn
CMD ["gunicorn", \
     "--bind", "0.0.0.0:8000", \
     "--workers", "2", \
     "--threads", "2", \
     "--timeout", "60", \
     "app:app"]
