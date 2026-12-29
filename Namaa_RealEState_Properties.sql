use Namaa_RealEstate;

-- لو عاوز اعرف عدد الصفوف اللي داخل كل جدول

select 'Properties' as Table_Name, count(*) as Row_Count from raw.properties
union all 
select 'Agents', count(*) from raw.agents
union all
select 'Branches', count(*) from raw.branches
union all
select 'Customers', count(*) from raw.customers
union all
select 'Leads', count(*) from raw.leads
union all
select 'Marketing', count(*) from raw.marketing
union all
select 'Sales', count(*) from raw.sales;

--  لو عاوز اعرف اسم كل عمود داخل الدول ونوعه ويقبل القيم الفارغة ام لا والحجم

select 
    column_name,
    data_type,
    is_nullable,
    character_maximum_length
from information_schema.columns
where table_schema = 'raw'
  and table_name = 'properties'
order by ordinal_position;
-------------------------------------------------
-- لو حبيت اعرف كام قيمه فارغه داخل كل الاعمده داخل الجدول

select
    count(*) - count(Property_ID) as Property_ID_NULLs,
    count(*) - count(Property_Type) as Property_Type_NULLs,
    count(*) - count(City) as City_NULLs,
    count(*) - count(District) as District_NULLs,
    count(*) - count(Bedrooms) as Bedrooms_NULLs,
    count(*) - count(Area_SQM) as Area_SQM_NULLs,
    count(*) - count(Price) as Price_NULLs,
    count(*) - count(Property_Status) as Property_Status_NULLs,
    count(*) - count(Listing_Date) as Listing_Date_NULLs
from raw.properties;



-- لو عاوز اجيب عدد الصفوف بالقيم الفارغه وعدد الصفوف من غير القيم الفارغه و عدد القيم الفارغه و الاشكال الغير منطقيه

select
    count(*) as Total_rows,
    count(City) as Non_null,
    count(*) - count(City) as Null_count,
    sum(
        case
            when City is not null
             and (
                    trim(City) = ''
                    or upper(trim(City)) in
                       ('N/A', 'NA', 'NULL', 'UNKNOWN', '-')
                 )
            then 1
            else 0
        end
    ) as Missing_Indicators
from raw.properties;

select City,count(*) as count
from raw.properties
where City is not null
group by City;



--نفس فكرة العمود اللي فوق بس على عمود مختلف
-- District check

select 
        count(*) as total_rows,
        count(District) as Non_null,
        count(*) - count(District) as Null_count,
        sum(
            case
                when District is not null
                and(
                        trim(District) = ''
                        or upper(trim(District)) in 
                            ('N/A','NA','NULL','UNKNOWN','-')        
                    )
                    then 1
                    else 0
            end
        ) as Missing_Indicators
from raw.properties;

--طب لو ظهر عندي قيم غير معروفه اشوفها ازاي واعدها في نفس الوقت

select 
      District,
      count(*) as count
from raw.properties
where District is not null
and (trim(District) = ''
or upper(trim(District)) in
    ('N/A','NA','NULL','UNKNOWN','-')
    )
group by District
order by count desc;




--لو حبينا نعرف باقي الاعمده ونستكشفها
-- Bedrooms check

select 
      count(*) as Total_rows,
      count(Bedrooms) as Non_null,
      count(*) - count(Bedrooms) as Null_count,
      sum(
            case
                when Bedrooms is not null
                and(
                        trim(Bedrooms) = ''
                or      upper(trim(Bedrooms)) in
                         ('N/A','NA','NULL','UNKNOWN','-')
                  )
                  then 1
                  else 0
              end
            ) as Missing_Indicators
from raw.properties;

--لو حبيت اكمل استكشاف للعمود لان ممكن يكون في قيمه سالب او كلمه جنب الرقم

select 
        Bedrooms,
        count(*) as count
from raw.properties
where Bedrooms is not null
group by Bedrooms
order by count desc;

select
    Bedrooms,
    count(*) as count
from raw.properties
where Bedrooms is not null
  and cast(Bedrooms as decimal(10,2)) <= 0
group by Bedrooms;



--Area_SQM check

select Area_SQM,count(*)
from raw.properties
where Area_SQM is not null
group by Area_SQM
order by count(*);

select Area_SQM , count(*)
from raw.properties
where Area_SQM is not null and cast(Area_SQM as decimal (10,2)) <= 0
group by Area_SQM;

