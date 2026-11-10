# =========================================================
# SILO CLIENT
# mc compatible client
# =========================================================
FROM docker.io/pgsty/mc:RELEASE.2026-11-09T00-00-00Z AS mc-client


# =========================================================
# JUPYTERLAB
# Python 3.15.2
# =========================================================
FROM python:3.15.2-slim AS lab

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /workspace

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        libzstd-dev \
    && rm -rf /var/lib/apt/lists/*

COPY pyproject.toml ./
COPY src ./src

RUN python -m pip install --upgrade pip setuptools wheel \
    && pip install --only-binary=pyarrow ".[notebook,dev]" \
    && pip check \
    && python -c "import numpy, pandas, polars, pyarrow, sklearn, matplotlib, seaborn, shap, duckdb, pyiceberg, jupyterlab"

EXPOSE 8888

CMD ["jupyter", "lab", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--ServerApp.root_dir=/workspace"]


# =========================================================
# AIRFLOW
# Airflow 3.4.0 / Python 3.12
# =========================================================
FROM apache/airflow:3.4.0-python3.12 AS airflow

USER root

WORKDIR /opt/airflow

COPY src /opt/airflow/project/src

ENV PYTHONPATH=/opt/airflow/project/src

USER airflow

RUN pip install --no-cache-dir \
    --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.4.0/constraints-3.12.txt" \
    apache-airflow-providers-amazon \
    apache-airflow-providers-postgres \
    && pip check


# =========================================================
# OBJECT STORAGE INITIALIZATION
# Alpine + SILO-compatible mc client
# =========================================================
FROM alpine:3.22 AS minio-init

RUN apk add --no-cache ca-certificates

COPY --from=mc-client /usr/bin/mc /usr/local/bin/mc

ENTRYPOINT ["/bin/sh", "-c"]