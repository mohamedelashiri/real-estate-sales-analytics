use Namaa_RealEstate;

--select * into stg.sales from raw.sales;

select count(*) from stg.sales;
select count(*) from raw.sales;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema ='stg' and table_name ='sales'
order by ordinal_position;


--Profiling

select
    count(*) as Total_Rows,
    sum(case when Sale_ID is null then 1 else 0 end) as Null_Sale_ID,
    sum(case when Property_ID is null then 1 else 0 end) as Null_Property_ID,
    sum(case when Customer_ID is null then 1 else 0 end) as Null_Customer_ID,
    sum(case when Agent_ID is null then 1 else 0 end) as Null_Agent_ID,
    sum(case when Sale_Date is null then 1 else 0 end) as Null_Sale_Date,
    sum(case when Sale_Price is null then 1 else 0 end) as Null_Sale_Price,
    sum(case when Payment_Method is null then 1 else 0 end) as Null_Payment_Method,
    sum(case when Commission is null then 1 else 0 end) as Null_Commission,
    sum(case when Sale_Status is null then 1 else 0 end) as Null_Sale_Status
from stg.sales;

select Sale_Status, count(*) from stg.sales where Payment_Method is null group by Sale_Status;

--Sale_ID

select Sale_ID,count(*) as row_count
from stg.sales
group by Sale_ID
having count(*) >1;

with duplicates as 
( 
    select * , row_number() over (partition by Sale_ID,Property_ID,Customer_ID,Agent_ID,
                                  Sale_Date,Sale_Price,Payment_Method,Commission,Sale_Status
                                  order by (select null)) as rn
    from stg.sales
)
select count(*) as Exact_duplicates 
from duplicates
where rn >1;


with duplicates as 
( 
    select * , row_number() over (partition by Sale_ID,Property_ID,Customer_ID,Agent_ID,
                                  Sale_Date,Sale_Price,Payment_Method,Commission,Sale_Status
                                  order by (select null)) as rn
    from stg.sales
)
select *,case when rn = 1 then 'Keep' else 'Delete' end as action 
from duplicates
where rn >1;


with duplicates as 
( 
    select * , row_number() over (partition by Sale_ID,Property_ID,Customer_ID,Agent_ID,
                                  Sale_Date,Sale_Price,Payment_Method,Commission,Sale_Status
                                  order by (select null)) as rn
    from stg.sales
)
delete from duplicates
where rn >1;

select Sale_ID,count(*) as row_count
from stg.sales
group by Sale_ID
having count(*) >1;


--Property_ID

select count(*) as invalid_Property_ids
from stg.sales s
left join stg.properties p
 on s.Property_ID = p.Property_ID
where p.Property_ID is null;

--Customer_ID

select count(*) as invalid_Customers_ids
from stg.sales s
left join stg.customers c
 on s.Customer_ID = c.Customer_ID
where c.Customer_ID is null;

select count(*) as Found_In_RAW
from stg.sales s
inner join raw.customers c
    on s.Customer_ID = c.Customer_ID
where not exists (select 1 from stg.customers sc where sc.Customer_ID = s.Customer_ID);


--Agent_ID

select count(*) as invalid_Agents_ids
from stg.sales s
left join stg.agents a
 on s.Agent_ID = a.Agent_ID
where a.Agent_ID is null;


--Sale_Date

select case 
			 when Sale_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Sale_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Sale_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end as date_formats,
	   count(*) as row_count
from stg.sales
group by case 
			 when Sale_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Sale_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Sale_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end
order by row_count desc;

select case 
            when try_convert(int, left(Sale_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Sale_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end as date_type,
        count(*) as row_count
from stg.sales
where Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
group by case 
            when try_convert(int, left(Sale_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Sale_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end;


with classified_dates as (
    select
        Sale_Date,
        case
            when Sale_Date like
                 '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when Sale_Date like
                 '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when Sale_Date like
                 '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when Sale_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Sale_Date, 2)) between 13 and 31
                 and try_convert(int, substring(Sale_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Sale_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Sale_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Sale_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when Sale_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Sale_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Sale_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Sale_Date like
                 '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Sale_Date, 2)) between 1 and 31
                 and try_convert(int, substring(Sale_Date, 4, 2)) between 1 and 12
                then 'DD-MM-YYYY'

            else 'Other'
        end as Format_Pattern
    from stg.sales
)
select
    Format_Pattern,
    count(*) as row_count
from classified_dates
group by Format_Pattern
order by row_count desc;



update stg.sales
set Sale_Date =
    case
        when Sale_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then convert(varchar(10), try_convert(date, Sale_Date, 106), 23)

        when Sale_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Sale_Date, 23), 23)

        when Sale_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Sale_Date, 111), 23)

        when Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Sale_Date, 2)) between 13 and 31
            and try_convert(int, substring(Sale_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Sale_Date, 103), 23)

        when Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Sale_Date, 2)) between 1 and 12
            and try_convert(int, substring(Sale_Date, 4, 2)) between 13 and 31
            then convert(varchar(10), try_convert(date, Sale_Date, 101), 23)

        when Sale_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Sale_Date, 2)) between 1 and 12
            and try_convert(int, substring(Sale_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Sale_Date, 103), 23)

        else Sale_Date
    end;


