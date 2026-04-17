-- 1-mashq
WITH dates AS (
    SELECT 
        fail_date AS date,
        'failed' AS status
    FROM failed
    UNION ALL
    SELECT 
        success_date AS date,
        'succeeded' AS status
    FROM succeeded
),
grouped AS (
    SELECT 
        date,
        status,
        date - INTERVAL (ROW_NUMBER() OVER (PARTITION BY status ORDER BY date) - 1) DAY AS grp
    FROM dates
)
SELECT 
    status,
    MIN(date) AS start_date,
    MAX(date) AS end_date
FROM grouped
GROUP BY status, grp
ORDER BY start_date;
-- 2-mashq
WITH streaks AS (
    SELECT 
        player_id,
        match_date,
        result,
        ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY match_date) AS rn,
        ROW_NUMBER() OVER (PARTITION BY player_id, result ORDER BY match_date) AS rn_result
    FROM matches
),
grouped AS (
    SELECT 
        player_id,
        result,
        COUNT(*) AS streak_length
    FROM streaks
    WHERE result = 'win'
    GROUP BY player_id, (rn - rn_result)
)
SELECT player_id, MAX(streak_length) AS longest_streak
FROM grouped
GROUP BY player_id;
