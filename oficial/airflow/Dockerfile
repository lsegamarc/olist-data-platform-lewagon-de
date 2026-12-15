FROM python:3.12.8-slim

ARG DEBIAN_FRONTEND=noninteractive

ENV PYTHONUNBUFFERED=1
# Sem __pycache__ nas pastas montadas
ENV PYTHONDONTWRITEBYTECODE=1

ENV AIRFLOW_HOME=/app/airflow

ENV DBT_DIR=$AIRFLOW_HOME/dbt
ENV DBT_PROFILES_DIR=$AIRFLOW_HOME
# target/ e logs do dbt fora da pasta montada
ENV DBT_TARGET_PATH=$AIRFLOW_HOME/dbt_target
ENV DBT_LOG_PATH=$AIRFLOW_HOME/logs/dbt

# curl: healthcheck do webserver
RUN apt-get update && apt-get install -y curl

WORKDIR $AIRFLOW_HOME

COPY scripts scripts
RUN chmod +x scripts/entrypoint.sh

COPY pyproject.toml poetry.lock ./

RUN pip3 install --upgrade --no-cache-dir pip \
    && pip3 install poetry \
    && poetry install --only main
