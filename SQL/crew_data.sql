-- 1. CREATE TABLE
CREATE TABLE reserve_crew_data (
    date DATE,
    required_crew INT,
    assigned_crew INT,
    reserve_crew_available INT,
    reserve_used INT
);

-- 2. ENABLE LOCAL FILE IMPORT (IF NEEDED)
SET GLOBAL local_infile = 1;

-- 3. LOAD CSV (Update path if needed)
LOAD DATA LOCAL INFILE 'C:\\Users\\midhl\\Downloads\\reserve_crew_3months.csv'
INTO TABLE reserve_crew_data
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(date, required_crew, assigned_crew, reserve_crew_available, reserve_used);

--------------------------------------------------------------------
-- ===================== KPI CALCULATIONS =========================
--------------------------------------------------------------------

-- KPI 1: Daily Reserve Utilization %
SELECT 
    date,
    reserve_used,
    reserve_crew_available,
    ROUND((reserve_used / reserve_crew_available) * 100, 2) AS reserve_utilization_pct
FROM reserve_crew_data;

-- KPI 2: Average Reserve Utilization %
SELECT 
    ROUND(AVG((reserve_used / reserve_crew_available) * 100), 2) AS avg_reserve_utilization_pct
FROM reserve_crew_data;

-- KPI 3: Understaffed vs Overstaffed Days
SELECT
    SUM(CASE WHEN assigned_crew < required_crew THEN 1 ELSE 0 END) AS understaffed_days,
    SUM(CASE WHEN assigned_crew > required_crew THEN 1 ELSE 0 END) AS overstaffed_days
FROM reserve_crew_data;

-- KPI 4: Staffing Match Index (Daily)
SELECT
    date,
    assigned_crew - required_crew AS staffing_match_index
FROM reserve_crew_data;

-- KPI 5: Average Crew Buffer
SELECT 
    ROUND(AVG(assigned_crew - required_crew), 2) AS avg_crew_buffer
FROM reserve_crew_data;

-- KPI 6: Reserve Activation Rate
SELECT
    ROUND(AVG(reserve_used / required_crew), 3) AS avg_reserve_activation_rate
FROM reserve_crew_data;

-- KPI 7: Peak Reserve Usage (Worst Day)
SELECT 
    date,
    reserve_used
FROM reserve_crew_data
ORDER BY reserve_used DESC
LIMIT 1;

-- KPI 8: Reserve Adequacy %
SELECT
    ROUND(
        (SUM(CASE WHEN reserve_used <= reserve_crew_available THEN 1 ELSE 0 END) / COUNT(*)) * 100
    , 2) AS reserve_adequacy_pct
FROM reserve_crew_data;

-- KPI 9: Forecasting Error (Daily)
SELECT
    date,
    ABS(required_crew - assigned_crew) AS forecast_error
FROM reserve_crew_data;

-- KPI 10: Monthly Summary Report
SELECT 
    DATE_FORMAT(date, '%Y-%m') AS month,
    ROUND(AVG((reserve_used / reserve_crew_available) * 100), 2) AS avg_reserve_utilization,
    SUM(CASE WHEN assigned_crew < required_crew THEN 1 ELSE 0 END) AS understaffed_days,
    SUM(CASE WHEN assigned_crew > required_crew THEN 1 ELSE 0 END) AS overstaffed_days,
    ROUND(AVG(ABS(required_crew - assigned_crew)), 2) AS avg_forecast_error
FROM reserve_crew_data
GROUP BY month
ORDER BY month;

--------------------------------------------------------------------
-- OPTIONAL: CREATE A DAILY SUMMARY VIEW
--------------------------------------------------------------------
CREATE VIEW daily_crew_summary AS
SELECT
    date,
    required_crew,
    assigned_crew,
    reserve_crew_available,
    reserve_used,
    ROUND((reserve_used / reserve_crew_available) * 100, 2) AS reserve_utilization_pct,
    (assigned_crew - required_crew) AS staffing_match_index,
    ABS(assigned_crew - required_crew) AS forecast_error
FROM reserve_crew_data;
