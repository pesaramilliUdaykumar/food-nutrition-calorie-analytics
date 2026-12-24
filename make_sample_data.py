"""Creates SAMPLE data: nutrition facts + simulated YOLO food-detection output.
Replace data/detections.csv with your real YOLO output to run on real data."""
import numpy as np, pandas as pd

rng = np.random.default_rng(42)

# food, kcal, protein, carbs, fat  (approx. values per 100 g)
foods = [
    ("rice", 130, 2.7, 28, 0.3), ("chapati", 297, 9, 46, 7), ("dal", 116, 9, 20, 0.4),
    ("idli", 156, 4.5, 33, 0.4), ("dosa", 168, 3.9, 29, 3.7), ("biryani", 200, 8, 25, 7),
    ("paneer_curry", 260, 11, 8, 20), ("chicken_curry", 180, 16, 5, 10),
    ("banana", 89, 1.1, 23, 0.3), ("apple", 52, 0.3, 14, 0.2), ("egg", 155, 13, 1.1, 11),
    ("samosa", 262, 3.5, 24, 17), ("salad", 20, 1.2, 3.5, 0.2), ("pizza", 266, 11, 33, 10),
    ("french_fries", 312, 3.4, 41, 15),
]
nf = pd.DataFrame(foods, columns=["food_name", "kcal_per_100g", "protein_g", "carbs_g", "fat_g"])
nf.to_csv("data/nutrition_facts.csv", index=False)

users = pd.DataFrame({"user_id": range(1, 9),
                      "daily_goal_kcal": [1800, 2000, 2200, 1600, 2000, 2500, 1900, 2100]})
users.to_csv("data/users.csv", index=False)

rows, img = [], 1
for d in pd.date_range("2025-01-01", "2025-03-31"):
    for u in users.user_id:
        for meal, n in (("breakfast", 2), ("lunch", 3), ("dinner", 3)):
            for _ in range(rng.integers(1, n + 1)):
                true = rng.choice(nf.food_name)
                pred = true if rng.random() < 0.93 else rng.choice(nf.food_name)
                conf = float(np.clip(rng.normal(0.88 if pred == true else 0.55, 0.08), 0.2, 0.99))
                rows.append((f"IMG{img:06d}", u, d.date(), meal, true, f" {pred.upper()} " if rng.random() < .03 else pred,
                             round(conf, 2), int(rng.integers(60, 350))))
                img += 1
det = pd.DataFrame(rows, columns=["image_id", "user_id", "meal_date", "meal_type",
                                  "true_label", "predicted_label", "confidence", "portion_g"])
det = pd.concat([det, det.sample(15, random_state=1)])   # a few duplicate rows to clean
det.to_csv("data/detections.csv", index=False)
print("detections:", len(det))
