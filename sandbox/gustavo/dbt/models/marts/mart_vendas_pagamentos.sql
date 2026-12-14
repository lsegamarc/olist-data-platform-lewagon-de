-- Grão: 1 linha por mês da compra e tipo de pagamento
-- Só pedidos válidos (ADR-006)
WITH payments AS (
    SELECT
        FORMAT_DATE('%Y-%m', orders.purchase_date) AS year_month,
        payments.payment_type,
        payments.order_id,
        payments.payment_value,
        payments.payment_installments
    FROM {{ ref('fct_payments') }} AS payments
    INNER JOIN {{ ref('fct_orders') }} AS orders
        ON payments.order_id = orders.order_id
    WHERE orders.is_valid_order
)

SELECT
    year_month,
    payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_payments,
    SUM(payment_value) AS payment_total,
    ROUND(AVG(payment_installments), 2) AS avg_installments
FROM payments
GROUP BY year_month, payment_type
