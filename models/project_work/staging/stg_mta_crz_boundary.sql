
{{ config(materialized='table') }}

-- Combine the official MTA geographic polygons
-- into a single congestion zone boundary.

WITH source AS (

    SELECT
        ST_GEOGFROMTEXT(polygon) AS geometry

    FROM {{ source('raw', 'source_mta_crz_boundary') }}

)

SELECT
    1 AS boundary_key,

    ST_UNION_AGG(geometry) AS crz_geography,

    COUNT(*) AS polygon_count,

    CURRENT_TIMESTAMP() AS _stg_loaded_at

FROM source