select 
        count(*) as Total_rows,
        count(Area_SQM) as Non_null,
        count(*) - count(Area_SQM) as Null_count,
        sum(
            case
                when Area_SQM is not null
                and (
                        trim(Area_SQM) = ''
                        or upper(trim(Area_SQM)) in
                          ('N/A','NA','NULL','UNKNOWN','-')
                     )
                then 1
                else 0
            end
            ) as Missing_Indicators
from raw.properties
        

select Area_SQM , count(*) as count
from raw.properties
where cast(Area_SQM as decimal (20,2)) is null
group by Area_SQM
order by count desc;
     

select min(cast(Area_SQM as decimal(20,2))) as min_area ,
       max(cast(Area_SQM as decimal(20,2))) as max_area ,
       avg(cast(Area_SQM as decimal(20,2))) as avg_area
from raw.properties;


-- Price check

select Price, count(*) as count
from raw.properties
where Price is not null
group by Price
order by count desc;

select Price, count(*) as count
from raw.properties
where Price is not null and cast(Price as decimal(20,2)) <=0
group by Price;

-- ازاي اعرف القيم الغير رقميه داخل عمود رقمي
-- How can I know non numeric 

select Price, count(*) as count
from raw.properties
where cast(Price as decimal(20,2)) is null and trim(Price) <> ''
group by Price;

-- How can I check min,max,avg value

select 
        min(cast(Price as decimal (30,2))) as min_price,
        max(cast(Price as decimal (38,2))) as max_price,
        avg(cast(Price as decimal (30,2))) as avg_price
from raw.properties

select 
        count(*) as Total_rows,
        count(Price) as Non_null,
        count(*) - count(Price) as Null_count,
        sum(
            case 
                when Price is not null 
                    and (
                         trim(Price) = '' or
                         upper(trim(Price))  in 
                         ('N/A','NA','NULL','UNKNOWN','-')
                         )
                then 1
                else 0
            end
           ) as Missing_Indicators
from raw.properties;

select Price,count(*) as count
from raw.properties
where cast(Price as decimal(20,2)) >= 100000000
group by Price;


-- Property_ID check

select Property_ID, count(*) as count
from raw.properties
where Property_ID is not null
group by Property_ID;

select count(*) as null_count
from raw.properties
where Property_ID is null;

-- Duplicate Property_ID

select Property_ID, count(*) as count
from raw.properties
where Property_ID is not null
group by Property_ID
having count(*) > 1;

-- بعد ما عرفت ان في تكرار لو حبيت اعرف كام صف داخل التكرار وكام صف زياده لان ممكن يكون في حاجه متكرره اربع او خمس مرات

select
    count(*) as Duplicate_IDs,
    sum(total) as Rows_Involved,
    sum(total - 1) as Extra_Rows
from (
    select Property_ID,count(*) as total
    from raw.properties
    group by Property_ID
    having count(*) > 1
) as duplicates;


--Property_Type check

select Property_Type,count(*) as total
from raw.properties
where Property_Type is not null
group by Property_Type;

select count(*) as null_count
from raw.properties where Property_ID is null;


select 
        count(*) as Total_rows,
        count(Property_Type) as Non_null,
        count(*) - count(Property_Type) as Null_count,
        sum(
            case 
                when Property_Type is not null 
                    and (
                         trim(Property_Type) = '' or
                         upper(trim(Property_Type))  in 
                         ('N/A','NA','NULL','UNKNOWN','-')
                         )
                then 1
                else 0
            end
           ) as Missing_Indicators
from raw.properties;


--Property_Status check

select 
        count(*) as Total_rows,
        count(Property_Status) as Non_null,
        count(*) - count(Property_Status) as Null_count,
        sum(
            case 
                when Property_Status is not null 
                    and (
                         trim(Property_Status) = '' or
                         upper(trim(Property_Status))  in 
                         ('N/A','NA','NULL','UNKNOWN','-')
                         )
                then 1
                else 0
            end
           ) as Missing_Indicators
from raw.properties;

select Property_Status,count(*) as total
from raw.properties
where Property_Status is not null
group by Property_Status;


--Listing_Date check


