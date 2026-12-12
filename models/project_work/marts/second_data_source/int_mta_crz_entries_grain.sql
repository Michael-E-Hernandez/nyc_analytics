
{{ config(materialized='table') }}

-- Milestone 5: Enforce MTA local-time reporting grain.
-- Combine repeated daylight saving time intervals
-- without losing recorded vehicle entry counts.

WITH source AS (

    SELECT *
    FROM {{ ref('stg_mta_crz_entries') }}

),

aggregated AS (

    SELECT
        toll_date,
        toll_hour,
        toll_10_minute_block,
        minute_of_hour,
        hour_of_day,
        day_of_week_int,
        day_of_week,
        toll_week,
        time_period,
        vehicle_class,
        detection_group,
        detection_region,

        -- Preserve additive traffic measures
        SUM(crz_entries) AS crz_entries,

        SUM(excluded_roadway_entries)
            AS excluded_roadway_entries,

        -- Data quality metadata
        COUNT(*) AS source_row_count,

        COUNT(*) > 1 AS is_repeated_interval,

        MAX(_stg_loaded_at) AS _stg_loaded_at

    FROM source

    GROUP BY
        toll_date,
        toll_hour,
        toll_10_minute_block,
        minute_of_hour,
        hour_of_day,
        day_of_week_int,
        day_of_week,
        toll_week,
        time_period,
        vehicle_class,
        detection_group,
        detection_region

)

SELECT *
FROM aggregated
