SELECT
    order_id,
    CAST(order_item_id AS INT64) AS order_item_id,
    product_id,
    seller_id,
    CAST(shipping_limit_date AS TIMESTAMP) AS shipping_limit_at,
    CAST(price AS NUMERIC) AS price,
    CAST(freight_value AS NUMERIC) AS freight_value
FROM {{ source('olist_raw', 'order_items') }}
