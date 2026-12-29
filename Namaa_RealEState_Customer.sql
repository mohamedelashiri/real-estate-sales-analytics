use Namaa_RealEstate;

/*select * 
into stg.customers
from raw.customers;*/

select count(*) from raw.customers;
select count(*) from stg.customers;

select column_name,data_type,is_nullable,character_maximum_length
from information_schema.columns
where table_schema='stg' and table_name='customers'
order by ordinal_position;

select 
		sum(case when Customer_ID is null then 1 else 0 end) as null_id,
		sum(case when Customer_Name is null then 1 else 0 end ) as null_name,
		sum(case when Gender is null then 1 else 0 end ) as null_gender,
		sum(case when Age is null then 1 else 0 end ) as null_age,
		sum(case when City is null then 1 else 0 end ) as null_city,
		sum(case when Registration_Date is null then 1 else 0 end ) as null_r_date,
		sum(case when Customer_Type is null then 1 else 0 end ) as null_c_type

from stg.customers;

--Customer_ID profiling

select Customer_ID,count(*) as row_count 
from stg.customers
group by Customer_ID
having count(*) > 1
order by row_count desc;

select count(*) as duplicate_id,sum(row_count) as rows_involved,sum(row_count-1) as Extra_rows
from (  select Customer_ID,count(*) as row_count 
		from stg.customers
		group by Customer_ID
		having count(*) > 1) as duplicates;

with duplicates as 
( 
	select *,row_number() over (partition by 
								Customer_ID,Customer_Name,Gender,
							    Age,City,Registration_Date,Customer_Type 
								order by (select null) 
								) as rn
	from stg.customers
)
select count(*) as Exact_duplicate_rows
from duplicates
where rn >1;


select count(*) as Exact_duplicate_rows
from ( select *, count(*) as row_count
		from stg.customers
		group by Customer_ID,Customer_Name,Gender,
				 Age,City,Registration_Date,Customer_Type
		having count(*) > 1) as d;

select *, count(*) as row_count
from stg.customers
group by Customer_ID,Customer_Name,Gender,Age,City,Registration_Date,Customer_Type
having count(*) > 1 order by Customer_ID;

--نظرًا لوجود عدم موثوقية في بيانات Gender وعدم إمكانية الاعتماد عليها في التحليل أو في تحديد التكرارات بشكل دقيق،
--سيتم استبعاد عمود Gender من طبقة العمل (STG) قبل تنفيذ فحص التكرارات.
--مع الحفاظ على العمود كما هو في طبقة البيانات الخام (RAW) دون أي تعديل.

/*alter table  stg.customers
drop column Gender;*/

with duplicates as 
( 
	select *,row_number() over (partition by 
								Customer_ID,Customer_Name,
							    Age,City,Registration_Date,Customer_Type 
								order by (select null) 
								) as rn
	from stg.customers
)
select count(*) as Exact_duplicate_rows
from duplicates
where rn >1;


select count(*) as Exact_duplicate_rows
from ( select *, count(*) as row_count
		from stg.customers
		group by Customer_ID,Customer_Name,
				 Age,City,Registration_Date,Customer_Type
		having count(*) > 1) as d;

--preview

select *, count(*) as row_count
from stg.customers
group by Customer_ID,Customer_Name,Age,City,Registration_Date,Customer_Type
having count(*) > 1 order by Customer_ID;

--إذا كان هناك أكثر من سجل لنفس العميل وكانت جميع بيانات العميل الأخرى متطابقة،
--يتم الاحتفاظ بسجل واحد فقط وحذف النسخ المكررة.

--Removing

with duplicates as 
(
	select *, row_number() over (partition by
								 Customer_ID,Customer_Name,
							     Age,City,Registration_Date,Customer_Type
								 order by (select null)
								 ) as rn
	from stg.customers
)
delete from duplicates									
where rn > 1;


--validation

with duplicates as 
( 
	select *,row_number() over (partition by 
								Customer_ID,Customer_Name,
							    Age,City,Registration_Date,Customer_Type 
								order by (select null) 
								) as rn
	from stg.customers
)
select count(*) as Exact_duplicate_rows
from duplicates
where rn >1;
----------------------------------------------
select Customer_ID,count(*) as row_count 
from stg.customers
group by Customer_ID
having count(*) > 1
order by row_count desc;

