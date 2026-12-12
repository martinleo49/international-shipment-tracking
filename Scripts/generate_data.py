"""
Generate synthetic data for the International Shipment Tracking portfolio project.
All names, IDs and values are fictional. Output: CSV files in ../data
Run: python scripts/generate_data.py
"""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(42)
TODAY = date(2026, 12, 11)  # reference date for the demo dataset
N_SHIPMENTS = 220
OUT = Path(__file__).resolve().parent.parent / "data"
OUT.mkdir(exist_ok=True)

# ---------- Carriers (fictional) ----------
carriers = [
    (1, "Atlantic Blue Lines", "Sea"),
    (2, "Oceanic Cargo Lines", "Sea"),
    (3, "Pacific Star Shipping", "Sea"),
    (4, "Meridian Container Line", "Sea"),
    (5, "SkyBridge Cargo", "Air"),
    (6, "AeroFreight Express", "Air"),
    (7, "Global Air Cargo", "Air"),
    (8, "TransAndes Logistics", "Road"),
    (9, "RodoSul Transportes", "Road"),
    (10, "Continental Road Freight", "Road"),
]
# Carrier reliability: probability of arriving on time (drives realistic KPIs)
RELIABILITY = {1: .82, 2: .68, 3: .75, 4: .60, 5: .90, 6: .80, 7: .72, 8: .78, 9: .65, 10: .85}
by_modal = {m: [c[0] for c in carriers if c[2] == m] for m in ("Sea", "Air", "Road")}

# ---------- Routes: (country, city, modal, typical transit days) ----------
BR_SEA = [("Brazil", "Santos"), ("Brazil", "Paranagua"), ("Brazil", "Itajai"), ("Brazil", "Rio de Janeiro")]
BR_AIR = [("Brazil", "Sao Paulo (GRU)"), ("Brazil", "Campinas (VCP)")]
BR_ROAD = [("Brazil", "Foz do Iguacu"), ("Brazil", "Uruguaiana"), ("Brazil", "Sao Paulo")]

SEA_PARTNERS = [("China", "Shanghai", 34), ("China", "Shenzhen", 36), ("Netherlands", "Rotterdam", 22),
                ("Germany", "Hamburg", 24), ("Spain", "Valencia", 18), ("USA", "Houston", 20),
                ("USA", "Los Angeles", 30), ("Argentina", "Buenos Aires", 7)]
AIR_PARTNERS = [("USA", "Miami", 3), ("Germany", "Frankfurt", 4), ("China", "Shanghai", 5), ("Chile", "Santiago", 3)]
ROAD_PARTNERS = [("Argentina", "Buenos Aires", 4), ("Paraguay", "Asuncion", 3), ("Uruguay", "Montevideo", 4), ("Chile", "Santiago", 7)]

INCOTERMS = {"Sea": ["FOB", "CIF", "EXW", "DAP", "FCA"], "Air": ["FCA", "CPT", "DAP", "EXW", "DDP"],
             "Road": ["FCA", "DAP", "EXW", "CPT"]}
COST_RANGE = {"Sea": (1800, 9500), "Air": (2800, 18000), "Road": (900, 5200)}
DELAY_REASONS = ["Port congestion", "Weather conditions", "Vessel schedule change", "Missed connection",
                 "Truck breakdown", "Border queue", "Late cargo release", "Airline capacity shortage"]
TRANSPORT_DOC = {"Sea": "Bill of Lading", "Air": "Air Waybill", "Road": "CMR"}


def build_route(modal):
    export = random.random() < 0.45
    if modal == "Sea":
        br = random.choice(BR_SEA); pc, pcity, days = random.choice(SEA_PARTNERS)
    elif modal == "Air":
        br = random.choice(BR_AIR); pc, pcity, days = random.choice(AIR_PARTNERS)
    else:
        br = random.choice(BR_ROAD); pc, pcity, days = random.choice(ROAD_PARTNERS)
    partner = (pc, pcity)
    return (br, partner, days) if export else (partner, br, days)


def delay_days(modal, on_time_prob):
    if random.random() < on_time_prob:
        return random.choice([0, 0, 0, 1]) if modal != "Sea" else random.choice([0, 0, 1, 2])
    scale = {"Sea": (3, 18), "Air": (1, 5), "Road": (1, 6)}[modal]
    return random.randint(*scale)


shipments, events, documents = [], [], []
event_id, doc_id = 1, 1