select 
        count(*) as Total_rows,
        count(Listing_Date) as Non_null,
        count(*) - count(Listing_Date) as Null_count,
        sum(
            case 
                when Listing_Date is not null 
                    and (
                         trim(Listing_Date) = '' or
                         upper(trim(Listing_Date))  in 
                         ('N/A','NA','NULL','UNKNOWN','-')
                         )
                then 1
                else 0
            end
           ) as Missing_Indicators
from raw.properties;


select Listing_Date,count(*) as total
from raw.properties
where Listing_Date is not null
group by Listing_Date



-- Data Quality + Basic Transformation

-- Property_ID

select Property_ID, count(*) as total
from raw.properties
group by Property_ID having count(*) > 1
order by total desc;

select *
from raw.properties
where Property_ID in ('P002074','P013841','P021589','P013226','P018401',
                      'P024111','P021825','P021523','P009919','P021872',
                      'P018739','P021269','P021525')
order by Property_ID;

--حبيت اتأكد ان كل حاجه ظهرت مره واحده بس الصفوف المتكرره عشان يبقا الصفين زي بعض مفيش اختلاف لو ظهر رقم غير الواحد يبقا في اختلاف في الصفوف

select Property_ID,count(*) as totalrows,
                   count(distinct(Property_Type)) as Property_count,
                   count(distinct(City)) as City_count,
                   count(distinct(District)) as District_count,
                   count(distinct(Bedrooms)) as Bedrooms_count,
                   count(distinct(Area_SQM)) as Area_count,
                   count(distinct(Price)) as Price_count,
                   count(distinct(Property_Status)) as PropertyStatus_count,
                   count(distinct(Listing_Date)) as ListingDate_count

from raw.properties
group by Property_ID having count(*) >1;

--بعد ما لاحظت ان في اختلاف في بعض الصوف اللي المفروض انها مكرره حبيت اعرف كام صف فيهم اختلاف واي هما

select Property_ID,count(*) as Row_Count,
                   count(distinct concat(Property_Type, '|',City, '|',District, '|',Bedrooms, '|',
                                         Area_SQM, '|',Price, '|',Property_Status, '|',Listing_Date
                                       )) as Distinct_Rows
from raw.properties
group by Property_ID having count(*) > 1
order by Distinct_Rows desc, Property_ID;

--بعد ما عرفتهم هعرضهم عشان اعرف الاختلاف فين وهتعامل معاهم ازاي

select * from raw.properties
where Property_ID in ('P002484','P003807','P004342','P006958','P016570','P017261','P017331')
order by Property_ID;

--هبدأ اتعامل معاهم بقا فهعمل سكيما جديده اشتغل عليها عشان القديمه اعتبرها نسخه محفوظه

--create schema stg;

/*select * 
into stg.properties
from raw.properties;*/

--هنا كنت بتأكد ان النسخه اتعملت صح وصفوفها نفس القديمه

select count(*) as totalrows
from stg.properties;

select count(*) as totalrows
from raw.properties;

--هجيب الصفوف المكرره تكرار تام شبه بعض في كل حاجه واعرف عددهم

select count(*) - 
       count(distinct concat(Property_ID, '|',Property_Type, '|',City, '|',District, '|',Bedrooms, '|',
                             Area_SQM, '|',Price, '|',Property_Status, '|',Listing_Date)
            ) as Exact_Duplicate_Rows
from stg.properties;

--الكود اللي فات ممكن يكون في مشكله مع القيم الفارغه بسبب concat ف هنحلها ب row number

with Duplicates as
(
    select *,row_number() over (partition by 
                                   Property_ID,Property_Type,City,District,Bedrooms,
                                   Area_SQM,Price,Property_Status,Listing_Date
                                   order by (select null)
                                ) as rn
    from stg.properties
)
select count(*) as Exact_Duplicate_Rows
from Duplicates 
where rn > 1;

--بعد ما عرفتت عددهم حبيت اشوفهم ذات نفسهم

with Duplicates as
(
    select *,row_number() over (partition by 
                                   Property_ID,Property_Type,City,District,Bedrooms,
                                   Area_SQM,Price,Property_Status,Listing_Date
                                   order by (select null)
                                ) as rn
    from stg.properties
)
select *
from Duplicates 
where rn > 1;

-- هحذفهم بقا

