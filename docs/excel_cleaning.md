# Excel cleaning walkthrough

The cleaning rules in `scripts/clean_data.py` can be reproduced by hand in Excel. Doing so shows the Excel part of the stack, and it is a good thing to screen-record for the portfolio. Use `data/raw/users.csv` (50,310 rows).

| Step | Issue | Excel method | Expected result |
| --- | --- | --- | --- |
| 1 | Duplicate rows | **Data → Remove Duplicates** (all columns) | 310 removed, 50,000 left |
| 2 | City spellings (Bengaluru, BLR, "bangalore ", Bombay, Gurgaon…) | Add a `City_Map` lookup sheet, then `=XLOOKUP(LOWER(TRIM(E2)), City_Map[raw], City_Map[clean], TRIM(E2))` | 13 clean city names |
| 3 | Gender codes (M, f, NB) | `=SWITCH(LOWER(TRIM(F2)),"m","Male","male","Male","f","Female","female","Female","nb","Non-binary","non-binary","Non-binary")` | 3 values |
| 4 | OS casing ("ios") | `=IF(LOWER(H2)="ios","iOS","Android")` | 2 values |
| 5 | Impossible ages (0, 16, 17, 99, 120) | `=IF(AND(G2>=18,G2<=70),G2,"")` | 60 set blank |
| 6 | Missing ages | Leave blank and exclude only from the age analysis. Don't impute. | 810 blank in total |
| 7 | Validate | Pivot table: count by channel, city and gender. Check that `COUNTIFS` on registration matches 38,626. | – |

For `user_activity.csv` (498k rows), use Power Query instead of a worksheet:
- **Remove Duplicates**
- Merge with users on `user_id` and filter out rows where `activity_date < install_date`
- Replace negative `minutes_in_app` with its absolute value

The expected counts are in `reports/data_quality.md`.

A results workbook with one sheet per SQL query is generated at `outputs/growthlens_results.xlsx`. You can use it for pivot charts or as a Power BI source.
