/* 
  Customer Profile Analysis
  Author: Ari 
  Objective: Create descriptive statistics and cross-segment views 
  to help a bank understand who their customers are (demographics, 
  engagement, risk, and value dimensions). 
  Dataset: customer_churn (https://www.kaggle.com/datasets/radheshyamkollipara/bank-customer-churn/data)
  Next phase: Customer churn analysis. 
*/

-- Display dataset
select *
from customer_churn;

-- Total Number of customers
select count(*) as TotalCustomers
from customer_churn;

-- Determine if any missing/NULL data values for relevant columns
select *
from customer_churn
where CustomerId is null 
or Surname is null
or CreditScore is null
or Geography is null
or Gender is null
or Age is null
or Tenure is null
or Balance is null
or NumOfProducts is null
or IsActiveMember is null
or EstimatedSalary is null;

/* ============================================================
   I. Customer Demographics (Country, Gender, Age, Balance, 
   Salary, CreditScore, Tenure, Member Status)
   ============================================================ */
   
-- Distribution of customers by country
select Geography, 
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by Geography
order by TotalCustomerPercentage desc;
/* Note: For CustomerPercentage, we could have also done the subquery:
round((count(*) / (select count(*) from customer_churn))*100, 1) as TotalCustomerPercentage */

-- Distribution of gender
select Gender,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by Gender
order by TotalCustomerPercentage desc;

-- Age Stats: Min, Max, Avg
select min(Age) as MinimumAge,
max(Age) as MaximumAge,
round(avg(Age)) as AverageAge
from customer_churn;

-- Distribution of Age: Count and overall percentage of each group
select 
case when Age < 20 then 'Teenager (18-19 Years)' 
	 when Age < 40 then 'Adult (20-39 Years)' 
     when Age < 60 then 'Middle Age (40-59 Years)' 
     when Age >= 60 then 'Senior (60+ Years)'
end as AgeGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by AgeGroups
order by TotalCustomerPercentage desc;

-- Balance Stats
select min(Balance) as MinBalance,
round(max(Balance)) as MaxBalance,
round(avg(Balance)) as AvgBalance
from customer_churn;

-- Distribution of Balances: 0-50k, 50k-100k, 100k-150k, 150k+
select
case when Balance < 50000 then 'Low ($0-$50K)'
	 when Balance < 100000 then 'Medium ($50K-$100K)'
     when Balance < 150000 then 'High ($100K-$150K)'
     else 'Very High ($150K+)'
end as BalanceGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by BalanceGroups
order by TotalCustomerPercentage desc;

-- Salary Stats: Min, Max, Avg
select round(min(EstimatedSalary)) as MinSalary,
round(max(EstimatedSalary)) as MaxSalary,
round(avg(EstimatedSalary)) as AvgSalary
from customer_churn;

-- Salary Distribution: 
select 
case when EstimatedSalary < 50000 then 'Low Income ($0-$50K)'
	 when EstimatedSalary < 100000 then 'Moderate Income ($50K-$100K)'
     when EstimatedSalary < 150000 then 'Comfortable Income ($100K-$150K)'
     else 'High Net-Worth ($150K+)'
end as Salary,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))* 100, 1) as TotalCustomerPercentage 
from customer_churn
group by Salary
order by TotalCustomerPercentage desc;


-- Credit Score stats
select min(CreditScore) as MinCreditScore,
round(max(CreditScore)) as MaxCreditScore,
round(avg(CreditScore)) as AvgCreditScore
from customer_churn;

-- Credit Score Distribution: 350-450, 451-550, 551-650, 651-750, 751+
select
case when CreditScore < 500 then 'Poor (350-499)'
	 when CreditScore < 650 then 'Fair (500-649)'
     when CreditScore < 750 then 'Good (650-749)'
     else 'Excellent (750+)'
end as CreditScoreGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by CreditScoreGroups
order by TotalCustomerPercentage desc;

-- Tenure basic stats
select min(tenure) as MinTenure_Years,
max(tenure) as MaxTenure_Years,
round(avg(tenure)) as AvgTenure_Years
from customer_churn;

-- Tenure Distribution: Short term (0-3), Medium term (4-7), Long Term (8-10)
select 
case when Tenure < 4 then 'Short Term (0-3 Years)'
	 when Tenure < 8 then 'Medium Term (4-7 Years)'
     else 'Long Term (8-10 Years)'
end as TenureGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by TenureGroups
order by TotalCustomerPercentage desc;

-- Number of Products held basics stats
select min(NumOfProducts) as MinProducts,
max(NumOfProducts) as MaxProducts,
round(avg(NumOfProducts)) as AvgProducts
from customer_churn;

