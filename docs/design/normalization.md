# Normalization: from the raw file to Third Normal Form

Source: `data/raw/wfp-rwanda-621f8339.xlsx` (2,062 rows, 39 columns). The counts quoted here are in `data/dataset_card.md`. Values are shown exactly as they appear in the raw file ("(empty)" is an empty cell; "N/A" and "No Data" are text in the file); conversions are listed in section 6 and happen in Phase IV. Ids such as `village_id` are illustrative; Phase IV assigns them.

## 0. Summary

The raw data is one wide table. It becomes **9 related tables** (the survey cluster), plus **7 tables from the Phase I business process** (fault reports, inspections, work orders and so on) that the raw data does not contain. The full design is in `erd.png` and `data_dictionary.md`.

| Raw table to 3NF | Rows after loading |
|---|---|
| DISTRICTS | 3 |
| SECTORS | 48 |
| CELLS | 220 |
| VILLAGES | 870 |
| TECHNOLOGIES | 8 (the raw file has 9 distinct technology and improved pairs; cleaning drops the unimproved "Other" of the one conflicting row) |
| WATER_POINTS | 2,061 |
| SURVEY_OBSERVATIONS | 2,061 |
| WATER_QUALITY_TESTS | 4 |
| WATER_QUALITY_RESULTS (junction) | 6,720 (1,680 records x 4 tests) |

The one row without an `Instance Id` is not loaded (a placeholder row).

## 1. Identify the entities (task 3)

| Entity | Where it comes from in the raw data | Why it is separate |
|---|---|---|
| DISTRICTS, SECTORS, CELLS, VILLAGES | `Geo Level 2` to `Geo Level 5` | A repeated value that depends on another repeated value (village in cell in sector in district): one table per level, each pointing to its parent. |
| TECHNOLOGIES | `Tech Type Improved` and `Tech Type UnImproved` | Repeated text that decides whether a point counts as improved. |
| WATER_POINTS | `Unique ID`, coordinates, elevation, location, technology, piped or handpump | Facts about the physical water point that do not change from survey to survey. |
| SURVEY_OBSERVATIONS | Date and the service indicators | Facts about one visit. WPDx says the data is collected annually, so one water point will have many visits. This split is a design choice, not a normal-form rule; the raw file has exactly one visit per water point. |
| WATER_QUALITY_TESTS | The four test column names | The list of tests. |
| WATER_QUALITY_RESULTS | The four "meets standard" test columns | **Junction table.** A survey visit can have many test results, and a test appears in many visits, so the many-to-many link needs its own table (key: observation and test). |
| FAULT_REPORTS, INSPECTIONS, WORK_ORDERS, MAINTENANCE_RECORDS, TECHNICIANS, APP_USERS, AUDIT_LOG | Phase I business process (no raw columns) | Created and filled by AquaWatch after loading. |

## 2. UNF: the raw record

One record as the source stores it, grouped by meaning (record `rulindosurveysgp4-9E58YQ`):

```json
{
 "unique_id": "rulindosurveysgp4-9E58YQ",
 "date_serial": 44321.31359953704,
 "location": {
  "latitude": -1.7388566000000119,
  "longitude": 29.939446999999998,
  "elevation": 1771.2327510762047
 },
 "geo": {
  "level_1": "Rwanda",
  "level_2": "Rulindo",
  "level_3": "Mbogo",
  "level_4": "Bukoro",
  "level_5": "Gasama",
  "level_6": 0,
  "level_7": 0
 },
 "technology": {
  "improved": "Public Tap",
  "unimproved": null,
  "has_improved_flag": 1,
  "piped_or_handpump": "Piped System"
 },
 "indicators": {
  "Functional >3m": "Yes",
  "Protected": 1,
  "# Users": 20,
  "Users OK": 1,
  "Out of service/broken": 1,
  "Times broken": null,
  "Days broken": null,
  "Out of service 1d/mo": 1,
  "Water available": 1,
  "Seconds to fill 20L": 62.894,
  "Handpump flow": null,
  "L/person/day": 1373.7399433968262,
  "Quantity OK": 1,
  "Quality OK": 1,
  "Good overall": 1
 },
 "water_quality": [
  {
   "test": "E. coli",
   "meets_standard": 1
  },
  {
   "test": "Residual chlorine",
   "meets_standard": 1
  },
  {
   "test": "Bacteria",
   "meets_standard": 1
  },
  {
   "test": "Other contaminant of concern",
   "meets_standard": 1
  }
 ],
 "other_contaminant": "Yes",
 "computed_by_source": {
  "score": 8,
  "level": "High Level of Service"
 },
 "instance_id": "rulindosurveysgp4-9E58YQ"
}
```

