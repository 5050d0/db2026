WITH weekly_views AS (
    SELECT vh.user_id,
           (EXTRACT(ISODOW FROM vh.date_added)::int - 1) * 8
             + EXTRACT(HOUR FROM vh.date_added)::int / 3 AS slot
    FROM view_history AS vh
    WHERE vh.date_added >= date_trunc('week', now()) - INTERVAL '1 week'
      AND vh.date_added <  date_trunc('week', now())
)
SELECT u.login,
       BOOL_OR(w.slot = 0)  AS "пн 00-03",
       BOOL_OR(w.slot = 1)  AS "пн 03-06",
       BOOL_OR(w.slot = 2)  AS "пн 06-09",
       BOOL_OR(w.slot = 3)  AS "пн 09-12",
       BOOL_OR(w.slot = 4)  AS "пн 12-15",
       BOOL_OR(w.slot = 5)  AS "пн 15-18",
       BOOL_OR(w.slot = 6)  AS "пн 18-21",
       BOOL_OR(w.slot = 7)  AS "пн 21-24",

       BOOL_OR(w.slot = 8)  AS "вт 00-03",
       BOOL_OR(w.slot = 9)  AS "вт 03-06",
       BOOL_OR(w.slot = 10) AS "вт 06-09",
       BOOL_OR(w.slot = 11) AS "вт 09-12",
       BOOL_OR(w.slot = 12) AS "вт 12-15",
       BOOL_OR(w.slot = 13) AS "вт 15-18",
       BOOL_OR(w.slot = 14) AS "вт 18-21",
       BOOL_OR(w.slot = 15) AS "вт 21-24",

       BOOL_OR(w.slot = 16) AS "ср 00-03",
       BOOL_OR(w.slot = 17) AS "ср 03-06",
       BOOL_OR(w.slot = 18) AS "ср 06-09",
       BOOL_OR(w.slot = 19) AS "ср 09-12",
       BOOL_OR(w.slot = 20) AS "ср 12-15",
       BOOL_OR(w.slot = 21) AS "ср 15-18",
       BOOL_OR(w.slot = 22) AS "ср 18-21",
       BOOL_OR(w.slot = 23) AS "ср 21-24",

       BOOL_OR(w.slot = 24) AS "чт 00-03",
       BOOL_OR(w.slot = 25) AS "чт 03-06",
       BOOL_OR(w.slot = 26) AS "чт 06-09",
       BOOL_OR(w.slot = 27) AS "чт 09-12",
       BOOL_OR(w.slot = 28) AS "чт 12-15",
       BOOL_OR(w.slot = 29) AS "чт 15-18",
       BOOL_OR(w.slot = 30) AS "чт 18-21",
       BOOL_OR(w.slot = 31) AS "чт 21-24",

       BOOL_OR(w.slot = 32) AS "пт 00-03",
       BOOL_OR(w.slot = 33) AS "пт 03-06",
       BOOL_OR(w.slot = 34) AS "пт 06-09",
       BOOL_OR(w.slot = 35) AS "пт 09-12",
       BOOL_OR(w.slot = 36) AS "пт 12-15",
       BOOL_OR(w.slot = 37) AS "пт 15-18",
       BOOL_OR(w.slot = 38) AS "пт 18-21",
       BOOL_OR(w.slot = 39) AS "пт 21-24",

       BOOL_OR(w.slot = 40) AS "сб 00-03",
       BOOL_OR(w.slot = 41) AS "сб 03-06",
       BOOL_OR(w.slot = 42) AS "сб 06-09",
       BOOL_OR(w.slot = 43) AS "сб 09-12",
       BOOL_OR(w.slot = 44) AS "сб 12-15",
       BOOL_OR(w.slot = 45) AS "сб 15-18",
       BOOL_OR(w.slot = 46) AS "сб 18-21",
       BOOL_OR(w.slot = 47) AS "сб 21-24",

       BOOL_OR(w.slot = 48) AS "вс 00-03",
       BOOL_OR(w.slot = 49) AS "вс 03-06",
       BOOL_OR(w.slot = 50) AS "вс 06-09",
       BOOL_OR(w.slot = 51) AS "вс 09-12",
       BOOL_OR(w.slot = 52) AS "вс 12-15",
       BOOL_OR(w.slot = 53) AS "вс 15-18",
       BOOL_OR(w.slot = 54) AS "вс 18-21",
       BOOL_OR(w.slot = 55) AS "вс 21-24"
FROM weekly_views AS w
JOIN users AS u ON u.user_id = w.user_id
GROUP BY u.user_id, u.login
ORDER BY u.login;