{{ config(materialized='table') }}

WITH date_spine AS (

    SELECT calendar_date
    FROM UNNEST(
        GENERATE_DATE_ARRAY(
            DATE_SUB(CURRENT_DATE(), INTERVAL 7 YEAR),
            CURRENT_DATE()
        )
    ) AS calendar_date

)

SELECT
    CAST(FORMAT_DATE('%Y%m%d', calendar_date) AS INT64)
        AS date_key,

    calendar_date,
    EXTRACT(YEAR FROM calendar_date) AS year,
    EXTRACT(QUARTER FROM calendar_date) AS quarter,
    EXTRACT(MONTH FROM calendar_date) AS month,
    FORMAT_DATE('%B', calendar_date) AS month_name,
    EXTRACT(ISOWEEK FROM calendar_date) AS week_of_year,
    EXTRACT(DAY FROM calendar_date) AS day_of_month,
    EXTRACT(DAYOFWEEK FROM calendar_date) AS day_of_week,
    FORMAT_DATE('%A', calendar_date) AS day_name,

    CASE
        WHEN EXTRACT(DAYOFWEEK FROM calendar_date)
            IN (1, 7) THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM date_spine