CREATE SCHEMA IF NOT EXISTS
      brighttv_analytics;

USE SCHEMA brighttv_analytics;


SHOW TABLES IN brighttv_analytics;


SELECT *
FROM brighttv_analytics.viewership
LIMIT 10;

SELECT *
FROM brighttv_analytics.user_profiles
LIMIT 10;

DESCRIBE TABLE
brighttv_analytics.viewership;

DESCRIBE TABLE 
brighttv_analytics.user_profiles;


SELECT 
   COUNT(*) AS total_records
   FROM brighttv_analytics.user_profiles
WHERE UserID IS NULL OR 
    Name IS NULL OR
     Surname IS NULL
      OR Email IS NULL OR 
        Gender IS NULL 
        OR Race IS NULL
        OR Province IS NULL 
        OR `Social Media Handle` IS NULL;





SELECT 
   COUNT(*) AS records_with_blanks
 FROM brighttv_analytics.user_profiles
 WHERE TRIM (Name)=''
 OR TRIM (Surname)=''
 OR TRIM(Email)=''
 OR TRIM(Gender)=''
 OR TRIM(Race)=''
 OR TRIM(Province)=''
 OR TRIM(`Social Media Handle`)='';


SELECT 
  SUM (CASE WHEN TRIM(Name)='' THEN 1 ELSE 0 END ) AS blank_names,
    SUM(CASE WHEN TRIM (Surname)='' THEN 1 ELSE 0 END ) AS blank_surnames,
      SUM(CASE WHEN TRIM(Gender)='' THEN 1 ELSE 0 END) AS blank_gender,
        SUM(CASE WHEN TRIM(Race)='' THEN 1 ELSE 0 END) AS blank_race,
         SUM(CASE WHEN TRIM(Province)='' THEN 1 ELSE 0 END) AS blank_province,
          SUM(CASE WHEN TRIM(`Social Media Handle`)='' THEN 1 ELSE 0 END) AS blank_handles
FROM brighttv_analytics.user_profiles;


SELECT
   COUNT(*) AS total_records,
     COUNT(DISTINCT userid4) AS unique_user_ids
FROM brighttv_analytics.viewership;


SELECT 
  COUNT(*) AS total_records,
    COUNT(DISTINCT *) AS unique_records
FROM brighttv_analytics.viewership;



SELECT*,
  COUNT(*) AS duplicate_count
FROM brighttv_analytics.viewership
GROUP BY ALL
HAVING COUNT(*)>1;


CREATE OR REPLACE TABLE
 brighttv_analytics.viewership_clean AS 
 SELECT DISTINCT 
 UserID0,
 Channel2,
 RecordDate2,
 `Duration 2` AS Duration_2,userid4
 FROM brighttv_analytics.viewership;


SELECT
  COUNT(*) AS total_records
FROM brighttv_analytics.viewership_clean;


SELECT
   COUNT(*) AS total_records,
     SUM(CASE WHEN UserID0 IS NULL THEN 1 ELSE 0 END ) AS missing_userid,
      SUM(CASE WHEN Channel2 IS NULL THEN 1 ELSE 0 END ) AS missing_channel,
       SUM(CASE WHEN RecordDate2 IS NULL THEN 1 ELSE 0 END) AS missing_record_date,
        SUM(CASE WHEN Duration_2 IS NULL THEN 1 ELSE 0 END) AS missing_duration,
         SUM(CASE WHEN userid4 IS NULL THEN 1 ELSE 0 END) AS missing_userid4
FROM brighttv_analytics.viewership_clean;


DESCRIBE TABLE
brighttv_analytics.viewership_clean;


SELECT
  Duration_2,
    COUNT(*) AS records
  FROM brighttv_analytics.viewership_clean
  GROUP BY Duration_2
  ORDER BY Duration_2
  LIMIT 10;



SELECT
   MIN(timestampdiff(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2)/1000000.0) AS minimum_seconds,
   MAX(timestampdiff(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2)/1000000.0) AS maximum_seconds,
   AVG(timestampdiff(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2)/1000000.0) AS average_seconds
FROM brighttv_analytics.viewership_clean;


SELECT
  UserID0,
  Channel2,
  RecordDate2,
  timestampdiff(SECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2) AS duration_seconds
FROM brighttv_analytics.viewership_clean
ORDER BY duration_seconds DESC
LIMIT 10;


