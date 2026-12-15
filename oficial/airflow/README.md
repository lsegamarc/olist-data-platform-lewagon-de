# Airflow do Olist (T38 a T41)

Orquestra o pipeline no ambiente **oficial**: grava em `raw/olist` no GCS e nos datasets `olist_*` no BigQuery. O treino fica em `sandbox/<nome>/airflow/`, que só muda no `.env`, no caminho do `data/` e no `profiles.yml`.

Três containers, como no curso: `postgres` (banco do Airflow), `scheduler` (roda as tarefas, com o LocalExecutor) e `webserver` (interface em http://localhost:8080).

## A DAG `olist_pipeline`

```
validar_csvs > enviar_gcs > carregar_bigquery > conferir_contagens > dbt_run > dbt_test
```

| Tarefa | O que faz |
|---|---|
| `validar_csvs` | `ingest.py --dry-run`: confere os 9 CSVs sem enviar nada |
| `enviar_gcs` | `ingest.py`: envia os CSVs e o manifesto para o GCS |
| `carregar_bigquery` | `load_to_bigquery.py`: carrega a raw, substituindo as tabelas |
| `conferir_contagens` | `validate_counts.py`: compara o manifesto com o BigQuery |
| `dbt_run` e `dbt_test` | Constroem e testam os modelos do dbt |

- Disparo manual (`schedule=None`). O lote usa a data da execução (`--date {{ ds }}`).
- Cada tarefa tem 2 retries, com 1 minuto entre eles.
- O ambiente vem do `.env` (`ENVIRONMENT` e `USER_NAME`): a DAG é a mesma no sandbox e no oficial.

## Pastas montadas no container

| Na VM | No container |
|---|---|
| `dags/` | `/app/airflow/dags` |
| `../ingestion/` | `/app/airflow/ingestion` |
| `../dbt/` | `/app/airflow/dbt` |
| `data/` da raiz | `/app/airflow/data` |
| `profiles.yml` | `/app/airflow/profiles.yml` (perfil do dbt com a service account) |
| `~/.gcp_keys/` | `/app/airflow/.gcp_keys` (só leitura) |

## Credenciais (T40)

- **GCP:** service account `olist-airflow`, com chave JSON em `~/.gcp_keys/olist-airflow.json`, fora do repositório.
- **Senhas do Postgres e do admin:** no `.env` desta pasta, que não vai para o Git.
- O `profiles.yml` e o `.env.example` não têm segredo: só apontam para a chave e para variáveis.

### Criar a service account (uma vez por projeto)

```bash
gcloud iam service-accounts create olist-airflow \
  --display-name="Airflow do Olist" --project=olist-marketplace-516400

for role in roles/storage.objectAdmin roles/bigquery.dataEditor roles/bigquery.user; do
  gcloud projects add-iam-policy-binding olist-marketplace-516400 \
    --member="serviceAccount:olist-airflow@olist-marketplace-516400.iam.gserviceaccount.com" \
    --role="$role"
done
```

### Criar a chave (uma vez por pessoa, na própria VM)

```bash
mkdir -p ~/.gcp_keys
gcloud iam service-accounts keys create ~/.gcp_keys/olist-airflow.json \
  --iam-account=olist-airflow@olist-marketplace-516400.iam.gserviceaccount.com
```

## Subir do zero (T38)

De dentro desta pasta:

```bash
cp .env.example .env      # e preencher POSTGRES_PASSWORD e AIRFLOW_ADMIN_PASSWORD
poetry lock               # só na primeira vez, ou quando mudar o pyproject.toml
docker compose up --build -d
```

- Interface: http://localhost:8080, usuário `admin` e a senha do `.env`. No VS Code remoto, a porta 8080 é encaminhada automaticamente.
- Acompanhar a subida: `docker compose ps` e `docker compose logs -f webserver`.
- Parar: `docker compose down`.
- O sandbox e o oficial usam as mesmas portas: suba um de cada vez.

## Rodar a DAG (T39)

Na interface: ativar a `olist_pipeline` e clicar em **Trigger DAG**. Ou pela linha de comando:

```bash
docker compose exec scheduler poetry run airflow dags unpause olist_pipeline
docker compose exec scheduler poetry run airflow dags trigger olist_pipeline
```

## Onde ver cada informação na interface

| O que ver | Onde |
|---|---|
| Situação de cada tarefa | Aba **Grid**: cada coluna é uma execução, e cada quadrado é uma tarefa (verde: ok; amarelo: retry; vermelho: falhou) |
| Duração total de uma execução | Aba **Grid** > clicar na barra da execução, no topo da coluna > **Details** (Start Date, End Date e Duration) |
| Duração de cada tarefa | Aba **Grid** > clicar na execução > aba **Gantt** |
| Saída de uma tarefa | Clicar no quadrado da tarefa > **Logs**. Cada tentativa (retry) tem o próprio log |

O Airflow mostra os horários em UTC (3 horas à frente do horário de Brasília).
