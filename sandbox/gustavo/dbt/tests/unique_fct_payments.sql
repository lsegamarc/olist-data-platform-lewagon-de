-- Falha se a chave composta se repetir (o teste passa quando não volta nenhuma linha)
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS total
FROM {{ ref('fct_payments') }}
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
