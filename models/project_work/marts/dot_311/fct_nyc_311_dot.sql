
{{ config(materialized='table') }}

-- NYC DOT service request fact table.
-- Grain: one row per unique service request.
-- Supports geographic and temporal spillover analysis.

WITH service_requests AS (

    SELECT
        *,

        -- Standardized geographic attributes
        UPPER(TRIM(borough)) AS normalized_borough,

        NULLIF(TRIM(zip), '') AS normalized_zip,

        -- Standardized request status
        COALESCE(
            NULLIF(UPPER(TRIM(status)), ''),
            'UNKNOWN'
        ) AS normalized_status,

        -- Preserve source clock time pending timezone verification
        DATETIME(created_date, 'UTC') AS created_local_datetime

    FROM {{ ref('stg_nyc_311_dot') }}

),

prepared AS (

    SELECT
        *,

        -- Assign requests to 10-minute reporting intervals
        EXTRACT(HOUR FROM created_local_datetime) * 60
        + DIV(
            EXTRACT(MINUTE FROM created_local_datetime),
            10
        ) * 10 AS reporting_time_key

    FROM service_requests

),

dim_date AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

dim_time AS (

    SELECT *
    FROM {{ ref('dim_time') }}

),

dim_complaint_type AS (

    SELECT *
    FROM {{ ref('dim_complaint_type') }}

),

dim_borough AS (

    SELECT *
    FROM {{ ref('dim_borough') }}

),

dim_location AS (

    SELECT *
    FROM {{ ref('dim_location') }}

),

dim_request_status AS (

    SELECT *
    FROM {{ ref('dim_request_status') }}

)

SELECT
    -- Unique source identifier
    sr.request_id,

    -- Foreign keys
    dd.date_key,
    dt.time_key,
    ct.complaint_type_key,
    b.borough_key,
    loc.location_key,
    rs.request_status_key,

    -- Request details
    sr.created_date,
    sr.closed_date,
    sr.created_local_datetime,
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
        WHEN sr.normalized_status = 'CLOSED'
            THEN 1
        ELSE 0
    END AS is_closed,

    -- Load metadata
    CURRENT_TIMESTAMP() AS _fct_loaded_at

FROM prepared sr

LEFT JOIN dim_date dd
    ON DATE(sr.created_local_datetime) = dd.calendar_date

LEFT JOIN dim_time dt
    ON sr.reporting_time_key = dt.time_key

LEFT JOIN dim_complaint_type ct
    ON TRIM(sr.complaint_type) = ct.complaint_type

LEFT JOIN dim_borough b
    ON sr.normalized_borough = b.borough

LEFT JOIN dim_location loc
    ON sr.normalized_borough IS NOT DISTINCT FROM loc.borough
    AND sr.normalized_zip IS NOT DISTINCT FROM loc.zip
    AND sr.latitude IS NOT DISTINCT FROM loc.latitude
    AND sr.longitude IS NOT DISTINCT FROM loc.longitude

LEFT JOIN dim_request_status rs
    ON sr.normalized_status = rs.request_status