with Duplicates as
(
    select *,row_number() over (partition by 
                                   Property_ID,Property_Type,City,District,Bedrooms,
                                   Area_SQM,Price,Property_Status,Listing_Date
                                   order by (select null)
                                ) as rn
    from stg.properties
)
delete from Duplicates 
where rn > 1;

select count(*) as STG_Rows
from stg.properties;

--بعد ما حذفت التكرار التام دلوقتي عندي تكرار لكن مش تام 

select Property_ID, count(*) as total
from stg.properties
group by Property_ID having count(*) > 1
order by total desc;

--هقسم الداتا بحيث اعرف هحذف انهي صف وهسيب انهي

select *, case
             when cast(Area_SQM as decimal(20,2)) <= 0 then 'Remove'
             when City is null then 'Remove'
             when cast(Price as decimal(20,2)) = 999999999 then 'Remove'
             else 'Keep'
          end as Action

from stg.properties
where Property_ID in ('P002484','P003807','P004342','P006958','P016570','P017261','P017331')
order by Property_ID;

-- هحذف الصفوف اللي قررت اني احفها بسبب قيمها الغير منطقية

delete from stg.properties
where Property_ID in ('P002484','P003807','P004342','P006958','P016570','P017261','P017331')
and (cast(Area_SQM as decimal(20,2))  <= 0
  or City is null
  or cast(Price as decimal(20,2)) = 999999999);

-- هتأكد من عدد الصفوف بعد ما حذفتهم و هتأكد انهم خلاص ظهروا مره واحده

select count(*) as totalrows
from stg.properties;

select Property_ID, count(*) as total
from stg.properties
where Property_ID in ('P002484','P003807','P004342','P006958','P016570','P017261','P017331')
group by Property_ID;



--Area_SQM

--هنا انا فحصت العمود تاني وظهر قيم غير منطقيه

select count(*) as invalid_data
from stg.properties
where cast(Area_SQM as decimal(20,2)) <=0;

--هنا انا هعرض الصفوف اللي فيها القيم دي وهستكشف اذا كان ينفع قيم تانيه تعوضها ولا احط مكانها null
-- ممكن الافضل من الحذف اني احط قيم فارغه لحد ما ارجع لمدخل البيانات او اي طريقه اعوض القيم 

select top 117 Property_ID,Property_Type,City,District,Bedrooms,
               Area_SQM,Price,Property_Status,Listing_Date
from stg.properties
where cast(Area_SQM as decimal(20,2)) <= 0
order by Property_ID;

-- هنا انا كنت بعمل زي اعادة نظر للقيم اللي هتتحذف و القيم اللي هتتحط مكانها

select Property_ID,Area_SQM as Current_Area,null as New_Area
from stg.properties
where cast(Area_SQM as decimal(20,2)) <= 0;

--هنا انا هستبدل القيم الغير صالحه بقيم فارغه لاني معنديش قيم تعوضها في الوقت الحالي

update stg.properties
set Area_SQM = null
where cast(Area_SQM as decimal (20,2)) <= 0;

-- validation

select count(*) 
from stg.properties
where cast(Area_SQM as decimal(20,2)) <=0;


select count(*) 
from stg.properties
where Area_SQM is null;


--Price

--هنا انا بعيد النظر للقيم من تاني واشوف هل في اخري تعوضها ام انها قيم غير صالحه 

select count(*) 
from stg.properties
where cast(Price as decimal(20,2)) = 999999999;

select * 
from stg.properties
where cast(Price as decimal(20,2)) = 999999999
order by Property_ID;

/*
هنا انا حبيت اجيب اكبر قيمه و اصغر قيمه و المتوسط عشان اتأكد ان القيم فعلا غير منطقيه
لان الفرق هيكون كبير جدا ما بينهم ف بالتالي و لفايدة باقي القيم في باقي الاعمده 
هستبدلهم بقيم فارغه لحين الحصول على قيم منطقيه من احد المصادر المطلعه على البيانات
*/

select min(cast(Price as decimal (20,2))) as min_price,
       max(cast(Price as decimal (20,2))) as max_price,
       avg(cast(Price as decimal (20,2))) as avg_price
from stg.properties
where cast(Price as decimal (20,2)) <> 999999999;

--هحدد القيم اللي هتتحذف و القيم اللي المقابله لها

select Property_ID,Price as Current_Price,null as New_Price
from stg.properties
where cast(Price as decimal(20,2)) = 999999999;

--هحدث البيانات القديمه بالجديده

