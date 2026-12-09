{{ config(materialized='table') }}

WITH source AS (

    SELECT DISTINCT
        UPPER(TRIM(borough)) AS borough

    FROM {{ ref('stg_nyc_311_dot') }}

    WHERE borough IS NOT NULL
        AND UPPER(TRIM(borough)) IN (
            'MANHATTAN',
            'BROOKLYN',
            'QUEENS',
            'BRONX',
            'STATEN ISLAND',
            'UNKNOWN OR CITYWIDE'
        )

)

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'borough'
    ]) }} AS borough_key,

    borough

FROM source