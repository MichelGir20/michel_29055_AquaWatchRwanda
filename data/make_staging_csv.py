"""Phase IV, task 7: write the raw sheet to a text-only CSV for SQL*Loader.
Every cell is written exactly as stored in the xlsx (numbers as their stored value, text as is, empty cells empty).
Nothing is cleaned here; the raw xlsx is only read. Run from the repository root: python data/make_staging_csv.py
Needs: openpyxl."""
import csv
from openpyxl import load_workbook

RAW = "data/raw/wfp-rwanda-621f8339.xlsx"
OUT = "data/processed/wfp_rwanda_staging.csv"
# Staging column names, in the order of the 39 raw columns.
COLS = ["instance_id", "report_date", "unique_id", "latitude", "longitude", "elevation",
        "geo_level_1", "geo_level_2", "geo_level_3", "geo_level_4", "geo_level_5", "geo_level_6", "geo_level_7",
        "level_of_service_score", "level_of_service", "has_improved_water_point", "tech_type_improved",
        "tech_type_unimproved", "functional_over_3_months", "source_protected", "num_users",
        "users_meets_standard", "out_of_service_or_broken", "times_broken_ok", "days_broken_ok",
        "oos_one_day_per_month", "water_available_on_visit", "seconds_to_fill_20l", "piped_or_handpump",
        "handpump_flow_rate", "liters_per_person_per_day", "quantity_meets_standard", "test_e_coli",
        "test_residual_chlorine", "test_bacteria", "other_contaminant_of_concern", "test_other_contaminant",
        "quality_meets_standard", "good_overall_condition"]

def as_text(v):
    if v is None: return ""
    if isinstance(v, bool): return str(v)
    if isinstance(v, int): return str(v)
    if isinstance(v, float): return repr(v)          # shortest text that gives the same number back
    return str(v)

ws = load_workbook(RAW, read_only=True, data_only=True).worksheets[0]
rows = list(ws.iter_rows(values_only=True))
header, data = rows[0], rows[1:]
assert len(header) == 39 and len(COLS) == 39, "expected 39 columns"
with open(OUT, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(COLS)
    for r in data: w.writerow([as_text(v) for v in r])
print(f"{len(data)} data rows written to {OUT}")
