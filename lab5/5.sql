WITH theme_docs AS (
    SELECT dt.theme_id,
           d.document_id,
           d.title,
           d.author,
           d.date_added,
           ROW_NUMBER() OVER (
               PARTITION BY dt.theme_id
               ORDER BY d.date_added DESC, d.document_id DESC
           ) AS rn
    FROM document_themes dt
    JOIN documents d ON d.document_id = dt.document_id
)
SELECT t.theme_name,
       t.description,
       COUNT(DISTINCT td.document_id) AS document_count,
       COUNT(DISTINCT td.author) AS author_count,
       COUNT(vh.view_id) AS total_views,
       MAX(td.title) FILTER (WHERE td.rn = 1) AS last_document,
       MAX(td.date_added) FILTER (WHERE td.rn = 1) AS last_document_date
FROM themes t
LEFT JOIN theme_docs td ON td.theme_id = t.theme_id
LEFT JOIN view_history vh ON vh.document_id = td.document_id
GROUP BY t.theme_id, t.theme_name, t.description
ORDER BY t.theme_name;