select * 
from stg.customers
where Customer_ID in (select Customer_ID 
					  from stg.customers
					  group by Customer_ID
					  having count(*) >1)
order by Customer_ID;

--عند تكرار العميل، إذا كانت السجلات تمثل نفس العميل ولا تحتوي على اختلافات متعارضة، يتم الاحتفاظ بالسجل الأكثر اكتمالًا،
--وحذف السجل الذي يحتوي على عدد أكبر من القيم الفارغة. إذا كان عدد القيم الفارغةمتساويًا،
--لا يتم الحذف تلقائيًا ويتم إجراء مراجعة إضافية.  

with duplicates as
(
    select *,row_number() over (partition by Customer_ID
                                order by(case when Customer_Name is null then 1 else 0 end +
                                         case when Age is null then 1 else 0 end +
                                         case when City is null then 1 else 0 end +
                                         case when Registration_Date is null then 1 else 0 end +
                                         case when Customer_Type is null then 1 else 0 end),
                                         (select null)) as rn
    from stg.customers
    where Customer_ID in
    (
        select Customer_ID
        from stg.customers
        group by Customer_ID
        having count(*) > 1
    )
)
select Customer_ID,Customer_Name,Age,City,Registration_Date,Customer_Type,
       (case when Customer_Name is null then 1 else 0 end +
        case when Age is null then 1 else 0 end +
        case when City is null then 1 else 0 end +
        case when Registration_Date is null then 1 else 0 end +
        case when Customer_Type is null then 1 else 0 end) as Null_Count, rn
from duplicates
order by Customer_ID, rn;
--هنا انا كنت بقوله يعملي ترقيم لكل عميل كمجموعة منفصلة بحيث الصف اللي فيه عدد قيم فارغه اقل ياخد 1
--والصف اللي فيه عدد قيم فارغه اكثر ياخد 2
--وطبعا دا على العملاء المكررين فقط وتكرار مش تام 
--اثناء الفحص ظهر حالتين نقدر نستفيد من اختلاف الصفوف فحدثتهم 
--وهيتم حذف الصف الاقل تلائم اللي هو المفروض واخد رقم 2

update stg.customers
set Customer_Type = 'VIP'
where Customer_ID = 'C0012471' and Customer_Name = 'Hassan Alenezi';

update stg.customers
set City = 'Dammam'
where Customer_ID = 'C0033456' and Customer_Type = 'Corporate';


with duplicates as
(
    select *,row_number() over (partition by Customer_ID
                                order by(case when Customer_Name is null then 1 else 0 end +
                                         case when Age is null then 1 else 0 end +
                                         case when City is null then 1 else 0 end +
                                         case when Registration_Date is null then 1 else 0 end +
                                         case when Customer_Type is null then 1 else 0 end),
                                         (select null)) as rn
    from stg.customers
    where Customer_ID in
    (
        select Customer_ID
        from stg.customers
        group by Customer_ID
        having count(*) > 1
    )
)
select Customer_ID,Customer_Name,Age,City,Registration_Date,Customer_Type,
       (case when Customer_Name is null then 1 else 0 end +
        case when Age is null then 1 else 0 end +
        case when City is null then 1 else 0 end +
        case when Registration_Date is null then 1 else 0 end +
        case when Customer_Type is null then 1 else 0 end) as Null_Count, rn
from duplicates
order by Customer_ID, rn;

--هحذف بقا القيم الاقل تلائم وكمان انا معنديش مصدر ارجعله لكن لو عندي هتختلف قاعده الحل

with duplicates as
(
    select *,row_number() over (partition by Customer_ID
                                order by (case when Customer_Name is null then 1 else 0 end +
                                          case when Age is null then 1 else 0 end +
                                          case when City is null then 1 else 0 end +
                                          case when Registration_Date is null then 1 else 0 end +
                                          case when Customer_Type is null then 1 else 0 end)) as rn
    from stg.customers
    where Customer_ID in
    (
        select Customer_ID
        from stg.customers
        group by Customer_ID
        having count(*) > 1
    )
)
delete from duplicates
where rn = 2;

