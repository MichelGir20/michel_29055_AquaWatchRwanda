# Phase V expected-results and execution record

These are **acceptance criteria**, not claims that the user's local Oracle database has already produced these outputs. Fill in the Actual result and Evidence columns after running each script in SQL Developer.

| Test | Expected result | Actual result | Evidence |
|---|---|---|---|
| Compile check | All package, standalone procedures and standalone functions show `VALID`; zero matching `USER_ERRORS` rows. | Pending local Oracle execution | `screenshots/phase_v/` |
| Function normal tests | Four functions return values within their documented domains; service score 0–8; priority score 0–10; functionality percentage 0–100. | Pending local Oracle execution | `screenshots/phase_v/` |
| Function invalid tests | Unknown district, water point and technician raise clear application errors. | Pending local Oracle execution | `screenshots/phase_v/` |
| Cursor/bulk test | Explicit cursor fetches active fault reports in batches; `FORALL` updates priority; row count is printed; rollback restores prior values. | Pending local Oracle execution | `screenshots/phase_v/` |
| Procedure workflow | Inspection, work order, maintenance attempt and independent verification complete; workflow is rolled back. | Pending local Oracle execution | `screenshots/phase_v/` |
| Invalid procedure test | Nonexistent work-order ID is rejected with a clear message. | Pending local Oracle execution | `screenshots/phase_v/` |
| Transaction rollback | Work order and test fault report created within the transaction are absent after rollback. | Pending local Oracle execution | `screenshots/phase_v/` |

Do not replace Pending with PASS until the corresponding SQL Developer output has been observed. Include the PDB name and schema in the evidence.
