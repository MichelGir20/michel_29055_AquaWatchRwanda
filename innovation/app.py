import os
from datetime import date
import pandas as pd
import oracledb
import streamlit as st
from dotenv import load_dotenv

load_dotenv()
st.set_page_config(page_title="AquaWatch Rwanda", page_icon="💧", layout="wide")

DB_USER = os.getenv("DB_USER", "AQUAWATCH_APP")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_DSN = os.getenv("DB_DSN", "localhost:1521/wed_29055_michel_aquawatch_db")
DB_SCHEMA = os.getenv("DB_SCHEMA", "MICHEL_ADMIN").upper()

st.title("AquaWatch Rwanda")
st.caption("Rural Water Point Reliability and Maintenance Prioritization")

if not DB_PASSWORD:
    st.error("DB_PASSWORD is missing. Copy .env.example to .env and enter the local app password.")
    st.stop()

@st.cache_resource
def connection():
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)

def qdf(sql, params=None):
    with connection().cursor() as cur:
        cur.execute(sql, params or {})
        columns = [c[0].lower() for c in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=columns)

def obj(name):
    return f"{DB_SCHEMA}.{name}"

try:
    identity = qdf("SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb, SYS_CONTEXT('USERENV','SESSION_USER') db_user FROM dual")
    pdb = str(identity.iloc[0]["pdb"])
    if "AQUAWATCH" not in pdb.upper():
        st.error(f"Unexpected Oracle container: {pdb}. Check DB_DSN.")
        st.stop()
    st.sidebar.success(f"PDB: {pdb}")
    st.sidebar.caption(f"DB user: {identity.iloc[0]['db_user']}")
except Exception as exc:
    st.error(f"Oracle connection failed: {exc}")
    st.stop()

overview, priorities, map_tab, inspection, audit = st.tabs(
    ["Overview", "Maintenance priorities", "Map", "Record inspection", "Audit monitor"]
)

with overview:
    st.subheader("Water-point reliability")
    k = qdf(f"""
        SELECT COUNT(*) total,
               SUM(CASE WHEN current_status='Functional' THEN 1 ELSE 0 END) functional,
               SUM(CASE WHEN current_status='Needs maintenance' THEN 1 ELSE 0 END) maintenance,
               SUM(CASE WHEN current_status='Unknown' THEN 1 ELSE 0 END) unknown
        FROM {obj('WATER_POINTS')} WHERE is_active='Y'
    """).iloc[0]
    c1,c2,c3,c4 = st.columns(4)
    c1.metric("Active points", int(k.total or 0))
    c2.metric("Functional", int(k.functional or 0))
    c3.metric("Needs maintenance", int(k.maintenance or 0))
    c4.metric("Unknown", int(k.unknown or 0))
    districts = qdf(f"""
        SELECT d.district_name, COUNT(*) total_points,
               SUM(CASE WHEN wp.current_status='Functional' THEN 1 ELSE 0 END) functional_points,
               ROUND(100*SUM(CASE WHEN wp.current_status='Functional' THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(*),0),2) functionality_pct
        FROM {obj('WATER_POINTS')} wp
        JOIN {obj('VILLAGES')} v ON v.village_id=wp.village_id
        JOIN {obj('CELLS')} c ON c.cell_id=v.cell_id
        JOIN {obj('SECTORS')} s ON s.sector_id=c.sector_id
        JOIN {obj('DISTRICTS')} d ON d.district_id=s.district_id
        WHERE wp.is_active='Y'
        GROUP BY d.district_name ORDER BY d.district_name
    """)
    st.dataframe(districts, use_container_width=True, hide_index=True)
    st.caption("Values are queried from the connected Oracle PDB at runtime.")

