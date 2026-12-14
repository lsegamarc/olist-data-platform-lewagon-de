-- Grão: 1 linha por pagamento do pedido
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM {{ ref('stg_order_payments') }}
