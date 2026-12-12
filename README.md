
# NYC Transportation Analytics Data Warehouse

## Project Overview

This project integrates NYC DOT 311 service requests and MTA Congestion Relief Zone (CRZ) vehicle entry data into a unified dimensional data warehouse using Google BigQuery, dbt, and Kimball modeling principles.

The objective is to investigate changes in transportation-related complaints across New York City following the implementation of congestion pricing, with particular attention to potential geographic spillover outside the congestion zone.

Developed for CIS 9440 at Baruch College, Zicklin School of Business.

## Research Questions

- How have traffic-entry patterns and transportation-related complaints changed over time?
- How do peak and off-peak traffic patterns relate to different types of transportation complaints?
- How has the geographic distribution of complaints changed inside, near, and outside the congestion pricing zone?

## Technology Stack

- Google BigQuery
- dbt Cloud
- SQL
- BigQuery GIS
- GitHub
- Looker Studio (planned)

## Data Sources

| Source | Description |
|---|---|
| NYC Open Data | NYC DOT 311 service requests |
| NY State Open Data | MTA CRZ vehicle entry observations |
| NY State Open Data | MTA congestion zone geographic boundary |

## Data Warehouse Architecture

The project follows a layered ELT architecture:

    Raw Data → Staging → Intermediate → Dimensional Warehouse → BI

Two independent fact tables preserve their respective grains while sharing conformed date and time dimensions.

| Fact Table | Grain | Records |
|---|---|---:|
| fct_nyc_311_dot | One row per service request | 1,508,668 |
| fct_mta_crz_entries | Ten-minute interval by vehicle class and detection location | 7,184,160 |

### Dimensional Model

```mermaid
flowchart LR
    DATE[dim_date] --> F311[fct_nyc_311_dot]
    DATE --> FMTA[fct_mta_crz_entries]
    TIME[dim_time] --> F311
    TIME --> FMTA
    BOROUGH[dim_borough] --> F311
    COMPLAINT[dim_complaint_type] --> F311
    LOCATION[dim_location] --> F311
    STATUS[dim_request_status] --> F311
    VEHICLE[dim_vehicle_class] --> FMTA
    DETECTION[dim_detection_location] --> FMTA
```

The conformed dimensions enable cross-mart analysis at compatible temporal aggregation levels without compromising the original fact table grains.

## Key Engineering Accomplishments

- Integrated independent datasets with different fact table grains.
- Developed eight dimension tables and two fact tables.
- Implemented geographic classifications using official MTA boundary polygons.
- Resolved repeated MTA reporting intervals associated with daylight saving time while preserving vehicle counts.
- Optimized surrogate key generation to overcome BigQuery computational resource limits.
- Implemented automated data quality and referential integrity tests.

## Data Validation

| Metric | Result |
|---|---:|
| Total fact records | 8,692,828 |
| CRZ vehicle entries preserved | 335,596,379 |
| dbt models | 15 |
| Automated tests passed | 55/55 |
| Reconciliation checks passed | 10/10 |
| Missing dimension keys | 0 |
| Full warehouse build | 70/70 passed |
| Build execution time | 26.2 seconds |

Validation completed December 12, 2026.

## BigQuery Environment

**Project:** michaelcis9440

| Dataset | Purpose |
|---|---|
| nyc_project_raw_data | Raw source data |
| nyc_homework_staging | Cleaned and standardized data |
| nyc_homework_warehouse_marts | Dimensional warehouse |

## Reproducing the Project

Clone the repository:

```bash
git clone https://github.com/Michael-E-Hernandez/nyc_analytics.git
cd nyc_analytics
```

Configure the BigQuery connection, create the required datasets, and load the raw source tables.

Install dependencies and build the warehouse:

```bash
dbt deps
dbt build --select project_work
```

Generate project documentation:

```bash
dbt docs generate
```

## Analytical Limitations

NYC 311 complaints represent reported transportation problems rather than direct traffic measurements. The project investigates descriptive relationships and potential geographic spillover patterns without claiming causation.

## Project Status

- [x] Raw data integration
- [x] Staging transformations
- [x] Dimensional modeling
- [x] Conformed dimensions
- [x] Geographic enrichment
- [x] Automated testing
- [x] Warehouse validation
- [ ] Cross-mart analytical queries
- [ ] Business intelligence dashboard
- [ ] Final research findings

## Author

**Michael Hernandez**

MS in Business Analytics  
Baruch College – Zicklin School of Business

CIS 9440 | Data Warehousing and Analytics
