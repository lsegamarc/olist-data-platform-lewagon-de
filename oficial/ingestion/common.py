"""Configurações e funções usadas pelos scripts de ingestão do Olist."""
import csv
import os
import sys
from datetime import date

from dotenv import load_dotenv

# Lê o .env da raiz do repositório
load_dotenv()

PROJECT_ID = os.getenv("GCP_PROJECT_ID")
BUCKET_NAME = os.getenv("GCS_BUCKET_NAME")
BQ_LOCATION = os.getenv("BQ_LOCATION")
DATA_DIR = os.getenv("LOCAL_DATA_DIR", "data")

MANIFEST_NAME = "_manifest.json"

# Os 9 arquivos do Olist: nome do arquivo -> (tabela no BigQuery, colunas esperadas)
# As colunas estão na mesma ordem do CSV, porque a carga no BigQuery é por posição.
# ("lenght" está escrito errado no próprio dataset original.)
FILES = {
    "olist_customers_dataset.csv": ("customers", [
        "customer_id", "customer_unique_id", "customer_zip_code_prefix",
        "customer_city", "customer_state",
    ]),
    "olist_geolocation_dataset.csv": ("geolocation", [
        "geolocation_zip_code_prefix", "geolocation_lat", "geolocation_lng",
        "geolocation_city", "geolocation_state",
    ]),
    "olist_order_items_dataset.csv": ("order_items", [
        "order_id", "order_item_id", "product_id", "seller_id",
        "shipping_limit_date", "price", "freight_value",
    ]),
    "olist_order_payments_dataset.csv": ("order_payments", [
        "order_id", "payment_sequential", "payment_type",
        "payment_installments", "payment_value",
    ]),
    "olist_order_reviews_dataset.csv": ("order_reviews", [
        "review_id", "order_id", "review_score", "review_comment_title",
        "review_comment_message", "review_creation_date", "review_answer_timestamp",
    ]),
    "olist_orders_dataset.csv": ("orders", [
        "order_id", "customer_id", "order_status", "order_purchase_timestamp",
        "order_approved_at", "order_delivered_carrier_date",
        "order_delivered_customer_date", "order_estimated_delivery_date",
    ]),
    "olist_products_dataset.csv": ("products", [
        "product_id", "product_category_name", "product_name_lenght",
        "product_description_lenght", "product_photos_qty", "product_weight_g",
        "product_length_cm", "product_height_cm", "product_width_cm",
    ]),
    "olist_sellers_dataset.csv": ("sellers", [
        "seller_id", "seller_zip_code_prefix", "seller_city", "seller_state",
    ]),
    "product_category_name_translation.csv": ("product_category_name_translation", [
        "product_category_name", "product_category_name_english",
    ]),
}


def add_common_args(parser) -> None:
    """
    Adiciona os argumentos que os três scripts usam.

    Os valores padrão vêm do .env, então no dia a dia basta rodar o script sem argumentos.
    """
    parser.add_argument("--env", choices=["sandbox", "oficial"],
                        default=os.getenv("ENVIRONMENT", "sandbox"),
                        help="sandbox (treino) ou oficial")
    parser.add_argument("--user", default=os.getenv("USER_NAME"),
                        help="seu nome, usado no sandbox (ex.: lucas)")
    parser.add_argument("--date", default=date.today().isoformat(),
                        help="data do lote, no formato YYYY-MM-DD (padrão: hoje)")


def check_setup(args) -> None:
    """
    Para o script com uma mensagem clara se faltar alguma configuração.
    No ambiente oficial, pede uma confirmação antes de continuar.

    :param args: argumentos lidos pelo argparse
    """
    if not PROJECT_ID or not BUCKET_NAME or not BQ_LOCATION:
        sys.exit("ERRO: preencha GCP_PROJECT_ID, GCS_BUCKET_NAME e BQ_LOCATION no .env")

    if args.env == "sandbox" and not args.user:
        sys.exit("ERRO: no sandbox, preencha USER_NAME no .env ou use --user")

    if args.env == "oficial":
        answer = input("Você está no ambiente OFICIAL. Digite 'oficial' para continuar: ")
        if answer != "oficial":
            sys.exit("Cancelado.")


def get_destination(env: str, user: str) -> tuple:
    """
    Devolve onde os dados ficam no GCS e no BigQuery.

    :param env: "sandbox" ou "oficial"
    :param user: nome de quem está rodando (usado só no sandbox)
    :return: (prefixo no bucket, dataset raw no BigQuery)
    """
    if env == "oficial":
        return os.getenv("GCS_RAW_PREFIX", "raw/olist"), os.getenv("BQ_DATASET_RAW", "olist_raw")
    return f"sandbox/{user}/raw/olist", f"sandbox_{user}_raw"


def read_csv_info(path: str) -> tuple:
    """
    Lê o cabeçalho e conta as linhas de dados de um CSV.

    Usamos o módulo csv, e não a contagem de linhas do arquivo, porque os
    comentários das avaliações têm quebras de linha dentro das aspas.

    :param path: caminho do arquivo
    :return: (lista de colunas do cabeçalho, número de linhas de dados)
    """
    # utf-8-sig remove o BOM que alguns arquivos têm no início
    with open(path, newline="", encoding="utf-8-sig") as f:
        reader = csv.reader(f)
        header = next(reader, [])
        rows = sum(1 for row in reader if row)
    return header, rows
