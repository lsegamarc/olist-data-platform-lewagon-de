-- Grão: 1 linha por seller
-- Tier por pedidos válidos (ADR-016)
WITH valid_orders AS (
    -- ADR-006
    SELECT order_id
    FROM {{ ref('stg_orders') }}
    WHERE order_status NOT IN ('canceled', 'unavailable')
),

seller_orders AS (
    SELECT
        items.seller_id,
        COUNT(DISTINCT items.order_id) AS total_orders
    FROM {{ ref('stg_order_items') }} AS items
    INNER JOIN valid_orders
        ON items.order_id = valid_orders.order_id
    GROUP BY items.seller_id
)

SELECT
    sellers.seller_id,
    sellers.zip_code_prefix,
    sellers.city,
    sellers.state,
    COALESCE(seller_orders.total_orders, 0) AS total_orders,
    CASE
        WHEN seller_orders.total_orders >= 100 THEN 'Grande'
        WHEN seller_orders.total_orders >= 10 THEN 'Médio'
        WHEN seller_orders.total_orders >= 1 THEN 'Pequeno'
        ELSE 'Sem pedidos'
    END AS seller_tier
FROM {{ ref('stg_sellers') }} AS sellers
LEFT JOIN seller_orders
    ON sellers.seller_id = seller_orders.seller_id
