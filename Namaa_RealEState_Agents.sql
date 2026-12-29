use Namaa_RealEstate;

select * into stg.agents from raw.agents;

select count(*) from stg.agents;
select count(*) from raw.agents;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema ='stg' and table_name ='agents'
order by ordinal_position;

--Profiling

select
    count(*) as Total_Rows,
    sum(case when Agent_ID is null then 1 else 0 end) as Null_Agent_ID,
    sum(case when Agent_Name is null then 1 else 0 end) as Null_Agent_Name,
    sum(case when Branch is null then 1 else 0 end) as Null_Branch,
    sum(case when Hire_Date is null then 1 else 0 end) as Null_Hire_Date,
    sum(case when Target is null then 1 else 0 end) as Null_Target,
    sum(case when Team is null then 1 else 0 end) as Null_Team
from stg.agents;

--Agent_ID

select Agent_ID,count(*) as row_count
from stg.agents
group by Agent_ID;

--كله سليم

--Agent_Name

select Agent_Name,count(*) as row_count
from stg.agents
group by Agent_Name;

--كله فل الفل

--Branch

select Branch,count(*) as row_count
from stg.agents
group by Branch;

--كله ميه ميه

--Hire_Date

select Hire_Date,count(*) as date_count
from stg.agents
group by Hire_Date;

select Hire_Date,try_convert(date,Hire_Date)
from stg.agents;

alter table stg.agents
alter column Hire_Date date;

select column_name,data_type
from information_schema.columns
where table_schema = 'stg'
  and table_name = 'agents'
  and column_name = 'Hire_Date';

--حولت العمود لتاريخ بما ان الصيغه كانت واضحه و القيم قابله للتحويل


--Target

select Target,count(*) as row_count
from stg.agents
group by Target;

select Target,try_convert(int,Target)
from stg.agents;

alter table stg.agents
alter column Target int;

select column_name,data_type
from information_schema.columns
where table_schema = 'stg' and
      table_name = 'agents' and
      column_name = 'Target';

--حولت العمود لاعداد صحيحه كله تمام مفيش مشاكل


--Team

select Team,count(*) as row_count
from stg.agents
group by Team;

--كله تمام

--Final check

select
    count(*) as Total_Rows,
    sum(case when Agent_ID is null then 1 else 0 end) as Null_Agent_ID,
    sum(case when Agent_Name is null then 1 else 0 end) as Null_Agent_Name,
    sum(case when Branch is null then 1 else 0 end) as Null_Branch,
    sum(case when Hire_Date is null then 1 else 0 end) as Null_Hire_Date,
    sum(case when Target is null then 1 else 0 end) as Null_Target,
    sum(case when Team is null then 1 else 0 end) as Null_Team,
    count(distinct Agent_ID) as Distinct_Agents
from stg.agents;