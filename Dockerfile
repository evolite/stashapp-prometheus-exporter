FROM python:3.15.3-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a AS runtime

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Install minimal OS dependencies (mostly for SSL certificates and pip)
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
# pip is not needed at runtime, and the packages bundled in it keep collecting CVEs
RUN pip install --no-cache-dir -r requirements.txt && pip uninstall -y pip

# Copy application source
COPY src ./src

# Create non-root user
RUN useradd --system --create-home --home-dir /nonroot stash_exporter && \
    chown -R stash_exporter:stash_exporter /app

USER stash_exporter

# Sensible defaults – can be overridden at runtime
ENV EXPORTER_LISTEN_PORT=10066

EXPOSE 10066

# Run the exporter
CMD ["python", "-m", "src.main"]


