-- Grão: 1 linha por seller. O tier entra quando a decisão 5 fechar
WITH seller_orders AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM {{ ref('stg_order_items') }}
    GROUP BY seller_id
)

SELECT
    sellers.seller_id,
    sellers.zip_code_prefix,
    sellers.city,
    sellers.state,
    COALESCE(seller_orders.total_orders, 0) AS total_orders
FROM {{ ref('stg_sellers') }} AS sellers
LEFT JOIN seller_orders
    ON sellers.seller_id = seller_orders.seller_id
