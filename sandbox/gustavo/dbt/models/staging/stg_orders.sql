SELECT
    order_id,
    customer_id,
    order_status,
    CAST(order_purchase_timestamp AS TIMESTAMP) AS purchased_at,
    CAST(order_approved_at AS TIMESTAMP) AS approved_at,
    CAST(order_delivered_carrier_date AS TIMESTAMP) AS shipped_at,
    CAST(order_delivered_customer_date AS TIMESTAMP) AS delivered_at,
    -- A estimativa vem sempre à meia-noite, então só a data importa
    DATE(CAST(order_estimated_delivery_date AS TIMESTAMP)) AS estimated_delivery_date
FROM {{ source('olist_raw', 'orders') }}
