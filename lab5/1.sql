WITH pairs AS (
    SELECT DISTINCT lh1.login_ip, lh1.user_id AS user1_id, lh2.user_id AS user2_id
    FROM login_history lh1
    JOIN login_history lh2 ON (lh2.login_ip = lh1.login_ip AND lh1.user_id < lh2.user_id)
),
user_ip_stats AS (
    SELECT user_id,
           login_ip,
           MIN(login_ts) AS first_login,
           MAX(login_ts) AS last_login,
           COUNT(*) AS login_count
    FROM login_history
    GROUP BY user_id, login_ip
)
SELECT p.login_ip,
       us1.login, uis1.first_login, uis1.last_login, uis1.login_count,
       us2.login, uis2.first_login, uis2.last_login, uis2.login_count,
       closest.user1_ts, closest.user2_ts,
       ROUND(closest.diff_seconds / 60.0, 2) AS diff_minutes
FROM pairs p
JOIN user_ip_stats AS uis1 ON (uis1.user_id = p.user1_id AND uis1.login_ip = p.login_ip)
JOIN user_ip_stats AS uis2 ON (uis2.user_id = p.user2_id AND uis2.login_ip = p.login_ip)
JOIN users AS us1 ON (us1.user_id = p.user1_id)
JOIN users AS us2 ON (us2.user_id = p.user2_id)
CROSS JOIN LATERAL (
    SELECT a.login_ts AS user1_ts,
           b.login_ts AS user2_ts,
           ABS(EXTRACT(EPOCH FROM (a.login_ts - b.login_ts))) AS diff_seconds
    FROM login_history a
    JOIN login_history b ON b.login_ip = a.login_ip
    WHERE a.login_ip = p.login_ip
      AND a.user_id = p.user1_id
      AND b.user_id = p.user2_id
    ORDER BY diff_seconds, a.login_ts, b.login_ts
    LIMIT 1 
) AS closest;




-- С LAG
WITH pairs AS (
    SELECT DISTINCT lh1.login_ip, lh1.user_id AS user1_id, lh2.user_id AS user2_id
    FROM login_history lh1
    JOIN login_history lh2 ON (lh2.login_ip = lh1.login_ip AND lh1.user_id < lh2.user_id)
),
user_ip_stats AS (
    SELECT user_id,
           login_ip,
           MIN(login_ts) AS first_login,
           MAX(login_ts) AS last_login,
           COUNT(*) AS login_count
    FROM login_history
    GROUP BY user_id, login_ip
)
SELECT p.login_ip,
       us1.login, uis1.first_login, uis1.last_login, uis1.login_count,
       us2.login, uis2.first_login, uis2.last_login, uis2.login_count,
       closest.user1_ts, closest.user2_ts,
       ROUND(closest.diff_seconds / 60.0, 2) AS diff_minutes
FROM pairs p
JOIN user_ip_stats AS uis1 ON (uis1.user_id = p.user1_id AND uis1.login_ip = p.login_ip)
JOIN user_ip_stats AS uis2 ON (uis2.user_id = p.user2_id AND uis2.login_ip = p.login_ip)
JOIN users AS us1 ON (us1.user_id = p.user1_id)
JOIN users AS us2 ON (us2.user_id = p.user2_id)
CROSS JOIN LATERAL (
    SELECT CASE WHEN h.user_id = p.user1_id THEN h.login_ts ELSE h.prev_ts END AS user1_ts,
           CASE WHEN h.user_id = p.user2_id THEN h.login_ts ELSE h.prev_ts END AS user2_ts,
           EXTRACT(EPOCH FROM (h.login_ts - h.prev_ts)) AS diff_seconds
    FROM (
        SELECT lh.user_id, lh.login_ts,
               LAG(lh.user_id) OVER w AS prev_user_id,
               LAG(lh.login_ts) OVER w AS prev_ts
        FROM login_history lh
        WHERE lh.login_ip = p.login_ip
          AND lh.user_id IN (p.user1_id, p.user2_id)
        WINDOW w AS (ORDER BY lh.login_ts, lh.login_id)
    ) AS h
    WHERE h.user_id <> h.prev_user_id
    ORDER BY diff_seconds, user1_ts, user2_ts
    LIMIT 1
) AS closest;