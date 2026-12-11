# Dataset card: Water For People Rwanda 2021

## 1. Identity

| Item | Value |
|---|---|
| Name | Water For People_Rwanda_2021 (Water Point Data Exchange, WPDx) |
| Publisher | Water For People, hosted by the Water Point Data Exchange |
| Source link | https://catalog.waterpointdata.org/datasets/wfp-rwanda-621f8339/index.html |
| Direct file | https://catalog.waterpointdata.org/datafiles/wfp-rwanda-621f8339.xlsx |
| Licence | Data providers license their data to WPDx under Creative Commons Attribution 4.0 (CC BY 4.0), per the WPDx data submission policy (https://www.waterpointdata.org/?p=1507). Educational use is allowed with attribution. The dataset page itself shows no licence line. |
| Format | Excel workbook (.xlsx), 2 sheets: "Transformed Data" (2,062 data rows x 39 columns) and "ESRI_MAPINFO_SHEET" (empty) |
| Size | 510,801 bytes (2,062 records) |
| Raw file | `data/raw/wfp-rwanda-621f8339.xlsx`, stored exactly as downloaded and never edited |
| SHA-256 | `6158e3d69b40bacde43010858b5bfb7a6e540ed465d5259a42c13063c217f51c` |
| Date collected | Survey report dates 2015-01-01 to 2021-06-17. File downloaded by the student on November 6, 2026. |
| Coverage | Water For People districts: Gicumbi, Rulindo and Kicukiro. Cluster sampling, collected annually (WPDx metadata). It does not cover every water point in Rwanda. |
| One record represents | One water point visited in one survey (one survey form submission, identified by `Instance Id`, which equals `Unique ID`). It holds the water point's location, technology and its service-level indicators (users, breakdowns, water availability, quantity, quality, overall condition). |
| Personal data | None found (see section 3.9). |

## 2. Content in one view

| Group | Raw columns |
|---|---|
| Identity and time | Instance Id, Unique ID, Date |
| Location | Latitude, Longitude, Elevation, Geo Level 1 to 7 |
| Technology | Has Improved Water Point, Tech Type Improved, Tech Type UnImproved, Piped or handpump? |
| Service indicators | functional over 3 months, source protected, number of users and standard, broken or out of service (3 follow-up columns), water available on the day, seconds to fill 20 litres, handpump flow rate, litres per person per day, quantity standard, good overall condition |
| Water quality | E. coli, residual chlorine, bacteria, other contaminant, "other contaminant of concern" and the overall quality flag |
| Computed by the source | Level Of Service Score, Level Of Service |

## 3. Quality report (counts only; nothing has been fixed)

All counts come from `data/profile_raw.py`, which can be re-run on the raw file. The file uses three different kinds of "missing": an empty cell, the text "No Data" and the text "N/A". Spreadsheet tools and pandas silently treat "N/A" as empty, so the profiler reads it as text and counts it separately.

### 3.1 Records and keys

| Check | Result |
|---|---|
| Data rows (excluding the header) | 2,062 |
| Rows with no `Instance Id`, `Unique ID`, date, coordinates or location (Excel row 2063, a placeholder row) | 1 |
| Fully duplicated rows | 0 |
| Duplicated `Instance Id` values | 0 |
| Rows where `Instance Id` equals `Unique ID` (the two columns are identical) | 2,061 of 2,061 |
| Distinct `Instance Id` prefixes (the text before the dash) | 19 |

### 3.2 Missing values

37 of 39 columns contain at least one missing value. Only the two Level Of Service columns are complete. In total there are 648 cells with the text "N/A" (in 9 columns) and 746 cells with the text "No Data" (in 9 columns).

| # | Excel col | Column (shortened) | Empty cells | "No Data" text | "N/A" text | Total missing |
|---|---|---|---|---|---|---|
| 0 | A | Instance Id | 1 | 0 | 0 | 1 |
| 1 | B | Date | 1 | 0 | 0 | 1 |
| 2 | C | Unique ID | 1 | 0 | 0 | 1 |
| 3 | D | Latitude | 1 | 0 | 0 | 1 |
| 4 | E | Longitude | 1 | 0 | 0 | 1 |
| 5 | F | Elevation | 15 | 0 | 0 | 15 |
| 6 | G | Geo Level 1 | 1 | 0 | 0 | 1 |
| 7 | H | Geo Level 2 | 1 | 0 | 0 | 1 |
| 8 | I | Geo Level 3 | 1 | 0 | 0 | 1 |
| 9 | J | Geo Level 4 | 1 | 0 | 0 | 1 |
| 10 | K | Geo Level 5 | 1 | 0 | 0 | 1 |
| 11 | L | Geo Level 6 | 1 | 0 | 0 | 1 |
| 12 | M | Geo Level 7 | 1 | 0 | 0 | 1 |
| 15 | P | Has Improved Water Point (1) 1 = improved N/A = not improved ( | 0 | 1 | 4 | 5 |
| 16 | Q | Tech Type Improved | 5 | 0 | 0 | 5 |
| 17 | R | Tech Type UnImproved | 2057 | 0 | 0 | 2057 |
| 18 | S | Water point is Functional or not greater than 3 months without | 0 | 27 | 77 | 104 |
| 19 | T | Water Point Source is Protected | 0 | 1 | 81 | 82 |
| 20 | U | # of Users | 1 | 0 | 0 | 1 |
| 21 | V | # of Users Meets Standards (1) | 0 | 1 | 81 | 82 |
| 22 | W | Water Point/System Out Of Service Or Broken? | 6 | 0 | 0 | 6 |
| 23 | X | Water Point/System Number Of Times Broken Is Equal to Oncer Pe | 1488 | 0 | 0 | 1488 |
| 24 | Y | Water Point/System Number Of Days Broken Is One Day Or Less | 1488 | 0 | 0 | 1488 |
| 25 | Z | Water Point/ System Out Of Service For One Day Or Less Per Mon | 0 | 5 | 81 | 86 |
| 26 | AA | Water Is Available On The Day Of The Visit (1) | 0 | 2 | 81 | 83 |
| 27 | AB | Seconds to fill 20 liters | 409 | 0 | 0 | 409 |
| 28 | AC | Piped or handpump? | 5 | 0 | 0 | 5 |
| 29 | AD | FOR HANDPUMPS ONLY Handpump flow rate in L/s | 1690 | 0 | 0 | 1690 |
| 30 | AE | FOR PIPED ONLY Liters per person per day | 781 | 0 | 0 | 781 |
| 31 | AF | Quantity Of Water Available Meets Standards (1) | 0 | 328 | 81 | 409 |
| 32 | AG | E Coli Meets Standard | 382 | 0 | 0 | 382 |
| 33 | AH | Residual Chlorine Meets Standard | 382 | 0 | 0 | 382 |
| 34 | AI | Bacteria Meets Standard | 382 | 0 | 0 | 382 |
| 35 | AJ | Other contaminant of concern at Water Point? This may be blank | 38 | 0 | 0 | 38 |
| 36 | AK | Other Contaminant of Concern Meets Standard | 382 | 0 | 0 | 382 |
| 37 | AL | Water Quality Meets Standards (1) (E-Coli, Bacteria, Residual | 0 | 378 | 81 | 459 |
| 38 | AM | Water Point/System In Good Overall Condition and Functioning | 0 | 3 | 81 | 84 |

Notes:

- The two follow-up breakdown columns (#23 and #24) are empty in 1,488 rows by design: they are asked only when the water point was out of service (they are filled for 556 of the 559 rows with that answer 0).
- The "Functional" column (#18) contains only "Yes" (1,958 rows), "N/A" (77 rows) or "No Data" (27 rows). It holds no "No" value at all. The 77 "N/A" rows are as many as the 77 rows that the WPDx page reports with an unusable status.
- In column #15 the source header itself says that "N/A" means "not improved": its 4 "N/A" cells are the 4 unprotected springs.

### 3.3 Mixed types and placeholders

| Check | Result |
|---|---|
| Columns that mix numbers and text (numbers plus the text "No Data" or "N/A") | 8 |
| Yes/no flags stored as the numbers 1 and 0 (columns #15, 19, 21 to 26, 31 to 34, 36 to 38) | 15 columns |
| Text placeholder "Other (please specify)" used as a technology value | 2 rows (1 improved, 1 unimproved) |
| Rows where both technology columns (improved and unimproved) are filled | 1 |

### 3.4 Dates

| Check | Result |
|---|---|
| `Date` stored as an Excel serial number (a decimal), not as a date | 2,061 rows |
| Date range | 2015-01-01 to 2021-06-17 |
| Rows dated 2015 / rows dated 2021 | 30 / 2,031 |
| Distinct survey days | 48 |

### 3.5 Geography

| Check | Result |
|---|---|
| `Geo Level 1` has one constant value ("Rwanda") | 2,061 rows |
| `Geo Level 6` and `Geo Level 7` hold only the number 0 | 2,061 rows each |
| Districts / sectors / cells / villages (distinct full paths) | 3 / 48 / 220 / 870 |
| Distinct cell names vs cell paths | 192 names for 220 cells |
| Distinct village names vs village paths | 621 names for 870 villages |
| Cell names that appear under more than one sector | 19 |
| Village names that appear under more than one cell | 103 |
| Spelling variants of the same village name (capital letter vs lower case): "Gatete"/"gatete" and "Mahoro"/"mahoro" | 2 names, 15 rows |

### 3.6 Coordinates and elevation

| Check | Result |
|---|---|
| Coordinates outside Rwanda's bounding box | 0 |
| Coordinate pairs shared by more than one row | 2 pairs, 7 rows |
| Missing elevation | 15 across all 2,062 rows (14 among the 2,061 rows that have an ID) |
| Elevation stored as whole numbers in some rows and decimals in others | 243 whole, 1,804 decimal |

### 3.7 Text consistency

| Check | Result |
|---|---|
| Values with a trailing space ("Unprotected Spring ") | 4 rows |
| Same answer in two spellings ("Yes" and "yes") in the contaminant column | 1 row uses "yes" |
| Column headers containing a line break | 4 |
| Column headers with a trailing space | 3 |
| Column headers with a double space | 1 |
| Header cut off mid-phrase (column #37 ends in "Residual ") | 1 |

### 3.8 Redundant and derived columns (design inputs for normalization)

| Check | Result |
|---|---|
| `Level Of Service Score` equals the sum of 8 other flag columns (improved, protected, users standard, out of service one day or less, water available, quantity standard, quality standard, good overall condition) | 2,061 of 2,061 rows |
| `Level Of Service` is fully determined by the score | yes (every score maps to one level) |
| Handpump flow rate equals "Seconds to fill 20 liters" (the header says litres per second, the values are seconds) | 372 of 372 rows |
| "Has Improved Water Point" is 1 exactly when "Tech Type Improved" is filled | 2,061 of 2,061 rows |
| "Other contaminant of concern" is "Yes" exactly when the four water-quality test columns are filled | 2,061 of 2,061 rows |
| Rows with all four water-quality tests filled / of those, all four equal 1 | 1,680 / 1,680 |
| Rows where "# of Users Meets Standards" matches the rule users <= 300 | 1,980 of 1,980 rows that have the flag |

### 3.9 Personal data

| Check | Result |
|---|---|
| Columns holding names, phone numbers, e-mail addresses or ID numbers | 0 |
| Cells matching a phone, e-mail or long-number pattern | 0 |
| Instance IDs whose prefix contains a first name ("joelsurvey-...") | 131 rows (all Kicukiro). This looks like the name of the survey form owner, not a person served by the water points. Phase IV loads these keys with a neutral prefix; the raw file stays untouched. |

The contact name and e-mail on the WPDx dataset page belong to the page metadata and are not in the data file.

## 4. Limits to keep in mind

- The data is a snapshot from sampled districts (Gicumbi, Rulindo, Kicukiro), not the whole of Rwanda, and 2,031 of 2,061 records date from May and June 2021.
- The source has no maintenance, inspection or repair history. Those tables are filled by the AquaWatch system after loading.
- The source has no explicit "non-functional" value. Functionality is read from "In Good Overall Condition and Functioning" (145 rows with 0) and the breakdown columns.
- The coding of the 0/1 flags follows the source's "meets standard" convention. The meaning of 0 and 1 in "Out Of Service Or Broken?" is inferred from the follow-up columns and should be confirmed with Water For People.

## 5. Next step

The counts above become the cleaning checklist in Phase IV (see `docs/design/normalization.md`, section 7).