update stg.properties
set Price = null
where cast(Price as decimal(20,2)) = 999999999;

--validation

select count(*) 
from stg.properties
where cast(Price as decimal(20,2)) = 999999999;


-- City

--reprofiling

select City,count(*) as Row_Count
from stg.properties
group by City
order by Row_Count desc;

select count(*) as City_NULL_Count
from stg.properties
where City is null;

select * from stg.properties where City is null; 

/*
أي أسماء مختلفة تشير إلى نفس المدينة يتم توحيدها إلى اسم قياسي واحد.

riyadh       Riyadh
Riyad        Riyadh
الرياض       Riyadh

Dammam       Dammam
Dammam␠      Dammam

Khobar       Khobar
Al Khobar    Khobar

Madinah      Madinah
Medina       Madinah

Makkah       Makkah
Mecca        Makkah

JEDDAH       Jeddah

NULL → NULL لأننا مش هنخمن المدينة المفقودة.
*/

--preview
--حرف ال (N) اللي جنب الرياض عشان الكلمه عربي فمعناها انها نص unicode
/*
الفلتر اللي تحت اولا هيبعدني عن اي قيم فارغه وبعدين هيفحص باقي الصفوف
وهيدخل على اسم كل مدينه يشيل المسافات ويقارنها بالقيمه القياسيه 
اللي ال case هيحولها لها
فلو طلع الكلمتين متشابهين هيعتبرها سليمه مش محتاجه تغيير 
ولو طلع القيميتن مختلفين هيعتبرها محتاجه تغيير طبقا للشروط اللي انا حطيتهاله
يعني كأننا بنقول هاتلي فقط المدن اللي موجودة فعلًا واللي محتاجة تغيير.
*/

select City as Current_City,
       case
            when trim(City) in ('riyadh', 'Riyad', N'الرياض') then 'Riyadh'
            when trim(City) = 'Dammam' then 'Dammam'
            when trim(City) in ('Khobar', 'Al Khobar') then 'Khobar'
            when trim(City) in ('Madinah', 'Medina') then 'Madinah'
            when trim(City) in ('Makkah', 'Mecca') then 'Makkah'
            when upper(trim(City)) = 'JEDDAH' then 'Jeddah'
            else trim(City)
        end as New_City
from stg.properties
where City is not null 
  and (
       trim(City) <> 
       case
            when trim(City) in ('riyadh', 'Riyad', N'الرياض') then 'Riyadh'
            when trim(City) = 'Dammam' then 'Dammam'
            when trim(City) in ('Khobar', 'Al Khobar') then 'Khobar'
            when trim(City) in ('Madinah', 'Medina') then 'Madinah'
            when trim(City) in ('Makkah', 'Mecca') then 'Makkah'
            when upper(trim(City)) = 'JEDDAH' then 'Jeddah'
            else trim(City)
       end);



select City as Current_City,
       case
            when trim(City) in ('riyadh', 'Riyad', N'الرياض') then 'Riyadh'
            when trim(City) = 'Dammam' then 'Dammam'
            when trim(City) in ('Khobar', 'Al Khobar') then 'Khobar'
            when trim(City) in ('Madinah', 'Medina') then 'Madinah'
            when trim(City) in ('Makkah', 'Mecca') then 'Makkah'
            when upper(trim(City)) = 'JEDDAH' then 'Jeddah'
            else trim(City)
        end as New_City,
        count(*) as Row_Count
from stg.properties
where City is not null
group by City,
         case
            when trim(City) in ('riyadh', 'Riyad', N'الرياض') then 'Riyadh'
            when trim(City) = 'Dammam' then 'Dammam'
            when trim(City) in ('Khobar', 'Al Khobar') then 'Khobar'
            when trim(City) in ('Madinah', 'Medina') then 'Madinah'
            when trim(City) in ('Makkah', 'Mecca') then 'Makkah'
            when upper(trim(City)) = 'JEDDAH' then 'Jeddah'
            else trim(City)
         end
order by New_City, Current_City;

--هحدث البيانات القديمه بالجديده 

