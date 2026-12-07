-- Checking the Count of rows after improting the files -

Select count(*) as rows_2009_2010 from dbo.[Year 2009-2010];

Select count(*) as rows_2009_2010 from dbo.[Year 2010-2011];

--Combine bOth years and convert types safely 

Select Invoice, Stockcode, Description , Quantity,
   COALESCE (
              TRY_CONVERT(datetime2, Invoicedate, 120),
              TRY_CONVERT(datetime2, Invoicedate, 105)
             ) as Invoicedate,

             TRY_CONVERT(decimal(10,2) ,Price) AS Price,
             Customer_ID, Country,'2009-2010' AS Sourcesheet
              INTO dbo.RetailCombined
             FROM dbo.[Year 2009-2010]
    UNION ALL

    Select Invoice, Stockcode, Description , Quantity,
   COALESCE (
              TRY_CONVERT(datetime2, Invoicedate, 120),
              TRY_CONVERT(datetime2, Invoicedate, 105)
             ) as Invoicedate,

             TRY_CONVERT(decimal(10,2) ,Price) AS Price,
             Customer_ID, Country,'2010-2011' AS Sourcesheet
             FROM dbo.[Year 2010-2011]




---- Confirm the converison worked cleanly 

Select COUNT(*) as total_count from dbo.RetailCombined;
Select COUNT(*) as Failed_Count from dbo.RetailCombined where Invoicedate is null;
Select COUNT(*) as FailedPrice_Count from dbo.RetailCombined where Price is null;

--Exploratory Data Analysis (EDA)
-- 1. Missing values for customer id
Select Count(*) as total_customerid from dbo.RetailCombined
Where Customer_ID is null;

-- 2. Negative or Zero Quanity
Select Count(*) as total_negativevalue from dbo.RetailCombined
Where Quantity <= 0;


-- 3. Missing Description
Select Count(*) as total_Descriptionvalue from dbo.RetailCombined
Where Description is null;

--4. Exact Dulicate Rows
Select Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country, Count(*) as Excatdupcount 
from dbo.RetailCombined
Group by Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
Having count(*) > 1;


-- Remove duplicates and produce the final table
With Deduped as (
        Select *,
            Row_number()over(
                 Partition by Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country
                 order by (Select null)
                 ) as Rownum
                  from dbo.RetailCombined
                )
                 Select Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country, Sourcesheet
                 INTO dbo.RetailCleaned
                 from deduped
                 Where Rownum =1;

---Checking the new table
Select * from dbo.RetailCleaned