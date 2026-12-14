SELECT
    review_id,
    order_id,
    CAST(review_score AS INT64) AS review_score,
    review_comment_title,
    review_comment_message,
    CAST(review_creation_date AS TIMESTAMP) AS review_created_at,
    CAST(review_answer_timestamp AS TIMESTAMP) AS review_answered_at
FROM {{ source('olist_raw', 'order_reviews') }}
