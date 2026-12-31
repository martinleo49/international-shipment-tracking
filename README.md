# International Shipment Tracking

End-to-end logistics analytics and automated alerting project for monitoring international shipments across ocean, air, and road freight. The pipeline covers synthetic data generation, PostgreSQL database modeling and data quality validation, interactive Power BI reporting, and automated delay alerting with n8n.

---

## Key Highlights

- **Relational Data Model:** Normalized schema covering `carriers`, `shipments`, `shipment_events`, and `shipment_documents`.
- **Dynamic Data Generation:** Python script (`generate_data.py`) supporting dynamic reference dates via CLI (`argparse`) for reproducible snapshots.
- **SQL Analytics & Data Quality:** Analytical queries for KPIs, carrier reliability, delays, and automated integrity checks.
- **Executive Dashboard (Power BI):** Operational visibility of shipment status, active delay/exception alerts, and carrier On-Time % performance.
- **Automated Alerting & Resilience (n8n):** Daily scheduled workflow with retry logic, request timeout, and explicit failure logging.

---

## Repository Structure

```text
international-shipment-tracking/
├── automation/
│   ├── shipment_delay_alerts.json   # n8n workflow (schedule, filter, alerts & error logging)
│   └── n8n_workflow.png             # Updated workflow screenshot
├── Dashboard/
│   ├── dashboard.png                # Power BI dashboard screenshot
│   └── *.pbix                       # Power BI report file (if versioned)
├── Data/
│   ├── carriers.csv
│   ├── shipments.csv
│   ├── shipment_events.csv
│   └── shipment_documents.csv
├── scripts/
│   └── generate_data.py             # Synthetic dataset generator with dynamic --ref-date
├── sql/
│   ├── 01_create_tables.sql         # Database schema & constraints
│   ├── 02_queries.sql               # Business & operational KPI queries
│   └── 03_data_quality_checks.sql   # Referential, null, and logic validation checks
└── README.md

