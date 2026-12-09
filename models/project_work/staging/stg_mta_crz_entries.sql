{{ config(materialized='table') }}

WITH source AS (

    SELECT *
    FROM {{ source('raw', 'source_mta_crz_entries') }}

),

cleaned AS (

    SELECT
        toll_date,
        toll_hour,
        toll_10_minute_block,
        minute_of_hour,
        hour_of_day,
        day_of_week_int,
        TRIM(day_of_week) AS day_of_week,
        toll_week,
        TRIM(time_period) AS time_period,
        TRIM(vehicle_class) AS vehicle_class,
        TRIM(detection_group) AS detection_group,
        TRIM(detection_region) AS detection_region,
        crz_entries,
        excluded_roadway_entries,
        CURRENT_TIMESTAMP() AS _stg_loaded_at

    FROM source

    WHERE toll_date IS NOT NULL
        AND toll_10_minute_block IS NOT NULL
        AND crz_entries >= 0

)

SELECT *
FROM cleaned