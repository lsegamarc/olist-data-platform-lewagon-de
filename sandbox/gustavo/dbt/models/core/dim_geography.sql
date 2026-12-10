-- Grão: 1 linha por CEP
-- Inclui os CEPs de clientes e sellers que não existem na geolocalização (sem coordenadas)
WITH all_zips AS (
    SELECT zip_code_prefix, city, state FROM {{ ref('stg_customers') }}
    UNION ALL
    SELECT zip_code_prefix, city, state FROM {{ ref('stg_sellers') }}
),

missing_zips AS (
    SELECT
        all_zips.zip_code_prefix,
        MIN(all_zips.city) AS city,
        MIN(all_zips.state) AS state
    FROM all_zips
    LEFT JOIN {{ ref('int_geolocation_by_zip') }} AS geolocation
        ON all_zips.zip_code_prefix = geolocation.zip_code_prefix
    WHERE geolocation.zip_code_prefix IS NULL
    GROUP BY all_zips.zip_code_prefix
)

SELECT zip_code_prefix, city, state, latitude, longitude
FROM {{ ref('int_geolocation_by_zip') }}
UNION ALL
SELECT zip_code_prefix, city, state, NULL AS latitude, NULL AS longitude
FROM missing_zips
