WITH ip_stats AS (
    SELECT s.user_id,
           u.login,
           s.ip_address,
           s.date_added,
           COUNT(lh.login_id) AS login_count,
           MAX(lh.login_ts) AS last_login
    FROM safe_ips s
    JOIN users u ON u.user_id = s.user_id
    LEFT JOIN login_history lh
           ON lh.user_id = s.user_id
          AND lh.login_ip = s.ip_address
    WHERE s.is_active
    GROUP BY s.user_id, u.login, s.ip_address, s.date_added
    HAVING MAX(lh.login_ts) < now() - INTERVAL '1 month'
        OR (MAX(lh.login_ts) IS NULL AND s.date_added < now() - INTERVAL '1 month')
)
SELECT s.ip_address,
       u.user_id,
       u.login,
       s.login_count,
       s.last_login,
       EXTRACT(DAY FROM now() - COALESCE(s.last_login, s.date_added)) AS days_without_login,
       other.login_ts AS last_other_login,
       other.login_ip AS last_other_ip,
       COALESCE((
            SELECT b.is_blocked
            FROM block_events b
            WHERE b.blocked = s.user_id
            ORDER BY b.date_added DESC, b.block_id DESC
            LIMIT 1
       ), false) AS is_blocked
FROM ip_stats s
JOIN users u ON u.user_id = s.user_id
LEFT JOIN LATERAL (
    SELECT lh.login_ts, lh.login_ip
    FROM login_history lh
    WHERE lh.user_id = s.user_id
      AND lh.login_ip <> s.ip_address
    ORDER BY lh.login_ts DESC, lh.login_id DESC
    LIMIT 1
) AS other ON true
WHERE COALESCE(s.last_login, s.date_added) < now() - INTERVAL '1 month'
ORDER BY u.login, s.ip_address;