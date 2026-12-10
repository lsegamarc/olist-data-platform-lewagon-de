-- Falha se a chave composta se repetir (o teste passa quando não volta nenhuma linha)
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS total
FROM {{ ref('fct_order_items') }}
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