--validation

select Customer_ID,count(*) as row_count 
from stg.customers
group by Customer_ID
having count(*) > 1
order by row_count desc;





--Customer_Name profiling
select Customer_Name , count(*) as row_count
from stg.customers
group by Customer_Name;

/*
بعد ما فحصت العمود ظهر عندي مشكلة القيم الفارغه بس وبعدين حاولت استكشف اي نمط 
يساعدني استنتج الاسماء المفقوده دي حاولت اشوف هل مدينه معينه او عمر معين او سنه معينه
لكن مفيش ولا نمط واضح يساعد في استنتاج الاسماء وبما اني معنديش مصدر ارجعله هسيب القيم زي ما هي
*/

select Customer_Type,City, count(*) as row_count 
from stg.customers
where Customer_Name is null
group by Customer_Type,City;

select Age,count(*) as row_count 
from stg.customers
where Customer_Name is null
group by Age;

select year(try_convert(date,Registration_Date)) ,count(*) as row_count 
from stg.customers
where Customer_Name is null
group by year(try_convert(date,Registration_Date));





--City profiling
select City,count(*) as row_count
from stg.customers
group by City;

/*
بعد استكشاف المدن ظهر عندي اختلاف في كتاة اسماء المدن ف انا هوحد المدن دي كلها لاسم قياسي واحد
طبعا كنت بعمل اعدة نظر على المدن اللي هتتغير قبل التحديث لتجنب الاخطاء و القيم الفارغه هسيبها
*/

select City as Current_city,
    case 
        when trim(City) in ('Madinah','Medina') then 'Madinah'
        when trim(City) in ('Khobar','AL Khobar') then 'Khobar'
        when trim(City) in ('riyadh','Riyad',N'الرياض') then 'Riyadh'
        when trim(City) in ('Mecca','makkah') then 'Makkah'
        when lower(trim(City)) = 'dammam' then 'Dammam'
        when trim(City) = 'Jeddah' then 'Jeddah'
    else trim(City) end as New_city
from stg.customers
where City is not null 
and trim(City) <>
    case 
        when trim(City) in ('Madinah','Medina') then 'Madinah'
        when trim(City) in ('Khobar','AL Khobar') then 'Khobar'
        when trim(City) in ('riyadh','Riyad',N'الرياض') then 'Riyadh'
        when trim(City) in ('Mecca','makkah') then 'Makkah'
        when lower(trim(City)) = 'dammam' then 'Dammam'
        when trim(City) = 'Jeddah' then 'Jeddah'
    else trim(City) end;


select City as Current_city,
    case 
        when trim(City) in ('Madinah','Medina') then 'Madinah'
        when trim(City) in ('Khobar','AL Khobar') then 'Khobar'
        when trim(City) in ('riyadh','Riyad',N'الرياض') then 'Riyadh'
        when trim(City) in ('Mecca','makkah') then 'Makkah'
        when lower(trim(City)) = 'dammam' then 'Dammam'
        when trim(City) = 'Jeddah' then 'Jeddah'
    else trim(City) end as New_city,
    count(*) as row_count
from stg.customers
where City is not null 
group by City,
    case 
        when trim(City) in ('Madinah','Medina') then 'Madinah'
        when trim(City) in ('Khobar','AL Khobar') then 'Khobar'
        when trim(City) in ('riyadh','Riyad',N'الرياض') then 'Riyadh'
        when trim(City) in ('Mecca','makkah') then 'Makkah'
        when lower(trim(City)) = 'dammam' then 'Dammam'
        when trim(City) = 'Jeddah' then 'Jeddah'
    else trim(City) end
order by New_city;

-- هنا حدثت الاسماء كلها
update stg.customers
set City = case 
        when trim(City) in ('Madinah','Medina') then 'Madinah'
        when trim(City) in ('Khobar','AL Khobar') then 'Khobar'
        when trim(City) in ('riyadh','Riyad',N'الرياض') then 'Riyadh'
        when trim(City) in ('Mecca','makkah') then 'Makkah'
        when lower(trim(City)) = 'dammam' then 'Dammam'
        when trim(City) = 'Jeddah' then 'Jeddah'
    else trim(City) end
