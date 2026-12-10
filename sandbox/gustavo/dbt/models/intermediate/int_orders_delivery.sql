-- Grão: 1 linha por pedido. Só pedidos entregues e com data de entrega
WITH delivered AS (
    SELECT
        order_id,
        DATE(purchased_at) AS purchase_date,
        DATE(delivered_at) AS delivery_date,
        estimated_delivery_date
    FROM {{ ref('stg_orders') }}
    WHERE order_status = 'delivered'
        AND delivered_at IS NOT NULL
)

SELECT
    order_id,
    DATE_DIFF(delivery_date, purchase_date, DAY) AS delivery_days,
    DATE_DIFF(estimated_delivery_date, purchase_date, DAY) AS estimated_days,
    -- Compara por data: entregue no próprio dia previsto não é atraso (ADR-014)
    delivery_date > estimated_delivery_date AS is_late,
    GREATEST(DATE_DIFF(delivery_date, estimated_delivery_date, DAY), 0) AS days_late
FROM delivered
