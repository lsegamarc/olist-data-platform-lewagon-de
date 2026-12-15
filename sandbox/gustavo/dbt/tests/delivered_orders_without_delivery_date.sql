-- Aviso: pedido entregue sem data de entrega (problema da origem)
{{ config(severity='warn') }}

SELECT order_id
FROM {{ ref('stg_orders') }}
WHERE order_status = 'delivered'
    AND delivered_at IS NULL
