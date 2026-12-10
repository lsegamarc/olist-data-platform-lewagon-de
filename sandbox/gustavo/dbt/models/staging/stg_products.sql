SELECT
    product_id,
    product_category_name,
    -- "lenght" é um erro de escrita da origem, corrigido aqui
    CAST(product_name_lenght AS INT64) AS product_name_length,
    CAST(product_description_lenght AS INT64) AS product_description_length,
    CAST(product_photos_qty AS INT64) AS product_photos_qty,
    CAST(product_weight_g AS NUMERIC) AS product_weight_g,
    CAST(product_length_cm AS NUMERIC) AS product_length_cm,
    CAST(product_height_cm AS NUMERIC) AS product_height_cm,
    CAST(product_width_cm AS NUMERIC) AS product_width_cm
FROM {{ source('olist_raw', 'products') }}