alter table stg.sales
alter column Sale_Date date;

select Sale_Date from stg.sales;



--Sale_Price

select Sale_Price,count(*) as row_count
from stg.sales
group by Sale_Price
order by row_count desc;

select
    count(*) as Total_Rows,
    sum(case when Sale_Price is null then 1 else 0 end) as Null_Sale_Price,
    sum(case
            when try_convert(decimal(18,2), Sale_Price) is null
                 and Sale_Price is not null
            then 1 else 0
        end) as Non_Numeric,
    sum(case
            when try_convert(decimal(18,2), Sale_Price) < 0
            then 1 else 0
        end) as Negative_Sale_Price,
    min(try_convert(decimal(18,2), Sale_Price)) as Min_Sale_Price,
    max(try_convert(decimal(18,2), Sale_Price)) as Max_Sale_Price,
    avg(try_convert(decimal(18,2), Sale_Price)) as Avg_Sale_Price
from stg.sales;

update stg.sales
set Sale_Price = null
where try_convert(decimal(18,2), Sale_Price) = -500000;

alter table stg.sales
alter column Sale_Price decimal(18,2);


select
    count(*) as Total_Rows,
    sum(case when Sale_Price is null then 1 else 0 end) as Null_Sale_Price,
    sum(case
            when try_convert(decimal(18,2), Sale_Price) is null
                 and Sale_Price is not null
            then 1 else 0
        end) as Non_Numeric,
    sum(case
            when try_convert(decimal(18,2), Sale_Price) < 0
            then 1 else 0
        end) as Negative_Sale_Price,
    min(try_convert(decimal(18,2), Sale_Price)) as Min_Sale_Price,
    max(try_convert(decimal(18,2), Sale_Price)) as Max_Sale_Price,
    avg(try_convert(decimal(18,2), Sale_Price)) as Avg_Sale_Price
from stg.sales;


--Payment_Method

select Payment_Method,count(*) as row_count
from stg.sales
group by Payment_Method;

select Sale_Status ,count(*)  
from stg.sales
where Payment_Method is null
group by Sale_Status;

update stg.sales
set Payment_Method = 'Mortgage'
where Payment_Method = 'MORTGAGE';


select Payment_Method,count(*) as row_count
from stg.sales
group by Payment_Method;


--Commission

select Commission,count(*) as row_count
from stg.sales
group by Commission
order by row_count desc;

select
    count(*) as Total_Rows,
    sum(case when Commission is null then 1 else 0 end) as Null_Commission,
    sum(case
            when try_convert(decimal(18,2), Commission) is null
                 and Commission is not null
            then 1 else 0
        end) as Non_Numeric,
    sum(case
            when try_convert(decimal(18,2), Commission) < 0
            then 1 else 0
        end) as Negative_Commission,
    min(try_convert(decimal(18,2), Commission)) as Min_Commission,
    max(try_convert(decimal(18,2), Commission)) as Max_Commission,
    avg(try_convert(decimal(18,2), Commission)) as Avg_Commission
from stg.sales;

update stg.sales
set Commission = null
where try_convert(decimal(18,2), Commission) = 99999999;

alter table stg.sales
alter column Commission decimal(18,2);

select
    count(*) as Total_Rows,
    sum(case when Commission is null then 1 else 0 end) as Null_Commission,
    sum(case
            when try_convert(decimal(18,2), Commission) is null
                 and Commission is not null
            then 1 else 0
        end) as Non_Numeric,
    sum(case
            when try_convert(decimal(18,2), Commission) < 0
            then 1 else 0
        end) as Negative_Commission,
    min(try_convert(decimal(18,2), Commission)) as Min_Commission,
    max(try_convert(decimal(18,2), Commission)) as Max_Commission,
    avg(try_convert(decimal(18,2), Commission)) as Avg_Commission
from stg.sales;


--Sale_Status

select Sale_Status,count(*) as row_count
from stg.sales
group by Sale_Status;


--Final

select
    count(*) as Total_Rows,
    count(distinct Sale_ID) as Distinct_Sale_ID,
    sum(case when Sale_ID is null then 1 else 0 end) as Null_Sale_ID,
    sum(case when Property_ID is null then 1 else 0 end) as Null_Property_ID,
    sum(case when Customer_ID is null then 1 else 0 end) as Null_Customer_ID,
    sum(case when Agent_ID is null then 1 else 0 end) as Null_Agent_ID,
    sum(case when Sale_Date is null then 1 else 0 end) as Null_Sale_Date,
    sum(case when Sale_Price is null then 1 else 0 end) as Null_Sale_Price,
    sum(case when Payment_Method is null then 1 else 0 end) as Null_Payment_Method,
    sum(case when Commission is null then 1 else 0 end) as Null_Commission,
    sum(case when Sale_Status is null then 1 else 0 end) as Null_Sale_Status
from stg.sales;
