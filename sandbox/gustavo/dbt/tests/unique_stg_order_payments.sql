-- Chave composta única
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS total
FROM {{ ref('stg_order_payments') }}
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
