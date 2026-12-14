-- Grão: 1 linha por pedido entregue
-- Prazo do seller: o maior entre os itens do pedido (ADR-022)
WITH order_limits AS (
    SELECT
        order_id,
        MAX(DATE(shipping_limit_at)) AS shipping_limit_date
    FROM {{ ref('stg_order_items') }}
    GROUP BY order_id
),

delivered AS (
    SELECT
        orders.order_id,
        DATE(orders.purchased_at) AS purchase_date,
        DATE(orders.shipped_at) AS shipped_date,
        DATE(orders.delivered_at) AS delivery_date,
        orders.estimated_delivery_date,
        order_limits.shipping_limit_date
    FROM {{ ref('stg_orders') }} AS orders
    LEFT JOIN order_limits
        ON orders.order_id = order_limits.order_id
    WHERE orders.order_status = 'delivered'
        AND orders.delivered_at IS NOT NULL
)

SELECT
    order_id,
    DATE_DIFF(delivery_date, purchase_date, DAY) AS delivery_days,
    DATE_DIFF(estimated_delivery_date, purchase_date, DAY) AS estimated_days,
    -- Atraso por data (ADR-018)
    delivery_date > estimated_delivery_date AS is_late,
    GREATEST(DATE_DIFF(delivery_date, estimated_delivery_date, DAY), 0) AS days_late,
    -- Causa só para pedidos atrasados (ADR-022)
    CASE
        WHEN delivery_date <= estimated_delivery_date THEN NULL
        WHEN shipped_date IS NULL THEN 'Sem data de despacho'
        WHEN shipped_date > shipping_limit_date THEN 'Seller despachou atrasado'
        ELSE 'Atraso no transporte'
    END AS late_cause
FROM delivered