Four real rows, selected columns:

| Instance Id | Date | Latitude | District | Sector | Cell | Village | Tech Improved | Tech UnImproved | Piped or handpump | # Users | E Coli | Residual Cl | Bacteria | Other contaminant OK | Level Of Service Score |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Gicumbisurveysgp1-3FB72Q | 42005.52948 | -1.6008708 | Gicumbi | Miyove | Mubuga | Kirwa | Protected Spring | (empty) | Handpump | 50 | (empty) | (empty) | (empty) | (empty) | 6 |
| rulindosurveysgp4-9E58YQ | 44321.3136 | -1.7388566 | Rulindo | Mbogo | Bukoro | Gasama | Public Tap | (empty) | Piped System | 20 | 1 | 1 | 1 | 1 | 8 |
| joelsurvey-9ED56L | 44324.30103 | -2.0286885 | Kicukiro | Gahanga | Karembure | Mubuga | Public Tap | (empty) | Piped System | 46 | 1 | 1 | 1 | 1 | 8 |
| Gicumbisurveysgp1-3T88ZM | 42150.04588 | -1.6036726 | Gicumbi | Miyove | Mubuga | Gatare | (empty) | Unprotected Spring  | (empty) | 100 | (empty) | (empty) | (empty) | (empty) | 0 |

Problems visible in the unnormalised data:

- **Repeating group:** four water-quality columns (E Coli, Residual Chlorine, Bacteria, Other Contaminant) hold the same kind of fact, "meets standard" for one test.
- **One attribute split over two columns:** the technology is in `Tech Type Improved` for improved points and in `Tech Type UnImproved` for the other 5 (the other column stays empty).
- **A chain of dependent values:** `Geo Level 2` to `Geo Level 5` repeat district, sector and cell text on every row.
- **Values that can be calculated:** the score and level of service, the improved flag, and the "other contaminant" flag.
- **Duplicated and constant columns:** `Instance Id` equals `Unique ID`; the handpump flow rate equals the seconds to fill; `Geo Level 1`, `6` and `7` never change.

## 3. First Normal Form (1NF)

What changes and why:

1. **Repeating group removed.** The four water-quality columns become one row per record and test. Key: (`Unique ID`, test).
2. **One attribute in two columns removed.** `Tech Type Improved` and `Tech Type UnImproved` merge into one technology column, because they are the same attribute (repeating group of columns).
3. Every column now holds one value per row. The placeholders "No Data" and "N/A" in numeric columns and the Excel date number are typing problems recorded in section 6.

Technology after the merge:

| Unique ID | Technology column used | Technology (merged) |
|---|---|---|
| Gicumbisurveysgp1-3FB72Q | Improved | Protected Spring |
| rulindosurveysgp4-9E58YQ | Improved | Public Tap |
| joelsurvey-9ED56L | Improved | Public Tap |
| Gicumbisurveysgp1-3T88ZM | UnImproved | Unprotected Spring |

Real rows after 1NF (record `rulindosurveysgp4-9E58YQ`, one row per test; the other 30 or so columns repeat on every row and are omitted here):

| Unique ID | Date | District | Sector | Technology | Users | Test | Meets standard |
|---|---|---|---|---|---|---|---|
| rulindosurveysgp4-9E58YQ | 44321.3136 | Rulindo | Mbogo | Public Tap | 20 | E. coli | 1 |
| rulindosurveysgp4-9E58YQ | 44321.3136 | Rulindo | Mbogo | Public Tap | 20 | Residual chlorine | 1 |
| rulindosurveysgp4-9E58YQ | 44321.3136 | Rulindo | Mbogo | Public Tap | 20 | Bacteria | 1 |
| rulindosurveysgp4-9E58YQ | 44321.3136 | Rulindo | Mbogo | Public Tap | 20 | Other contaminant of concern | 1 |

## 4. Second Normal Form (2NF)

After 1NF the key has two parts, (`Unique ID`, test). Every survey column (date, location, technology, users, indicators) depends only on `Unique ID`, which is half of the key. Only `meets_standard` depends on both parts.