for i in range(1, N_SHIPMENTS + 1):
    sid = f"SHP-2026-{i:04d}"
    modal = random.choices(["Sea", "Air", "Road"], weights=[.55, .20, .25])[0]
    carrier_id = random.choice(by_modal[modal])
    (o_country, o_city), (d_country, d_city), base_days = build_route(modal)
    planned_transit = max(1, base_days + random.randint(-2, 3) if modal == "Sea" else base_days + random.randint(0, 1))

    days_ago = int(random.triangular(2, 165, 2))           # more shipments are recent
    etd_planned = TODAY - timedelta(days=days_ago)
    etd_actual = min(etd_planned + timedelta(days=random.choice([0, 0, 0, 1, 1, 2, 3])), TODAY)
    eta_planned = etd_planned + timedelta(days=planned_transit)
    delay = delay_days(modal, RELIABILITY[carrier_id])
    arrival = eta_planned + timedelta(days=delay)  # delay measured against the planned ETA
    arrival = max(arrival, etd_actual + timedelta(days=1))  # transit is at least 1 day

    if arrival <= TODAY:
        status, eta_actual = "Delivered", arrival
    else:
        eta_actual = None
        status = "Delayed" if TODAY > eta_planned else "In Transit"
        if random.random() < 0.20:
            status = "Exception"

    lo, hi = COST_RANGE[modal]
    cost = round(random.uniform(lo, hi), 2)
    shipments.append([sid, o_country, o_city, d_country, d_city, carrier_id, modal,
                      random.choice(INCOTERMS[modal]), etd_planned, etd_actual, eta_planned,
                      eta_actual or "", status, cost])

    def add_event(d, etype, desc):
        global event_id
        if d <= TODAY:
            events.append([event_id, sid, d, etype, desc]); event_id += 1

    add_event(etd_actual, "Status Change", f"Departed {o_city}")
    if etd_actual > etd_planned:
        add_event(etd_actual, "Delay", f"Departure delayed by {(etd_actual - etd_planned).days} day(s)")
    if status == "Delivered":
        add_event(eta_actual, "Status Change", f"Delivered at {d_city}")
    if delay >= 2:
        mid = etd_actual + timedelta(days=max(1, planned_transit // 2))
        add_event(mid, "Delay", f"{random.choice(DELAY_REASONS)} - estimated delay {delay} day(s)")
    if status == "Delayed" and delay < 2:
        add_event(eta_planned, "Delay", f"{random.choice(DELAY_REASONS)} - ETA missed")

    docs_pending_prob = 0.03 if status == "Delivered" else 0.15
    if status == "Exception":
        kind = random.choice(["Customs Hold", "Customs Hold", "Damage", "Documentation Pending"])
        d = min(TODAY, etd_actual + timedelta(days=max(1, planned_transit // 2)))
        desc = {"Customs Hold": f"Cargo held by customs at {d_city if random.random() < .6 else o_city} - inspection",
                "Damage": "Damaged packaging reported - claim opened",
                "Documentation Pending": "Shipment blocked: missing documents"}[kind]
        add_event(d, kind, desc)
        docs_pending_prob = 0.55 if kind == "Documentation Pending" else 0.2
    elif status == "Delivered" and random.random() < 0.06:
        add_event(etd_actual + timedelta(days=max(1, planned_transit // 2)), "Customs Hold",
                  "Cargo held by customs - released after clearance")
    elif status == "Delivered" and random.random() < 0.03:
        add_event(etd_actual + timedelta(days=max(1, planned_transit // 2)), "Damage", "Minor damage reported")

    doc_types = ["Commercial Invoice", TRANSPORT_DOC[modal], "Packing List"]
    if random.random() < 0.3:
        doc_types.append("Certificate of Origin")
    pending_docs = 0
    for dt in doc_types:
        st = "Pending" if random.random() < docs_pending_prob else "Received"
        pending_docs += st == "Pending"
        documents.append([doc_id, sid, dt, st]); doc_id += 1
    if status == "Exception" and kind == "Documentation Pending" and pending_docs == 0:
        documents[-1][3] = "Pending"


def write(name, header, rows):
    with open(OUT / name, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(header); w.writerows(rows)


write("carriers.csv", ["carrier_id", "carrier_name", "modal"], carriers)
write("shipments.csv", ["shipment_id", "origin_country", "origin_city", "destination_country",
                        "destination_city", "carrier_id", "modal", "incoterm", "etd_planned", "etd_actual",
                        "eta_planned", "eta_actual", "status", "freight_cost_usd"], shipments)
write("shipment_events.csv", ["event_id", "shipment_id", "event_date", "event_type", "description"], events)
write("shipment_documents.csv", ["document_id", "shipment_id", "document_type", "doc_status"], documents)
print(f"carriers={len(carriers)} shipments={len(shipments)} events={len(events)} documents={len(documents)}")
