
{{ config(materialized='table') }}

-- NYC 311 service request status dimension.
-- Grain: one row per distinct standardized status.

WITH source AS (

    SELECT DISTINCT
        COALESCE(
            NULLIF(UPPER(TRIM(status)), ''),
            'UNKNOWN'
        ) AS request_status

    FROM {{ ref('stg_nyc_311_dot') }}

),

final AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'request_status'
        ]) }} AS request_status_key,

        request_status,

        CASE
            WHEN request_status = 'CLOSED'
                THEN 'Closed'
            WHEN request_status IN ('OPEN', 'IN PROGRESS', 'PENDING')
                THEN 'Active'
            WHEN request_status = 'UNKNOWN'
                THEN 'Unknown'
            ELSE 'Other'
        END AS status_category,

        request_status = 'CLOSED' AS is_closed

    FROM source

)

SELECT *
FROM final
