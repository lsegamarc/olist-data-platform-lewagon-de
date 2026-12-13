SELECT
    customer_id,
    customer_unique_id,  -- identifica a pessoa
    customer_zip_code_prefix AS zip_code_prefix,
    customer_city AS city,
    customer_state AS state
FROM {{ source('olist_raw', 'customers') }}
