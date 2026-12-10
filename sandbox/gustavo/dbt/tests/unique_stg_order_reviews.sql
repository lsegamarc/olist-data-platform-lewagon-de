-- Falha se a chave composta se repetir (o teste passa quando não volta nenhuma linha)
SELECT
    review_id,
    order_id,
    COUNT(*) AS total
FROM {{ ref('stg_order_reviews') }}
GROUP BY review_id, order_id
HAVING COUNT(*) > 1
