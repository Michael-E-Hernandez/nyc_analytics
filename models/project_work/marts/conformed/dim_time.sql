
{{ config(materialized='table') }}

-- Shared time dimension at 10-minute reporting grain.
-- 144 reporting intervals per standard 24-hour clock day.

WITH time_spine AS (

    SELECT
        interval_number * 10 AS minute_of_day

    FROM UNNEST(GENERATE_ARRAY(0, 143))
        AS interval_number

),

time_attributes AS (

    SELECT
        minute_of_day AS time_key,

        TIME(
            DIV(minute_of_day, 60),
            MOD(minute_of_day, 60),
            0
        ) AS time_block,

        DIV(minute_of_day, 60) AS hour_of_day,

        MOD(minute_of_day, 60) AS minute_of_hour,

        minute_of_day

    FROM time_spine

)

SELECT
    time_key,
    time_block,
    hour_of_day,
    minute_of_hour,
    minute_of_day,

    FORMAT_TIME('%I:%M %p', time_block) AS time_label,

    CASE
        WHEN hour_of_day < 6 THEN 'Overnight'
        WHEN hour_of_day < 10 THEN 'Morning Rush'
        WHEN hour_of_day < 16 THEN 'Midday'
        WHEN hour_of_day < 20 THEN 'Evening Rush'
        ELSE 'Evening'
    END AS reporting_period,

    CASE
        WHEN hour_of_day >= 6 AND hour_of_day < 10
            THEN TRUE
        WHEN hour_of_day >= 16 AND hour_of_day < 20
            THEN TRUE
        ELSE FALSE
    END AS is_rush_hour

FROM time_attributes