with priorities:
    st.subheader("Maintenance priority queue")
    st.write("Priority scores are calculated by MICHEL_ADMIN.PKG_AQUAWATCH_APP_API.FN_PRIORITY_SCORE.")
    points = qdf(f"""
        SELECT water_point_id, current_status FROM {obj('WATER_POINTS')}
        WHERE is_active='Y' ORDER BY water_point_id FETCH FIRST 300 ROWS ONLY
    """)
    if points.empty:
        st.info("No active water points were returned.")
    else:
        scores = []
        with connection().cursor() as cur:
            for point_id in points.water_point_id:
                cur.execute(f"SELECT {obj('PKG_AQUAWATCH_APP_API')}.FN_PRIORITY_SCORE(:id) FROM dual", {"id":point_id})
                scores.append(cur.fetchone()[0])
        points["priority_score"] = scores
        st.dataframe(points.sort_values("priority_score", ascending=False, na_position="last"),
                     use_container_width=True, hide_index=True)
        st.caption("The demonstration evaluates at most 300 active water points per refresh.")

with map_tab:
    st.subheader("Water-point locations")
    mapped = qdf(f"""
        SELECT water_point_id, latitude, longitude, current_status
        FROM {obj('WATER_POINTS')}
        WHERE is_active='Y' AND latitude IS NOT NULL AND longitude IS NOT NULL
    """)
    if mapped.empty:
        st.info("No active water points with usable coordinates were returned.")
    else:
        st.map(mapped.rename(columns={"latitude":"lat","longitude":"lon"})[["lat","lon"]])
        st.dataframe(mapped, use_container_width=True, hide_index=True)

with inspection:
    st.subheader("Record an inspection through PL/SQL")
    users = qdf(f"""
        SELECT user_id, full_name FROM {obj('APP_USERS')}
        WHERE role='Inspector' AND is_active='Y' ORDER BY full_name
    """)
    points = qdf(f"""
        SELECT water_point_id FROM {obj('WATER_POINTS')}
        WHERE is_active='Y' ORDER BY water_point_id
    """)
    if users.empty or points.empty:
        st.warning("An active Inspector and an active water point are required.")
    else:
        with st.form("inspection_form"):
            point_id = st.selectbox("Water point", points.water_point_id.tolist())
            inspector_options = {
                f"{r.full_name} (ID {r.user_id})": int(r.user_id)
                for _, r in users.iterrows()
            }
            inspector_label = st.selectbox("Inspector", list(inspector_options))
            kind = st.selectbox("Inspection type", ["Routine","Fault","Verification"])
            planned = st.date_input("Planned date", value=date.today())
            condition = st.text_input("Condition found", max_chars=200)
            notes = st.text_area("Notes", max_chars=1000)
            status = st.selectbox("New water-point status",
                                  ["Functional","Needs maintenance","Unknown"])
            submit = st.form_submit_button("Record inspection")
        if submit:
            try:
                with connection().cursor() as cur:
                    inspection_id = cur.var(oracledb.NUMBER)
                    new_status = cur.var(str, size=20)
                    new_status.setvalue(0, status)
                    cur.callproc(f"{DB_SCHEMA}.PKG_AQUAWATCH_APP_API.PR_RECORD_INSPECTION", [
                        point_id, inspector_options[inspector_label], kind, planned,
                        condition or None, notes or None, inspection_id, new_status
                    ])
                    result_id = inspection_id.getvalue()
                    result_status = new_status.getvalue()
                connection().commit()
                st.success(f"Inspection recorded. ID: {result_id}; status: {result_status}")
            except Exception as exc:
                connection().rollback()
                st.error(f"Oracle rejected the inspection: {exc}")

with audit:
    st.subheader("Phase VI DML policy audit")
    audit_rows = qdf(f"""
        SELECT attempt_id, db_user, attempted_at, table_name, operation,
               result, error_message, rows_affected
        FROM {obj('DML_ATTEMPT_AUDIT')}
        ORDER BY attempted_at DESC FETCH FIRST 100 ROWS ONLY
    """)
    st.dataframe(audit_rows, use_container_width=True, hide_index=True)
    st.caption("Read-only view of the autonomous DML-attempt audit.")
