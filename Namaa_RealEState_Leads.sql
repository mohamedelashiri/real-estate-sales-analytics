use Namaa_RealEstate;

select *
into stg.leads
from raw.leads;

select count(*) from raw.leads;
select count(*) from stg.leads;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema ='stg' and table_name ='leads'
order by ordinal_position;

--Profiling

select
	   count(*) as total_rows,
	   sum(case when Lead_ID is null then 1 else 0 end ) as null_lid,
	   sum(case when Customer_ID is null then 1 else 0 end ) as null_cid,
	   sum(case when Lead_Source is null then 1 else 0 end ) as null_source,
	   sum(case when Lead_Date is null then 1 else 0 end ) as null_date,
	   sum(case when Property_ID is null then 1 else 0 end ) as null_pid,
	   sum(case when Agent_ID is null then 1 else 0 end ) as null_aid,
	   sum(case when Lead_Status is null then 1 else 0 end ) as null_status,
	   sum(case when Lost_Reason is null then 1 else 0 end ) as null_reason
from stg.leads;





--Lost_Reason profiling

select Lead_Status,
    case
        when Lost_Reason is null then 'NULL'
        else 'Has Reason'
    end as Lost_Reason_Status,
    count(*) as rows_count
from stg.leads
group by Lead_Status,
    case
        when Lost_Reason is null then 'NULL'
        else 'Has Reason'
    end
order by Lead_Status,Lost_Reason_Status;

select Lost_Reason,count(*) as row_count
from stg.leads
group by Lost_Reason
order by row_count desc;

select Lead_Status,Lost_Reason,count(*) as row_count
from stg.leads
where Lost_Reason is not null
group by Lead_Status,Lost_Reason
order by row_count desc;

/*
من خلال فحص عمود اسباب الخساره مع حالة العميل طبعا ظهر ان الاسباب فقط في حالة الخساره 
وبالتالي عدد القيم الفارغه كبير جدا ومنطقي لان مش هيظهر سبب خساره في حالة بيع
وبالتالي عمود اسباب الخساره منطقي من ناحية محتواه من اسباب وقيم فارغه
*/





--Lead_Status profiling

select Lead_Status,count(*) as row_count
from stg.leads
group by Lead_Status
order by row_count;

--مفيش فيه اي مشاكل من حيث كتابه او قيم فارغه كل حاجه فيه منطقيه





--Lead_Source profiling

select Lead_Source,count(*) as row_count
from stg.leads
group by Lead_Source
order by row_count;

--واضح ان كل حاجه منطقيه في العمود ومفيش مشاكل





--Lead_Date profiling

select Lead_Date,count(*) as row_count
from stg.leads
group by Lead_Date
order by row_count;

select case 
			 when Lead_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Lead_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Lead_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Lead_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end as date_formats,
	   count(*) as row_count
from stg.leads
group by case 
			 when Lead_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
				then 'DD-MMM-YYYY 106'
			 when Lead_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
				then 'YYYY-MM-DD 23'
			 when Lead_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
				then 'YYYY/MM/DD 111'
			 when Lead_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
				then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
			else 'Unknown' 
	   end
order by row_count desc;



with classified_dates as (
    select
        Lead_Date,
        case
            when Lead_Date like
                 '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when Lead_Date like
                 '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when Lead_Date like
                 '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when Lead_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Lead_Date, 2)) between 13 and 31
                 and try_convert(int, substring(Lead_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Lead_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Lead_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Lead_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when Lead_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Lead_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Lead_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Lead_Date like
                 '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Lead_Date, 2)) between 1 and 31
                 and try_convert(int, substring(Lead_Date, 4, 2)) between 1 and 12
                then 'DD-MM-YYYY'

            else 'Other'
        end as Format_Pattern
    from stg.leads
)
select
    Format_Pattern,
    count(*) as row_count
from classified_dates
group by Format_Pattern
order by row_count desc;



update stg.leads
set Lead_Date =
    case
        when Lead_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then convert(varchar(10), try_convert(date, Lead_Date, 106), 23)

        when Lead_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Lead_Date, 23), 23)

        when Lead_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Lead_Date, 111), 23)

        when Lead_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Lead_Date, 2)) between 13 and 31
            and try_convert(int, substring(Lead_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Lead_Date, 103), 23)

        when Lead_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Lead_Date, 2)) between 1 and 12
            and try_convert(int, substring(Lead_Date, 4, 2)) between 13 and 31
            then convert(varchar(10), try_convert(date, Lead_Date, 101), 23)

        when Lead_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Lead_Date, 2)) between 1 and 12
            and try_convert(int, substring(Lead_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Lead_Date, 103), 23)

        else Lead_Date
    end;


alter table stg.leads
alter column Lead_Date date;