update stg.properties
set City =
    case
        when trim(City) in ('riyadh', 'Riyad', N'الرياض') then 'Riyadh'
        when trim(City) = 'Dammam' then 'Dammam'
        when trim(City) in ('Khobar', 'Al Khobar') then 'Khobar'
        when trim(City) in ('Madinah', 'Medina') then 'Madinah'
        when trim(City) in ('Makkah', 'Mecca') then 'Makkah'
        when upper(trim(City)) = 'JEDDAH' then 'Jeddah'
        else trim(City)
    end
where City is not null;

--validation

select City,count(*) as Row_Count
from stg.properties
group by City
order by City;


-- District

select count(*) as total, count(District) as non_null,sum(case when District is null then 1 else 0 end) as null_count
from stg.properties

select  District ,count(*) as total
from stg.properties
group by District


select Property_ID, City, District as Current_District, null as New_District
from stg.properties
where trim(District) in ('N/A', 'Unknown');

update stg.properties
set District = null
where trim(District) in ('N/A', 'Unknown');

--validation

select District,count(*) as Row_Count
from stg.properties
group by District
order by Row_Count desc;

select count(*) as Invalid_District_Values
from stg.properties
where trim(District) in ('N/A', 'Unknown');


--Bedrooms

select count(*) as Total_Rows,count(Bedrooms) as Non_NULL,
       sum(case when Bedrooms is null then 1 else 0 end) as NULL_Count
from stg.properties;

select Bedrooms,count(*) as Row_Count
from stg.properties
group by Bedrooms
order by Bedrooms;


select Property_Type,count(*) as Zero_Bedroom_Rows
from stg.properties
where cast(Bedrooms as decimal(20,2)) = 0
group by Property_Type
order by Zero_Bedroom_Rows desc;


select Property_Type,City,Property_Status,count(*) as Null_Bedrooms
from stg.properties
where Bedrooms is null
group by Property_Type,City,Property_Status
order by Null_Bedrooms desc;


--Listing_Date

select Listing_Date, count(*) as total_rows
from stg.properties
group by Listing_Date
order by total_rows desc


select
    case
        when Listing_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then 'DD-MMM-YYYY'
        when Listing_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            then 'DD/MM/YYYY or MM/DD/YYYY'
        when Listing_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then 'YYYY/MM/DD'
        when Listing_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then 'YYYY-MM-DD'
        else 'Other / Unknown'
    end as Date_Format,
    count(*) as Row_Count
from stg.properties
group by
    case
        when Listing_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then 'DD-MMM-YYYY'
        when Listing_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
            then 'DD/MM/YYYY or MM/DD/YYYY'
        when Listing_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then 'YYYY/MM/DD'
        when Listing_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then 'YYYY-MM-DD'
        else 'Other / Unknown'
    end
order by Row_Count desc;

/*
    106	    DD-MMM-YYYY	    07-Nov-2024
    23	    YYYY-MM-DD	    2023-04-14
    111	    YYYY/MM/DD	    2026/02/27
    103	    DD/MM/YYYY	    21/04/2024
    101	    MM/DD/YYYY	    12/24/2024
*/

select
    case
        when try_convert(int, left(Listing_Date, 2)) > 12
            then 'Definitely DD/MM/YYYY'
        when try_convert(int, substring(Listing_Date, 4, 2)) > 12
            then 'Definitely MM/DD/YYYY'
        else 'Ambiguous'
    end as Date_Interpretation,
    count(*) as Row_Count
from stg.properties
where Listing_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
group by
    case
        when try_convert(int, left(Listing_Date, 2)) > 12
            then 'Definitely DD/MM/YYYY'
        when try_convert(int, substring(Listing_Date, 4, 2)) > 12
            then 'Definitely MM/DD/YYYY'
        else 'Ambiguous'
    end;



select count(*) as Other_Format_Rows
from stg.properties
where Listing_Date not like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
  and Listing_Date not like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
  and Listing_Date not like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
  and Listing_Date not like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]';


select
    Listing_Date,
    case
        when Listing_Date like '[0-9][0-9]-[A-Za-z][A-Za-z][A-Za-z]-[0-9][0-9][0-9][0-9]'
            then try_convert(date, Listing_Date, 106)
        when Listing_Date like '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            then try_convert(date, Listing_Date, 23)
        when Listing_Date like '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]'
            then try_convert(date, Listing_Date, 111)
        when Listing_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
             and try_convert(int, left(Listing_Date, 2)) > 12
            then try_convert(date, Listing_Date, 103)
        when Listing_Date like '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
             and try_convert(int, substring(Listing_Date, 4, 2)) > 12
            then try_convert(date, Listing_Date, 101)
        else null
    end as New_Listing_Date
