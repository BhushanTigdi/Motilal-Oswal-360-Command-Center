USE MotilalOswal360_DB;
GO

SELECT 'employee_incentives' AS Table_Name, COUNT(*) AS Total_Rows FROM dbo.employee_incentives
UNION ALL
SELECT 'marketing_roi', COUNT(*) FROM dbo.marketing_roi
UNION ALL
SELECT 'monthly_expenses', COUNT(*) FROM dbo.monthly_expenses
UNION ALL
SELECT 'sales_revenue', COUNT(*) FROM dbo.sales_revenue
UNION ALL
SELECT 'stock_market_motilalofs', COUNT(*) FROM dbo.stock_market_motilalofs
UNION ALL
SELECT 'hr_payroll', COUNT(*) FROM dbo.hr_payroll;
GO
CREATE OR ALTER VIEW dbo.vw_Executive_Monthly_PnL AS
WITH Rev AS (
    SELECT [Month], SUM(Revenue_INR) AS Total_Revenue, SUM(New_Demat_Accounts) AS Total_New_Demat
    FROM dbo.sales_revenue GROUP BY [Month]
),
Pay AS (
    SELECT [Month], SUM(Gross_Salary_INR) AS Total_Payroll_Gross, SUM(PF_12pct_INR) AS Total_PF_Contribution
    FROM dbo.hr_payroll GROUP BY [Month]
),
Inc AS (
    SELECT [Month], SUM(Incentive_Earned_INR) AS Total_Incentives
    FROM dbo.employee_incentives GROUP BY [Month]
),
Exp AS (
    SELECT [Month], SUM(Expense_Amount_INR) AS Total_OpEx
    FROM dbo.monthly_expenses GROUP BY [Month]
),
Mkt AS (
    SELECT [Month], SUM(Marketing_Spend_INR) AS Total_Marketing_Spend, SUM(Converted_Clients) AS Total_Converted_Clients
    FROM dbo.marketing_roi GROUP BY [Month]
),
Stk AS (
    SELECT [Month], ROUND(AVG([Close]), 2) AS Avg_Stock_Close_Price
    FROM dbo.stock_market_motilalofs GROUP BY [Month]
)
SELECT 
    r.[Month],
    r.Total_Revenue,
    r.Total_New_Demat,
    p.Total_Payroll_Gross,
    p.Total_PF_Contribution,
    i.Total_Incentives,
    e.Total_OpEx,
    m.Total_Marketing_Spend,
    m.Total_Converted_Clients,
    (p.Total_Payroll_Gross + i.Total_Incentives + e.Total_OpEx + m.Total_Marketing_Spend) AS Total_Cost,
    (r.Total_Revenue - (p.Total_Payroll_Gross + i.Total_Incentives + e.Total_OpEx + m.Total_Marketing_Spend)) AS Net_Profit_INR,
    ROUND(
        (CAST(r.Total_Revenue - (p.Total_Payroll_Gross + i.Total_Incentives + e.Total_OpEx + m.Total_Marketing_Spend) AS FLOAT) 
        / NULLIF(r.Total_Revenue, 0)) * 100, 2
    ) AS Net_Margin_Pct,
    s.Avg_Stock_Close_Price
FROM Rev r
LEFT JOIN Pay p ON r.[Month] = p.[Month]
LEFT JOIN Inc i ON r.[Month] = i.[Month]
LEFT JOIN Exp e ON r.[Month] = e.[Month]
LEFT JOIN Mkt m ON r.[Month] = m.[Month]
LEFT JOIN Stk s ON r.[Month] = s.[Month];
GO
CREATE OR ALTER VIEW dbo.vw_Branch_Performance_360 AS
WITH Branch_Rev AS (
    SELECT [Month], Branch, SUM(Revenue_INR) AS Branch_Revenue, SUM(New_Demat_Accounts) AS New_Demat
    FROM dbo.sales_revenue GROUP BY [Month], Branch
),
Branch_Exp AS (
    SELECT [Month], Branch, SUM(Expense_Amount_INR) AS Branch_OpEx
    FROM dbo.monthly_expenses GROUP BY [Month], Branch
),
Branch_Pay AS (
    SELECT [Month], Branch, SUM(Gross_Salary_INR) AS Branch_Payroll
    FROM dbo.hr_payroll GROUP BY [Month], Branch
)
SELECT 
    r.[Month],
    r.Branch,
    r.Branch_Revenue,
    r.New_Demat,
    p.Branch_Payroll,
    e.Branch_OpEx,
    (r.Branch_Revenue - (p.Branch_Payroll + e.Branch_OpEx)) AS Branch_Operating_Profit
FROM Branch_Rev r
LEFT JOIN Branch_Pay p ON r.[Month] = p.[Month] AND r.Branch = p.Branch
LEFT JOIN Branch_Exp e ON r.[Month] = e.[Month] AND r.Branch = e.Branch;
GO
CREATE OR ALTER VIEW dbo.vw_Sales_RM_Leaderboard AS
SELECT 
    Employee_ID,
    Employee_Name,
    Department,
    Branch,
    SUM(Target_Revenue_INR) AS Total_Target_INR,
    SUM(Achieved_Revenue_INR) AS Total_Achieved_INR,
    ROUND((CAST(SUM(Achieved_Revenue_INR) AS FLOAT) / NULLIF(SUM(Target_Revenue_INR), 0)) * 100, 2) AS Overall_Achievement_Pct,
    SUM(Incentive_Earned_INR) AS Total_Incentive_INR
FROM dbo.employee_incentives
GROUP BY Employee_ID, Employee_Name, Department, Branch;
GO
SELECT TOP 5 * FROM dbo.vw_Executive_Monthly_PnL ORDER BY [Month];
SELECT TOP 5 * FROM dbo.vw_Branch_Performance_360 ORDER BY [Month], Branch;
SELECT TOP 5 * FROM dbo.vw_Sales_RM_Leaderboard ORDER BY Total_Achieved_INR DESC;