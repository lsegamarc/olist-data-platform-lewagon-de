-- Mesmos pedidos que os entregues com itens da fct_orders
WITH totals AS (
    SELECT
        (SELECT COUNT(DISTINCT order_id) FROM {{ ref('mart_logistica') }}) AS mart_total,
        (
            SELECT COUNT(*)
            FROM {{ ref('fct_orders') }}
            WHERE is_late IS NOT NULL
                AND item_count > 0
        ) AS fct_total
)

SELECT *
FROM totals
WHERE mart_total != fct_total
