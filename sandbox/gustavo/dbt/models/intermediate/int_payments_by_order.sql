-- Grão: 1 linha por pedido
SELECT
    order_id,
    SUM(payment_value) AS payment_total
FROM {{ ref('stg_order_payments') }}
GROUP BY order_id
