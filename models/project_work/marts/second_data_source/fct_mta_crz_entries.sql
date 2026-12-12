
{{ config(materialized='table') }}

WITH entries AS (

    SELECT *
    FROM {{ ref('int_mta_crz_entries_grain') }}

),

dim_date AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

dim_time AS (

    SELECT *
    FROM {{ ref('dim_time') }}

),

dim_vehicle_class AS (

    SELECT *
    FROM {{ ref('dim_vehicle_class') }}

),

dim_detection_location AS (

    SELECT *
    FROM {{ ref('dim_detection_location') }}

)

SELECT
    -- Foreign keys
    dd.date_key,
    dt.time_key,
    vc.vehicle_class_key,
    dl.detection_location_key,

    -- Time attributes
    e.toll_date,
    e.toll_hour,
    e.toll_10_minute_block,
    e.hour_of_day,
    e.minute_of_hour,
    e.time_period,

    -- Measures
    e.crz_entries,
    e.excluded_roadway_entries,

    -- Data quality metadata
    e.source_row_count,
    e.is_repeated_interval,

    -- Load metadata
    CURRENT_TIMESTAMP() AS _fct_loaded_at

FROM entries e

LEFT JOIN dim_date dd
    ON e.toll_date = dd.calendar_date

LEFT JOIN dim_time dt
    ON TIME(e.toll_10_minute_block) = dt.time_block

LEFT JOIN dim_vehicle_class vc
    ON TRIM(e.vehicle_class) = vc.vehicle_class

LEFT JOIN dim_detection_location dl
    ON TRIM(e.detection_group) = dl.detection_group
    AND TRIM(e.detection_region) = dl.detection_region