- **Partial dependency removed:** date, location, technology and all indicators depend only on `Unique ID`, so they move to one row per record (WATER_POINT_SURVEY below); only the test result stays in WATER_QUALITY_RESULT with the key (`Unique ID`, test).

WATER_POINT_SURVEY (key `Unique ID`, four real rows):

| Unique ID (PK) | Date | District | Sector | Cell | Village | Technology | Piped or handpump | # Users | Good overall |
|---|---|---|---|---|---|---|---|---|---|
| Gicumbisurveysgp1-3FB72Q | 42005.52948 | Gicumbi | Miyove | Mubuga | Kirwa | Protected Spring | Handpump | 50 | 1 |
| rulindosurveysgp4-9E58YQ | 44321.3136 | Rulindo | Mbogo | Bukoro | Gasama | Public Tap | Piped System | 20 | 1 |
| joelsurvey-9ED56L | 44324.30103 | Kicukiro | Gahanga | Karembure | Mubuga | Public Tap | Piped System | 46 | 1 |
| Gicumbisurveysgp1-3T88ZM | 42150.04588 | Gicumbi | Miyove | Mubuga | Gatare | Unprotected Spring | (empty) | 100 | N/A |

WATER_QUALITY_RESULT (key `Unique ID` + test, record `rulindosurveysgp4-9E58YQ`):

| Unique ID (PK part 1) | Test (PK part 2) | Meets standard |
|---|---|---|
| rulindosurveysgp4-9E58YQ | E. coli | 1 |
| rulindosurveysgp4-9E58YQ | Residual chlorine | 1 |
| rulindosurveysgp4-9E58YQ | Bacteria | 1 |
| rulindosurveysgp4-9E58YQ | Other contaminant of concern | 1 |

Records without test results (381 of 2,061) have no rows in this table, which also removes empty cells.

## 5. Third Normal Form (3NF)

Each step below removes a transitive dependency (a non-key column that depends on another non-key column) or a redundancy.

### 5.1 Geography: village, cell, sector, district

- **Transitive dependency removed:** `Unique ID` determines the village, the village determines its cell, the cell determines its sector, and the sector determines its district, so district, sector and cell text move to their own tables linked by foreign keys.
- Names alone are not unique (19 cell names occur under more than one sector, and 103 village names under more than one cell), so each table gets its own id and is unique together with its parent.

| district_id | district_name |
|---|---|
| 1 | Gicumbi |
| 2 | Kicukiro |
| 3 | Rulindo |

| sector_id | district_id | sector_name |
|---|---|---|
| 9 | 1 | Miyove |
| 41 | 3 | Mbogo |
| 22 | 2 | Gahanga |
| 9 | 1 | Miyove |

| cell_id | sector_id | cell_name |
|---|---|---|
| 44 | 9 | Mubuga |
| 189 | 41 | Bukoro |
| 111 | 22 | Karembure |
| 44 | 9 | Mubuga |

Same cell name, different sectors (why `cell_name` cannot be the key):

| cell_id | sector_id | cell_name | (sector name, for reading) |
|---|---|---|---|
| 68 | 14 | Butare | Nyankenke (Gicumbi) |
| 162 | 35 | Butare | Buyoga (Rulindo) |

| village_id | cell_id | village_name |
|---|---|---|
| 150 | 44 | Kirwa |
| 727 | 189 | Gasama |
| 371 | 111 | Mubuga |
| 146 | 44 | Gatare |

### 5.2 Technology

- **Transitive dependency removed:** `Unique ID` determines the technology, and the technology determines whether it is improved, so technology name and the improved flag move to TECHNOLOGIES; the raw `Has Improved Water Point` column is dropped because it repeats this fact (it is 1 exactly when the improved technology is filled, in 2,061 of 2,061 rows).
- The raw file has "Other (please specify)" as an improved value (1 row) and as an unimproved value (1 row, the row that also has an improved technology). Cleaning keeps the improved value of that row, so TECHNOLOGIES ends with 8 rows. The table is still unique on name and improved flag together, because the same name could be both.

| technology_id | technology_name | is_improved |
|---|---|---|
| 1 | Afridev Handpump | Y |
| 3 | Private Tap on a piped system | Y |
| 4 | Protected Spring | Y |
| 8 | Unprotected Spring | N |

