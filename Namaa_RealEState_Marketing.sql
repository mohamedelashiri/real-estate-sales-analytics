use Namaa_RealEstate;

select * into stg.marketing from raw.marketing;

select count(*) from stg.marketing;
select count(*) from raw.marketing;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema ='stg' and table_name ='marketing'
order by ordinal_position;


--Profiling

select
    count(*) as total_rows,
    sum(case when Campaign_ID is null then 1 else 0 end) as null_campaign_id,
    sum(case when Campaign_Name is null then 1 else 0 end) as null_campaign_name,
    sum(case when Channel is null then 1 else 0 end) as null_channel,
    sum(case when Start_Date is null then 1 else 0 end) as null_start_date,
    sum(case when End_Date is null then 1 else 0 end) as null_end_date,
    sum(case when Cost is null then 1 else 0 end) as null_cost,
    sum(case when Leads_Generated is null then 1 else 0 end) as null_leads_generated
from stg.marketing;


--Campaign_ID

select Campaign_ID,count(*) as row_count
from stg.marketing
group by Campaign_ID
order by row_count desc;

select *
from stg.marketing
where Campaign_ID in ('CAM00021','CAM00125','CAM00137','CAM00170','CAM00218','CAM00147','CAM00252',
                      'CAM00310','CAM00277','CAM00165','CAM00135','CAM00275','CAM00379','CAM00393','CAM00394')
order by Campaign_ID;

with duplicates as 
( 
	select*,row_number() over (partition by Campaign_ID,Campaign_Name,Channel,
											Start_Date,End_Date,Cost,
											Leads_Generated
								order by (select null)) as rn
	from stg.marketing
)
select count(*) as Exact_duplicate
from duplicates
where rn > 1;


with duplicates as 
( 
	select*,row_number() over (partition by Campaign_ID,Campaign_Name,Channel,
											Start_Date,End_Date,Cost,
											Leads_Generated
								order by (select null)) as rn
	from stg.marketing
)
select * , case when rn = 1 then 'Keep' else 'Delete' end as action
from duplicates
where Campaign_ID in (select Campaign_ID from duplicates where rn > 1 );


with duplicates as 
( 
	select*,row_number() over (partition by Campaign_ID,Campaign_Name,Channel,
											Start_Date,End_Date,Cost,
											Leads_Generated
								order by (select null)) as rn
	from stg.marketing
)
delete from duplicates
where rn > 1;

select count(*) as total_rows
from stg.marketing;
---------------------

select * from stg.marketing
where Campaign_ID in ('CAM00277','CAM00393');

select * , case when try_convert(int,Cost) = -1000 then 'Delete' else 'Keep' end as action
from stg.marketing
where Campaign_ID in ('CAM00277','CAM00393');

delete from stg.marketing
where Campaign_ID in ('CAM00277','CAM00393') and Cost ='-1000';

select count(*) as total_rows
from stg.marketing;

select Campaign_ID,count(*) as campaign_count
from stg.marketing
group by Campaign_ID
having count(*) > 1;

--Campaign_Name


select Campaign_Name,count(*) as row_count
from stg.marketing
group by Campaign_Name;

--مفيش مشاكل

--Channel

select Channel,count(*) as row_count
from stg.marketing
group by Channel;

update stg.marketing
set Channel = 'Google Ads'
where Channel = 'Google ads';

select Channel,count(*) as row_count
from stg.marketing
group by Channel;

--Done

--Start_Date

select Start_Date,count(*) as row_count
from stg.marketing
group by Start_Date;

select case 
			 when Start_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Start_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Start_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end as date_formats,
	   count(*) as row_count
from stg.marketing
group by case 
			 when Start_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Start_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Start_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end
order by row_count desc;

select case 
            when try_convert(int, left(Start_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Start_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end as date_type,
        count(*) as row_count
from stg.marketing
where Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
group by case 
            when try_convert(int, left(Start_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Start_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end;




with classified_dates as (
    select
        Start_Date,
        case
            when Start_Date like
                 '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when Start_Date like
                 '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when Start_Date like
                 '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when Start_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Start_Date, 2)) between 13 and 31
                 and try_convert(int, substring(Start_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Start_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Start_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Start_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when Start_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Start_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Start_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Start_Date like
                 '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Start_Date, 2)) between 1 and 31
                 and try_convert(int, substring(Start_Date, 4, 2)) between 1 and 12
                then 'DD-MM-YYYY'

            else 'Other'
        end as Format_Pattern
    from stg.marketing
)
select
    Format_Pattern,
    count(*) as row_count
from classified_dates
group by Format_Pattern
order by row_count desc;



update stg.marketing
set Start_Date =
    case
        when Start_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then convert(varchar(10), try_convert(date, Start_Date, 106), 23)

        when Start_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Start_Date, 23), 23)

        when Start_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Start_Date, 111), 23)

        when Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Start_Date, 2)) between 13 and 31
            and try_convert(int, substring(Start_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Start_Date, 103), 23)

        when Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Start_Date, 2)) between 1 and 12
            and try_convert(int, substring(Start_Date, 4, 2)) between 13 and 31
            then convert(varchar(10), try_convert(date, Start_Date, 101), 23)

        when Start_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Start_Date, 2)) between 1 and 12
            and try_convert(int, substring(Start_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Start_Date, 103), 23)

        else Start_Date
    end;


alter table stg.marketing
alter column Start_Date date;

select Start_Date from stg.marketing;


--End_Date

select case 
			 when End_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when End_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when End_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end as date_formats,
	   count(*) as row_count