-- Number of Products held distribution
select NumOfProducts, 
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by NumOfProducts
order by TotalCustomerPercentage desc;

-- Active vs inactive members count along with balance and creditscore
select 
case when IsActiveMember = 1 then 'Yes' else 'No' end as IsActiveMember, 
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage,
round(avg(Balance),2) as AvgBalance,
round(avg(CreditScore)) as AvgCreditScore
from customer_churn
group by IsActiveMember;

/* ============================================================
   II. Cross-Segment Analysis:
	1. Demographics: Age x Gender, Age x Geography 
	2. Engagement: Products x Tenure, Gender x Products
	3. Risk: Credit Score x Geography, Age x Credit Score, Salary x Credit Score
	4. Value: Balance x Geography, Active Status x Balance, Salary x Balance
   ============================================================ */

-- 1. Demographics
-- Age x Gender
select Gender,
case when Age < 20 then 'Teenager (18-19 Years)' 
	 when Age < 40 then 'Adult (20-39 Years)' 
     when Age < 60 then 'Middle Age (40-59 Years)' 
     when Age >= 60 then 'Senior (60+ Years)'
end as AgeGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by Gender)))* 100, 2) as PercentOfGender,
round((count(*) / (sum(count(*)) over()))*100, 2) as TotalCustomerPercentage
from customer_churn
group by Gender, AgeGroups
order by Gender, field(AgeGroups, 'Teenager (18-19 Years)', 'Adult (20-39 Years)', 'Middle Age (40-59 Years)', 'Senior (60+ Years)');

-- Age x Geography
select Geography,
case when Age < 20 then 'Teenager (18-19 Years)' 
	 when Age < 40 then 'Adult (20-39 Years)' 
     when Age < 60 then 'Middle Age (40-59 Years)' 
     when Age >= 60 then 'Senior (60+ Years)'
end as AgeGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by Geography)))* 100, 2) as PercentOfGeography,
round((count(*) / (sum(count(*)) over()))*100, 2) as TotalCustomerPercentage
from customer_churn
group by Geography, AgeGroups
order by Geography, field(AgeGroups, 'Teenager (18-19 Years)', 'Adult (20-39 Years)', 'Middle Age (40-59 Years)', 'Senior (60+ Years)');

-- 2. Engagement
-- Products x Tenure
select 
NumOfProducts,
case when Tenure < 4 then 'Short Term (0-3 Years)'
	 when Tenure < 8 then 'Medium Term (4-7 Years)'
     else 'Long Term (8-10 Years)'
end as TenureGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by NumOfProducts)))*100, 2) as PercentOfProducts,
round((count(*) / (sum(count(*)) over()))*100, 2) as TotalCustomerPercentage
from customer_churn
group by NumOfProducts, TenureGroups
order by NumOfProducts, field(TenureGroups, 'Short Term (0-3 Years)', 'Medium Term (4-7 Years)', 'Long Term (8-10 Years)');

-- Gender x Products 
select NumOfProducts, Gender,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by NumOfProducts)))*100, 2) as PercentOfProducts,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by NumOfProducts, Gender
order by NumOfProducts, PercentOfProducts desc;

-- 3. Risk
-- Credit Score x Geography 
select Geography,
case when CreditScore < 500 then 'Poor (350-499)'
	 when CreditScore < 650 then 'Fair (500-649)'
     when CreditScore < 750 then 'Good (650-749)'
     else 'Excellent (750+)'
end as CreditScoreGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by Geography)))*100, 2) as PercentOfGeography,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by Geography, CreditScoreGroups
order by Geography, field(CreditScoreGroups, 'Poor (350-499)', 'Fair (500-649)', 'Good (650-749)', 'Excellent (750+)');

-- Age x Credit Score
with base as (
select case when Age < 20 then 'Teenager (18-19 Years)' 
	 when Age < 40 then 'Adult (20-39 Years)' 
     when Age < 60 then 'Middle Age (40-59 Years)' 
     when Age >= 60 then 'Senior (60+ Years)'
end as AgeGroups,
case when CreditScore < 500 then 'Poor (350-499)'
	 when CreditScore < 650 then 'Fair (500-649)'
     when CreditScore < 750 then 'Good (650-749)'
     else 'Excellent (750+)'
end as CreditScoreGroups
from customer_churn)
select AgeGroups,
CreditScoreGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by AgeGroups)))*100, 2) as PercentageOfAgeGroup,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from base
group by AgeGroups, CreditScoreGroups
order by field(AgeGroups,'Teenager (18-19 Years)','Adult (20-39 Years)','Middle Age (40-59 Years)','Senior (60+ Years)'), 
field(CreditScoreGroups, 'Poor (350-499)', 'Fair (500-649)', 'Good (650-749)', 'Excellent (750+)');

