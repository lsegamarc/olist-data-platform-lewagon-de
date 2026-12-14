-- Chave composta única
SELECT
    year_month,
    payment_type,
    COUNT(*) AS total
FROM {{ ref('mart_vendas_pagamentos') }}
GROUP BY year_month, payment_type
HAVING COUNT(*) > 1
