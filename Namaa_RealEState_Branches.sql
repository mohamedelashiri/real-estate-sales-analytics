use Namaa_RealEstate;

select * into stg.branches from raw.branches;

select count(*) from stg.branches;
select count(*) from raw.branches;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema ='stg' and table_name ='branches'
order by ordinal_position;


--Profiling

select
    count(*) as total_rows,
    sum(case when Branch_ID is null then 1 else 0 end) as null_branch_id,
    sum(case when Branch_Name is null then 1 else 0 end) as null_branch_name,
    sum(case when City is null then 1 else 0 end) as null_city,
    sum(case when District is null then 1 else 0 end) as null_district,
    sum(case when Manager is null then 1 else 0 end) as null_manager
from stg.branches;

--Branch_ID

select Branch_ID,count(*) as row_count
from stg.branches
group by Branch_ID;

--Branch_Name

select Branch_Name,count(*) as row_count
from stg.branches
group by Branch_Name;

update stg.branches
set Branch_Name = 'Jeddah Branch'
where Branch_Name = 'Jeddah branch';

select Branch_Name,count(*) as row_count
from stg.branches
group by Branch_Name;


--City

select City,count(*) as row_count
from stg.branches
group by City;

update stg.branches
set City= case when trim(City) = 'Al-Khobar' then 'Khobar'
               when trim(City) = 'dammam' then 'Dammam'
               when trim(City) = 'jeddah' then 'Jeddah'
               when trim(City) = 'madinah' then 'Madinah'
               when trim(City) = N'الرياض' then 'Riyadh'
               else trim(City) 
          end

select City,count(*) as row_count
from stg.branches
group by City;

--غيرت شكل كتابة الاسماء


--District

select District,count(*) as row_count
from stg.branches
group by District;

--كله عسل 


--Manager

select Manager,count(*) as row_count
from stg.branches
group by Manager;

select * from stg.branches;

select
    count(*) as total_rows,
    sum(case when Branch_ID is null then 1 else 0 end) as null_branch_id,
    sum(case when Branch_Name is null then 1 else 0 end) as null_branch_name,
    sum(case when City is null then 1 else 0 end) as null_city,
    sum(case when District is null then 1 else 0 end) as null_district,
    sum(case when Manager is null then 1 else 0 end) as null_manager,
    count(distinct Branch_ID) as distinct_branches
from stg.branches;