SELECT
   COUNT(*) AS total_records,
     SUM(CASE
            WHEN Duration_2 < TIMESTAMP '1899-12-31 00:00:00' THEN 1 ELSE 0 END ) AS negative_durations,
        SUM(CASE
               WHEN Duration_2 = TIMESTAMP '1899-12-31 00:00:00' THEN 1 ELSE 0 END) AS zero_durations
FROM brighttv_analytics.viewership_clean;


SELECT
    Channel2,
    COUNT(*) AS zero_duration_records
FROM brighttv_analytics.viewership_clean
WHERE Duration_2 = TIMESTAMP '1899-12-31 00:00:00'
GROUP BY Channel2
ORDER BY zero_duration_records DESC;

SELECT
   COUNT(*) AS total_records,
   COUNT(DISTINCT *) AS unique_records
FROM brighttv_analytics.user_profiles;


SELECT
  COUNT(*) AS total_records,
  SUM(CASE
      WHEN Gender IS NULL OR TRIM(Gender)= '' THEN 1 ELSE 0 END ) AS missing_gender,
  SUM(CASE
       WHEN Race IS NULL OR TRIM(Race) = '' THEN 1 ELSE 0 END ) AS missing_race,
  SUM(CASE
        WHEN Province IS NULL OR TRIM(Province) = '' THEN 1 ELSE 0 END ) AS missing_province
  FROM brighttv_analytics.user_profiles;
  
  
  

CREATE OR REPLACE TABLE
brighttv_analytics.user_profiles_clean AS
SELECT 
UserID,
Name,
Surname,
Email,
Gender,
Race,
Age,
Province,
`Social Media Handle` AS Social_Media_Handle
FROM brighttv_analytics.user_profiles;


SELECT
COUNT(*) AS total_records
FROM brighttv_analytics.user_profiles_clean;


DESCRIBE TABLE
 brighttv_analytics.user_profiles_clean;


DESCRIBE TABLE 
brighttv_analytics.viewership_clean;

SELECT
   COALESCE(NULLIF(TRIM(Gender),''),'Missing') AS gender,
   COUNT(*) AS total_users,
   ROUND(COUNT(*)* 100.0/(SELECT COUNT(*) FROM brighttv_analytics.user_profiles_clean),2) AS percentage
   FROM
    brighttv_analytics.user_profiles_clean
GROUP BY COALESCE(NULLIF(TRIM(Gender),''),'Missing')
ORDER BY total_users DESC;


SELECT
   COALESCE(NULLIF(TRIM(Race),''),'Missing') AS race,
   COUNT(*) AS total_users,
   ROUND(COUNT(*)* 100.0/(SELECT COUNT(*) FROM brighttv_analytics.user_profiles_clean),2) AS percentage
   FROM brighttv_analytics.user_profiles_clean
   GROUP BY COALESCE(NULLIF(TRIM(Race),''),'Missing')
   ORDER BY total_users DESC;



SELECT
    MIN(Age) AS minimum_age,
    MAX(Age) AS maximum_age,
    ROUND(AVG(Age),1) AS average_age
FROM brighttv_analytics.user_profiles_clean;

SELECT
   COUNT(CASE 
     WHEN Age = 0 THEN 1 END ) AS age_zero,
     COUNT(CASE
            WHEN Age > 100 then 1 END ) AS above_100
  FROM brighttv_analytics.user_profiles_clean;


SELECT
   CASE
       WHEN Age < 18 THEN 'Under 18'
         WHEN Age BETWEEN 18 AND 24 THEN '18-24'
          WHEN Age BETWEEN 25 AND 34 THEN '25-34'
           WHEN Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN Age BETWEEN 45 AND 54 THEN '45-54'
            WHEN Age BETWEEN 55 AND 100 THEN '55+'
             ELSE 'Invalid'
                END AS age_group,
        COUNT(*) AS total_users
  FROM brighttv_analytics.user_profiles_clean
  GROUP BY age_group
  ORDER BY total_users DESC;


SELECT 
  COALESCE(NULLIF(TRIM(Province),''),'Missing') AS province,
  COUNT(*) AS total_users
FROM brighttv_analytics.user_profiles_clean
GROUP BY province
ORDER BY total_users DESC;


SELECT
   Province,
   Gender,
   COUNT(*) AS total_users
FROM brighttv_analytics.user_profiles_clean
GROUP BY Province,Gender
ORDER BY Province,total_users DESC;

DESCRIBE TABLE
brighttv_analytics.user_profiles_clean;



DESCRIBE TABLE
brighttv_analytics.user_profiles_clean;


SELECT
    COUNT(*) AS total_users,
    COUNT(Social_Media_Handle) AS users_with_handles,
    COUNT(*)-COUNT(Social_Media_Handle) AS missing_handles
