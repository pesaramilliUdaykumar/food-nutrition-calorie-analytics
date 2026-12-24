"""Food nutrition & calorie analytics pipeline:
detections CSV -> clean (Pandas) -> SQLite -> SQL analysis -> Excel report."""
import re, sqlite3
import pandas as pd

DB, XLSX = "output/calorie.db", "output/calorie_report.xlsx"


def clean(det: pd.DataFrame, valid_foods: set) -> pd.DataFrame:
    det = det.drop_duplicates()
    det["predicted_label"] = det["predicted_label"].str.strip().str.lower()
    det["true_label"] = det["true_label"].str.strip().str.lower()
    det["meal_date"] = pd.to_datetime(det["meal_date"]).dt.strftime("%Y-%m-%d")
    det = det[det["predicted_label"].isin(valid_foods)]          # unknown classes
    det = det[(det["portion_g"] > 0) & det["confidence"].between(0, 1)]
    return det.reset_index(drop=True)


def load_queries(path="queries.sql") -> dict:
    text, out = open(path).read(), {}
    for block in re.split(r"-- name: ", text)[1:]:
        name, sql = block.split("\n", 1)
        out[name.strip()] = sql.strip().rstrip(";")
    return out


def main():
    users = pd.read_csv("data/users.csv")
    foods = pd.read_csv("data/nutrition_facts.csv")
    det = pd.read_csv("data/detections.csv")
    print(f"raw detections: {len(det)}")
    det = clean(det, set(foods.food_name))
    print(f"clean detections: {len(det)}")

    con = sqlite3.connect(DB)
    con.executescript(open("schema.sql").read())
    users.to_sql("users", con, if_exists="append", index=False)
    foods.to_sql("foods", con, if_exists="append", index=False)
    det.to_sql("detections", con, if_exists="append", index=False)

    with pd.ExcelWriter(XLSX) as xl:
        for name, sql in load_queries().items():
            df = pd.read_sql_query(sql, con)
            df.to_excel(xl, sheet_name=name[:31], index=False)
            print(f"\n== {name} ==\n{df.head(5).to_string(index=False)}")
    con.close()
    print(f"\nSaved {DB} and {XLSX}")


if __name__ == "__main__":
    main()