-- Salary x Credit Score
with base as (
select 
case when EstimatedSalary < 50000 then 'Low Income ($0-$50K)'
	 when EstimatedSalary < 100000 then 'Moderate Income ($50K-$100K)'
     when EstimatedSalary < 150000 then 'Comfortable Income ($100K-$150K)'
     else 'High Net-Worth ($150K+)'
end as Salary,
case when CreditScore < 500 then 'Poor (350-499)'
	 when CreditScore < 650 then 'Fair (500-649)'
     when CreditScore < 750 then 'Good (650-749)'
     else 'Excellent (750+)'
end as CreditScoreGroups
from customer_churn)
select
CreditScoreGroups,
Salary,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by CreditScoreGroups)))*100, 2) as PercentOfCreditScoreGroups,
round((count(*) / (sum(count(*)) over()))*100, 2) as TotalCustomerPercentage
from base
group by CreditScoreGroups, Salary
order by field(CreditScoreGroups, 'Poor (350-499)', 'Fair (500-649)', 'Good (650-749)', 'Excellent (750+)'), 
field(Salary, 'Low Income ($0-$50K)', 'Moderate Income ($50K-$100K)', 'Comfortable Income ($100K-$150K)', 'High Net-Worth ($150K+)');

-- 4. Value
-- Balance x Geography 
select Geography,
case when Balance < 50000 then 'Low ($0-$50K)'
	 when Balance < 100000 then 'Medium ($50K-$100K)'
     when Balance < 150000 then 'High ($100K-$150K)'
     else 'Very High ($150K+)'
end as BalanceGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by Geography)))*100, 2) as PercentOfGeography,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from customer_churn
group by Geography, BalanceGroups
order by Geography, field(BalanceGroups, 'Low ($0-$50K)', 'Medium ($50K-$100K)', 'High ($100K-$150K)', 'Very High ($150K+)');

-- Active Status x Balance
with base as(
select 
case when IsActiveMember = 1 then 'Yes' else 'No' end as IsActiveMember,
case when Balance < 50000 then 'Low ($0-$50K)'
	 when Balance < 100000 then 'Medium ($50K-$100K)'
     when Balance < 150000 then 'High ($100K-$150K)'
     else 'Very High ($150K+)'
end as BalanceGroups
from customer_churn)
select IsActiveMember,
BalanceGroups,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by IsActiveMember)))*100, 2) as PercentOfActiveStatus,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from base
group by IsActiveMember, BalanceGroups
order by IsActiveMember desc, field(BalanceGroups, 'Low ($0-$50K)', 'Medium ($50K-$100K)', 'High ($100K-$150K)', 'Very High ($150K+)');

-- Salary x Balance
with base as (
select 
case when EstimatedSalary < 50000 then 'Low Income ($0-$50K)'
	 when EstimatedSalary < 100000 then 'Moderate Income ($50K-$100K)'
     when EstimatedSalary < 150000 then 'Comfortable Income ($100K-$150K)'
     else 'High Net-Worth ($150K+)'
end as Salary,
case when Balance < 50000 then 'Low ($0-$50K)'
	 when Balance < 100000 then 'Medium ($50K-$100K)'
     when Balance < 150000 then 'High ($100K-$150K)'
     else 'Very High ($150K+)'
end as BalanceGroups
from customer_churn)
select BalanceGroups,
Salary,
count(*) as CustomerCount,
round((count(*) / (sum(count(*)) over(partition by BalanceGroups)))*100, 2) as PercentOfBalanceGroups,
round((count(*) / (sum(count(*)) over()))*100, 1) as TotalCustomerPercentage
from base
group by BalanceGroups, Salary
order by field(BalanceGroups, 'Low ($0-$50K)', 'Medium ($50K-$100K)', 'High ($100K-$150K)', 'Very High ($150K+)'),
field(Salary, 'Low Income ($0-$50K)', 'Moderate Income ($50K-$100K)', 'Comfortable Income ($100K-$150K)', 'High Net-Worth ($150K+)');

/* ============================================================
   3. Capstone Insights (High-Value Customers)
   ============================================================ */

-- High Value Customers: Active, High Balance, Excellent Credit
select 
count(*) as HighValueCustomers,
round((count(*) / (select count(*) from customer_churn))*100, 2) as PercentofTotal,
round(avg(Age), 1) as AvgAge,
round(avg(EstimatedSalary)) as AvgSalary
from customer_churn
where IsActiveMember = 1
and Balance >= 150000
and CreditScore >= 750;