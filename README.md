# International Shipment Tracking

End-to-end Foreign Trade (*Comércio Exterior*) logistics analytics project built with **Python**, **PostgreSQL**, **Power BI**, and **automation workflows** to monitor international shipments, carrier on-time delivery performance, operational exceptions, and documentation readiness.

---

## Project Overview

This project simulates a complete shipment tracking pipeline—from synthetic data generation and relational database modeling to SQL data quality checks, automated workflows, and interactive operational monitoring in Power BI.

### Key Metrics Validated (PostgreSQL ↔ Power BI)
* **Total Shipments:** `220`
* **Carriers Monitored:** `10`
* **Status Breakdown:**
  * **Delivered:** `173`
  * **In Transit:** `35`
  * **Delayed:** `7`
  * **Exception:** `5`

---

## Repository Structure

```text
international-shipment-tracking/
├── Dashboard/
│   └── international_shipment_tracking.pbix
├── Data/
├── Scripts/
│   └── generate_data.py
├── automation/
├── docs/
│   ├── carrier_performance_query.png
│   └── powerbi_dashboard.png
├── sql/
│   └── 03_data_quality_checks.sql
├── .gitignore
├── LICENSE
└── README.md
