-- Chave composta única
SELECT
    order_id,
    seller_id,
    COUNT(*) AS total
FROM {{ ref('mart_logistica') }}
GROUP BY order_id, seller_id
HAVING COUNT(*) > 1
