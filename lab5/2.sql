WITH RECURSIVE versions AS (
    SELECT d.document_id, d.document_id AS root_id
    FROM documents AS d
    WHERE d.parent_version IS NULL

    UNION ALL

    SELECT d.document_id, v.root_id
    FROM documents AS d
    JOIN versions AS v ON d.parent_version = v.document_id
),
ranked_versions AS (
    SELECT v.root_id,
           d.document_id,
           d.title,
           d.date_added,
           COUNT(1) OVER (
               PARTITION BY v.root_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
           ) AS version_count,
           ROW_NUMBER() OVER (
               PARTITION BY v.root_id
               ORDER BY d.date_added DESC, d.document_id DESC
           ) AS rownumber
    FROM versions AS v
    JOIN documents AS d ON d.document_id = v.document_id
),
view_stats AS (
    SELECT v.root_id, COUNT(1) AS total_views
    FROM versions AS v
    JOIN view_history AS vh ON vh.document_id = v.document_id
    GROUP BY v.root_id
),
favorite_stats AS (
    SELECT v.root_id, COUNT(DISTINCT f.user_id) AS favorite_lists
    FROM versions AS v
    JOIN favorites AS f ON f.document_id = v.document_id
    GROUP BY v.root_id
)
SELECT rv.title,
       first_doc.date_added AS first_version_date,
       rv.date_added AS last_version_date,
       rv.version_count,
       u.login AS author,
       (
           SELECT COUNT(DISTINCT vh.user_id)
           FROM view_history AS vh
           WHERE vh.document_id = rv.document_id
       ) AS last_version_viewers,
       COALESCE(vs.total_views, 0) AS total_views,
       COALESCE(fs.favorite_lists, 0) AS favorite_lists
FROM ranked_versions AS rv
JOIN documents AS first_doc ON first_doc.document_id = rv.root_id
JOIN users AS u ON u.user_id = first_doc.author
LEFT JOIN view_stats AS vs ON vs.root_id = rv.root_id
LEFT JOIN favorite_stats AS fs ON fs.root_id = rv.root_id
WHERE rv.rownumber = 1
ORDER BY rv.root_id;