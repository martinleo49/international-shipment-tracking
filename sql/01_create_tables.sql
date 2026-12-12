CREATE TABLE carriers (
    carrier_id    SERIAL PRIMARY KEY,
    carrier_name  VARCHAR(100) NOT NULL,
    modal         VARCHAR(20) NOT NULL
);

CREATE TABLE shipments (
    shipment_id          VARCHAR(20) PRIMARY KEY,
    origin_country       VARCHAR(50),
    origin_city          VARCHAR(50),
    destination_country  VARCHAR(50),
    destination_city     VARCHAR(50),
    carrier_id           INT REFERENCES carriers(carrier_id),
    modal                VARCHAR(20),
    incoterm             VARCHAR(5),
    etd_planned          DATE,
    etd_actual           DATE,
    eta_planned          DATE,
    eta_actual           DATE,
    status               VARCHAR(20),
    freight_cost_usd     NUMERIC(12,2)
);

CREATE TABLE shipment_events (
    event_id     SERIAL PRIMARY KEY,
    shipment_id  VARCHAR(20) REFERENCES shipments(shipment_id),
    event_date   DATE,
    event_type   VARCHAR(30),
    description  TEXT
);

CREATE TABLE shipment_documents (
    document_id    SERIAL PRIMARY KEY,
    shipment_id    VARCHAR(20) REFERENCES shipments(shipment_id),
    document_type  VARCHAR(30),
    doc_status     VARCHAR(20)
);