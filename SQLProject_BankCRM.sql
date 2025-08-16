CREATE DATABASE CRM_BANK;
USE CRM_BANK;
SHOW DATABASES;
Select * from bank_data;

-- 1.What is the distribution of account balance across different regions?
select Region, round(sum(Balance)) as Account_Balance from Bank_data
group by Region
order by Account_Balance desc;

-- 2.	Identify the top 5 customers with the highest Estimated Salary in the last quarter of the year. (SQL)
SELECT customerid, surname, estimatedsalary
FROM Bank_data
WHERE EXTRACT(QUARTER FROM Bank_DOJ) = 4
ORDER BY EstimatedSalary DESC
LIMIT 5;

-- 3.	Calculate the average number of products used by customers who have a credit card. (SQL)
SELECT  AVG(NumOfProducts) as AVG_NoOfProducts  FROM bank_data
where HasCrCard = "CreditCardHolder";

-- 4.	Determine the churn rate by gender for the most recent year in the dataset.
WITH CTE AS(
SELECT Gender,COUNT(customerId) AS 'Churn'
FROM bank_data 
WHERE Exited_Status='Exited' AND YEAR(Bank_DOJ)=(SELECT MAX(YEAR(Bank_DOJ))
FROM bank_data)
GROUP BY Gender
), totalCTE as
( SELECT Gender, COUNT(*) AS 'total'
	FROM bank_data
    GROUP BY Gender
)
SELECT a.Gender,ROUND(Churn/total,2)*100 AS `churn rate`
FROM CTE a
JOIN totalCTE b
ON a.Gender=b.Gender
GROUP BY a.gender;
    
-- 5.	Compare the average credit score of customers who have exited and those who remain. (SQL)
select Exited_Status, Round(AVG(CreditScore),2) as Avg_creditScore
from bank_data
group by Exited_Status;

-- 6.	Which gender has a higher average estimated salary, and how does it relate to the number of active accounts? (SQL)
Select gender,
ROUND(AVG(EstimatedSalary),2) as Higher_Estimated_Salary,
Count(*) as CountofActive_Accounts
from bank_data
Where IsActiveMember = "Active" 
group by gender
Order by Higher_Estimated_Salary DESC 
Limit 1;

-- 7.	Segment the customers based on their credit score and identify the segment with the highest exit rate. (SQL)
SELECT CASE 
WHEN CreditScore BETWEEN 300 AND 580 THEN 'Poor'
WHEN CreditScore BETWEEN 580 AND 670 THEN 'Fair'
WHEN CreditScore BETWEEN 670 AND 740 THEN 'Good'
WHEN CreditScore BETWEEN 740 AND 800 THEN 'Very Good'
ELSE 'Excellent' END AS CreditScoreRange,
COUNT(customerId) AS Exit_Rate_Customers
from bank_data
where Exited_status='Exited'
Group by CreditScoreRange
order by Exit_Rate_Customers DESC;

-- 8.	Find out which geographic region has the highest number of active customers with a tenure greater than 5 years. (SQL)
Select Region, count(customerId) as NoofActiveCustomers
from bank_data
where Tenure >5 AND IsActiveMember = "Active"
group by Region
order by NoofActiveCustomers DESC
limit 1;

-- 9.	What is the impact of having a credit card on customer churn, based on the available data?
Select HasCrCard,Count(CustomerID) as 'CustomerCount'
From bank_data
where Exited_Status='Exited'
Group by HasCrCard;

-- 10.	For customers who have exited, what is the most common number of products they had used?
Select NumOfProducts, Count(NumOfProducts) as 'count'
from bank_data
where Exited_Status = "Exited"
group by NumOfProducts
Order by Count DESC
limit 1;

-- 11.	Examine the trend of customer joining over time and identify any seasonal patterns (yearly or monthly). Prepare the data through SQL and then visualize it.
Select YEAR(Bank_DOJ) as "Years",Count(CustomerID) as Customers
From Bank_data
Where Exited_Status="Exited"
group by "Years"
Order by Customers desc;

-- 12.	Analyze the relationship between the number of products and the account balance for customers who have exited.
select NumOfProducts, Round(Sum(Balance),2) as Account_Bal
from Bank_data
where Exited_Status = "Exited"
group by NumOfProducts
order by Account_Bal DESC;

-- 13.	Identify any potential outliers in terms of balance among customers who have remained with the bank.
select Surname, Round(Sum(Balance),2) as Account_balance
from Bank_data
Where Exited_Status = "Retain"
group by Surname
order by Account_balance DESC;

