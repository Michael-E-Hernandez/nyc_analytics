{{ config(materialized='table') }}

WITH source AS (

    SELECT DISTINCT
        TRIM(detection_group) AS detection_group,
        TRIM(detection_region) AS detection_region

    FROM {{ ref('stg_mta_crz_entries') }}

    WHERE detection_group IS NOT NULL
        AND detection_region IS NOT NULL

)

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'detection_group',
        'detection_region'
    ]) }} AS detection_location_key,

    detection_group,
    detection_region

FROM source