-- Chave composta única
SELECT
    purchase_month,
    payment_type,
    COUNT(*) AS total
FROM {{ ref('mart_vendas_pagamentos') }}
GROUP BY purchase_month, payment_type
HAVING COUNT(*) > 1
