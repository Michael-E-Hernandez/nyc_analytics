{{ config(materialized='table') }}

WITH source AS (

    SELECT DISTINCT
        TRIM(complaint_type) AS complaint_type

    FROM {{ ref('stg_nyc_311_dot') }}

    WHERE complaint_type IS NOT NULL
        AND TRIM(complaint_type) != ''

)

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'complaint_type'
    ]) }} AS complaint_type_key,

    complaint_type

FROM source