FROM brighttv_analytics.user_profiles_clean;



SELECT
  Social_Media_Handle,
  COUNT(*) AS total
FROM brighttv_analytics.user_profiles_clean
GROUP BY Social_Media_Handle
HAVING COUNT(*) > 1
ORDER BY total DESC;

SELECT
   COUNT(*) AS duplicated_handles
  FROM (SELECT Social_Media_Handle
  FROM brighttv_analytics.user_profiles_clean
  GROUP BY Social_Media_Handle
  HAVING COUNT(*) >1);



SELECT
  Social_Media_Handle,
  COUNT(*) AS total_users,
  COUNT(DISTINCT UserID) AS unique_users
FROM brighttv_analytics.user_profiles_clean
GROUP BY Social_Media_Handle
HAVING COUNT (*) > 1
ORDER BY total_users DESC
LIMIT 5;



SELECT
   COUNT(*) AS repeated_real_handles
   FROM (SELECT Social_Media_Handle
   FROM brighttv_analytics.user_profiles_clean
   WHERE
   LOWER(TRIM(Social_Media_Handle))<> 'none'
   GROUP BY Social_Media_Handle
   HAVING COUNT(*) > 1);


SELECT
  SUM(total_users) AS users_with_repeated_handles
  FROM (SELECT 
  Social_Media_Handle,
  COUNT(*)AS total_users
    FROM brighttv_analytics.user_profiles_clean
      WHERE
         LOWER(TRIM(Social_Media_Handle)) <> 'none'
         GROUP BY Social_Media_Handle
         HAVING COUNT(*) > 1);


SELECT
      Channel2,
      COUNT(*) AS total_views
FROM brighttv_analytics.viewership_clean
GROUP BY Channel2
ORDER BY total_views DESC
LIMIT 10;



SELECT
     Channel2,
     ROUND(SUM(timestampdiff(SECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2))/3600,2) AS total_viewing_hours
  FROM brighttv_analytics.viewership_clean
  GROUP BY Channel2
  ORDER BY total_viewing_hours DESC
  LIMIT 10;
  
  
  SELECT
     CASE
        WHEN timestampdiff(SECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2) = 0 THEN 'Zero Duration' ELSE 'Positive Duration' END AS duration_category,
        COUNT(*) AS total_records
    FROM brighttv_analytics.viewership_clean
    GROUP BY duration_category;



SELECT
    Channel2,
    COUNT(*) AS total_sessions
FROM brighttv_analytics.viewership_clean
GROUP BY Channel2
ORDER BY total_sessions DESC
LIMIT 10;



SELECT 
    TO_DATE(RecordDate2) AS viewing_date,
    COUNT(*) AS total_views
FROM brighttv_analytics.viewership_clean
GROUP BY TO_DATE(RecordDate2)
ORDER BY total_views DESC
LIMIT 10;


SELECT
    DAYNAME(RecordDate2) AS day_name,
    COUNT(*) AS total_views
  FROM brighttv_analytics.viewership_clean
  GROUP BY DAYNAME(RecordDate2)
  ORDER BY total_views DESC;


SELECT
     MONTHNAME(RecordDate2) AS month_name,
     COUNT(*) AS total_views
  FROM brighttv_analytics.viewership_clean
  GROUP BY MONTHNAME(RecordDate2)
  ORDER BY total_views DESC;


SELECT
     UserID0,
       COUNT(*) AS total_views
FROM brighttv_analytics.user_profiles_clean
GROUP BY UserID0
ORDER BY total_views DESC
LIMIT 10;



SELECT
     u.UserID,
     u.Name,
     u.Gender,
     u.Age,
     u.Province,
     v.Channel2,
     COUNT(*) AS total_views
FROM 
brighttv_analytics.user_profiles_clean u
INNER JOIN
brighttv_analytics.viewership_clean v 
ON u.UserID = v.UserID0
GROUP BY u.UserID,
         u.Name,
         u.Gender,
         u.Age,
         u.Province,
         v.Channel2
ORDER BY total_views DESC
LIMIT 10;


SELECT
     u.Province,
     COUNT(*) AS total_views
  FROM brighttv_analytics.user_profiles_clean u 
  INNER JOIN
  brighttv_analytics.viewership_clean v
  ON u.UserID = v.UserID0
  GROUP BY u.Province
  ORDER BY total_views DESC;



SELECT
   u.Gender,
   COUNT(*) AS total_views
