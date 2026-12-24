# Food Nutrition & Calorie Data Analytics

Python + SQL pipeline that turns food-detection output (YOLO) into calorie and nutrition insights, with SQL analysis and an Excel report.

> **Note:** `data/` contains **sample (simulated) data** so the project runs end to end. To use real data, replace `data/detections.csv` with your YOLO output (same columns) and re-run.

## Tech stack
Python (Pandas, NumPy), SQL (SQLite; queries are portable to MySQL), Excel (openpyxl)

## Pipeline
```
YOLO detections (CSV) -> clean with Pandas -> SQL database -> SQL analysis -> Excel report
```
1. **Clean:** remove duplicates, standardise labels, drop unknown classes and invalid portions/confidence.
2. **Load:** relational schema (`users`, `foods`, `detections`) plus view `vw_meal_calories`.
3. **Analyse (`queries.sql`):** joins, aggregations, CTEs and window functions (`RANK`, rolling `AVG`).
4. **Report:** each query is exported to a sheet in `output/calorie_report.xlsx`.

## Analyses
- Daily calorie intake vs. each user's goal (over / under / on target)
- 7-day rolling average intake per user
- Top foods ranked by total calories
- Monthly average calories and protein per user
- Detection accuracy overall and per food class

## Run
```bash
pip install -r requirements.txt
python make_sample_data.py   # skip if using your own data
python pipeline.py
```
Outputs are saved in `output/`.

## Files
| File | Purpose |
|---|---|
| `make_sample_data.py` | Generates sample nutrition table and detections |
| `schema.sql` | Tables, index and calorie view |
| `pipeline.py` | Clean -> load -> query -> Excel |
| `queries.sql` | Analysis queries |
