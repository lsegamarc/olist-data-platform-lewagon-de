-- Grão: 1 linha por pedido entregue e seller (ADR-025)
-- Valor em risco = preço + frete dos pedidos atrasados (ADR-017)
WITH seller_items AS (
    SELECT
        order_id,
        seller_id,
        SUM(price + freight_value) AS order_value
    FROM {{ ref('fct_order_items') }}
    GROUP BY order_id, seller_id
)

SELECT
    seller_items.order_id,
    seller_items.seller_id,
    sellers.seller_tier,
    sellers.state AS seller_state,
    seller_regions.region AS seller_region,
    orders.customer_state,
    customer_regions.region AS customer_region,
    FORMAT_DATE('%Y-%m', orders.purchase_date) AS year_month,
    orders.is_late,
    orders.days_late,
    orders.late_cause,
    seller_items.order_value,
    CASE WHEN orders.is_late THEN seller_items.order_value ELSE 0 END AS value_at_risk
FROM seller_items
INNER JOIN {{ ref('fct_orders') }} AS orders
    ON seller_items.order_id = orders.order_id
INNER JOIN {{ ref('dim_sellers') }} AS sellers
    ON seller_items.seller_id = sellers.seller_id
LEFT JOIN {{ ref('int_state_regions') }} AS seller_regions
    ON sellers.state = seller_regions.state
LEFT JOIN {{ ref('int_state_regions') }} AS customer_regions
    ON orders.customer_state = customer_regions.state
-- Só entregues: o atraso é nulo nos demais (ADR-021)
WHERE orders.is_late IS NOT NULL
