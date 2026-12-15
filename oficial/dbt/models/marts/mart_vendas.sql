-- Grão: 1 linha por mês da compra e categoria
-- Só pedidos válidos; faturamento = preço
WITH items AS (
    SELECT
        DATE_TRUNC(orders.purchase_date, MONTH) AS purchase_month,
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
    purchase_month,
    category,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(price) AS revenue,
    SUM(freight_value) AS freight
FROM items
GROUP BY purchase_month, category
