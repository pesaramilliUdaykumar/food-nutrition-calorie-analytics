DROP TABLE IF EXISTS detections;
DROP TABLE IF EXISTS foods;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    user_id          INTEGER PRIMARY KEY,
    daily_goal_kcal  INTEGER NOT NULL
);

CREATE TABLE foods (
    food_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    food_name      TEXT UNIQUE NOT NULL,
    kcal_per_100g  REAL NOT NULL,
    protein_g      REAL,
    carbs_g        REAL,
    fat_g          REAL
);

CREATE TABLE detections (
    detection_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    image_id        TEXT NOT NULL,
    user_id         INTEGER NOT NULL REFERENCES users(user_id),
    meal_date       DATE NOT NULL,
    meal_type       TEXT NOT NULL,
    true_label      TEXT,
    predicted_label TEXT NOT NULL REFERENCES foods(food_name),
    confidence      REAL,
    portion_g       REAL NOT NULL
);

CREATE INDEX idx_det_user_date ON detections(user_id, meal_date);

-- calories for every detected item
DROP VIEW IF EXISTS vw_meal_calories;
CREATE VIEW vw_meal_calories AS
SELECT d.detection_id, d.user_id, d.meal_date, d.meal_type, d.predicted_label AS food_name,
       d.portion_g,
       ROUND(f.kcal_per_100g * d.portion_g / 100.0, 1) AS calories,
       ROUND(f.protein_g * d.portion_g / 100.0, 1)     AS protein_g,
       ROUND(f.carbs_g   * d.portion_g / 100.0, 1)     AS carbs_g,
       ROUND(f.fat_g     * d.portion_g / 100.0, 1)     AS fat_g
FROM detections d JOIN foods f ON f.food_name = d.predicted_label;
