-- Chave composta única
SELECT
    purchase_month,
    category,
    COUNT(*) AS total
FROM {{ ref('mart_vendas') }}
GROUP BY purchase_month, category
HAVING COUNT(*) > 1
