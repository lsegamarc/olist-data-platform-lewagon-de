-- Grão: 1 linha por dia, cobrindo todas as datas dos pedidos
SELECT
    date_day,
    EXTRACT(YEAR FROM date_day) AS year,
    EXTRACT(QUARTER FROM date_day) AS quarter,
    EXTRACT(MONTH FROM date_day) AS month,
    FORMAT_DATE('%Y-%m', date_day) AS year_month,
    EXTRACT(DAYOFWEEK FROM date_day) AS day_of_week,  -- 1 = domingo
    EXTRACT(DAYOFWEEK FROM date_day) IN (1, 7) AS is_weekend
FROM UNNEST(GENERATE_DATE_ARRAY('2016-01-01', '2018-12-31')) AS date_day
