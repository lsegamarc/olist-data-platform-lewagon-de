-- Grão: 1 linha por CEP
SELECT
    zip_code_prefix,
    AVG(latitude) AS latitude,
    AVG(longitude) AS longitude
FROM {{ ref('stg_geolocation') }}
-- Só coordenadas dentro do Brasil
WHERE latitude BETWEEN -34 AND 6
    AND longitude BETWEEN -74 AND -34
GROUP BY zip_code_prefix
