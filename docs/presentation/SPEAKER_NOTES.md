# AquaWatch Rwanda - Speaker Notes

Michel Girinshuti | Student ID 29055 | Wednesday Group (WED)
INSY 8311 - Database Development with PL/SQL | Instructor: Eric Maniraguha

1. **Title:** Introduce AquaWatch as a rural water-point reliability and maintenance-prioritization prototype combining Oracle, PL/SQL and Streamlit.
2. **Problem and scope:** Source is Water For People Rwanda 2021 via WPDx. The workbook has 2,062 rows, 39 columns and 2,061 identified records. It covers sampled districts Gicumbi, Kicukiro and Rulindo, with reports from Jan 2015 to Jun 2021. It is not a current nationwide inventory.
3. **Solution:** Explain the three layers: source/data design, Oracle database engine and Streamlit interface. Business rules and inspection writes stay in PL/SQL.
4. **Design:** Explain the geographic hierarchy and separation of reference, survey, water-quality and operational data. Metrics: 16 tables, 18 FKs, 47 checks, 17 indexes, 6 views. Distinguish 2,062 raw rows from 2,061 identified water points.
5. **Business process:** Fault report or scheduled inspection, inspection, priority evaluation, technician assignment, repair, verification and closure.
6. **PL/SQL:** Five procedures and four functions in PKG_AQUAWATCH. Explain BULK COLLECT/FORALL, exceptions, savepoints and caller-owned transaction control. Analytics: ROW_NUMBER, LAG, RANK and SUM OVER.
7. **Security:** Mon-Fri DML denied; weekends permitted unless registered holiday. Four simple triggers and one compound trigger protect five operational tables. Autonomous audit preserves denied attempts. ALLOWED means policy passed, not that the outer transaction committed. AQUAWATCH_APP has SELECT on required tables and EXECUTE only on the restricted wrapper.
8. **Innovation:** Show actual app screenshot. Identify PDB and AQUAWATCH_APP user. Walk through Overview, priorities, map, inspection and audit monitor. XAMPP is not required.
9. **Results:** Snapshot: 2,061 active; 1,833 functional; 145 need maintenance; 83 unknown. Gicumbi 860/742/86.28%; Kicukiro 577/541/93.76%; Rulindo 624/550/88.14%. Priority queue capped at 300 per refresh. These are captured database values, not current national statistics.
10. **Pipeline and next steps:** Source -> profiling -> normalization/design -> Oracle PDB -> cleaning/loading -> PL/SQL -> triggers/security/audit -> Streamlit -> outputs. Future work: data refresh, wider coverage, role-specific authentication, notifications, configurable rules, trends and automated integration tests.

## Live demo order
1. Repository and README.
2. PDB identity.
3. PKG_AQUAWATCH and PKG_AQUAWATCH_APP_API.
4. A controlled allowed/denied DML policy example and audit record.
5. Streamlit overview, priority queue, map.
6. Submit inspection only when the policy permits and a valid inspector/point exists; show inspection ID and resulting INSPECTIONS row.
7. Audit monitor.
8. Pipeline and limitations.

## Likely defence questions
- **Why Oracle?** Relational integrity, transaction management, PL/SQL, triggers, roles and database-level auditing.
- **Why a wrapper package?** It limits the app user to the two operations needed by the UI.
- **How does a denied audit survive?** The audit logger uses an autonomous transaction.
- **Does ALLOWED mean committed?** No; it only means the date-policy check passed.
- **Is this all Rwanda?** No; sampled districts and a 2015-2021 snapshot only.
- **Why limit priorities to 300?** Demonstration cap; larger-scale use needs pagination and performance evaluation.
