
{{ config(materialized='table') }}

-- Geographic dimension for NYC transportation complaints.
-- Supports citywide geographic spillover analysis.
-- Grain: one row per distinct borough, ZIP and coordinate combination.

WITH source AS (

    SELECT DISTINCT
        UPPER(TRIM(borough)) AS borough,
        NULLIF(TRIM(zip), '') AS zip,
        latitude,
        longitude

    FROM {{ ref('stg_nyc_311_dot') }}

),

boundary AS (

    SELECT crz_geography

    FROM {{ ref('stg_mta_crz_boundary') }}

),

locations AS (

    SELECT
        *,

        -- Broad NYC coordinate validity screening.
        CASE
            WHEN latitude BETWEEN 40.40 AND 41.00
                AND longitude BETWEEN -74.35 AND -73.65
            THEN ST_GEOGPOINT(
                CAST(longitude AS FLOAT64),
                CAST(latitude AS FLOAT64)
            )
            ELSE NULL
        END AS location_point

    FROM source

),

spatial_analysis AS (

    SELECT
        l.*,

        ST_COVERS(
            b.crz_geography,
            l.location_point
        ) AS is_inside_crz,

        ST_DISTANCE(
            l.location_point,
            b.crz_geography
        ) AS distance_to_crz_meters

    FROM locations l

    CROSS JOIN boundary b

),

final AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'borough',
            'zip',
            'latitude',
            'longitude'
        ]) }} AS location_key,

        borough,
        zip,
        latitude,
        longitude,
        location_point,

        distance_to_crz_meters,

        CASE
            WHEN location_point IS NULL
                THEN 'Unknown'

            WHEN is_inside_crz
                THEN 'Inside CRZ'

            WHEN distance_to_crz_meters <= 1000
                THEN 'Near CRZ'

            ELSE 'Outside CRZ'

        END AS crz_location_status,

        CASE
            WHEN location_point IS NULL
                THEN FALSE
            ELSE TRUE
        END AS has_valid_coordinates

    FROM spatial_analysis

)

SELECT *
FROM final