where City is not null;

--validation

select City,count(*) as row_count
from stg.customers
where City is not null
group by City;




--Age profiling
select Age,count(*) as row_count
from stg.customers
group by Age
order by row_count desc;

select Customer_Type,City,count(*) as row_count
from stg.customers
where Age is null
group by Customer_Type,City
order by row_count desc;

select year(try_convert(date,Registration_Date)),count(*) as row_count 
from stg.customers
where Age is null 
group by year(try_convert(date,Registration_Date))
order by row_count desc;

/*
بعد استكشاف عمود العمر مفيش غير مشكلة القيم الفارغه بس اللي واجهتني 
وبعد محاولة استكشاف نمط لتعويضها ملقتش اي حاجه واضحه اعوض منها القيم المفقوده دي ف هسيب القيم دي زي ما هي
*/





--Registration_Date profiling
select Registration_Date , count(*) as row_count
from stg.customers
group by Registration_Date
order by row_count desc;

select case 
            when Registration_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-MMM-YYYY 106'
            when Registration_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD 23'
            when Registration_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD 111'
            when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
            else 'Unknown format' 
        end as date_formats ,
            count(*) as row_count
from stg.customers
group by case 
            when Registration_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-MMM-YYYY 106'
            when Registration_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD 23'
            when Registration_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD 111'
            when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                then 'DD/MM/YYYY 103 or MM/DD/YYYY 101'
            else 'Unknown format' end
order by row_count desc;

select case 
            when try_convert(int, left(Registration_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Registration_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end as date_type,
        count(*) as row_count
from stg.customers
where Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
group by case 
            when try_convert(int, left(Registration_Date,2)) > 12
                then 'DD/MM/YYYY 103'
            when try_convert(int,substring(Registration_Date,4,2)) > 12
                then 'MM/DD/YYYY 101'
            else 'Ambiguous'
        end;


select year(try_convert(date, Registration_Date, 103)),count(*) as rows_count
from stg.customers
where Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
  and try_convert(int, left(Registration_Date, 2)) <= 12
  and try_convert(int, substring(Registration_Date, 4, 2)) <= 12
group by year(try_convert(date, Registration_Date, 103));

select City,count(*) as rows_count
from stg.customers
where Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
  and try_convert(int, left(Registration_Date, 2)) <= 12
  and try_convert(int, substring(Registration_Date, 4, 2)) <= 12
group by City;




with classified_dates as (
    select
        Registration_Date,
        case
            when Registration_Date like
                 '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when Registration_Date like
                 '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when Registration_Date like
                 '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when Registration_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Registration_Date, 2)) between 13 and 31
                 and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Registration_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Registration_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Registration_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when Registration_Date like
                 '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Registration_Date, 2)) between 1 and 12
                 and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Registration_Date like
                 '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]'
                 and try_convert(int, left(Registration_Date, 2)) between 1 and 31
                 and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
                then 'DD-MM-YYYY'

            else 'Other'
        end as Format_Pattern
    from stg.customers
)
select
    Format_Pattern,
    count(*) as row_count
from classified_dates
group by Format_Pattern
order by row_count desc;






with classified_dates as (
    select
        Registration_Date,
        case
            when Registration_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
                then 'DD-Mon-YYYY'

            when Registration_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
                then 'YYYY-MM-DD'

            when Registration_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
                then 'YYYY/MM/DD'

            when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                and try_convert(int, left(Registration_Date, 2)) between 13 and 31
                and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'

            when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                and try_convert(int, left(Registration_Date, 2)) between 1 and 12
                and try_convert(int, substring(Registration_Date, 4, 2)) between 13 and 31
                then 'MM/DD/YYYY'

            when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                and try_convert(int, left(Registration_Date, 2)) between 1 and 12
                and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
                then 'DD/MM/YYYY'
            when Registration_Date is null
                then 'NULL'

            else 'Other'
        end as Format_Pattern
    from stg.customers
),
converted_dates as (
    select
        Registration_Date,
        Format_Pattern,
        case Format_Pattern
            when 'DD-Mon-YYYY'
                then try_convert(date, Registration_Date, 106)
            when 'YYYY-MM-DD'
                then try_convert(date, Registration_Date, 23)
            when 'YYYY/MM/DD'
                then try_convert(date, Registration_Date, 111)
            when 'DD/MM/YYYY'
                then try_convert(date, Registration_Date, 103)
            when 'MM/DD/YYYY'
                then try_convert(date, Registration_Date, 101)
        end as Parsed_Date
    from classified_dates
)
select
    Format_Pattern,
    count(*) as row_count,
    sum(case
            when Format_Pattern not in ('NULL', 'Other')
                 and Parsed_Date is null
                then 1
            else 0
        end) as failed_conversions
from converted_dates
group by Format_Pattern
order by row_count desc;



update stg.customers
set Registration_Date =
    case
        when Registration_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then convert(varchar(10), try_convert(date, Registration_Date, 106), 23)

        when Registration_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Registration_Date, 23), 23)

        when Registration_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then convert(varchar(10), try_convert(date, Registration_Date, 111), 23)

        when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Registration_Date, 2)) between 13 and 31
            and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Registration_Date, 103), 23)

        when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Registration_Date, 2)) between 1 and 12
            and try_convert(int, substring(Registration_Date, 4, 2)) between 13 and 31
            then convert(varchar(10), try_convert(date, Registration_Date, 101), 23)

        when Registration_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            and try_convert(int, left(Registration_Date, 2)) between 1 and 12
            and try_convert(int, substring(Registration_Date, 4, 2)) between 1 and 12
            then convert(varchar(10), try_convert(date, Registration_Date, 103), 23)

        else Registration_Date
    end;


