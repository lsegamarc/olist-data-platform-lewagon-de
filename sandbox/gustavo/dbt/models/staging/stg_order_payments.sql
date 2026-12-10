SELECT
    order_id,
    CAST(payment_sequential AS INT64) AS payment_sequential,
    payment_type,
    CAST(payment_installments AS INT64) AS payment_installments,
    CAST(payment_value AS NUMERIC) AS payment_value
FROM {{ source('olist_raw', 'order_payments') }}
