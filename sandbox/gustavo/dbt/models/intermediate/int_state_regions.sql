-- Grão: 1 linha por UF de clientes e sellers
-- Região do IBGE (ADR-026)
WITH states AS (
    SELECT state FROM {{ ref('stg_customers') }}
    UNION DISTINCT
    SELECT state FROM {{ ref('stg_sellers') }}
)

SELECT
    state,
    CASE
        WHEN state IN ('AC', 'AM', 'AP', 'PA', 'RO', 'RR', 'TO') THEN 'Norte'
        WHEN state IN ('AL', 'BA', 'CE', 'MA', 'PB', 'PE', 'PI', 'RN', 'SE') THEN 'Nordeste'
        WHEN state IN ('DF', 'GO', 'MS', 'MT') THEN 'Centro-Oeste'
        WHEN state IN ('ES', 'MG', 'RJ', 'SP') THEN 'Sudeste'
        WHEN state IN ('PR', 'RS', 'SC') THEN 'Sul'
    END AS region
FROM states