from stg.properties;


--Property_Type
select Property_Type,count(*) as Row_Count
from stg.properties
group by Property_Type
order by Property_Type;


/*
Apartment   Apartment
APT         Apartment
Apart.      Apartment
شقة         Apartment

Villa       Villa
فلل         Villa

TownHouse   TownHouse
town house   TownHouse

Office      Office

retail      Retail

Shop        Shop
*/


select Property_Type as Current_Property_Type,
    case
        when trim(Property_Type) in
             ('Apartment', 'APT', 'Apart.', N'شقة')
            then 'Apartment'
        when trim(Property_Type) in
             ('Villa', N'فلل')
            then 'Villa'
        when trim(Property_Type) in
             ('TownHouse', 'town house')
            then 'TownHouse'
        when upper(trim(Property_Type)) = 'OFFICE'
            then 'Office'
        when lower(trim(Property_Type)) = 'retail'
            then 'Retail'
        when trim(Property_Type) = 'Shop'
            then 'Shop'
        else trim(Property_Type)
    end as New_Property_Type,
    count(*) as Row_Count

from stg.properties
group by Property_Type,
    case
        when trim(Property_Type) in
             ('Apartment', 'APT', 'Apart.', N'شقة')
            then 'Apartment'
        when trim(Property_Type) in
             ('Villa', N'فلل')
            then 'Villa'
        when trim(Property_Type) in
             ('TownHouse', 'town house')
            then 'TownHouse'
        when upper(trim(Property_Type)) = 'OFFICE'
            then 'Office'
        when lower(trim(Property_Type)) = 'retail'
            then 'Retail'
        when trim(Property_Type) = 'Shop'
            then 'Shop'
        else trim(Property_Type)
    end
order by Current_Property_Type;



update stg.properties
set Property_Type =
    case
        when trim(Property_Type) in
             ('Apartment', 'APT', 'Apart.', N'شقة')
            then 'Apartment'
        when trim(Property_Type) in
             ('Villa', N'فلل')
            then 'Villa'
        when trim(Property_Type) in
             ('TownHouse', 'town house')
            then 'TownHouse'
        when upper(trim(Property_Type)) = 'OFFICE'
            then 'Office'
        when lower(trim(Property_Type)) = 'retail'
            then 'Retail'
        when trim(Property_Type) = 'Shop'
            then 'Shop'
        else trim(Property_Type)
    end;


select Property_Type,count(*) as Row_Count
from stg.properties
group by Property_Type
order by Property_Type;


--Final Profiling

select count(*) as Total_Rows,
    sum(case when Property_ID is null then 1 else 0 end) as Null_Property_ID,
    sum(case when Property_Type is null then 1 else 0 end) as Null_Property_Type,
    sum(case when City is null then 1 else 0 end) as Null_City,
    sum(case when District is null then 1 else 0 end) as Null_District,
    sum(case when Bedrooms is null then 1 else 0 end) as Null_Bedrooms,
    sum(case when Area_SQM is null then 1 else 0 end) as Null_Area,
    sum(case when Price is null then 1 else 0 end) as Null_Price,
    sum(case when Property_Status is null then 1 else 0 end) as Null_Property_Status,
    sum(case when Listing_Date is null then 1 else 0 end) as Null_Listing_Date
from stg.properties;


select count(*) as Total_Rows,
    sum(case when Property_ID is null then 1 else 0 end) As Null_Property_ID,
    sum(case when City is null then 1 else 0 end) as Null_City,
    sum(case when trim(Property_Type) not in
             ('Apartment', 'Office', 'Retail', 'Shop', 'TownHouse', 'Villa')
        then 1 else 0 end) as Invalid_Property_Type,
    sum(case when try_convert(decimal(18,2), Area_SQM) <= 0
        then 1 else 0 end) as Invalid_Area,
    sum(case when try_convert(decimal(18,2), Price) = 999999999
        then 1 else 0 end) as Invalid_Price,
    sum(case when trim(District) in ('N/A', 'Unknown')
        then 1 else 0 end) as Invalid_District,
    sum(case when try_convert(decimal(10,2), Bedrooms) < 0
        then 1 else 0 end) as Invalid_Bedrooms
from stg.properties;