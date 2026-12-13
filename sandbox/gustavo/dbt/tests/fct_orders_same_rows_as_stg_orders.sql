-- Mesmo total de pedidos que a stg_orders
WITH totals AS (
    SELECT
        (SELECT COUNT(*) FROM {{ ref('fct_orders') }}) AS fct_total,
        (SELECT COUNT(*) FROM {{ ref('stg_orders') }}) AS stg_total
)

SELECT *
FROM totals
WHERE fct_total != stg_total
