SELECT
    customer_id,            -- muda a cada pedido
    customer_unique_id,     -- identifica a pessoa
    customer_zip_code_prefix AS zip_code_prefix,
    customer_city AS city,
    customer_state AS state
FROM {{ source('olist_raw', 'customers') }}
