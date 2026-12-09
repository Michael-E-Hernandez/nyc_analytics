
# NYC Congestion Pricing: Transportation Analytics Warehouse

**Author:** Michael E. Hernandez  
**Institution:** Baruch College - Zicklin School of Business  
**Program:** MS in Business Analytics  
**Course:** CIS 9440 - Data Warehousing  
**Semester:** Fall 2026

## Project Overview

This project develops a dimensional data warehouse integrating NYC 311 Department of Transportation service requests and MTA Congestion Relief Zone vehicle entry data.

The objective is to support analysis of the relationship between traffic patterns and transportation-related complaints across comparable reporting periods.

## Technology Stack

- Google BigQuery
- dbt Cloud
- GoogleSQL
- Jinja
- YAML
- Git and GitHub
- dbt-utils

## Data Sources

- NYC 311 Service Requests
- MTA Congestion Relief Zone Vehicle Entries

## ELT Architecture

The pipeline follows the Kimball dimensional modeling methodology and consists of three layers:

1. Raw data
2. Staging and data transformation
3. Dimensional warehouse and data marts

Both data marts share a conformed calendar dimension, enabling cross-source analysis.

## BigQuery Datasets

| Layer | Dataset |
|---|---|
| Raw | nyc_project_raw_data |
| Staging | nyc_homework_staging |
| Warehouse | nyc_homework_warehouse_marts |

## Project Structure

```text
nyc_analytics/
├── macros/
│   └── generate_schema_name.sql
├── models/
│   └── project_work/
│       ├── staging/
│       │   ├── sources.yml
│       │   ├── test_311_sample.sql
│       │   ├── stg_nyc_311_dot.sql
│       │   └── stg_mta_crz_entries.sql
│       └── marts/
│           ├── conformed/
│           │   └── dim_date.sql
│           ├── dot_311/
│           │   ├── dim_borough.sql
│           │   ├── dim_complaint_type.sql
│           │   └── fct_nyc_311_dot.sql
│           ├── second_data_source/
│           │   ├── dim_vehicle_class.sql
│           │   ├── dim_detection_location.sql
│           │   └── fct_mta_crz_entries.sql
│           └── schema.yml
├── dbt_project.yml
├── packages.yml
└── README.md
```

## Data Quality and Validation

| Metric | Result |
|---|---:|
| NYC 311 fact records | 1,505,451 |
| MTA fact records | 7,185,024 |
| Total fact records | 8,690,475 |
| Dimension tables | 5 |
| Fact tables | 2 |
| Automated data quality tests | 24 |
| Successful build operations | 34 |
| Build errors | 0 |
| Build warnings | 0 |
| Missing foreign keys observed | 0 |

### Data Quality Remediation

During validation, 18,800 NYC 311 records were identified without matching borough dimension keys.

The original UNKNOWN OR CITYWIDE classification was incorporated into the borough dimension, resolving the missing foreign keys without removing historical records.

## Running the Pipeline

With an authenticated BigQuery connection and the required raw source tables available, execute:

```bash
dbt deps
dbt build --select project_work
```

To execute data quality tests independently:

```bash
dbt test
```

## Future Development

- Implement additional dimensions from the original dimensional model.
- Validate the composite grain of MTA vehicle entry records.
- Develop shared time-of-day and rush-hour classifications.
- Build analytical dashboards and reporting models.
- Analyze associations between congestion patterns and transportation complaints.

## Project Status

Milestone 4 - ELT implementation and validation completed.

Developed as part of the MS in Business Analytics program at Baruch College.
