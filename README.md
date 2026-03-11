# dbt + BigQuery Analytics Transforms

A production-style dbt project on BigQuery following the staging → intermediate → marts pattern. Transforms raw e-commerce event data into analytics-ready tables with tests, documentation, and CI/CD.

## Architecture

```
Raw Data (BigQuery)         dbt Transformations              Analytics Layer
┌─────────────────┐     ┌──────────────────────────┐     ┌──────────────────┐
│ raw_events       │────▶│ stg_events               │────▶│ fct_orders       │
│ raw_customers    │────▶│ stg_customers             │────▶│ fct_daily_revenue│
│ raw_products     │────▶│ stg_products              │────▶│ dim_customers    │
│ raw_orders       │────▶│ stg_orders                │     │ dim_products     │
│ raw_order_items  │     │                            │     │ mart_exec_summary│
│                  │     │ int_orders_enriched        │     │                  │
│                  │     │ int_customer_lifetime       │     │                  │
└─────────────────┘     └──────────────────────────┘     └──────────────────┘
                                    │
                              dbt tests +
                              documentation
```

## Project Structure

```
dbt-bigquery-transforms/
├── models/
│   ├── staging/                # 1:1 with source tables, light cleaning
│   │   ├── _stg_sources.yml   # Source definitions
│   │   ├── _stg_models.yml    # Tests and docs for staging models
│   │   ├── stg_events.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   ├── stg_orders.sql
│   │   └── stg_order_items.sql
│   ├── intermediate/          # Business logic joins and enrichments
│   │   ├── _int_models.yml
│   │   ├── int_orders_enriched.sql
│   │   └── int_customer_lifetime.sql
│   └── marts/                 # Final analytics tables
│       ├── _mart_models.yml
│       ├── fct_orders.sql
│       ├── fct_daily_revenue.sql
│       ├── dim_customers.sql
│       ├── dim_products.sql
│       └── mart_exec_summary.sql
├── tests/
│   └── assert_positive_revenue.sql
├── macros/
│   ├── cents_to_dollars.sql
│   └── generate_surrogate_key.sql
├── seeds/
│   └── country_codes.csv
├── analyses/
│   └── cohort_retention.sql
├── dbt_project.yml
├── packages.yml
├── profiles.yml.example
├── .github/workflows/ci.yml
└── README.md
```

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Transformation | dbt-core 1.8+ |
| Warehouse | BigQuery |
| Testing | dbt tests + custom singular tests |
| CI/CD | GitHub Actions + dbt Cloud (optional) |
| Documentation | dbt docs (auto-generated) |

## Models

### Staging (`stg_`)
One model per source table. Renames columns, casts types, filters out test/junk data. No business logic here.

### Intermediate (`int_`)
Joins and enrichments that are reused across multiple marts. For example, `int_orders_enriched` joins orders with line items and products to calculate order totals.

### Marts (`mart_` / `fct_` / `dim_`)
Final tables consumed by Looker and analysts. Fact tables for events, dimension tables for entities, and summary marts for executive dashboards.

## Setup

### Prerequisites
- Python 3.9+
- dbt-core and dbt-bigquery installed
- A GCP project with BigQuery enabled
- Service account with BigQuery Data Editor and Job User roles

### Install
```bash
pip install dbt-core dbt-bigquery
```

### Configure
```bash
cp profiles.yml.example ~/.dbt/profiles.yml
# Edit with your project ID and credentials
```

### Run
```bash
# Install packages (dbt_utils, etc.)
dbt deps

# Seed reference data
dbt seed

# Run all models
dbt run

# Run tests
dbt test

# Generate and serve docs
dbt docs generate
dbt docs serve
```

### Run specific layers
```bash
dbt run --select staging       # Only staging models
dbt run --select marts         # Only mart models
dbt run --select +fct_orders   # fct_orders and all upstream dependencies
```

## Testing Strategy

Every model has at minimum:
- `unique` and `not_null` on primary keys
- `accepted_values` on status/type columns
- `relationships` tests for foreign keys

Custom tests:
- `assert_positive_revenue` — makes sure we never have negative order totals (happened once during a refund bug)

## Incremental Models

`fct_orders` and `fct_daily_revenue` use incremental materialization to avoid full-table scans on every run:

```sql
{{
  config(
    materialized='incremental',
    unique_key='order_id',
    partition_by={'field': 'order_date', 'data_type': 'date'},
    cluster_by=['customer_id']
  )
}}
```

## Cost Optimization

- All fact tables are partitioned by date and clustered by high-cardinality filter columns
- Staging models use `view` materialization (no storage cost)
- Intermediate models use `ephemeral` where they're only referenced once
- The CI job runs `dbt build --defer` against production to avoid scanning unchanged tables

## License
MIT