### 5.3 Computed columns

- **Transitive dependency removed:** the score depends on eight flag columns, and the level depends on the score, so `Level Of Service Score` and `Level Of Service` are dropped and recomputed by functions. The sum matches the source score in 2,061 of 2,061 rows:

| Unique ID | Score in source | Level in source | Recomputed: is_improved + protected + users OK + out of service 1d + water available + quantity OK + quality OK + good overall |
|---|---|---|---|
| Gicumbisurveysgp1-3FB72Q | 6 | Intermediate Level of Service | 1 + 1 + 1 + 1 + 1 + 0 + 0 + 1 = 6 |
| rulindosurveysgp4-9E58YQ | 8 | High Level of Service | 1 + 1 + 1 + 1 + 1 + 1 + 1 + 1 = 8 |
| joelsurvey-9ED56L | 8 | High Level of Service | 1 + 1 + 1 + 1 + 1 + 1 + 1 + 1 = 8 |
| Gicumbisurveysgp1-3T88ZM | 0 | No Improved System | 0 + 0 + 0 + 0 + 0 + 0 + 0 + 0 = 0 |

- **Transitive dependency removed:** `Other contaminant of concern` is "Yes" exactly when the four test results exist (2,061 of 2,061 rows), so it is dropped and the result rows carry this fact.
- **Redundancy removed:** `Instance Id` (identical to `Unique ID`) and the handpump flow rate (identical to the seconds to fill in 372 of 372 rows) are dropped, and `Geo Level 1`, `6` and `7` (constants) are dropped.
- The flags "users meets standard", "quantity meets standard" and "quality meets standard" follow rules in most rows (for example users <= 300 in all 1,980 rows that have the flag) but are "N/A" in 81 rows where the inputs exist, so they are not a strict dependency and are **kept as recorded**.

### 5.4 Water point and survey observation

- The water point columns (location, technology, supply type) depend on the water point, and the indicators and date depend on the visit, so they sit in WATER_POINTS and SURVEY_OBSERVATIONS (explained in section 1).

Final tables with four real rows each:

**WATER_POINTS**

| water_point_id (PK) | village_id | technology_id | supply_type | latitude | longitude | elevation_m |
|---|---|---|---|---|---|---|
| Gicumbisurveysgp1-3FB72Q | 150 | 4 | Handpump | -1.6008708 | 29.9591314 | 2145.434418 |
| rulindosurveysgp4-9E58YQ | 727 | 5 | Piped System | -1.7388566 | 29.939447 | 1771.232751 |
| joelsurvey-9ED56L | 371 | 5 | Piped System | -2.0286885 | 30.0811765 | 1468.257263 |
| Gicumbisurveysgp1-3T88ZM | 146 | 8 | (empty) | -1.6036726 | 29.9533675 | 2068.069238 |

**SURVEY_OBSERVATIONS** (11 of the 15 attribute columns shown)

| observation_id | water_point_id | observation_date | users_served | functional_over_3_months | source_protected | meets_users_standard | out_of_service_or_broken | water_available_on_visit | seconds_to_fill_20l | meets_quantity_standard | meets_quality_standard | good_overall_condition |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Gicumbisurveysgp1-3FB72Q | 42005.52948 | 50 | Yes | 1 | 1 | 1 | 1 | 133.551 | 0 | No Data | 1 |
| 31 | rulindosurveysgp4-9E58YQ | 44321.3136 | 20 | Yes | 1 | 1 | 1 | 1 | 62.894 | 1 | 1 | 1 |
| 140 | joelsurvey-9ED56L | 44324.30103 | 46 | Yes | 1 | 1 | 1 | 1 | 69.24 | 1 | 1 | 1 |
| 30 | Gicumbisurveysgp1-3T88ZM | 42150.04588 | 100 | No Data | N/A | N/A | (empty) | N/A | (empty) | N/A | N/A | N/A |

**WATER_QUALITY_TESTS**

| test_id | test_name |
|---|---|
| 1 | E. coli |
| 2 | Residual chlorine |
| 3 | Bacteria |
| 4 | Other contaminant of concern |

**WATER_QUALITY_RESULTS** (junction, record `rulindosurveysgp4-9E58YQ`, observation_id 31)