-- 15.	Using SQL, write a query to find out the gender wise average income of male and female in each geography id. Also rank the gender according to the average value. (SQL)
With  Gender_Wise_Avg_Income as 
( Select 
Gender,
Region,
Round(Avg(estimatedSalary),2) as Average_Income,
RANK() OVER (PARTITION BY Region ORDER BY AVG(estimatedsalary) DESC) AS gender_rank
FROM Bank_data
group by Region, Gender
)
Select
Region,
Gender,
Average_Income,
gender_rank
from Gender_Wise_Avg_Income;
 
-- 16.	Using SQL, write a query to find out the average tenure of the people who have exited in each age bracket (18-30, 30-50, 50+).
SELECT CASE 
	WHEN Age BETWEEN 18 AND 30 THEN '18-30'
    WHEN Age BETWEEN 30 AND 50 THEN '30-50'
    ELSE '50+' END AS AGE_BRACKET,
    ROUND(AVG(Tenure),0) AVG_TENURE
From Bank_data 
WHERE Exited_Status ='Exited'
Group by AGE_BRACKET
ORDER BY AGE_BRACKET;

-- 19.	. Rank each bucket of credit score as per the number of customers who have churned the bank.
SELECT CASE 
WHEN CreditScore BETWEEN 300 AND 580 THEN 'Poor'
WHEN CreditScore BETWEEN 580 AND 670 THEN 'Fair'
WHEN CreditScore BETWEEN 670 AND 740 THEN 'Good'
WHEN CreditScore BETWEEN 740 AND 800 THEN 'Very Good'
ELSE 'Excellent' END AS CreditScore,
    COUNT(*) AS Churned_Customers,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS CreditScoreRank
FROM bank_data
GROUP BY CreditScore;

-- 20.	According to the age buckets find the number of customers who have a credit card. Also retrieve those buckets who have lesser than average number of credit cards per bucket.
WITH CreditCardCounts AS (
    SELECT CASE 
	WHEN Age BETWEEN 18 AND 30 THEN '18-30'
    WHEN Age BETWEEN 30 AND 50 THEN '30-50'
    ELSE '50+' END AS AGE_BUCKET,
	SUM(CASE WHEN HasCrCard = 'CreditCardHolder' THEN 1 ELSE 0 END) AS CreditCardCount
    FROM Bank_data
    GROUP BY AGE_BUCKET
)
SELECT 
    AGE_BUCKET,
    CreditCardCount
FROM CreditCardCounts
WHERE CreditCardCount < (SELECT AVG(CreditCardCount) 
    FROM CreditCardCounts);
    
-- 21.	Rank the Locations as per the number of people who have churned the bank and average balance of the learners.
WITH AverageBalance AS (
    SELECT 
        Region,
        COUNT(*) AS ChurnedCount,
        Round(AVG(Balance),2) AS AvgBalance
    FROM 
        Bank_data
    Where Exited_status='Exited'
    GROUP BY Region
)
SELECT
    Region,
    ChurnedCount,
    AvgBalance,
    RANK() OVER (ORDER BY ChurnedCount DESC, AvgBalance DESC) AS LocationRank
FROM AverageBalance;

-- 22.	As we can see that the “CustomerInfo” table has the CustomerID and Surname, now if we have to join it with a table where the primary key is also a combination of CustomerID and Surname, come up with a column where the format is “CustomerID_Surname”.
Select Concat(CustomerId,'_',Surname) as CustomerID_Surname
From Bank_data;

-- 25.	Write the query to get the customer ids, their last name and whether they are active or not for the customers whose surname  ends with “on”.
select CustomerId, Surname, IsActiveMember
from Bank_data
where surname like '%on';

-- 9.	Utilize SQL queries to segment customers based on demographics and account details.
-- Segment customers based on age groups:
SELECT CASE WHEN Age BETWEEN 18 AND 30 THEN '18-30'
    WHEN Age BETWEEN 30 AND 50 THEN '30-50'
    ELSE '50+' END AS AGE_BUCKET,
    COUNT(*) AS num_customers
FROM Bank_data
GROUP BY AGE_BUCKET
ORDER BY AGE_BUCKET;

-- Segment customers based on gender and geography:
SELECT Gender, Region, COUNT(*) AS num_customers
FROM Bank_data
GROUP BY Gender, Region
ORDER BY Region;

-- Segment customers based on geography and churn status:
SELECT Exited_Status, Region, COUNT(*) AS num_customers
FROM Bank_data
GROUP BY Exited_Status, Region
Order by Region;

-- Segment customers based on account details with Credit card Holder:
SELECT Exited_Status, HasCrCard, COUNT(*) AS num_customers, Round(sum(balance),2) as AccountBalance
FROM bank_data
GROUP BY Exited_Status, HasCrCard;

14.	In the “Bank_Churn” table how can you modify the name of “HasCrCard” column to “Has_creditcard”?
ALTER TABLE Bank_data
RENAME COLUMN HasCrCard TO Has_creditcard;