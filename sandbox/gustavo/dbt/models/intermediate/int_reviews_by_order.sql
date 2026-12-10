-- Grão: 1 linha por pedido. Se houver várias avaliações, fica a mais recente (ADR-005)
WITH ranked AS (
    SELECT
        order_id,
        review_id,
        review_score,
        review_answered_at,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answered_at DESC, review_id
        ) AS position
    FROM {{ ref('stg_order_reviews') }}
)

SELECT
    order_id,
    review_id,
    review_score,
    review_answered_at
FROM ranked
WHERE position = 1
