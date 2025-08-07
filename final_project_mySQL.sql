# ЗАДАНИЕ 1
# 1.1 Выводим клиентов с непрерывной историей за год, у которых не было пропусков за указанный годовой период

SELECT ID_client
FROM (
    SELECT
        ID_client,
        COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) AS months_active
    FROM transactions
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
    GROUP BY ID_client
) AS monthly_activity
WHERE months_active = 12;

# 1.2 Выводим средний чек за период с 01.06.2015 по 01.06.2016 по клиентам с непрерывной историей за год

SELECT
    ID_client,
    ROUND(AVG(Sum_payment), 2) AS avg_check
FROM transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  AND ID_client IN (
      SELECT
          ID_client
      FROM (
          SELECT ID_client, COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) AS months_active
          FROM transactions
          WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
          GROUP BY ID_client
      ) AS active
      WHERE months_active = 12
  )
GROUP BY ID_client;

# 1.3 Выводим среднюю сумму покупок за месяц по клиентам с непрерывной историей за год

SELECT
    ID_client,
    ROUND(SUM(Sum_payment) / 12, 2) AS avg_monthly_payment
FROM transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  AND ID_client IN (
      SELECT
          ID_client
      FROM (
          SELECT ID_client, COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) AS months_active
          FROM transactions
          WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
          GROUP BY ID_client
      ) AS active
      WHERE months_active = 12
  )
GROUP BY ID_client;

# 1.4 Выводим количество всех операций по клиентам с непрерывной историей за год

SELECT
    ID_client,
    COUNT(*) AS total_operations
FROM transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  AND ID_client IN (
      SELECT
          ID_client
      FROM (
          SELECT ID_client, COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) AS months_active
          FROM transactions
          WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
          GROUP BY ID_client
      ) AS active
      WHERE months_active = 12
  )
GROUP BY ID_client;

# 1.5 Выводим общий запрос по пунктам 1.1 - 1.4

SELECT
    t.ID_client,
    ROUND(AVG(t.Sum_payment), 2) AS avg_check,
    ROUND(SUM(t.Sum_payment) / 12, 2) AS avg_monthly_payment,
    COUNT(*) AS total_operations
FROM transactions t
JOIN (
    SELECT ID_client
    FROM transactions
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
    GROUP BY ID_client
    HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12
) AS active_clients
ON t.ID_client = active_clients.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY t.ID_client
ORDER BY t.ID_client;

# ЗАДАНИЕ 2
# 2.a Выводим среднюю сумму чека в месяц

SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    ROUND(AVG(t.Sum_payment), 2) AS avg_check
FROM transactions t
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

# 2.b Выводим среднее количество операций в месяц

SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    COUNT(*) AS total_operations
FROM transactions t
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

# 2.c Выводим среднее количество клиентов, которые совершали операции

SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    COUNT(DISTINCT t.ID_client) AS unique_clients
FROM transactions t
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

# 2.d Выводим долю от общего количества операций за год и долю в месяц от общей суммы операций

SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    COUNT(*) AS ops_in_month,
    ROUND(SUM(t.Sum_payment), 2) AS sum_in_month,
    ROUND(COUNT(*) / total_ops * 100, 2) AS share_ops_pct,
    ROUND(SUM(t.Sum_payment) / total_sum * 100, 2) AS share_sum_pct
FROM transactions t,
    (SELECT COUNT(*) AS total_ops, SUM(Sum_payment) AS total_sum            # total_ops - общее количество операций за год; total_sum - общая сумма за год
     FROM transactions
     WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01') AS totals
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month, total_ops, total_sum
ORDER BY month;

# 2.e Выводим % соотношение M/F/NA в каждом месяце с их долей затрат

SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    c.Gender,
    COUNT(DISTINCT t.ID_client) AS clients_count,
    ROUND(COUNT(DISTINCT t.ID_client) * 100.0 / tc.total_clients, 2) AS gender_share_pct,
    ROUND(SUM(t.Sum_payment) * 100.0 / tc.total_sum, 2) AS gender_cost_share_pct
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
JOIN (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(DISTINCT ID_client) AS total_clients,     # Общее число клиентов
        SUM(Sum_payment) AS total_sum                   # Общую сумма затрат
    FROM transactions
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
    GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) AS tc
  ON DATE_FORMAT(t.date_new, '%Y-%m') = tc.month
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY
    DATE_FORMAT(t.date_new, '%Y-%m'),
    c.Gender,
    tc.total_clients,
    tc.total_sum
ORDER BY month, c.Gender;

# ЗАДАНИЕ 3
# Выводим возрастные группы с указанием сумм и количества операций за весь период

SELECT
    CASE
        WHEN c.Age IS NULL THEN 'Unknown'
        WHEN c.Age < 20 THEN '10-19'
        WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
        WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
        WHEN c.Age BETWEEN 60 AND 69 THEN '60-69'
        WHEN c.Age BETWEEN 70 AND 79 THEN '70-79'
        WHEN c.Age BETWEEN 80 AND 89 THEN '80-89'
        ELSE '90+'
    END AS age_group,
    COUNT(*) AS total_ops,                                 # количество операций за весь период
    ROUND(SUM(t.Sum_payment), 2) AS total_sum              # сумма
FROM transactions t
JOIN customers c 
ON t.ID_client = c.ID_client
GROUP BY age_group
ORDER BY age_group;

# Выводим возрастные группы с указанием средних показателей и % поквартально

SELECT
    age_group,
    quarter,
    ROUND(AVG(ops_in_quarter), 2) AS avg_ops,
    ROUND(AVG(sum_in_quarter), 2) AS avg_sum,
    ROUND(SUM(sum_in_quarter) * 100.0 / (SELECT SUM(Sum_payment) FROM transactions), 2) AS percent_of_total
FROM (
    SELECT
        CASE
            WHEN c.Age IS NULL THEN 'Unknown'
            WHEN c.Age < 20 THEN '10-19'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN c.Age BETWEEN 60 AND 69 THEN '60-69'
            WHEN c.Age BETWEEN 70 AND 79 THEN '70-79'
            WHEN c.Age BETWEEN 80 AND 89 THEN '80-89'
            ELSE '90+'
        END AS age_group,
        CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS quarter,
        COUNT(*) AS ops_in_quarter,
        SUM(t.Sum_payment) AS sum_in_quarter
    FROM transactions t
    JOIN customers c ON t.ID_client = c.ID_client
    GROUP BY age_group, quarter
) AS grouped_data
GROUP BY age_group, quarter
ORDER BY age_group, quarter;


