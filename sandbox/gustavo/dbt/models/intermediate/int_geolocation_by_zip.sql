-- Grão: 1 linha por CEP
WITH points AS (
    SELECT *
    FROM {{ ref('stg_geolocation') }}
    -- Descarta 42 pontos com coordenada fora do Brasil
    WHERE latitude BETWEEN -34 AND 6
        AND longitude BETWEEN -74 AND -34
),

-- Cidade e estado que mais aparecem em cada CEP
city_ranked AS (
    SELECT
        zip_code_prefix,
        city,
        state,
        ROW_NUMBER() OVER (
            PARTITION BY zip_code_prefix
            ORDER BY COUNT(*) DESC, city, state
        ) AS position
    FROM points
    GROUP BY zip_code_prefix, city, state
),

coordinates AS (
    SELECT
        zip_code_prefix,
        AVG(latitude) AS latitude,
        AVG(longitude) AS longitude
    FROM points
    GROUP BY zip_code_prefix
)

SELECT
    coordinates.zip_code_prefix,
    city_ranked.city,
    city_ranked.state,
    coordinates.latitude,
    coordinates.longitude
FROM coordinates
JOIN city_ranked
    ON coordinates.zip_code_prefix = city_ranked.zip_code_prefix
WHERE city_ranked.position = 1