| observation_id | test_id | meets_standard |
|---|---|---|
| 31 | 1 | 1 |
| 31 | 2 | 1 |
| 31 | 3 | 1 |
| 31 | 4 | 1 |

Every table now has a primary key, every non-key column depends on the key, the whole key and nothing but the key. The Phase I tables are in `erd.png` and `data_dictionary.md`.

## 6. Field mapping (task 5)

All 39 raw fields: the target, or why it is dropped, and the conversion needed.

| # | Raw field | Target table.column | Conversion or reason dropped |
|---|---|---|---|
| 0 | Instance Id | dropped | Duplicate of Unique ID (identical in 2,061 of 2,061 rows). |
| 1 | Date | SURVEY_OBSERVATIONS.observation_date | Excel serial number (decimal) to DATE with time. |
| 2 | Unique ID | WATER_POINTS.water_point_id | Text key. 131 keys with the prefix "joelsurvey" get a neutral prefix. |
| 3 | Latitude | WATER_POINTS.latitude | Decimal to NUMBER. |
| 4 | Longitude | WATER_POINTS.longitude | Decimal to NUMBER. |
| 5 | Elevation | WATER_POINTS.elevation_m | Decimal to NUMBER; 14 empty cells stay NULL. |
| 6 | Geo Level 1 | dropped | Constant "Rwanda" in every row. |
| 7 | Geo Level 2 | DISTRICTS.district_name | Text; 3 distinct values. |
| 8 | Geo Level 3 | SECTORS.sector_name | Text; unique within a district. |
| 9 | Geo Level 4 | CELLS.cell_name | Text; unique within a sector (not globally). |
| 10 | Geo Level 5 | VILLAGES.village_name | Text; unique within a cell. Fix 2 case variants (Gatete, Mahoro; 15 rows). |
| 11 | Geo Level 6 | dropped | Constant 0 in every row (empty level). |
| 12 | Geo Level 7 | dropped | Constant 0 in every row (empty level). |
| 13 | Level Of Service Score | dropped (computed) | Equals the sum of 8 flag columns in 2,061 of 2,061 rows; recomputed by a function. Kept in staging to check the function. |
| 14 | Level Of Service | dropped (computed) | Fully determined by the score; recomputed by a function. |
| 15 | Has Improved Water Point (1) 1 = improved N/A = not improv | dropped (derived) | 1 exactly when Tech Type Improved is filled ("N/A" means not improved); read from TECHNOLOGIES.is_improved. |
| 16 | Tech Type Improved | TECHNOLOGIES.technology_name (is_improved = Y), via WATER_POINTS.technology_id | Text. |
| 17 | Tech Type UnImproved | TECHNOLOGIES.technology_name (is_improved = N), via WATER_POINTS.technology_id | Trim trailing space (4 rows). 1 row also has an improved value: the improved one is kept. |
| 18 | Water point is Functional or not greater than 3 months wit | SURVEY_OBSERVATIONS.functional_over_3_months | "Yes" to Y; 'No Data', 'N/A' and empty to NULL. |
| 19 | Water Point Source is Protected | SURVEY_OBSERVATIONS.source_protected | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |
| 20 | # of Users | SURVEY_OBSERVATIONS.users_served | Whole number. |
| 21 | # of Users Meets Standards (1) | SURVEY_OBSERVATIONS.meets_users_standard | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |
| 22 | Water Point/System Out Of Service Or Broken? | SURVEY_OBSERVATIONS.out_of_service_or_broken | 1/0 to Y/N; 6 empty cells stay NULL; meaning of 0 and 1 to confirm. |
| 23 | Water Point/System Number Of Times Broken Is Equal to Once | SURVEY_OBSERVATIONS.broken_once_per_month_or_less | 1 to Y; empty (by design) stays NULL. |
| 24 | Water Point/System Number Of Days Broken Is One Day Or Les | SURVEY_OBSERVATIONS.broken_one_day_or_less | 1/0 to Y/N; empty (by design) stays NULL. |
| 25 | Water Point/ System Out Of Service For One Day Or Less Per | SURVEY_OBSERVATIONS.out_of_service_one_day_or_less_per_month | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |
| 26 | Water Is Available On The Day Of The Visit (1) | SURVEY_OBSERVATIONS.water_available_on_visit | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |
| 27 | Seconds to fill 20 liters | SURVEY_OBSERVATIONS.seconds_to_fill_20l | Decimal to NUMBER; 408 empty cells stay NULL. |
| 28 | Piped or handpump? | WATER_POINTS.supply_type | Text, 2 values; 4 empty cells stay NULL. |
| 29 | FOR HANDPUMPS ONLY Handpump flow rate in L/s | dropped | Identical to Seconds to fill 20 liters in 372 of 372 rows (header says L/s, values are seconds). |
| 30 | FOR PIPED ONLY Liters per person per day | SURVEY_OBSERVATIONS.liters_per_person_per_day | Decimal to NUMBER; piped systems only. |
| 31 | Quantity Of Water Available Meets Standards (1) | SURVEY_OBSERVATIONS.meets_quantity_standard | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |
| 32 | E Coli Meets Standard | WATER_QUALITY_RESULTS.meets_standard (test = E. coli) | Unpivot: one row per record and test; 1 to Y. |
| 33 | Residual Chlorine Meets Standard | WATER_QUALITY_RESULTS.meets_standard (test = Residual chlorine) | Unpivot; 1 to Y. |
| 34 | Bacteria Meets Standard | WATER_QUALITY_RESULTS.meets_standard (test = Bacteria) | Unpivot; 1 to Y. |
| 35 | Other contaminant of concern at Water Point? This may be b | dropped (derived) | "Yes" exactly when the four test columns are filled (2,061 of 2,061 rows); the result rows carry this fact. |
| 36 | Other Contaminant of Concern Meets Standard | WATER_QUALITY_RESULTS.meets_standard (test = Other contaminant of concern) | Unpivot; 1 to Y. |
| 37 | Water Quality Meets Standards (1) (E-Coli, Bacteria, Resid | SURVEY_OBSERVATIONS.meets_quality_standard | 1 to Y; 'No Data', 'N/A' and empty to NULL. Header is cut off. |
| 38 | Water Point/System In Good Overall Condition and Functioni | SURVEY_OBSERVATIONS.good_overall_condition | 1/0 to Y/N; 'No Data', 'N/A' and empty to NULL. |

## 7. Cleaning checklist for Phase IV

| # | Task | Count |
|---|---|---|
| 1 | Skip the row with no `Instance Id` | 1 row |
| 2 | Convert `Date` from Excel serial number to DATE | 2,061 rows |
| 3 | Replace the placeholder texts "No Data" (737 cells) and "N/A" (648 cells) with NULL (9 columns); empty cells are already NULL | 1385 cells |
| 4 | Convert 1/0 flags to Y/N (14 columns) and "Yes" to Y (column #18) | 15 columns |
| 5 | Trim trailing space in "Unprotected Spring " | 4 rows |
| 6 | Standardise capitalisation of the village names "Gatete" and "Mahoro" | 6 rows (the lower-case spellings) |
| 7 | Resolve the row that has both an improved and an unimproved technology (keep the improved value, as the flag says 1) | 1 row |
| 8 | Replace the prefix "joelsurvey" in the key with a neutral prefix | 131 rows |
| 9 | Build the 4 geography levels with unique-within-parent keys | 3 / 48 / 220 / 870 rows |
| 10 | Unpivot the 4 test columns into result rows | 6,720 rows |
| 11 | Rename the headers (line breaks, trailing spaces, one cut-off header) | 8 headers |
| 12 | Decide whether the 2 coordinate pairs shared by 7 rows are repeat visits or separate points (keep all 7 as separate water points unless confirmed) | 7 rows |
| 13 | After loading, check: recomputed service score equals the source score | 2,061 rows |
| 14 | After loading, check the row counts in section 0 | 9 tables |

## 8. Worked example for the class demo: one record, start to finish

Record `rulindosurveysgp4-9E58YQ` (Rulindo, a public tap). Each of its 39 raw values and where it ends up:

| # | Raw field | Value in this record | Ends up in |
|---|---|---|---|
| 0 | Instance Id | rulindosurveysgp4-9E58YQ | dropped (not stored) |
| 1 | Date | 44321.3136 (2021-05-05 07:31:35) | SURVEY_OBSERVATIONS.observation_date |
| 2 | Unique ID | rulindosurveysgp4-9E58YQ | WATER_POINTS.water_point_id |
| 3 | Latitude | -1.7388566 | WATER_POINTS.latitude |
| 4 | Longitude | 29.939447 | WATER_POINTS.longitude |
| 5 | Elevation | 1771.232751 | WATER_POINTS.elevation_m |
| 6 | Geo Level 1 | Rwanda | dropped (not stored) |
| 7 | Geo Level 2 | Rulindo | DISTRICTS.district_name |
| 8 | Geo Level 3 | Mbogo | SECTORS.sector_name |
| 9 | Geo Level 4 | Bukoro | CELLS.cell_name |
| 10 | Geo Level 5 | Gasama | VILLAGES.village_name |
| 11 | Geo Level 6 | 0 | dropped (not stored) |
| 12 | Geo Level 7 | 0 | dropped (not stored) |
| 13 | Level Of Service Score | 8 | dropped (computed) (not stored) |
| 14 | Level Of Service | High Level of Service | dropped (computed) (not stored) |
| 15 | Has Improved Water Point (1) 1 = improved N/ | 1 | dropped (derived) (not stored) |
| 16 | Tech Type Improved | Public Tap | TECHNOLOGIES.technology_name (is_improved = Y), via WATER_POINTS.technology_id |
| 17 | Tech Type UnImproved | (empty) | TECHNOLOGIES.technology_name (is_improved = N), via WATER_POINTS.technology_id |
| 18 | Water point is Functional or not greater tha | Yes | SURVEY_OBSERVATIONS.functional_over_3_months |
| 19 | Water Point Source is Protected | 1 | SURVEY_OBSERVATIONS.source_protected |
| 20 | # of Users | 20 | SURVEY_OBSERVATIONS.users_served |
| 21 | # of Users Meets Standards (1) | 1 | SURVEY_OBSERVATIONS.meets_users_standard |
| 22 | Water Point/System Out Of Service Or Broken? | 1 | SURVEY_OBSERVATIONS.out_of_service_or_broken |
| 23 | Water Point/System Number Of Times Broken Is | (empty) | SURVEY_OBSERVATIONS.broken_once_per_month_or_less |
| 24 | Water Point/System Number Of Days Broken Is  | (empty) | SURVEY_OBSERVATIONS.broken_one_day_or_less |
| 25 | Water Point/ System Out Of Service For One D | 1 | SURVEY_OBSERVATIONS.out_of_service_one_day_or_less_per_month |
| 26 | Water Is Available On The Day Of The Visit ( | 1 | SURVEY_OBSERVATIONS.water_available_on_visit |
| 27 | Seconds to fill 20 liters | 62.894 | SURVEY_OBSERVATIONS.seconds_to_fill_20l |
| 28 | Piped or handpump? | Piped System | WATER_POINTS.supply_type |
| 29 | FOR HANDPUMPS ONLY Handpump flow rate in L/s | (empty) | dropped (not stored) |
| 30 | FOR PIPED ONLY Liters per person per day | 1373.739943 | SURVEY_OBSERVATIONS.liters_per_person_per_day |
| 31 | Quantity Of Water Available Meets Standards  | 1 | SURVEY_OBSERVATIONS.meets_quantity_standard |
| 32 | E Coli Meets Standard | 1 | WATER_QUALITY_RESULTS.meets_standard (test = E. coli) |
| 33 | Residual Chlorine Meets Standard | 1 | WATER_QUALITY_RESULTS.meets_standard (test = Residual chlorine) |
| 34 | Bacteria Meets Standard | 1 | WATER_QUALITY_RESULTS.meets_standard (test = Bacteria) |
| 35 | Other contaminant of concern at Water Point? | Yes | dropped (derived) (not stored) |
| 36 | Other Contaminant of Concern Meets Standard | 1 | WATER_QUALITY_RESULTS.meets_standard (test = Other contaminant of concern) |
| 37 | Water Quality Meets Standards (1) (E-Coli, B | 1 | SURVEY_OBSERVATIONS.meets_quality_standard |
| 38 | Water Point/System In Good Overall Condition | 1 | SURVEY_OBSERVATIONS.good_overall_condition |

In 5 minutes: open the raw file, go to this row (Excel row 32), then follow the "Ends up in" column: the geography goes to the four location tables (village_id 727), the technology to TECHNOLOGIES (technology_id 5), the location and supply type to WATER_POINTS, the date and indicators to SURVEY_OBSERVATIONS (observation_id 31), and the four test columns become four rows in WATER_QUALITY_RESULTS.
