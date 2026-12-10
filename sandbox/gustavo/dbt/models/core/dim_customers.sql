-- Grão: 1 linha por pessoa (customer_unique_id)
-- Quem mudou de endereço fica com o do pedido mais recente (ADR-014)
WITH ranked AS (
    SELECT
        customers.customer_unique_id,
        customers.zip_code_prefix,
        customers.city,
        customers.state,
        ROW_NUMBER() OVER (
            PARTITION BY customers.customer_unique_id
            ORDER BY orders.purchased_at DESC, orders.order_id
        ) AS position
    FROM {{ ref('stg_customers') }} AS customers
    JOIN {{ ref('stg_orders') }} AS orders
        ON customers.customer_id = orders.customer_id
)

SELECT
    customer_unique_id,
    zip_code_prefix,
    city,
    state
FROM ranked
WHERE position = 1
