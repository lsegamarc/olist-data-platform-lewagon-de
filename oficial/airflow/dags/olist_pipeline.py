"""DAG principal do Olist: ingestão, carga e dbt. Ambiente definido no .env."""
import os
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator

AIRFLOW_HOME = os.getenv("AIRFLOW_HOME")
DBT_DIR = os.getenv("DBT_DIR")
INGESTION_DIR = f"{AIRFLOW_HOME}/ingestion"


with DAG(
    "olist_pipeline",
    default_args={
        "retries": 2,
        "retry_delay": timedelta(minutes=1),
    },
    start_date=datetime(2026, 12, 1),
    schedule=None,
    catchup=False,
    tags=["olist"],
) as dag:
    date = "{{ ds }}"
    # --yes: sem confirmação interativa no oficial
    ingestion_args = f"--date {date} --yes"

    validate_csvs = BashOperator(
        task_id="validar_csvs",
        bash_command=f"python {INGESTION_DIR}/ingest.py --dry-run {ingestion_args}",
    )

    upload_to_gcs = BashOperator(
        task_id="enviar_gcs",
        bash_command=f"python {INGESTION_DIR}/ingest.py {ingestion_args}",
    )

    load_to_bigquery = BashOperator(
        task_id="carregar_bigquery",
        bash_command=f"python {INGESTION_DIR}/load_to_bigquery.py {ingestion_args}",
    )

    check_counts = BashOperator(
        task_id="conferir_contagens",
        bash_command=f"python {INGESTION_DIR}/validate_counts.py {ingestion_args}",
    )

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=f"dbt run --project-dir {DBT_DIR}",
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"dbt test --project-dir {DBT_DIR}",
    )

    validate_csvs >> upload_to_gcs >> load_to_bigquery >> check_counts >> dbt_run >> dbt_test
