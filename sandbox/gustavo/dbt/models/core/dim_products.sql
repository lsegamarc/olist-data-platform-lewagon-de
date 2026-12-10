-- Grão: 1 linha por produto
SELECT
    products.product_id,
    COALESCE(products.product_category_name, 'sem_categoria') AS category,
    -- Sem tradução, mantém o nome em português
    COALESCE(
        translation.product_category_name_english,
        products.product_category_name,
        'sem_categoria'
    ) AS category_english,
    products.product_photos_qty,
    products.product_weight_g,
    products.product_length_cm,
    products.product_height_cm,
    products.product_width_cm
FROM {{ ref('stg_products') }} AS products
LEFT JOIN {{ ref('stg_category_translation') }} AS translation
    ON products.product_category_name = translation.product_category_name
