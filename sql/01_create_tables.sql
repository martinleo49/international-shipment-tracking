-- International Shipment Tracking - Schema DDL (PostgreSQL)
-- Drop order respects foreign key dependencies (safe for full rebuilds)
DROP TABLE IF EXISTS shipment_documents;
DROP TABLE IF EXISTS shipment_events;
DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS carriers;

CREATE TABLE carriers (
    carrier_id    SERIAL PRIMARY KEY,
    carrier_name  VARCHAR(100) NOT NULL,
    modal         VARCHAR(20)  NOT NULL,
    CONSTRAINT uq_carriers_name_modal UNIQUE (carrier_name, modal),
    CONSTRAINT uq_carriers_id_modal   UNIQUE (carrier_id, modal),
    CONSTRAINT chk_carriers_modal     CHECK (modal IN ('Sea', 'Air', 'Road'))
);

CREATE TABLE shipments (
    shipment_id          VARCHAR(20)   PRIMARY KEY,
    origin_country       VARCHAR(50)   NOT NULL,
    origin_city          VARCHAR(50)   NOT NULL,
    destination_country  VARCHAR(50)   NOT NULL,
    destination_city     VARCHAR(50)   NOT NULL,
    carrier_id           INT           NOT NULL,
    modal                VARCHAR(20)   NOT NULL,
    incoterm             VARCHAR(5)    NOT NULL,
    etd_planned          DATE          NOT NULL,
    etd_actual           DATE          NOT NULL,
    eta_planned          DATE          NOT NULL,
    eta_actual           DATE,
    status               VARCHAR(20)   NOT NULL,
    freight_cost_usd     NUMERIC(12,2) NOT NULL,

    -- Ensures shipment modal matches carrier modal
    CONSTRAINT fk_shipments_carrier_modal
        FOREIGN KEY (carrier_id, modal)
        REFERENCES carriers (carrier_id, modal)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT chk_shipments_id_format
        CHECK (shipment_id ~ '^SHP-[0-9]{4}-[0-9]{4}$'),
    CONSTRAINT chk_shipments_modal
        CHECK (modal IN ('Sea', 'Air', 'Road')),
    CONSTRAINT chk_shipments_incoterm
        CHECK (incoterm IN ('EXW', 'FCA', 'CPT', 'CIP', 'DAP', 'DPU', 'DDP', 'FAS', 'FOB', 'CFR', 'CIF')),
    CONSTRAINT chk_shipments_status
        CHECK (status IN ('In Transit', 'Delayed', 'Exception', 'Delivered')),
    CONSTRAINT chk_shipments_cost_positive
        CHECK (freight_cost_usd > 0),
    CONSTRAINT chk_shipments_planned_dates
        CHECK (eta_planned >= etd_planned),
    CONSTRAINT chk_shipments_actual_dates
        CHECK (eta_actual IS NULL OR eta_actual >= etd_actual),
    -- Delivered shipments must have eta_actual; active ones must not
    CONSTRAINT chk_shipments_status_eta
        CHECK (
            (status = 'Delivered' AND eta_actual IS NOT NULL)
            OR
            (status <> 'Delivered' AND eta_actual IS NULL)
        )
);

CREATE TABLE shipment_events (
    event_id     SERIAL      PRIMARY KEY,
    shipment_id  VARCHAR(20) NOT NULL,
    event_date   DATE        NOT NULL,
    event_type   VARCHAR(30) NOT NULL,
    description  TEXT        NOT NULL,

    CONSTRAINT fk_events_shipment
        FOREIGN KEY (shipment_id)
        REFERENCES shipments (shipment_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_events_type
        CHECK (event_type IN ('Status Change', 'Delay', 'Customs Hold', 'Damage', 'Documentation Pending'))
);

CREATE TABLE shipment_documents (
    document_id    SERIAL      PRIMARY KEY,
    shipment_id    VARCHAR(20) NOT NULL,
    document_type  VARCHAR(30) NOT NULL,
    doc_status     VARCHAR(20) NOT NULL,

    CONSTRAINT fk_documents_shipment
        FOREIGN KEY (shipment_id)
        REFERENCES shipments (shipment_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_shipment_doc_type
        UNIQUE (shipment_id, document_type),
    CONSTRAINT chk_documents_type
        CHECK (document_type IN (
            'Commercial Invoice', 'Bill of Lading', 'Air Waybill',
            'CMR', 'Packing List', 'Certificate of Origin'
        )),
    CONSTRAINT chk_documents_status
        CHECK (doc_status IN ('Pending', 'Received'))
);

-- Indexes for frequent JOINs and dashboard filters
CREATE INDEX idx_shipments_carrier_id ON shipments (carrier_id);
CREATE INDEX idx_shipments_status     ON shipments (status);
CREATE INDEX idx_shipments_eta_plan   ON shipments (eta_planned);
CREATE INDEX idx_events_shipment_id   ON shipment_events (shipment_id);
CREATE INDEX idx_events_event_type    ON shipment_events (event_type);
CREATE INDEX idx_docs_shipment_id     ON shipment_documents (shipment_id);
CREATE INDEX idx_docs_status          ON shipment_documents (doc_status);
