USE customer_support_db;
SHOW COLUMNS FROM customer_support_db;

ALTER TABLE customer_support_db
CHANGE `Unique id` unique_id VARCHAR(100),
CHANGE `channel_name` channel_name VARCHAR(100),
CHANGE `category` category VARCHAR(100),
CHANGE `Sub-category` sub_category VARCHAR(100),
CHANGE `Customer Remarks` customer_remarks TEXT,
CHANGE `Order_id` order_id VARCHAR(100),
CHANGE `Customer_City` customer_city VARCHAR(100),
CHANGE `Product_category` product_category VARCHAR(100),
CHANGE `Item_price` item_price FLOAT,
CHANGE `connected_handling_time` connected_handling_time FLOAT,
CHANGE `Agent_name` agent_name VARCHAR(100),
CHANGE `Supervisor` supervisor VARCHAR(100),
CHANGE `Manager` manager VARCHAR(100),
CHANGE `Tenure Bucket` tenure_bucket VARCHAR(50),
CHANGE `Agent Shift` agent_shift VARCHAR(50),
CHANGE `CSAT Score` csat_score INT;

ALTER TABLE customer_support_db
ADD COLUMN issue_reported_at_fixed DATETIME;

SET SQL_SAFE_UPDATES=0;

UPDATE customer_support_db
SET issue_reported_at_fixed = STR_TO_DATE(`Issue_reported at`, '%d-%m-%Y %H:%i');

ALTER TABLE customer_support_data
ADD COLUMN order_date_time_fixed DATETIME;

UPDATE customer_support_data
SET order_date_time_fixed = STR_TO_DATE(order_date_time, '%d-%m-%Y %H:%i');



ALTER TABLE customer_support_db
ADD COLUMN order_date_time_fixed DATETIME;

UPDATE customer_support_db
SET order_date_time_fixed = STR_TO_DATE(order_date_time, '%d-%m-%Y %H:%i');

ALTER TABLE customer_support_db
DROP COLUMN order_date_time,
CHANGE order_date_time_fixed order_date_time DATETIME;


ALTER TABLE customer_support_db
ADD COLUMN issue_responded_fixed DATETIME;

UPDATE customer_support_db
SET issue_responded_fixed = STR_TO_DATE(issue_responded, '%d-%m-%Y %H:%i');

ALTER TABLE customer_support_db
DROP COLUMN issue_responded,
CHANGE issue_responded_fixed issue_responded DATETIME;


ALTER TABLE customer_support_db
DROP COLUMN survey_response_date_fixed;

ALTER TABLE customer_support_db
ADD COLUMN survey_response_date_fixed DATETIME;


DESCRIBE customer_support_db;

UPDATE customer_support_db
SET survey_response_date_fixed = STR_TO_DATE(`Survey_response_Date`, '%d-%b-%y');

ALTER TABLE customer_support_db
DROP COLUMN `Survey_response_Date`;

ALTER TABLE customer_support_db
CHANGE survey_response_date_fixed survey_response_date DATETIME;


SELECT * FROM customer_support_db LIMIT 10;

SELECT DISTINCT customer_city FROM customer_support_db;

SELECT COUNT(*) AS total_issues FROM customer_support_db;

SELECT agent_name, COUNT(*) AS  total_issues FROM customer_support_db
GROUP BY agent_name;

SELECT agent_name, COUNT(*) AS  total_issues FROM customer_support_db
GROUP BY agent_name HAVING COUNT(*) > 20;

SELECT * FROM customer_support_db WHERE csat_score <10;

SELECT * FROM customer_support_db
 WHERE YEAR(issue_reported_at_fixed)=2023;
 
SELECT agent_name, AVG(csat_score) AS  avg_csat FROM customer_support_db
GROUP BY agent_name
ORDER BY avg_csat DESC; 

SELECT product_category, COUNT(*) AS total_issues FROM customer_support_db
GROUP BY product_category;

SELECT * FROM customer_support_db WHERE agent_shift = "Night";

SELECT agent_name, AVG(connected_handling_time) AS connection_handling_time FROM customer_support_db
WHERE connected_handling_time IS NOT NULL GROUP BY agent_name;

SELECT agent_name, SUM(connected_handling_time) AS connected_handling_time FROM customer_support_db
GROUP BY agent_name ORDER BY connected_handling_time DESC LIMIT 1;

