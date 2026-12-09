{{ config(materialized='table') }}

WITH service_requests AS (

    SELECT *
    FROM {{ ref('stg_nyc_311_dot') }}

),

dim_date AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

dim_complaint_type AS (

    SELECT *
    FROM {{ ref('dim_complaint_type') }}

),

dim_borough AS (

    SELECT *
    FROM {{ ref('dim_borough') }}

)

SELECT
    sr.request_id,

    -- Foreign keys
    dd.date_key,
    ct.complaint_type_key,
    b.borough_key,

    -- Request details
    sr.created_date,
    sr.closed_date,
    sr.status,
    sr.descriptor,
    sr.zip,
    sr.latitude,
    sr.longitude,
    sr.method_of_submission,

    -- Measures
    1 AS request_count,

    CASE
        WHEN sr.closed_date >= sr.created_date
        THEN TIMESTAMP_DIFF(
            sr.closed_date,
            sr.created_date,
            MINUTE
        ) / 60.0
        ELSE NULL
    END AS resolution_hours,

    CASE
        WHEN UPPER(TRIM(sr.status)) = 'CLOSED' THEN 1
        ELSE 0
    END AS is_closed,

    CURRENT_TIMESTAMP() AS _fct_loaded_at

FROM service_requests sr

LEFT JOIN dim_date dd
    ON DATE(sr.created_date) = dd.calendar_date

LEFT JOIN dim_complaint_type ct
    ON TRIM(sr.complaint_type) = ct.complaint_type

LEFT JOIN dim_borough b
    ON UPPER(TRIM(sr.borough)) = b.borough