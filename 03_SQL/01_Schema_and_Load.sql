USE Rskale_Customer_Analytics;
SELECT 'Clean_Customers' AS t, COUNT(*) AS n FROM Clean_Customers
UNION ALL SELECT 'Clean_Subscriptions', COUNT(*) FROM Clean_Subscriptions
UNION ALL SELECT 'Clean_Customer_Activity', COUNT(*) FROM Clean_Customer_Activity
UNION ALL SELECT 'Clean_Support_Tickets', COUNT(*) FROM Clean_Support_Tickets;

CREATE TABLE Dim_Customers (
    Customer_ID VARCHAR(10) PRIMARY KEY,
    Age INT NULL, City VARCHAR(50), Region VARCHAR(20),
    Signup_Date DATE NULL, Subscription_Plan VARCHAR(20),
    Customer_Segment VARCHAR(30), Customer_Status VARCHAR(20),
    Monthly_Fee DECIMAL(10,2) NULL, Acquisition_Channel VARCHAR(30),
    Preferred_Channel VARCHAR(30), Tenure_Months INT NULL
);
CREATE TABLE Fact_Subscriptions (
    Subscription_ID VARCHAR(12) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL REFERENCES Dim_Customers(Customer_ID),
    Plan_Name VARCHAR(20), Start_Date DATE NULL, End_Date DATE NULL,
    Billing_Cycle VARCHAR(20), Subscription_Fee DECIMAL(10,2) NULL,
    Renewal_Type VARCHAR(20), Subscription_Status VARCHAR(20)
);
CREATE TABLE Fact_Customer_Activity (
    Activity_ID VARCHAR(12) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL REFERENCES Dim_Customers(Customer_ID),
    Activity_Month DATE NULL, Login_Sessions INT NULL, Feature_Uses INT NULL,
    Usage_Minutes DECIMAL(10,1) NULL, Support_Tickets INT NULL,
    Usage_Channel VARCHAR(20)
);
CREATE TABLE Fact_Support_Tickets (
    Ticket_ID VARCHAR(12) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL REFERENCES Dim_Customers(Customer_ID),
    Opened_Date DATE NULL, Issue_Category VARCHAR(30), Priority VARCHAR(20),
    Resolved_Date DATE NULL, Contact_Channel VARCHAR(20), Ticket_Status VARCHAR(20),
    Satisfaction_Rating DECIMAL(3,1) NULL, Ticket_Resolution_Days INT NULL
);


INSERT INTO Dim_Customers
SELECT Customer_ID, TRY_CAST(Age AS INT), City, Region, TRY_CAST(Signup_Date AS DATE),
       Subscription_Plan, Customer_Segment, Customer_Status,
       TRY_CAST(Monthly_Fee AS DECIMAL(10,2)), Acquisition_Channel,
       Preferred_Channel, TRY_CAST(Tenure_Months AS INT)
FROM Clean_Customers;

INSERT INTO Fact_Subscriptions
SELECT Subscription_ID, Customer_ID, Plan_Name, TRY_CAST(Start_Date AS DATE),
       TRY_CAST(End_Date AS DATE), Billing_Cycle,
       TRY_CAST(Subscription_Fee AS DECIMAL(10,2)), Renewal_Type, Subscription_Status
FROM Clean_Subscriptions;

INSERT INTO Fact_Customer_Activity
SELECT Activity_ID, Customer_ID, TRY_CAST(Activity_Month AS DATE),
       TRY_CAST(Login_Sessions AS INT), TRY_CAST(Feature_Uses AS INT),
       TRY_CAST(Usage_Minutes AS DECIMAL(10,1)), TRY_CAST(Support_Tickets AS INT),
       Usage_Channel
FROM Clean_Customer_Activity;

INSERT INTO Fact_Support_Tickets
SELECT Ticket_ID, Customer_ID, TRY_CAST(Opened_Date AS DATE), Issue_Category, Priority,
       TRY_CAST(Resolved_Date AS DATE), Contact_Channel, Ticket_Status,
       TRY_CAST(Satisfaction_Rating AS DECIMAL(3,1)),
       TRY_CAST(Ticket_Resolution_Days AS INT)
FROM Clean_Support_Tickets;


SELECT 'Dim_Customers' AS table_name, COUNT(*) AS row_count FROM Dim_Customers
UNION ALL SELECT 'Fact_Subscriptions', COUNT(*) FROM Fact_Subscriptions
UNION ALL SELECT 'Fact_Customer_Activity', COUNT(*) FROM Fact_Customer_Activity
UNION ALL SELECT 'Fact_Support_Tickets', COUNT(*) FROM Fact_Support_Tickets;

SELECT 'Customers Age' AS chk,
       (SELECT COUNT(*) FROM Clean_Customers WHERE Age IS NULL) AS staging_nulls,
       (SELECT COUNT(*) FROM Dim_Customers WHERE Age IS NULL) AS final_nulls
UNION ALL SELECT 'Customers Signup_Date',
       (SELECT COUNT(*) FROM Clean_Customers WHERE Signup_Date IS NULL),
       (SELECT COUNT(*) FROM Dim_Customers WHERE Signup_Date IS NULL)
UNION ALL SELECT 'Subs End_Date',
       (SELECT COUNT(*) FROM Clean_Subscriptions WHERE End_Date IS NULL),
       (SELECT COUNT(*) FROM Fact_Subscriptions WHERE End_Date IS NULL)
UNION ALL SELECT 'Activity Usage_Minutes',
       (SELECT COUNT(*) FROM Clean_Customer_Activity WHERE Usage_Minutes IS NULL),
       (SELECT COUNT(*) FROM Fact_Customer_Activity WHERE Usage_Minutes IS NULL)
UNION ALL SELECT 'Tickets Rating',
       (SELECT COUNT(*) FROM Clean_Support_Tickets WHERE Satisfaction_Rating IS NULL),
       (SELECT COUNT(*) FROM Fact_Support_Tickets WHERE Satisfaction_Rating IS NULL);

DROP TABLE Clean_Customers;
DROP TABLE Clean_Subscriptions;
DROP TABLE Clean_Customer_Activity;
DROP TABLE Clean_Support_Tickets;

-- queries drafted with AI help; I ran, checked and can explain them.

