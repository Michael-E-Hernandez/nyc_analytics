
{{ config(materialized='table') }}

-- NYC DOT complaint classification dimension.
-- Grain: one row per distinct complaint type.
-- Supports geographic and temporal spillover analysis.

WITH source AS (

    SELECT DISTINCT
        TRIM(complaint_type) AS complaint_type

    FROM {{ ref('stg_nyc_311_dot') }}

    WHERE complaint_type IS NOT NULL
        AND TRIM(complaint_type) != ''

),

classified AS (

    SELECT
        complaint_type,

        CASE
            WHEN complaint_type IN (
                'Traffic Signal Condition',
                'Street Sign - Damaged',
                'Street Sign - Missing',
                'Street Sign - Dangling',
                'Highway Sign - Damaged',
                'Highway Sign - Missing',
                'Highway Sign - Dangling'
            )
                THEN 'Traffic Operations'

            WHEN complaint_type IN (
                'Street Condition',
                'Highway Condition',
                'Bridge Condition',
                'Tunnel Condition',
                'Curb Condition',
                'DEP Street Condition',
                'DEP Highway Condition',
                'DEP Bridge Condition'
            )
                THEN 'Road Infrastructure'

            WHEN complaint_type = 'Street Light Condition'
                THEN 'Street Lighting'

            WHEN complaint_type IN (
                'Sidewalk Condition',
                'DEP Sidewalk Condition'
            )
                THEN 'Pedestrian Infrastructure'

            WHEN complaint_type IN (
                'Broken Parking Meter',
                'Municipal Parking Facility'
            )
                THEN 'Parking Infrastructure'

            WHEN complaint_type IN (
                'Bike Rack',
                'Bike Rack Condition',
                'E-Scooter',
                'Citi Bike'
            )
                THEN 'Bicycle and Micromobility'

            WHEN complaint_type IN (
                'Bus Stop Shelter Complaint',
                'Bus Stop Shelter Placement',
                'Ferry Inquiry',
                'Ferry Complaint',
                'Ferry Permit'
            )
                THEN 'Public Transportation'

            WHEN complaint_type IN (
                'Outdoor Dining',
                'Bench',
                'Public Toilet',
                'Leaning Bar',
                'Wayfinding'
            )
                THEN 'Public Realm'

            ELSE 'Other Transportation'

        END AS complaint_category

    FROM source

)

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'complaint_type'
    ]) }} AS complaint_type_key,

    complaint_type,
    complaint_category,

    -- Narrow traffic operations classification
    complaint_category = 'Traffic Operations'
        AS is_traffic_operations,

    -- Broader roadway-related classification
    complaint_category IN (
        'Traffic Operations',
        'Road Infrastructure'
    ) AS is_roadway_related,

    complaint_category = 'Parking Infrastructure'
        AS is_parking_related

FROM classified
