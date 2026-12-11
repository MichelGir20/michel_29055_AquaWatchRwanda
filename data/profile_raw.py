"""Read-only profile of the raw dataset (Phase II, task 2).
Reports counts only. It never modifies data/raw/. Run: python data/profile_raw.py
Needs: pandas, openpyxl."""
import re, hashlib, collections
import pandas as pd

PATH = "data/raw/wfp-rwanda-621f8339.xlsx"

def profile(path=PATH):
    # keep_default_na=False: the text "N/A" must stay text (pandas would otherwise treat it as missing); only truly empty cells are NaN
    raw = pd.read_excel(path, sheet_name=0, dtype=object, keep_default_na=False, na_values=[""])
    C = list(raw.columns)
    m = {"file_sha256": hashlib.sha256(open(path, "rb").read()).hexdigest(),
         "sheets": pd.ExcelFile(path).sheet_names, "rows": len(raw), "cols": len(C)}
    d = raw[raw[C[0]].notna()].copy()                      # rows that have an Instance Id
    m["rows_without_id"] = len(raw) - len(d)
    m["dup_rows"] = int(raw.duplicated().sum())
    m["dup_ids"] = int(d[C[0]].duplicated().sum())
    m["id_equals_uid"] = int((d[C[0]] == d[C[2]]).sum())
    m["missing"] = [(i, c, int(raw[c].isna().sum()), int((raw[c] == "No Data").sum()), int((raw[c] == "N/A").sum())) for i, c in enumerate(C)]
    m["na_cells"] = sum(x[4] for x in m["missing"]); m["na_cols"] = sum(1 for x in m["missing"] if x[4])
    m["no_data_cells"] = sum(x[3] for x in m["missing"]); m["no_data_cols"] = sum(1 for x in m["missing"] if x[3])
    m["mixed_cols"] = [c for c in C if raw[c].dropna().map(lambda v: isinstance(v, str)).any()
                       and raw[c].dropna().map(lambda v: isinstance(v, (int, float))).any()]
    t = pd.to_datetime(d[C[1]].astype(float), unit="D", origin="1899-12-30")
    m["date_min"], m["date_max"] = str(t.min()), str(t.max())
    m["date_by_year"] = t.dt.year.value_counts().sort_index().to_dict()
    m["date_distinct_days"] = int(t.dt.date.nunique())
    lat, lon = d[C[3]].astype(float), d[C[4]].astype(float)
    m["coords_outside_rwanda_box"] = int(((lat < -3) | (lat > -1) | (lon < 28.8) | (lon > 31)).sum())
    g = d.groupby([C[3], C[4]]).size()
    m["coord_pairs_shared"], m["coord_rows_shared"] = int((g > 1).sum()), int(g[g > 1].sum())
    G = C[6:13]
    m["geo_const"] = {c: d[c].unique().tolist() for c in (G[0], G[5], G[6])}
    m["districts"] = int(d[G[1]].nunique())
    m["sectors"] = d.groupby(G[1:3]).ngroups
    m["cells"], m["cell_names"] = d.groupby(G[1:4]).ngroups, int(d[G[3]].nunique())
    m["villages"], m["village_names"] = d.groupby(G[1:5]).ngroups, int(d[G[4]].nunique())
    m["cell_names_in_many_sectors"] = int((d.groupby(G[3])[G[2]].nunique() > 1).sum())
    m["village_names_in_many_cells"] = int((d.groupby(G[4])[G[3]].nunique() > 1).sum())
    norm = lambda s: re.sub(r"[^a-z]", "", s.lower())
    var = collections.defaultdict(set)
    for v in d[G[4]].unique(): var[norm(v)].add(v)
    m["village_case_variants"] = {k: sorted(v) for k, v in var.items() if len(v) > 1}
    m["village_variant_rows"] = int(d[G[4]].isin([x for v in m["village_case_variants"].values() for x in v]).sum())
    m["trailing_space_cells"] = {c: int(d[c].map(lambda v: isinstance(v, str) and v != v.strip()).sum())
                                 for c in C if d[c].map(lambda v: isinstance(v, str) and v != v.strip()).any()}
    m["header_newlines"] = sum("\n" in c for c in C)
    m["header_trailing_space"] = sum(c != c.strip() for c in C)
    m["header_double_space"] = sum("  " in c for c in C)
    pref = d[C[0]].str.extract(r"^(.*)-")[0]
    m["id_prefixes"], m["joel_rows"] = int(pref.nunique()), int((pref == "joelsurvey").sum())
    # redundancy / derivation checks
    flag = lambda s: s.map(lambda v: 1 if (v == 1 or v == "Yes") else 0)
    score = sum(flag(d[C[i]]) for i in (15, 19, 21, 25, 26, 31, 37, 38))
    m["score_equals_sum_of_8_flags"] = int((score == d[C[13]].astype(int)).sum())
    lvl = raw.groupby(C[13])[C[14]].nunique()
    m["score_to_level_is_function"] = bool((lvl == 1).all())
    m["handpump_flow_equals_seconds"] = int((d[C[29]].dropna().astype(float) == d.loc[d[C[29]].notna(), C[27]].astype(float)).sum())
    m["handpump_flow_rows"] = int(d[C[29]].notna().sum())
    T = [C[32], C[33], C[34], C[36]]
    tested = d[T].notna().all(axis=1)
    m["rows_with_4_tests"], m["tests_all_equal_1"] = int(tested.sum()), int((d[T] == 1).all(axis=1).sum())
    yes = d[C[35]].astype(str).str.lower() == "yes"
    m["contaminant_yes_iff_tested"] = int((yes == tested).sum())
    m["contaminant_case_variants"] = d[C[35]].dropna().value_counts().to_dict()
    both = d[C[16]].notna() & d[C[17]].notna()
    m["rows_both_tech_columns"] = int(both.sum())
    m["improved_flag_iff_improved_tech"] = int((d[C[15]].eq(1) == d[C[16]].notna()).sum())
    m["structural_blank_cols_23_24"] = int(raw[C[23]].isna().sum())
    m["users_rule_300"] = {"rows_with_flag": int(d[C[21]].isin([0, 1]).sum()),
                           "rows_matching": int((((d[C[20]].astype(int) <= 300) & (d[C[21]] == 1)) | ((d[C[20]].astype(int) > 300) & (d[C[21]] == 0))).sum())}
    m["personal_pattern_hits"] = sum(1 for c in C for v in d[c].dropna()
                                     if isinstance(v, str) and re.search(r"(\+?\d[\d\s-]{8,}\d)|([\w.]+@[\w.]+)", v))
    return m

if __name__ == "__main__":
    for k, v in profile().items(): print(f"{k}: {v}")
