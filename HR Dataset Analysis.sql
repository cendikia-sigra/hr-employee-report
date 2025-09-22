CREATE DATABASE projects;

SELECT * FROM hr;

-- Rename
ALTER TABLE hr
CHANGE COLUMN ï»¿id emp_id VARCHAR(20) NULL;

-- Change format of the data
DESCRIBE hr;

-- change birthdate column format
SELECT birthdate FROM hr;

UPDATE hr
SET birthdate = CASE
	WHEN birthdate LIKE '%/%' THEN date_format(str_to_date(birthdate,'%m/%d/%Y'),'%Y-%m-%d')
    WHEN birthdate LIKE '%-%' THEN date_format(str_to_date(birthdate,'%m-%d-%Y'),'%Y-%m-%d')
    ELSE null
END;

ALTER TABLE hr
MODIFY COLUMN birthdate DATE;

-- change hire_date format
SELECT hire_date FROM hr;

UPDATE hr
SET hire_date = CASE
	WHEN hire_date LIKE '%/%' THEN date_format(str_to_date(hire_date,'%m/%d/%Y'),'%Y-%m-%d')
    WHEN hire_date LIKE '%-%' THEN date_format(str_to_date(hire_date,'%m-%d-%Y'),'%Y-%m-%d')
    ELSE null
END;

ALTER TABLE hr
MODIFY COLUMN hire_date DATE;

-- change termdate format
SELECT termdate FROM hr;

UPDATE hr
SET termdate = date(str_to_date(termdate,'%Y-%m-%d %H:%i:%s UTC'))
WHERE termdate IS NOT NULL AND termdate !='';

-- set the termdate as 1900-01-01 for null column
UPDATE hr
SET termdate = '1900-01-01'
WHERE TRIM(termdate) = '';

ALTER TABLE hr
MODIFY COLUMN termdate DATE;


ALTER TABLE hr ADD COLUMN age INT;

UPDATE hr
SET age = timestampdiff(YEAR, birthdate, CURDATE());

select birthdate, age FROM hr;

SELECT MIN(age) AS youngest, MAX(Age) AS oldest
FROM hr;

SELECT COUNT(*) FROM hr WHERE Age <18;


-- QUESTION
-- 1. What is the gender breakdown of employees in the Company?
SELECT gender, COUNT(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY gender;

-- 2. What is the race/ethnicity breakdown of employees in the company?
SELECT race, count(*) AS count
FROM HR
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY race
ORDER BY count(*) DESC;

-- 3. What is the age distribution of employees in the company?
SELECT min(age) AS youngest, max(age) AS oldest
FROM HR
WHERE age >= 18 AND termdate ='1900-01-01';

SELECT 
	CASE 
		WHEN age >= 18 AND age <=24 THEN '18-24'
        WHEN age >= 25 AND age <=34 THEN '25-34'
        WHEN age >= 35 AND age <=44 THEN '35-44'
        WHEN age >= 45 AND age <=54 THEN '44-54'
        WHEN age >= 55 AND age <=64 THEN '55-64'
        ELSE '65+'
	END AS age_group, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY age_group
ORDER BY age_group;

SELECT 
	CASE 
		WHEN age >= 18 AND age <=24 THEN '18-24'
        WHEN age >= 25 AND age <=34 THEN '25-34'
        WHEN age >= 35 AND age <=44 THEN '35-44'
        WHEN age >= 45 AND age <=54 THEN '44-54'
        WHEN age >= 55 AND age <=64 THEN '55-64'
        ELSE '65+'
	END AS age_group, gender, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY age_group, gender
ORDER BY age_group, gender;

-- 4. How many employees work at headquarters versus remote locations?
SELECT location, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY location;

-- 5. What is the average length of employement fot employees who have been terminated?
SELECT 
	round(avg(datediff(termdate, hire_date))/365,0) AS avg_length_employeement
FROM hr
WHERE termdate <= curdate() AND termdate <> '1900-01-01'AND age>=18;

-- 6. How does the gender distribution vary across departements and job titles?
SELECT department, gender, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY department, gender
ORDER BY department;

-- 7. What is the distribution of job titles across the company?
SELECT jobtitle, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY jobtitle
ORDER BY jobtitle DESC;

-- 8. Which department has the highest turnover rate?
SELECT department, total_count, terminated_count, terminated_count/total_count AS termination_rate
FROM (
	SELECT department, count(*) as total_count, SUM(CASE WHEN termdate <> '1900-01-01' AND termdate <= curdate() THEN 1 ELSE 0 END) AS terminated_count
    FROM hr
    WHERE age >= 18
    GROUP BY department
    ) AS subquery
    ORDER by termination_rate DESC;
    
-- 9. What is the distribution od employees across location by city and state?
SELECT location_state, count(*) AS count
FROM hr
WHERE age >= 18 AND termdate ='1900-01-01'
GROUP BY location_state
ORDER BY count DESC;

-- 10. How has the company's employee count changed over time based on hire and term dates?
SELECT 
	year, 
    hires, 
    terminations, 
    hires - terminations AS net_change, 
    round((hires - terminations)/hires*100,2) AS net_change_percent
FROM (
	SELECT 
		YEAR(hire_date) as year, 
        count(*) as hires, 
        SUM(CASE WHEN termdate <> '1900-01-01' AND termdate <= curdate() THEN 1 ELSE 0 END) AS terminations
	FROM hr
    WHERE age >= 18
    GROUP BY YEAR(hire_date)
    ) AS subquery
ORDER BY year ASC;

-- 11. What is the tenure distribution for each departement?
SELECT department, round(avg(datediff(termdate, hire_date)/365),0) AS avg_tenure
FROM hr
WHERE termdate <= curdate() AND termdate <> '1900-01-01' AND age>= 18
GROUP BY department;