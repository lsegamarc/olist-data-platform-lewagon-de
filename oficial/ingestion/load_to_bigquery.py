"""T24: carrega os CSVs do GCS para o BigQuery (camada raw).

- Todas as colunas entram como STRING. Os tipos são definidos depois, no staging do dbt.
- WRITE_TRUNCATE: cada carga substitui a tabela inteira, então rodar de novo não duplica.

Rodar sempre a partir da raiz do repositório:
    python sandbox/lucas/ingestion/load_to_bigquery.py
    python sandbox/lucas/ingestion/load_to_bigquery.py --date 2026-12-08
"""
import argparse
import time

from google.cloud import bigquery

from common import (BQ_LOCATION, BUCKET_NAME, FILES, PROJECT_ID,
                    add_common_args, check_setup, get_destination)


def load_csv_to_bigquery(uri: str, table_id: str, columns: list) -> int:
    """
    Carrega um CSV do GCS numa tabela do BigQuery, substituindo o conteúdo anterior.

    :param uri: endereço do arquivo no GCS (gs://...)
    :param table_id: tabela de destino (projeto.dataset.tabela)
    :param columns: nomes das colunas, na ordem do CSV
    :return: número de linhas carregadas
    """
    client = bigquery.Client(project=PROJECT_ID, location=BQ_LOCATION)

    job_config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,                       # pula o cabeçalho
        schema=[bigquery.SchemaField(col, "STRING") for col in columns],
        write_disposition="WRITE_TRUNCATE",        # substitui a tabela: não duplica
        allow_quoted_newlines=True,                # comentários com quebra de linha
    )

    job = client.load_table_from_uri(uri, table_id, job_config=job_config)
    job.result()  # espera a carga terminar (e mostra o erro, se houver)
    return job.output_rows


def main() -> None:
    parser = argparse.ArgumentParser(description="Carrega os CSVs do GCS no BigQuery (raw).")
    add_common_args(parser)
    args = parser.parse_args()
    check_setup(args)

    prefix, dataset = get_destination(args.env, args.user)
    folder = f"gs://{BUCKET_NAME}/{prefix}/{args.date}"
    print(f"Ambiente: {args.env} | Origem: {folder}/ | Destino: {PROJECT_ID}.{dataset}\n")

    start = time.time()
    for file_name, (table, columns) in FILES.items():
        table_start = time.time()
        rows = load_csv_to_bigquery(
            f"{folder}/{file_name}", f"{PROJECT_ID}.{dataset}.{table}", columns
        )
        print(f"OK  {table:<36} {rows:>9} linhas em {time.time() - table_start:.1f}s")

    print(f"\nCarga concluída em {time.time() - start:.1f}s. Próximo passo: validate_counts.py")


if __name__ == "__main__":
    main()
