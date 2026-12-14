-- Grão: 1 linha por mês da compra e categoria
-- Só pedidos válidos (ADR-006); faturamento = preço (ADR-023)
WITH items AS (
    SELECT
        FORMAT_DATE('%Y-%m', orders.purchase_date) AS year_month,
        products.category,
        items.order_id,
        items.price,
        items.freight_value
    FROM {{ ref('fct_order_items') }} AS items
    INNER JOIN {{ ref('fct_orders') }} AS orders
        ON items.order_id = orders.order_id
    INNER JOIN {{ ref('dim_products') }} AS products
        ON items.product_id = products.product_id
    WHERE orders.is_valid_order
)

SELECT
    year_month,
    category,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    SUM(price) AS revenue,
    SUM(freight_value) AS freight,
    ROUND(SAFE_DIVIDE(SUM(freight_value), SUM(price)), 4) AS freight_ratio,
    ROUND(SAFE_DIVIDE(SUM(price), COUNT(DISTINCT order_id)), 2) AS avg_ticket
FROM items
GROUP BY year_month, category
