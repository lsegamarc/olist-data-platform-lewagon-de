-- Grão: 1 linha por CEP (ADR-019)
-- Inclui CEPs de clientes e sellers sem geolocalização, com coordenadas nulas
WITH all_zips AS (
    SELECT zip_code_prefix FROM {{ ref('stg_customers') }}
    UNION DISTINCT
    SELECT zip_code_prefix FROM {{ ref('stg_sellers') }}
),

missing_zips AS (
    SELECT all_zips.zip_code_prefix
    FROM all_zips
    LEFT JOIN {{ ref('int_geolocation_by_zip') }} AS geolocation
        ON all_zips.zip_code_prefix = geolocation.zip_code_prefix
    WHERE geolocation.zip_code_prefix IS NULL
)

SELECT zip_code_prefix, latitude, longitude
FROM {{ ref('int_geolocation_by_zip') }}
UNION ALL
SELECT zip_code_prefix, NULL AS latitude, NULL AS longitude
FROM missing_zips