from stg.marketing
group by case 
			 when End_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when End_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when End_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end
order by row_count desc;

select case 
            when try_convert(int, left(End_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(End_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end as date_type,
        count(*) as row_count
from stg.marketing
where End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
group by case 
            when try_convert(int, left(End_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(End_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end;





with classified_dates as (
    select
        End_Date,
        case
            when End_Date like
                 '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when End_Date like
                 '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when End_Date like
                 '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when End_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(End_Date, 2)) between 13 and 31
                 and try_convert(int, substring(End_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when End_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(End_Date, 2)) between 1 and 12
                 and try_convert(int, substring(End_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when End_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(End_Date, 2)) between 1 and 12
                 and try_convert(int, substring(End_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when End_Date like
                 '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(End_Date, 2)) between 1 and 31
                 and try_convert(int, substring(End_Date, 4, 2)) between 1 and 12
                then 'DD-MM-YYYY'

            else 'Other'
        end as Format_Pattern
    from stg.marketing
)
select
    Format_Pattern,
    count(*) as row_count
from classified_dates
group by Format_Pattern
order by row_count desc;



update stg.marketing
set End_Date =
    case
        when End_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then convert(varchar(10), try_convert(date, End_Date, 106), 23)

        when End_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then convert(varchar(10), try_convert(date, End_Date, 23), 23)

        when End_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then convert(varchar(10), try_convert(date, End_Date, 111), 23)

        when End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(End_Date, 2)) between 13 and 31
            and try_convert(int, substring(End_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, End_Date, 103), 23)

        when End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(End_Date, 2)) between 1 and 12
            and try_convert(int, substring(End_Date, 4, 2)) between 13 and 31
            then convert(varchar(10), try_convert(date, End_Date, 101), 23)

        when End_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(End_Date, 2)) between 1 and 12
            and try_convert(int, substring(End_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, End_Date, 103), 23)

        else End_Date
    end;


alter table stg.marketing
alter column End_Date date;

select End_Date from stg.marketing;

select Start_Date, End_Date from stg.marketing;


--Cost

select Cost,count(*) as row_count
from stg.marketing
group by Cost;

select
    sum(case
            when try_convert(decimal(18,2), Cost) is null
            then 1 else 0
        end) as Non_Numeric,

    sum(case
            when try_convert(decimal(18,2), Cost) <= 0
            then 1 else 0
        end) as Negative_Cost,

    min(try_convert(decimal(18,2), Cost)) as Min_Cost,

    max(try_convert(decimal(18,2), Cost)) as Max_Cost,

    avg(try_convert(decimal(18,2), Cost)) as Avg_Cost
from stg.marketing;

select * from stg.marketing where Cost='-1000';

select
    Campaign_ID,
    Cost,
    case
        when try_convert(decimal(18,2), Cost) = -1000
            then null
        else try_convert(decimal(18,2), Cost)
    end as Cost_After
from stg.marketing
where try_convert(decimal(18,2), Cost) = -1000;

update stg.marketing
set Cost = case
        when try_convert(decimal(18,2), Cost) = -1000
            then null
        else try_convert(decimal(18,2), Cost)
    end

select Cost,count(*) as row_count
from stg.marketing
group by Cost;


select
    count(*) as Total_Rows,
    sum(case when Cost is null then 1 else 0 end) as Null_Cost,
    sum(case
            when try_convert(decimal(18,2), Cost) is null
                 and Cost is not null
            then 1 else 0
        end) as Non_Numeric_Cost
from stg.marketing;

alter table stg.marketing
alter column Cost decimal(20,2);



--Leads_Generated

select
    count(*) as Total_Rows,
    sum(case when Leads_Generated is null then 1 else 0 end) as Null_Leads,
    sum(case
            when try_convert(int, Leads_Generated) is null
                 and Leads_Generated is not null
            then 1 else 0
        end) as Non_Numeric_Leads,
    min(try_convert(int, Leads_Generated)) as Min_Leads,
    max(try_convert(int, Leads_Generated)) as Max_Leads
from stg.marketing;

select * from stg.marketing where Leads_Generated is null ;

select
    case
        when Leads_Generated is null then 'NULL'
        else 'Not NULL'
    end as Leads_Status,
    count(*) as Campaign_Count,
    avg(Cost) as Avg_Cost,
    min(Cost) as Min_Cost,
    max(Cost) as Max_Cost
from stg.marketing
group by
    case
        when Leads_Generated is null then 'NULL'
        else 'Not NULL'
    end;

alter table stg.marketing
alter column Leads_Generated int;

--Final 

select
    count(*) as Total_Rows,
    sum(case when Campaign_ID is null then 1 else 0 end) as Null_Campaign_ID,
    sum(case when Campaign_Name is null then 1 else 0 end) as Null_Campaign_Name,
    sum(case when Channel is null then 1 else 0 end) as Null_Channel,
    sum(case when Start_Date is null then 1 else 0 end) as Null_Start_Date,
    sum(case when End_Date is null then 1 else 0 end) as Null_End_Date,
    sum(case when Cost is null then 1 else 0 end) as Null_Cost,
    sum(case when Leads_Generated is null then 1 else 0 end) as Null_Leads_Generated,
    sum(case when Cost < 0 then 1 else 0 end) as Invalid_Cost,
    sum(case when Leads_Generated < 0 then 1 else 0 end) as Invalid_Leads_Generated,
    count(distinct Campaign_ID) as Distinct_Campaign_ID
from stg.marketing;