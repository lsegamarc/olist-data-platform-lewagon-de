-- Chave composta única
SELECT
    order_id,
    seller_id,
    COUNT(*) AS total
FROM {{ ref('mart_satisfacao') }}
GROUP BY order_id, seller_id
HAVING COUNT(*) > 1