FROM brighttv_analytics.user_profiles_clean u 
JOIN brighttv_analytics.viewership_clean v
ON u.UserID = v.UserID0
GROUP BY u.Gender
ORDER BY total_views DESC;



SELECT
  CASE
      WHEN u.Age < 18 THEN 'Under 18'
         WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
           WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
            WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
              WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
              WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
                ELSE 'Invalid'
                END AS age_group,
                  COUNT(*) AS total_views
   
  FROM  brighttv_analytics.user_profiles_clean u 
  JOIN brighttv_analytics.viewership_clean v
  ON u.UserID = v.UserID0
  GROUP BY age_group
  ORDER BY total_views DESC;




SELECT
  CASE
      WHEN u.Age < 18 THEN 'Under 18'
         WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
           WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
            WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
              WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
              WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
                ELSE 'Invalid'
                END AS age_group,
                v.Channel2,
                  COUNT(*) AS total_views
   
  FROM  brighttv_analytics.user_profiles_clean u 
  JOIN brighttv_analytics.viewership_clean v
  ON u.UserID = v.UserID0
  GROUP BY age_group,v.Channel2
  ORDER BY total_views DESC;


SELECT
   Channel2,
   COUNT(*) AS total_views
  FROM brighttv_analytics.viewership_clean
GROUP BY Channel2
ORDER BY total_views DESC
LIMIT 10;


