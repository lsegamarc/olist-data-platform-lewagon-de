"""T25: confere se as linhas de cada CSV chegaram inteiras ao BigQuery.

Compara as contagens do manifesto (gravado pelo ingest.py) com um COUNT(*) de cada tabela.
Para provar que a carga não duplica: rode a carga duas vezes e valide depois de cada uma.

Rodar sempre a partir da raiz do repositório:
    python sandbox/lucas/ingestion/validate_counts.py
    python sandbox/lucas/ingestion/validate_counts.py --date 2026-12-08
"""
import argparse
import json
import sys

from google.cloud import bigquery, storage

from common import (BQ_LOCATION, BUCKET_NAME, FILES, MANIFEST_NAME, PROJECT_ID,
                    add_common_args, check_setup, get_destination)


def read_manifest(blob_name: str) -> dict:
    """
    Lê o manifesto gravado pelo ingest.py.

    :param blob_name: caminho do manifesto dentro do bucket
    :return: conteúdo do manifesto
    """
    client = storage.Client(project=PROJECT_ID)
    blob = client.bucket(BUCKET_NAME).blob(blob_name)
    if not blob.exists():
        sys.exit(f"ERRO: manifesto não encontrado em gs://{BUCKET_NAME}/{blob_name}. Rode o ingest.py antes.")
    return json.loads(blob.download_as_text())


def count_rows(table_id: str) -> int:
    """
    Conta as linhas de uma tabela no BigQuery.

    :param table_id: projeto.dataset.tabela
    :return: número de linhas
    """
    client = bigquery.Client(project=PROJECT_ID, location=BQ_LOCATION)
    query = f"SELECT COUNT(*) AS total FROM `{table_id}`"
    result = client.query(query).result()
    return list(result)[0]["total"]


def main() -> None:
    parser = argparse.ArgumentParser(description="Compara as linhas dos CSVs com as do BigQuery.")
    add_common_args(parser)
    args = parser.parse_args()
    check_setup(args)

    prefix, dataset = get_destination(args.env, args.user)
    manifest = read_manifest(f"{prefix}/{args.date}/{MANIFEST_NAME}")

    print(f"Ambiente: {args.env} | Dataset: {dataset} | Lote: {args.date}\n")
    print(f"{'tabela':<36}{'CSV':>10}{'BigQuery':>10}  resultado")

    divergences = 0
    for table, _ in FILES.values():
        csv_rows = manifest["rows"][table]
        bq_rows = count_rows(f"{PROJECT_ID}.{dataset}.{table}")
        ok = csv_rows == bq_rows
        if not ok:
            divergences += 1
        print(f"{table:<36}{csv_rows:>10}{bq_rows:>10}  {'OK' if ok else 'DIVERGENTE'}")

    if divergences:
        sys.exit(f"\n{divergences} tabela(s) com contagem diferente.")
    print("\nTodas as contagens batem.")


if __name__ == "__main__":
    main()
