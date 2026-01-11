

USE finalprojet;

-- 1. Список клиентов с непрерывной историей за год
WITH monthly_activity AS (
    SELECT 
        ID_client,
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(DISTINCT Id_check) AS ops_per_month,
        SUM(Sum_payment) AS sum_per_month
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-30'
    GROUP BY ID_client, month
),
client_months AS (
    SELECT ID_client, COUNT(DISTINCT month) AS num_months
    FROM monthly_activity
    GROUP BY ID_client
    HAVING num_months = 13
)
SELECT 
    c.Id_clients,
    SUM(t.Sum_payment) AS total_sum,
    AVG(t.Sum_payment) AS avg_check,
    COUNT(DISTINCT t.Id_check) AS total_ops,
    AVG(ma.sum_per_month) AS avg_monthly_sum
FROM client_months cm
JOIN customers c ON cm.ID_client = c.Id_clients
JOIN transactions t ON cm.ID_client = t.ID_client
JOIN monthly_activity ma ON cm.ID_client = ma.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-30'
GROUP BY c.Id_clients
ORDER BY c.Id_clients;

-- 2. Информация в разрезе месяцев
WITH monthly_stats AS (
    SELECT 
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        AVG(Sum_payment) AS avg_check,
        COUNT(DISTINCT Id_check) AS num_ops,
        COUNT(DISTINCT ID_client) AS num_clients,
        SUM(Sum_payment) AS total_sum_month
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-30'
    GROUP BY month
),
total_year AS (
    SELECT 
        SUM(Sum_payment) AS total_sum_year,
        COUNT(DISTINCT Id_check) AS total_ops_year
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-30'
),
gender_stats AS (
    SELECT 
        DATE_FORMAT(t.date_new, '%Y-%m') AS month,
        c.Gender,
        COUNT(DISTINCT c.Id_clients) AS gender_clients,
        SUM(t.Sum_payment) AS gender_spend
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_clients
    WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-30'
    GROUP BY month, c.Gender
),
monthly_gender_totals AS (
    SELECT 
        month,
        SUM(gender_clients) AS total_clients_month,
        SUM(gender_spend) AS total_spend_month
    FROM gender_stats
    GROUP BY month
)
SELECT 
    ms.month,
    ms.avg_check,
    ms.num_ops,
    ms.num_clients,
    (ms.num_ops / ty.total_ops_year) * 100 AS share_ops_pct,
    (ms.total_sum_month / ty.total_sum_year) * 100 AS share_sum_pct,
    (gs_m.gender_clients / mgt.total_clients_month) * 100 AS M_pct_clients,
    (gs_f.gender_clients / mgt.total_clients_month) * 100 AS F_pct_clients,
    (gs_na.gender_clients / mgt.total_clients_month) * 100 AS NA_pct_clients,
    (gs_m.gender_spend / mgt.total_spend_month) * 100 AS M_pct_spend,
    (gs_f.gender_spend / mgt.total_spend_month) * 100 AS F_pct_spend,
    (gs_na.gender_spend / mgt.total_spend_month) * 100 AS NA_pct_spend
FROM monthly_stats ms
CROSS JOIN total_year ty
LEFT JOIN gender_stats gs_m ON ms.month = gs_m.month AND gs_m.Gender = 'M'
LEFT JOIN gender_stats gs_f ON ms.month = gs_f.month AND gs_f.Gender = 'F'
LEFT JOIN gender_stats gs_na ON ms.month = gs_na.month AND gs_na.Gender IS NULL
JOIN monthly_gender_totals mgt ON ms.month = mgt.month
ORDER BY ms.month;

-- 3. Возрастные группы клиентов (общий за период)
WITH age_groups AS (
    SELECT 
        CASE 
            WHEN Age BETWEEN 0 AND 9 THEN '0-9'
            WHEN Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN Age BETWEEN 60 AND 69 THEN '60-69'
            WHEN Age BETWEEN 70 AND 79 THEN '70-79'
            WHEN Age BETWEEN 80 AND 89 THEN '80-89'
            WHEN Age BETWEEN 90 AND 99 THEN '90-99'
            ELSE 'NA'
        END AS age_group,
        SUM(t.Sum_payment) AS total_sum,
        COUNT(DISTINCT t.Id_check) AS total_ops
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_clients
    WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-30'
    GROUP BY age_group
),
total_all AS (
    SELECT SUM(total_sum) AS grand_total_sum, SUM(total_ops) AS grand_total_ops
    FROM age_groups
)
SELECT 
    ag.age_group,
    ag.total_sum,
    ag.total_ops,
    (ag.total_sum / ta.grand_total_sum) * 100 AS pct_sum,
    (ag.total_ops / ta.grand_total_ops) * 100 AS pct_ops
FROM age_groups ag
CROSS JOIN total_all ta
ORDER BY ag.age_group;

-- 3. Возрастные группы клиентов (поквартально)
WITH quarterly_stats AS (
    SELECT 
        CONCAT(YEAR(date_new), 'Q', QUARTER(date_new)) AS quarter,
        CASE 
            WHEN Age BETWEEN 0 AND 9 THEN '0-9'
            WHEN Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN Age BETWEEN 60 AND 69 THEN '60-69'
            WHEN Age BETWEEN 70 AND 79 THEN '70-79'
            WHEN Age BETWEEN 80 AND 89 THEN '80-89'
            WHEN Age BETWEEN 90 AND 99 THEN '90-99'
            ELSE 'NA'
        END AS age_group,
        SUM(Sum_payment) AS q_sum,
        COUNT(DISTINCT Id_check) AS q_ops,
        AVG(Sum_payment) AS avg_check
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_clients
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-30'
    GROUP BY quarter, age_group
),
quarterly_totals AS (
    SELECT quarter, SUM(q_sum) AS total_sum_quarter, SUM(q_ops) AS total_ops_quarter
    FROM quarterly_stats
    GROUP BY quarter
)
SELECT 
    qs.quarter,
    qs.age_group,
    qs.q_sum,
    qs.q_ops,
    (qs.q_sum / qt.total_sum_quarter) * 100 AS pct_sum,
    (qs.q_ops / qt.total_ops_quarter) * 100 AS pct_ops,
    qs.avg_check
FROM quarterly_stats qs
JOIN quarterly_totals qt ON qs.quarter = qt.quarter
ORDER BY qs.quarter, qs.age_group;