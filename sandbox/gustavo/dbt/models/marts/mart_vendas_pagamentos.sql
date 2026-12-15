-- Grão: 1 linha por mês da compra e tipo de pagamento
-- Só pedidos válidos
WITH payments AS (
    SELECT
        DATE_TRUNC(orders.purchase_date, MONTH) AS purchase_month,
        payments.payment_type,
        payments.order_id,
        payments.payment_value
    FROM {{ ref('fct_payments') }} AS payments
    INNER JOIN {{ ref('fct_orders') }} AS orders
        ON payments.order_id = orders.order_id
    WHERE orders.is_valid_order
)

SELECT
    purchase_month,
    payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(payment_value) AS payment_total
FROM payments
GROUP BY purchase_month, payment_type