SELECT 
  Channel2,
  ROUND(SUM(timestampdiff(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',Duration_2))/3600000000,2) AS total_watch_hours

  FROM brighttv_analytics.viewership_clean
GROUP BY Channel2
ORDER BY total_watch_hours DESC
LIMIT 10;

SELECT 
   CASE
       WHEN u.Age < 18 THEN 'Under 18'
             WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
                WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
                   WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
       WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
       WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Invalid'
            END AS age_group,v.Channel2,
              COUNT(*) AS total_views
  FROM brighttv_analytics.user_profiles_clean u
    INNER JOIN
      brighttv_analytics.viewership_clean v
        ON u.UserID = UserID0
  GROUP BY age_group,v.Channel2
  ORDER BY age_group,total_views DESC;




WITH Channel_views AS
  (SELECT 
   CASE
       WHEN u.Age < 18 THEN 'Under 18'
             WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
                WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
                   WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
       WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
       WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Invalid'
            END AS age_group,v.Channel2,
              COUNT(*) AS total_views
  FROM brighttv_analytics.user_profiles_clean u
    INNER JOIN
      brighttv_analytics.viewership_clean v
        ON u.UserID = UserID0
  GROUP BY age_group,v.Channel2),
  
            ranked AS (SELECT *,
            ROW_NUMBER()OVER(PARTITION BY age_group
            ORDER BY total_views DESC) AS ranking
            FROM channel_views)
SELECT age_group ,Channel2,total_views
FROM ranked
WHERE ranking <= 3 
ORDER BY age_group,ranking;



SELECT
     u.Gender,v.Channel2,
         COUNT(*) AS total_views
  FROM brighttv_analytics.user_profiles_clean u
  JOIN
     brighttv_analytics.viewership_clean v
     ON u.UserID = v.UserID0
GROUP BY u.Gender,v.Channel2
ORDER BY total_views DESC;


SELECT
   CASE
     WHEN u.Age < 18 THEN 'Under 18'
     WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
           WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
             WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
                WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
                  ELSE 'Invalid'
                    END AS age_group,v.Channel2,
                      COUNT(*) AS total_views
FROM brighttv_analytics.user_profiles_clean u
JOIN 
brighttv_analytics.viewership_clean v
ON u.UserID = v.UserID0
GROUP BY 
  CASE
     WHEN u.Age < 18 THEN 'Under 18'
       WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
          WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
          WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN u.Age BETWEEN 45 AND 54 THEN '45-54'
              WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
                ELSE 'Invalid'
                  END ,v.Channel2
ORDER BY age_group,total_views DESC;



SELECT
   Channel2,
   COUNT(*) AS total_views
FROM brighttv_analytics.viewership_clean
GROUP BY Channel2
ORDER BY total_views DESC;


SELECT
  MONTHNAME(RecordDate2) AS month_name,
    COUNT(*) AS total_views
FROM brighttv_analytics.viewership_clean
GROUP BY MONTHNAME(RecordDate2)
ORDER BY total_views DESC;


SELECT




SELECT
   Province,
   Channel2,
   COUNT(*) AS total_views
FROM brighttv_analytics.user_profiles_clean
JOIN
brighttv_analytics.viewership_clean
ON user_profiles_clean.UserID = viewership_clean.UserID0
GROUP BY Province,Channel2
ORDER BY Province,total_views DESC;


WITH province_channels AS (SELECT
u.Province,
v.Channel2,
COUNT(*) AS total_views
FROM brighttv_analytics.user_profiles_clean u 
JOIN brighttv_analytics.viewership_clean v
ON  u.UserID = v.UserID0
GROUP BY u.Province,v.Channel2)
SELECT * 
FROM province_channels
ORDER BY Province,total_views DESC;



SELECT
   v.UserID0 AS UserID,
   u.Gender,
   u.Race,
  u.Province,
  v.Channel2 AS Channel,
            CAST(v.RecordDate2 AS DATE) AS Viewing_Date,
            MONTHNAME(v.RecordDate2) AS Month_Name,
            DAYNAME(v.RecordDate2) AS Day_Name,
            COUNT(*) AS Total_Views,
SUM(TIMESTAMPDIFF(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',v.Duration_2)/3600000000.0) AS Total_Viewing_Hours
FROM brighttv_analytics.user_profiles_clean u
JOIN brighttv_analytics.viewership_clean v
ON u.UserID = v.UserID0
GROUP BY v.UserID0,
         u.Gender,
         u.Race,
         u.Province,
         v.Channel2,
         CAST(v.RecordDate2 AS DATE),
         MONTHNAME(v.RecordDate2),
         DAYNAME(v.RecordDate2)
  ORDER BY Viewing_Date;

            




SELECT
   viewership_clean.UserID0 AS UserID,
   user_profiles_clean.Gender,
   user_profiles_clean.Race,
  user_profiles_clean.Province,
  viewership_clean.Channel2 AS Channel,Age,
  CASE
     WHEN   Age = 0 THEN 'Age 0-Review'
     WHEN Age BETWEEN 1 AND 17 THEN 'Under 18'
     WHEN Age BETWEEN 18 AND 24 THEN '18-24'
     WHEN Age BETWEEN 25 AND 34 THEN '25-34'
     WHEN Age BETWEEN 35 AND 44 THEN '35-44'
     WHEN Age BETWEEN 45 AND 54 THEN '45-54'
     WHEN Age BETWEEN 55 AND 100 THEN '55+'
     ELSE 'Invalid'
     END AS Age_Group,
            CAST(v.RecordDate2 AS DATE) AS Viewing_Date,
            MONTHNAME(v.RecordDate2) AS Month_Name,
            DAYNAME(v.RecordDate2) AS Day_Name,
            COUNT(*) AS Total_Views,
SUM(TIMESTAMPDIFF(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',v.Duration_2)/3600000000.0) AS Total_Viewing_Hours
FROM brighttv_analytics.user_profiles_clean u
JOIN brighttv_analytics.viewership_clean v
ON u.UserID = v.UserID0
GROUP BY v.UserID0,
         u.Gender,
         u.Race,
         u.Province,
         v.Channel2,
         u.Age,
         CAST(v.RecordDate2 AS DATE),
         MONTHNAME(v.RecordDate2),
         DAYNAME(v.RecordDate2)
  ORDER BY Viewing_Date;



SELECT
     v.UserID0 AS UserID,
     u.Gender,
     u.Race,
     u.Province,
     v.Channel2 AS Channel,
     u.Age,
        CASE
            WHEN u.Age = 0 THEN 'Age 0-Review'
               WHEN u.Age BETWEEN 1 AND 17 THEN 'Under 18'
                 WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
                     WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
                         WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN u.Age BETWEEN 45  AND 54 THEN '45-54'
            WHEN u.Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Invalid'
            END AS Age_Group,
            CAST(v.RecordDate2 AS DATE) AS Viewing_Date,
            MONTHNAME(v.RecordDate2) AS Month_Name,
            DAYNAME(v.RecordDate2) AS Day_Name,
            COUNT(*) AS Total_Views,
            SUM(TIMESTAMPDIFF(MICROSECOND,TIMESTAMP '1899-12-31 00:00:00',v.Duration_2)/36000000.0) AS Total_Viewing_Hours
FROM brighttv_analytics.user_profiles_clean u
JOIN brighttv_analytics.viewership_clean v
 ON u.UserID = v.UserID0
 GROUP BY v.UserID0,
          u.Gender,
          u.Race,
          u.Province,
          v.Channel2,
          u.Age,
CAST(v.RecordDate2 AS DATE),
MONTHNAME(v.RecordDate2),
DAYNAME(v.RecordDate2)
ORDER BY Viewing_Date;






























