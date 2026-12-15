-- Grão: 1 linha por pedido válido com avaliação e seller
WITH order_sellers AS (
    SELECT DISTINCT
        order_id,
        seller_id
    FROM {{ ref('fct_order_items') }}
)

SELECT
    order_sellers.order_id,
    order_sellers.seller_id,
    sellers.seller_tier,
    sellers.state AS seller_state,
    seller_regions.region AS seller_region,
    orders.customer_state,
    customer_regions.region AS customer_region,
    DATE_TRUNC(orders.purchase_date, MONTH) AS purchase_month,
    orders.review_score,
    orders.review_score <= 2 AS is_negative_review,
    orders.is_late,  -- nulo se não entregue
    orders.late_cause
FROM order_sellers
INNER JOIN {{ ref('fct_orders') }} AS orders
    ON order_sellers.order_id = orders.order_id
INNER JOIN {{ ref('dim_sellers') }} AS sellers
    ON order_sellers.seller_id = sellers.seller_id
LEFT JOIN {{ ref('int_state_regions') }} AS seller_regions
    ON sellers.state = seller_regions.state
LEFT JOIN {{ ref('int_state_regions') }} AS customer_regions
    ON orders.customer_state = customer_regions.state
WHERE orders.is_valid_order
    AND orders.review_score IS NOT NULL
