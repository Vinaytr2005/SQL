/*
QUESTION 46
TOPIC: DATENAME, YEAR, MONTH, FORMAT, WHERE, IN, BETWEEN, GROUP BY, HAVING
DIFFICULTY: Intermediate
QUESTION:
Find the busiest registration weekdays in each month.
DISPLAY:
1. registration_year
2. month_name
3. weekday_name
4. total_registrations
5. first_registration (earliest registration_date in the format dd-MMM-yyyy)
6. last_registration (latest registration_date in the format dd-MMM-yyyy)
REQUIREMENTS:
1. Use the registrations table only.
2. Include only registration_status IN ('Enrolled', 'Completed') and registration_date BETWEEN '2024-08-01' AND '2024-09-30'.
3. Group by year, month name, and weekday name, and keep only groups having 5 or more registrations.
4. Order by registration_year ASC, total_registrations DESC.
TABLES:
- registrations (registration_id, learner_id, section_id, registration_date, registration_status)
*/

select 
	datepart(year,registration_date) as registration_year,
	format(registration_date,'MMMM') as month_name,
	datename(weekday,registration_date) as weeekday_name,
	count(registration_id) as total_registrations,
	format(min(registration_date),'dd-MMM-yyyy') as first_registration,
	format(max(registration_date),'dd-MMM-yyyy') as last_registration
from registrations 
where registration_status in ('Enrolled', 'Completed') and registration_date between '2024-08-01' and '2024-09-30'
group by datepart(year,registration_date),
	format(registration_date,'MMMM'),
	datename(weekday,registration_date)
having count(registration_id)>=5
order by registration_year asc,total_registrations desc


/*
QUESTION 47
TOPIC: DATEADD, DATEDIFF, GETDATE, EOMONTH, DATEPART, CONCAT, JOIN, IS NOT NULL, NOT IN, TOP
DIFFICULTY: Intermediate
QUESTION:
Prepare a review schedule for the most recent grant awards.
DISPLAY:
1. award_id
2. recipient_name (first_name + ' ' + last_name)
3. award_date
4. review_date (3 months after award_date)
5. days_since_award (DATEDIFF in days from award_date to today)
6. quarter_label (in the format 'Q3-2024', built from DATEPART quarter and YEAR)
REQUIREMENTS:
1. Join grant_awards and learners.
2. Ignore awards where award_status IS NULL and exclude awards where award_status is 'Pending'.
3. Return only the TOP 10 awards ordered by award_date DESC.
TABLES:
- grant_awards (award_id, learner_id, award_name, award_amount, award_date, award_status)
- learners (learner_id, first_name, last_name)
*/

select top 10
	ga.award_id,
	l.first_name + ' '+l.last_name as recipient_name,
	ga.award_date,
	dateadd(month,3,ga.award_date) as review_date,
	datediff(day,ga.award_date,getdate()) as days_since_award,
	concat('Q',datepart(quarter,ga.award_date),'-',datepart(year,ga.award_date)) as quarter_label
from grant_awards ga
join learners l
on l.learner_id=ga.learner_id
where award_status is not null and award_status not in ('Pending')
order by ga.award_date desc

/*
QUESTION 48
TOPIC: String functions, ROUND, DATEDIFF, JOIN, WHERE, BETWEEN, NOT LIKE, GROUP BY, HAVING, TOP
DIFFICULTY: Intermediate
QUESTION:
Prepare a short report of experienced instructors who handle mid-sized class sections.
DISPLAY:
1. instructor_code (first 3 letters of instructor_name in UPPERCASE + '-' + instructor_id)
2. instructor_name
3. dept_name
4. total_sections
5. avg_seat_limit (1 decimal place)
6. years_of_service (DATEDIFF in years from hire_date to today)
REQUIREMENTS:
1. Join instructors, departments, and class_sections.
2. Include only sections whose seat_limit BETWEEN 35 AND 55 and exclude instructors whose instructor_name LIKE '%Rao%'.
3. Group by instructor_id, instructor_name, dept_name, and hire_date, and keep only groups having 2 or more sections.
4. Return only the TOP 5 rows ordered by avg_seat_limit DESC, then instructor_name ASC.
TABLES:
- instructors (instructor_id, instructor_name, dept_id, hire_date)
- departments (dept_id, dept_name)
- class_sections (section_id, instructor_id, seat_limit)
*/

select 
	instructor_code,
	instructor_name,
	dept_name,
	total_sections,
	avg_seat_limit,
	years_of_service
from (
select top 5
	i.instructor_name,
	d.dept_name,
	i.instructor_id,
	i.hire_date,
	concat(upper(left(i.instructor_name,3)),'-',i.instructor_id) as instructor_code,
	count(cs.section_id) as total_sections,
	round(avg(cs.seat_limit),1) as avg_seat_limit,
	datediff(year,i.hire_date,getdate()) as years_of_service
from instructors i
join departments d
on d.dept_id=i.dept_id
join class_sections cs
on cs.instructor_id=i.instructor_id
where cs.seat_limit between 35 and 55 and i.instructor_name not like '%Rao%'
group by i.instructor_name,
	d.dept_name,
	i.instructor_id,
	i.hire_date
having count(cs.section_id)>=2
)t
order by avg_seat_limit desc,instructor_name asc