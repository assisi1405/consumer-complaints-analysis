/* =========================================================================
   CONSUMER COMPLAINTS ANALYSIS
   Dataset: CFPB Consumer Complaints (2017-2023, ~62.5K complaints)
   Tool: PostgreSQL
   ========================================================================= */


/* -------------------------------------------------------------------------
   Q1. Do consumer complaints show any seasonal pattern?
   (Restricted to full calendar years 2018-2022 to avoid partial-year bias
    from 2017 and 2023.)
   ------------------------------------------------------------------------- */
SELECT
    EXTRACT(MONTH FROM date_received) AS month_num,
    TO_CHAR(date_received, 'Month')   AS month_name,
    COUNT(*)                          AS complaint_count
FROM consumer_complaints
WHERE EXTRACT(YEAR FROM date_received) BETWEEN 2018 AND 2022
GROUP BY 1, 2
ORDER BY 1;


/* -------------------------------------------------------------------------
   Q2. Which products generate the most complaints, and what are their
       most common issues?
   ------------------------------------------------------------------------- */
-- 2a. Complaint volume by product
SELECT
    product,
    COUNT(*) AS complaint_count
FROM consumer_complaints
GROUP BY 1
ORDER BY 2 DESC;

-- 2b. Top issues for the #1 product (Checking or savings account)
SELECT
    issue,
    COUNT(*) AS complaint_count
FROM consumer_complaints
WHERE product = 'Checking or savings account'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;


/* -------------------------------------------------------------------------
   Q3. How are complaints typically resolved?
   ------------------------------------------------------------------------- */
SELECT
    company_response_to_consumer,
    COUNT(*) AS complaint_count,
    ROUND(COUNT(*)::NUMERIC / SUM(COUNT(*)) OVER () * 100, 2) AS pct_of_total
FROM consumer_complaints
GROUP BY 1
ORDER BY 2 DESC;


/* -------------------------------------------------------------------------
   Q4. What can be learned from complaints with untimely responses?
   ------------------------------------------------------------------------- */
-- 4a. Untimely response rate by product
SELECT
    product,
    COUNT(*)                                                        AS total_complaints,
    SUM(CASE WHEN timely_response = 'No' THEN 1 ELSE 0 END)         AS untimely_count,
    ROUND(
        SUM(CASE WHEN timely_response = 'No' THEN 1 ELSE 0 END)::NUMERIC
        / COUNT(*) * 100, 2
    ) AS untimely_pct
FROM consumer_complaints
WHERE timely_response IS NOT NULL
GROUP BY 1
ORDER BY untimely_pct DESC;

-- 4b. Do untimely complaints result in different outcomes (e.g. more
--     monetary relief, as if companies "pay to make it go away" after
--     missing the deadline)?
SELECT
    CASE WHEN timely_response = 'No' THEN 'Untimely' ELSE 'Timely' END AS response_group,
    COUNT(*) AS total_complaints,
    ROUND(
        SUM(CASE WHEN company_response_to_consumer = 'Closed with monetary relief'
            THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) * 100, 2
    ) AS pct_closed_with_monetary_relief
FROM consumer_complaints
WHERE timely_response IS NOT NULL
GROUP BY 1;

-- 4c. Which submission channel has the most untimely responses?
SELECT
    submitted_via,
    COUNT(*) AS untimely_count
FROM consumer_complaints
WHERE timely_response = 'No'
GROUP BY 1
ORDER BY 2 DESC;
