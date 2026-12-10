# Ingestão: CSV → GCS → BigQuery (camada raw)

Tarefas da planilha: T21 (ingestão), T22 (testes), T23 (documentação), T24 (carga) e T25 (contagens).

```
data/*.csv  ──ingest.py──▶  gs://<bucket>/<prefixo>/<data>/  ──load_to_bigquery.py──▶  <dataset>_raw
                            (9 CSVs + _manifest.json)                                     │
                                                                validate_counts.py ◀──────┘
```

## Arquivos

| Arquivo | O que faz |
|---|---|
| `common.py` | Lê o `.env`, guarda a lista dos 9 arquivos com as colunas esperadas e diz para onde os dados vão |
| `ingest.py` | Valida os 9 CSVs e só envia para o GCS se **todos** passarem. Grava um manifesto (o "recibo" com as contagens) |
| `load_to_bigquery.py` | Carrega cada CSV numa tabela da raw, substituindo a anterior |
| `validate_counts.py` | Compara as linhas do manifesto com um `COUNT(*)` de cada tabela |

## Configuração

Os scripts usam o `.env` da raiz do repositório (copiado do `.env.example`). Variáveis usadas:

| Variável | Exemplo |
|---|---|
| `GCP_PROJECT_ID` | `olist-marketplace-516400` |
| `GCS_BUCKET_NAME` | `olist-marketplace-516400-bucket` |
| `GCS_RAW_PREFIX` | `raw/olist` (só no oficial) |
| `BQ_LOCATION` | `europe-west1` |
| `BQ_DATASET_RAW` | `olist_raw` (só no oficial) |
| `ENVIRONMENT` | `sandbox` ou `oficial` |
| `USER_NAME` | `lucas` ou `gustavo` (só no sandbox) |
| `LOCAL_DATA_DIR` | `data` |

Para onde cada ambiente grava:

| | GCS | BigQuery |
|---|---|---|
| sandbox | `sandbox/<nome>/raw/olist/<data>/` | `sandbox_<nome>_raw` |
| oficial | `raw/olist/<data>/` | `olist_raw` |

## Como rodar (sempre da raiz do repositório)

```bash
python sandbox/lucas/ingestion/ingest.py --dry-run     # 1. só valida
python sandbox/lucas/ingestion/ingest.py               # 2. valida e envia
python sandbox/lucas/ingestion/load_to_bigquery.py     # 3. carrega no BigQuery
python sandbox/lucas/ingestion/validate_counts.py      # 4. confere as contagens
```

Argumentos opcionais (os padrões vêm do `.env`):
- `--env oficial`: grava no oficial. O script pede para digitar "oficial" antes de continuar.
- `--user gustavo`: troca o nome do sandbox.
- `--date 2026-12-08`: escolhe a data do lote (padrão: hoje). A VM usa o horário UTC.

## Decisões

- **Validar antes de enviar:** se um arquivo falhar, nada é enviado. Assim nunca fica um lote pela metade no bucket.
- **Colunas esperadas:** o cabeçalho de cada CSV precisa ser igual à lista do `common.py`. Se o dataset mudar, o erro aparece aqui, e não lá no dbt.
- **Tudo STRING na raw:** a raw guarda o dado como ele chegou (o CEP `01310` não vira `1310`). Os tipos ficam para o staging do dbt.
- **WRITE_TRUNCATE:** cada carga substitui a tabela inteira, então rodar de novo não duplica. No curso, a DAG `load` fazia o mesmo com `DELETE` + `WRITE_APPEND`.
- **Contagem com o módulo `csv`:** os comentários das avaliações têm quebras de linha dentro das aspas. Contar linhas do arquivo daria um número errado.
- **Manifesto:** é gravado por último, com as contagens de cada arquivo. É ele que o `validate_counts.py` usa para conferir a carga.

## Testes (T22 e T25)

| Teste | Como | Esperado |
|---|---|---|
| Validação | `ingest.py --dry-run` | 9 linhas OK e nada enviado |
| Envio | `ingest.py` e depois `gcloud storage ls gs://<bucket>/sandbox/<nome>/raw/olist/<data>/` | 9 CSVs + `_manifest.json` |
| Reexecução | rodar `ingest.py` de novo | os mesmos 10 arquivos, sobrescritos |
| Arquivo ausente | mover um CSV para fora de `data/` e rodar `--dry-run` | ERRO "arquivo ausente" e nada enviado |
| Carga | `load_to_bigquery.py` | 9 tabelas OK |
| Sem duplicar | `validate_counts.py`, carga de novo, `validate_counts.py` de novo | as duas validações iguais, todas OK |