SELECT customer_city, AVG(csat_score) AS csat_score FROM customer_support_db
GROUP BY customer_city ORDER BY csat_score DESC LIMIT 3;

SELECT manager, COUNT(DISTINCT supervisor) AS total_supervisors
FROM customer_support_db GROUP BY manager;

SELECT  product_category, SUM(item_price) AS total_revenue FROM customer_support_db
GROUP BY product_category;

SELECT product_category,item_price FROM customer_support_db
 WHERE product_category IS NULL AND item_price IS NOT NULL;
 
 SELECT agent_name, AVG(connected_handling_time) AS avg_time
FROM customer_support_db
GROUP BY agent_name
HAVING AVG(connected_handling_time) > (
    SELECT AVG(connected_handling_time)
    FROM customer_support_db
);

SELECT order_id,
TIMESTAMPDIFF(MINUTE, issue_reported_at_fixed, issue_responded) AS response_delay_minutes
FROM customer_support_db;

SELECT MONTH(survey_response_date) AS month, COUNT(*) AS total_responses
FROM customer_support_db
GROUP BY MONTH(survey_response_date);

SELECT tenure_bucket, AVG(csat_score) AS avg_csat
FROM customer_support_db
GROUP BY tenure_bucket
ORDER BY avg_csat DESC;

WITH handling_cte AS (
    SELECT agent_name, AVG(connected_handling_time) AS avg_time
    FROM customer_support_db
    GROUP BY agent_name
)
SELECT * FROM handling_cte
WHERE avg_time > 10;

SELECT agent_name, AVG(csat_score) AS avg_csat,
ROW_NUMBER() OVER (ORDER BY AVG(csat_score) DESC) AS rank_no
FROM customer_support_db
GROUP BY agent_name;

WITH ranked_agents AS (
    SELECT tenure_bucket, agent_name, AVG(csat_score) AS avg_csat,
           ROW_NUMBER() OVER (PARTITION BY tenure_bucket ORDER BY AVG(csat_score) DESC) AS rank_no
    FROM customer_support_db
    GROUP BY tenure_bucket, agent_name
)
SELECT tenure_bucket, agent_name, avg_csat
FROM ranked_agents
WHERE rank_no = 1;

SELECT agent_name
FROM customer_support_db
GROUP BY agent_name
HAVING COUNT(DISTINCT customer_city) > 5;

CREATE INDEX idx_agent_issue_date
ON customer_support_db (agent_name, issue_reported_at_fixed);

SELECT agent_name,issue_reported_at_fixed FROM customer_support_db;

CREATE VIEW agent_performance_view AS
SELECT agent_name,
       COUNT(*) AS total_issues,
       AVG(csat_score) AS avg_csat,
       AVG(connected_handling_time) AS avg_handling_time
FROM customer_support_db
GROUP BY agent_name;

SELECT * FROM agent_performance_view;

DELIMITER //
CREATE PROCEDURE TopAgentsByCSAT()
BEGIN
    SELECT agent_name, AVG(csat_score) AS avg_csat
    FROM customer_support_db
    GROUP BY agent_name
    HAVING avg_csat > 4.5
    ORDER BY avg_csat DESC;
END //
DELIMITER ;

CALL TopAgentsByCSAT() ;

DELIMITER //
CREATE PROCEDURE AgentWorkload(IN shift_name VARCHAR(50))
BEGIN
    SELECT agent_name, COUNT(*) AS total_issues
    FROM customer_support_db
    WHERE agent_shift = shift_name
    GROUP BY agent_name
    ORDER BY total_issues DESC;
END //
DELIMITER ;

CALL AgentWorkload('Split') ;


WITH ranked_time AS (
    SELECT supervisor, agent_name,
           AVG(connected_handling_time) AS avg_time,
           ROW_NUMBER() OVER (PARTITION BY supervisor ORDER BY AVG(connected_handling_time)) AS rank_no
    FROM customer_support_db
    GROUP BY supervisor, agent_name
)
SELECT supervisor, agent_name, avg_time
FROM ranked_time
WHERE rank_no = 1;

CREATE VIEW delayed_responses AS
SELECT order_id, agent_name,
TIMESTAMPDIFF(MINUTE, issue_reported_at_fixed, issue_responded) AS response_delay_minutes
FROM customer_support_db
WHERE TIMESTAMPDIFF(MINUTE, issue_reported_at_fixed, issue_responded) > 60;

SELECT * FROM delayed_responses LIMIT 10,5;

SELECT * FROM customer_support_db;







