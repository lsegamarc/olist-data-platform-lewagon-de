-- Grão: 1 linha por pedido
-- Todos os joins abaixo têm no máximo 1 linha por pedido, por isso não multiplicam registros
SELECT
    orders.order_id,
    customers.customer_unique_id,
    customers.zip_code_prefix AS customer_zip_code_prefix,
    customers.state AS customer_state,
    orders.order_status,
    orders.order_status NOT IN ('canceled', 'unavailable') AS is_valid_order,  -- ADR-006
    DATE(orders.purchased_at) AS purchase_date,
    DATE(orders.delivered_at) AS delivery_date,
    orders.estimated_delivery_date,
    delivery.delivery_days,
    delivery.estimated_days,
    delivery.is_late,       -- nulo se o pedido não foi entregue
    delivery.days_late,
    reviews.review_score,
    COALESCE(items.item_count, 0) AS item_count,
    COALESCE(items.items_total, 0) AS items_total,
    COALESCE(items.freight_total, 0) AS freight_total,
    COALESCE(payments.payment_total, 0) AS payment_total
FROM {{ ref('stg_orders') }} AS orders
LEFT JOIN {{ ref('stg_customers') }} AS customers
    ON orders.customer_id = customers.customer_id
LEFT JOIN {{ ref('int_orders_delivery') }} AS delivery
    ON orders.order_id = delivery.order_id
LEFT JOIN {{ ref('int_reviews_by_order') }} AS reviews
    ON orders.order_id = reviews.order_id
LEFT JOIN {{ ref('int_items_by_order') }} AS items
    ON orders.order_id = items.order_id
LEFT JOIN {{ ref('int_payments_by_order') }} AS payments
    ON orders.order_id = payments.order_id
