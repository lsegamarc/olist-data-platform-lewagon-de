"""T21: valida os 9 CSVs do Olist e envia para o GCS (camada raw).

Rodar sempre a partir da raiz do repositório:
    python sandbox/lucas/ingestion/ingest.py --dry-run     # só valida
    python sandbox/lucas/ingestion/ingest.py               # valida e envia
"""
import argparse
import json
import os
import sys
import time

from google.cloud import storage

from common import (BUCKET_NAME, DATA_DIR, FILES, MANIFEST_NAME, PROJECT_ID,
                    add_common_args, check_setup, get_destination, read_csv_info)


def validate_files(data_dir: str) -> dict:
    """
    Confere os 9 CSVs antes de qualquer envio.
    Se algum arquivo tiver problema, mostra todos os erros e para o script.

    :param data_dir: pasta onde estão os CSVs
    :return: número de linhas por tabela, ex.: {"orders": 99441, ...}
    """
    errors = []
    rows_per_table = {}

    for file_name, (table, expected_columns) in FILES.items():
        path = os.path.join(data_dir, file_name)

        if not os.path.exists(path):
            errors.append(f"{file_name}: arquivo ausente")
            continue

        header, rows = read_csv_info(path)
        if header != expected_columns:
            errors.append(f"{file_name}: colunas diferentes do esperado")
            continue
        if rows == 0:
            errors.append(f"{file_name}: arquivo sem linhas de dados")
            continue

        rows_per_table[table] = rows
        print(f"OK    {file_name:<42} {rows:>9} linhas")

    if errors:
        for error in errors:
            print(f"ERRO  {error}")
        sys.exit("Validação falhou: nada foi enviado.")

    return rows_per_table


def upload_to_gcs(local_path: str, bucket_name: str, blob_name: str) -> None:
    """
    Envia um arquivo local para o bucket.

    :param local_path: caminho do arquivo na VM
    :param bucket_name: nome do bucket
    :param blob_name: caminho do arquivo dentro do bucket
    """
    client = storage.Client(project=PROJECT_ID)
    bucket = client.bucket(bucket_name)
    blob = bucket.blob(blob_name)
    blob.upload_from_filename(local_path, timeout=600)


def main() -> None:
    parser = argparse.ArgumentParser(description="Valida os CSVs do Olist e envia para o GCS.")
    add_common_args(parser)
    parser.add_argument("--dry-run", action="store_true", help="só valida, não envia nada")
    args = parser.parse_args()
    check_setup(args)

    prefix, _ = get_destination(args.env, args.user)
    folder = f"{prefix}/{args.date}"
    print(f"Ambiente: {args.env} | Destino: gs://{BUCKET_NAME}/{folder}/\n")

    # 1. Validar tudo antes de enviar
    rows_per_table = validate_files(DATA_DIR)

    if args.dry_run:
        print("\nDry-run concluído: 9 arquivos válidos. Nada foi enviado.")
        return

    # 2. Enviar os 9 arquivos
    start = time.time()
    for file_name in FILES:
        file_start = time.time()
        upload_to_gcs(os.path.join(DATA_DIR, file_name), BUCKET_NAME, f"{folder}/{file_name}")
        print(f"ENVIADO {file_name:<40} em {time.time() - file_start:.1f}s")

    # 3. Gravar o manifesto por último: ele é o "recibo" da ingestão,
    #    com as contagens que o validate_counts.py vai conferir.
    manifest = {"date": args.date, "env": args.env, "rows": rows_per_table}
    client = storage.Client(project=PROJECT_ID)
    client.bucket(BUCKET_NAME).blob(f"{folder}/{MANIFEST_NAME}").upload_from_string(
        json.dumps(manifest, indent=2)
    )

    print(f"\nIngestão concluída em {time.time() - start:.1f}s: gs://{BUCKET_NAME}/{folder}/")


if __name__ == "__main__":
    main()
