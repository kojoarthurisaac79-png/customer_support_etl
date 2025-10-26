 Customer Support Data — SQL Project

 Database: customer_support_db

 Table: customer_support_data



 Overview

This project analyzes customer support operations — focusing on response times, agent performance, and customer satisfaction.
The dataset was cleaned, transformed, and analyzed in MySQL using both beginner and advanced SQL concepts.



 Dataset Summary

Key columns include:
	•	unique_id – Ticket identifier
	•	channel_name – Support channel (Chat, Email, Call)
	•	issue_reported_at, issue_responded, survey_response_date – Time-based columns
	•	agent_name, supervisor, manager – Agent hierarchy
	•	connected_handling_time, item_price, csat_score – Key performance indicators

Some fields contained NULLs, which were handled with replacements or filtered when analyzing.



 SQL Concepts Applied
	•	Basic queries, filtering, and sorting
	•	Aggregation and grouping
	•	Subqueries and joins
	•	CTEs and window functions for advanced analysis
	•	Views, indexes, and stored procedures for optimization and automation



 Insights
	•	Agents in longer tenure buckets often achieved higher CSAT scores
	•	Morning shifts showed faster handling times
	•	Email was the most used customer channel
	•	Response delays directly impacted customer satisfaction



 Tools

MySQL, Python (Pandas) for data prep, and GitHub for documentation.



 Key Takeaways
	•	Practical experience in data cleaning, SQL optimization, and real-world dataset analysis
	•	Demonstrated ability to translate business operations into structured insights