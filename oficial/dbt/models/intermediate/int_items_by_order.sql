-- Grão: 1 linha por pedido
SELECT
    order_id,
    COUNT(*) AS item_count,
    SUM(price) AS items_total,
    SUM(freight_value) AS freight_total
FROM {{ ref('stg_order_items') }}
GROUP BY order_id
