-- Grão: 1 linha por item do pedido
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value
FROM {{ ref('stg_order_items') }}