select Lead_Date from stg.leads;


--Lead_ID profiling

select Lead_ID,count(*) as row_count
from stg.leads
group by Lead_ID
having count(*) > 1;

select count(*) as duplicate_ids,
	   sum(row_count) as Involvid_rows,
	   sum(row_count-1) as Extra_rows
from(select Lead_ID,count(*) as row_count
from stg.leads
group by Lead_ID
having count(*) > 1) d;



with duplicates as 
( 
	select*,row_number() over (partition by Lead_ID,Customer_ID,Lead_Source,
											Lead_Date,Lead_Status,Lost_Reason,
											Agent_ID,Property_ID
								order by (select null)) as rn
	from stg.leads
)
select count(*) as Exact_duplicate
from duplicates
where rn > 1;



with duplicates as 
( 
	select*,row_number() over (partition by Lead_ID,Customer_ID,Lead_Source,
											Lead_Date,Lead_Status,Lost_Reason,
											Agent_ID,Property_ID
								order by (select null)) as rn
	from stg.leads
)
select *
from duplicates
where rn > 1;



select *,count(*) as row_count
from stg.leads
group by Lead_ID,Customer_ID,Lead_Source,Lead_Date,Lead_Status,Lost_Reason,Agent_ID,Property_ID
having count(*) >1;



select count(*) 
from (select *,count(*) as row_count
      from stg.leads
	  group by Lead_ID,Customer_ID,Lead_Source,Lead_Date,Lead_Status,Lost_Reason,Agent_ID,Property_ID
	  having count(*) >1)d;



with duplicates as 
( 
	select*,row_number() over (partition by Lead_ID,Customer_ID,Lead_Source,
											Lead_Date,Lead_Status,Lost_Reason,
											Agent_ID,Property_ID
								order by (select null)) as rn
	from stg.leads
)
select *,case when rn = 1 then 'Keep' else 'Delete' end as action 
from duplicates
where Lead_ID in (select Lead_ID from duplicates where rn > 1);



with duplicates as 
( 
	select*,row_number() over (partition by Lead_ID,Customer_ID,Lead_Source,
											Lead_Date,Lead_Status,Lost_Reason,
											Agent_ID,Property_ID
								order by (select null)) as rn
	from stg.leads
)
delete from duplicates
where rn > 1;


select Lead_ID,count(*) as row_count
from stg.leads
group by Lead_ID
having count(*) > 1;

select count(*) from stg.leads;
--ظهر عندي تكرار ل 2500 وكلهم تكرار تام فحذفتهم





--Customer_ID profiling

select Customer_ID,count(*) as row_count
from stg.leads
group by Customer_ID
having count(*) > 1;

select count(*) as duplicate_ids,
	   sum(row_count) as Involvid_rows,
	   sum(row_count-1) as Extra_rows
from(select Customer_ID,count(*) as row_count
from stg.leads
group by Customer_ID
having count(*) > 1) d;


select count(*) as invalid_customer_ids
from stg.leads l
left join stg.customers c
on l.Customer_ID = c.Customer_ID
where c.Customer_ID is null;



select l.Customer_ID , count(*) as invalid_customer_ids
from stg.leads l
left join stg.customers c
on l.Customer_ID = c.Customer_ID
where c.Customer_ID is null
group by l.Customer_ID;


select top 20 l.Customer_ID,l.Lead_ID,l.Property_ID,l.Agent_ID,l.Lead_Date,l.Lead_Source,l.Lead_Status
from stg.leads l
left join stg.customers c
on l.Customer_ID = c.Customer_ID
where c.Customer_ID is null
order by l.Customer_ID;


select
    count(*) as found_in_raw
from stg.leads l
inner join raw.customers c
    on l.Customer_ID = c.Customer_ID
where not exists (
    select 1
    from stg.customers sc
    where sc.Customer_ID = l.Customer_ID);

/*
طبيعي يكون في تكرارا في اسم العميل لانه ممكن يعمل اكتر من تفاعل او فرصة بيع
ف بالتالي هيتكرر العميل مع اختلاف فرص البيع او التفاعل
*/





--Property_ID profiling

select count(*) as invalid_property_ids
from stg.leads l
left join stg.properties p
 on l.Property_ID = p.Property_ID
where p.Property_ID is null;

--كل عقار مرتبط بفرصة بيع





--Agent_ID profiling

select count(*) as invalid_agent_ids
from stg.leads l
left join stg.agents a
 on l.Agent_ID = a.Agent_ID
where a.Agent_ID is null;

select l.Agent_ID,count(*) as lead_count
from stg.leads l
left join stg.agents a
    on l.Agent_ID = a.Agent_ID
where a.Agent_ID is null
group by l.Agent_ID
order by lead_count desc;