alter table stg.customers
alter column Registration_Date date;

select Registration_Date from stg.customers

/*
بعد استكشاف عمود التاريخ طلع كله داخل الصيغ المعروفه لكن عندي مشكلة مع صيغه معينه 
او نوع معين من التاريخ اللي هو يا اما الشهر الاول او اليوم الاول و دي محتاجه تحليل اعميق ببايثون 
ف انا مش هغير حاجه في سيكوال وهعمل العمود دا ببايثون افضل 
*/





--Customer_Type

select Customer_Type,count(*) as rows_count
from stg.customers
group by Customer_Type;

select Customer_Type, 'Individual' as New_type, count(*) as row_count
from stg.customers
where Customer_Type = 'individual'
group by Customer_Type;

update stg.customers
set Customer_Type = 'Individual'
where Customer_Type = 'individual';

select Customer_Type,count(*) as rows_count
from stg.customers
group by Customer_Type;

select City, count(*) as rows_count
from stg.customers
where Customer_Type is null
group by City
order by rows_count desc;

select Age, count(*) as rows_count
from stg.customers
where Customer_Type is null
group by Age
order by rows_count desc;

select year(try_convert(date,Registration_Date)),count(*) as row_count
from stg.customers
where Customer_Type is null 
group by year(try_convert(date,Registration_Date));

/*
بعد استكشاف عمود نوع العميل كان عندي مشكلة بسيطف في الاول وهي كتابة نوع من ضمن الانواع وحليتها 
ولكن عندي مشكلة القيم الفارغه وحاةلت الاقي نمط اقدر اعوض القيم دي منه لكن مفيش نمط واضح احدد منه
القيم دي ف بالتالي هسيبها زي ما هي 
*/





--Final validation
select count(*) as total_rows
from stg.customers;

select count(*) as Total_Rows,
       sum(case when Customer_ID is null then 1 else 0 end) as Null_Customer_ID,
       sum(case when Customer_Name is null then 1 else 0 end) as Null_Customer_Name,
       sum(case when try_convert(decimal(10,2), Age) < 18 or try_convert(decimal(10,2), Age) > 75
                then 1 else 0 end) as Invalid_Age,
       sum(case when City is not null 
                          and trim(City) not in ('Riyadh','Jeddah','Dammam','Khobar','Madinah','Makkah')
           then 1 else 0 end) as Invalid_City,
       sum(case when Customer_Type is not null
                                   and trim(Customer_Type) not in ('Individual','Investor','Corporate','VIP')
           then 1 else 0 end) as Invalid_Customer_Type
from stg.customers;

select Customer_ID,count(*) as row_count
from stg.customers
group by Customer_ID
having count(*) >1;