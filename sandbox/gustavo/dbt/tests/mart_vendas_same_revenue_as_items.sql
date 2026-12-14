-- Faturamento do mart igual à soma dos preços dos pedidos válidos
WITH totals AS (
    SELECT
        (SELECT SUM(revenue) FROM {{ ref('mart_vendas') }}) AS mart_total,
        (
            SELECT SUM(items.price)
            FROM {{ ref('fct_order_items') }} AS items
            INNER JOIN {{ ref('fct_orders') }} AS orders
                ON items.order_id = orders.order_id
            WHERE orders.is_valid_order
        ) AS items_total
)

SELECT *
FROM totals
WHERE mart_total != items_total
