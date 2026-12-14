-- Chave composta única
SELECT
    year_month,
    category,
    COUNT(*) AS total
FROM {{ ref('mart_vendas') }}
GROUP BY year_month, category
HAVING COUNT(*) > 1
