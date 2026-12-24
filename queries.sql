-- name: daily_intake_vs_goal
WITH daily AS (
    SELECT user_id, meal_date, SUM(calories) AS total_kcal
    FROM vw_meal_calories GROUP BY user_id, meal_date
)
SELECT d.user_id, d.meal_date, ROUND(d.total_kcal) AS total_kcal, u.daily_goal_kcal,
       ROUND(d.total_kcal - u.daily_goal_kcal) AS diff_from_goal,
       CASE WHEN d.total_kcal > u.daily_goal_kcal * 1.1 THEN 'Over goal'
            WHEN d.total_kcal < u.daily_goal_kcal * 0.9 THEN 'Under goal'
            ELSE 'On target' END AS status
FROM daily d JOIN users u USING (user_id)
ORDER BY d.user_id, d.meal_date;

-- name: rolling_7day_avg
WITH daily AS (
    SELECT user_id, meal_date, SUM(calories) AS total_kcal
    FROM vw_meal_calories GROUP BY user_id, meal_date
)
SELECT user_id, meal_date, ROUND(total_kcal) AS total_kcal,
       ROUND(AVG(total_kcal) OVER (PARTITION BY user_id ORDER BY meal_date
                                   ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)) AS rolling_7day_avg
FROM daily ORDER BY user_id, meal_date;

-- name: top_foods_by_calories
SELECT food_name, COUNT(*) AS times_eaten, ROUND(SUM(calories)) AS total_kcal,
       RANK() OVER (ORDER BY SUM(calories) DESC) AS calorie_rank
FROM vw_meal_calories GROUP BY food_name ORDER BY calorie_rank;

-- name: monthly_user_summary
SELECT user_id, strftime('%Y-%m', meal_date) AS month,
       ROUND(SUM(calories) / COUNT(DISTINCT meal_date)) AS avg_daily_kcal,
       ROUND(SUM(protein_g) / COUNT(DISTINCT meal_date)) AS avg_daily_protein_g
FROM vw_meal_calories GROUP BY user_id, month ORDER BY user_id, month;

-- name: detection_accuracy_by_food
SELECT true_label AS food_name, COUNT(*) AS detections,
       SUM(CASE WHEN true_label = predicted_label THEN 1 ELSE 0 END) AS correct,
       ROUND(100.0 * SUM(CASE WHEN true_label = predicted_label THEN 1 ELSE 0 END) / COUNT(*), 1) AS accuracy_pct
FROM detections GROUP BY true_label ORDER BY accuracy_pct;

-- name: overall_accuracy
SELECT COUNT(*) AS total_detections,
       ROUND(100.0 * SUM(CASE WHEN true_label = predicted_label THEN 1 ELSE 0 END) / COUNT(*), 2) AS overall_accuracy_pct,
       ROUND(AVG(confidence), 3) AS avg_confidence
FROM detections;
