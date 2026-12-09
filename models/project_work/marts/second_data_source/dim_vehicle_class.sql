{{ config(materialized='table') }}

WITH source AS (

    SELECT DISTINCT
        TRIM(vehicle_class) AS vehicle_class

    FROM {{ ref('stg_mta_crz_entries') }}

    WHERE vehicle_class IS NOT NULL
        AND TRIM(vehicle_class) != ''

)

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'vehicle_class'
    ]) }} AS vehicle_class_key,

    vehicle_class

FROM source