FROM python:3.12.16-slim@sha256:df5f432ededef71dda688441d1e57f631b2427541ac6cce5cf65da41745d3f76 AS runtime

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
RUN pip install --no-cache-dir -r requirements.txt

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


