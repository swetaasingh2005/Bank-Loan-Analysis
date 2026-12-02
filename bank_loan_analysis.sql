CREATE DATABASE IF NOT EXISTS bank_loan;
USE bank_loan;

CREATE TABLE financial_loan (
  id BIGINT,
  address_state VARCHAR(5),
  application_type VARCHAR(30),
  emp_length VARCHAR(20),
  emp_title VARCHAR(150),
  grade VARCHAR(5),
  home_ownership VARCHAR(20),
  issue_date VARCHAR(15),
  last_credit_pull_date VARCHAR(15),
  last_payment_date VARCHAR(15),
  loan_status VARCHAR(20),
  next_payment_date VARCHAR(15),
  member_id BIGINT,
  purpose VARCHAR(40),
  sub_grade VARCHAR(5),
  term VARCHAR(15),
  verification_status VARCHAR(25),
  annual_income DECIMAL(12,2),
  dti DECIMAL(8,4),
  installment DECIMAL(10,2),
  int_rate DECIMAL(8,4),
  loan_amount INT,
  total_acc INT,
  total_payment INT
);

SET GLOBAL local_infile = 1;

   SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/financial_loan_data_excel.csv'
INTO TABLE financial_loan
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(id, address_state, application_type, emp_length, @emp_title, grade, home_ownership,
 issue_date, last_credit_pull_date, last_payment_date, loan_status, next_payment_date,
 member_id, purpose, sub_grade, term, verification_status, annual_income, dti,
 installment, int_rate, loan_amount, total_acc, total_payment)
SET emp_title = NULLIF(@emp_title, '');


SET SQL_SAFE_UPDATES = 0;

UPDATE financial_loan
SET issue_date = STR_TO_DATE(issue_date, '%d/%m/%Y'),
    last_credit_pull_date = STR_TO_DATE(last_credit_pull_date, '%d/%m/%Y'),
    last_payment_date = STR_TO_DATE(last_payment_date, '%d/%m/%Y'),
    next_payment_date = STR_TO_DATE(next_payment_date, '%d/%m/%Y');

ALTER TABLE financial_loan
  MODIFY issue_date DATE,
  MODIFY last_credit_pull_date DATE,
  MODIFY last_payment_date DATE,
  MODIFY next_payment_date DATE;

select * from financial_loan;
select count(*) from financial_loan;

-- total applications

select count(*) as Total_Application from financial_loan;



-- total funded amount
SELECT sum(loan_amount) as Total_funded_amount from financial_loan;

-- MTD Total Funded Amount

SELECT SUM(loan_amount) AS Total_Funded_Amount FROM financial_loan
WHERE MONTH(issue_date) = 12;


-- PMTD Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount FROM financial_loan
WHERE MONTH(issue_date) = 11;


-- Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Collected FROM financial_loan;

-- MTD Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Collected FROM financial_loan
WHERE MONTH(issue_date) = 12;

-- PMTD Total Amount Received

SELECT SUM(total_payment) AS Total_Amount_Collected FROM financial_loan
WHERE MONTH(issue_date) = 11;

-- Average Interest rate

select round(avg(int_rate)*100 , 2) as Average_Interest_Rate from financial_loan;

-- MTD Average Interest rate
select round(avg(int_rate)*100 , 2) as MTD_Average_Interest_Rate from financial_loan 
where month(issue_date)=12;

-- PMTD Average Interest rate
select round(avg(int_rate)*100 , 2) as PMTD_Average_Interest_Rate from financial_loan 
where month(issue_date)=11;


-- Avg DTI
SELECT AVG(dti)*100 AS Avg_DTI FROM financial_loan;

-- MTD Avg DTI
SELECT AVG(dti)*100 AS MTD_Avg_DTI FROM financial_loan
where month(issue_date)=12;

-- PMTD Avg DTI
SELECT AVG(dti)*100 AS PMTD_Avg_DTI FROM financial_loan
where month(issue_date)=11;

-- Good Loan Percentage
SELECT
    (COUNT(CASE WHEN loan_status = 'Fully Paid' OR loan_status = 'Current' THEN id END) * 100.0) / 
	COUNT(id) AS Good_Loan_Percentage
FROM financial_loan;

-- Good Loan Applications
SELECT COUNT(id) AS Good_Loan_Applications FROM financial_loan
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current';

-- Good Loan Funded Amount
SELECT SUM(loan_amount) AS Good_Loan_Funded_amount FROM financial_loan
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current';

-- Good Loan Amount Received
SELECT SUM(total_payment) AS Good_Loan_amount_received FROM financial_loan
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current';

-- BAD LOAN ISSUED
-- Bad Loan Percentage
SELECT
    (COUNT(CASE WHEN loan_status = 'Charged Off' THEN id END) * 100.0) / 
	COUNT(id) AS Bad_Loan_Percentage
FROM financial_loan;

-- Bad Loan Applications
SELECT COUNT(id) AS Bad_Loan_Applications FROM financial_loan
WHERE loan_status = 'Charged Off';

-- Bad Loan Funded Amount
SELECT SUM(loan_amount) AS Bad_Loan_Funded_amount FROM financial_loan
WHERE loan_status = 'Charged Off';

-- Bad Loan Amount Received
SELECT SUM(total_payment) AS Bad_Loan_amount_received FROM financial_loan
WHERE loan_status = 'Charged Off';


-- LOAN STATUS
	SELECT
        loan_status,
        COUNT(id) AS LoanCount,
        SUM(total_payment) AS Total_Amount_Received,
        SUM(loan_amount) AS Total_Funded_Amount,
        AVG(int_rate * 100) AS Interest_Rate,
        AVG(dti * 100) AS DTI
    FROM
        financial_loan
    GROUP BY
        loan_status;
        

SELECT 
	loan_status, 
	SUM(total_payment) AS MTD_Total_Amount_Received, 
	SUM(loan_amount) AS MTD_Total_Funded_Amount 
FROM financial_loan
WHERE MONTH(issue_date) = 12 
GROUP BY loan_status;


-- MONTH
SELECT 
	MONTH(issue_date) AS Month_Munber, 
	monthname( issue_date) AS Month_name, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY MONTH(issue_date), monthname(issue_date)
ORDER BY MONTH(issue_date);


-- STATE
SELECT 
	address_state AS State, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY address_state
ORDER BY address_state;

-- TERM
SELECT 
	term AS Term, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY term
ORDER BY term;

-- EMPLOYEE LENGTH
SELECT 
	emp_length AS Employee_Length, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY emp_length
ORDER BY emp_length;

-- PURPOSE
SELECT 
	purpose AS PURPOSE, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY purpose
ORDER BY purpose;

-- HOME OWNERSHIP
SELECT 
	home_ownership AS Home_Ownership, 
	COUNT(id) AS Total_Loan_Applications,
	SUM(loan_amount) AS Total_Funded_Amount,
	SUM(total_payment) AS Total_Amount_Received
FROM financial_loan
GROUP BY home_ownership
ORDER BY home_ownership;















