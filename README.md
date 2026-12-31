# International Shipment Tracking

End-to-end Foreign Trade (*Comércio Exterior*) logistics analytics project built with **PostgreSQL** and **Power BI** to monitor international shipments, carrier on-time delivery performance, operational exceptions, and documentation readiness.

---

## Project Overview

This project simulates a complete shipment tracking pipeline—from relational database modeling and SQL validation in PostgreSQL to interactive operational monitoring in Power BI.

### Key Metrics Validated (PostgreSQL ↔ Power BI)
* **Total Shipments:** `220`
* **Carriers Monitored:** `10`
* **Status Breakdown:**
  * **Delivered:** `173`
  * **In Transit:** `35`
  * **Delayed:** `7`
  * **Exception:** `5`

---

## Data Model

The PostgreSQL database (`shipment_tracking`) uses four relational tables connected via 1:N relationships:

| Table | Role | Key Relationship |
| :--- | :--- | :--- |
| `public.carriers` | Carrier master data & modal | `carrier_id` (1) → (*) `shipments` |
| `public.shipments` | Core shipment records, origin/destination, status, ETAs | `shipment_id` (1) → (*) `shipment_events` / `shipment_documents` |
| `public.shipment_events` | Tracking milestones and event history | Linked via `shipment_id` |
| `public.shipment_documents` | Trade documents and approval status (`doc_status`) | Linked via `shipment_id` |

---

## SQL Validation (PostgreSQL)

Diagnostic and carrier performance queries were executed directly in PostgreSQL to validate data integrity and compute on-time delivery rates (`On Time %`) per carrier before building the dashboard.

![Performance por transportadora no PostgreSQL](docs/carrier_performance_query.png)

---

## Power BI Dashboard

The interactive dashboard (`international_shipment_tracking.pbix`) mirrors the SQL results with zero discrepancies:

* **Total Shipments Card:** Confirms `220` total shipments.
* **Shipments by Status:** Displays `173` Delivered, `35` In Transit, `7` Delayed, and `5` Exception.
* **On-Time Delivery % by Carrier:** Ranks all 10 carriers from **AeroFreight Express** (`76.92%`) and **SkyBridge Cargo** (`73.68%`) down to **Meridian Container Line** (`26.09%`).
* **Critical Shipments Table:** Lists the 12 active shipments requiring immediate operational attention (`Delayed` and `Exception`) with origin country, destination city, status, and planned ETA.

![Dashboard de acompanhamento de embarques no Power BI](docs/powerbi_dashboard.png)

---

## Repository Structure

```text
international-shipment-tracking/
├── docs/
│   ├── carrier_performance_query.png
│   └── powerbi_dashboard.png
├── international_shipment_tracking.pbix
└── README.md
