/*
QUESTION 25
TOPIC: String functions (CONCAT, UPPER, LEFT), JOIN, COALESCE, GROUP BY, CASE
DIFFICULTY: Intermediate
QUESTION:
Create an instructor workload report based on seat capacity handled.
DISPLAY:
1. instructor_code (first 3 letters of instructor_name in UPPERCASE + '-' + instructor_id)
2. instructor_name
3. dept_name
4. academic_rank
5. total_sections (distinct count)
6. total_seat_capacity (sum of seat_limit, NULL as 0)
7. load_category ('Heavy' >= 100 seats, 'Moderate' 60-99, 'Light' < 60)
REQUIREMENTS:
1. Join instructors, departments, and class_sections (keep instructors without sections).
2. Group by instructor_id, instructor_name, dept_name, academic_rank.
3. Order by total_seat_capacity DESC.
TABLES:
- instructors (instructor_id, instructor_name, academic_rank, dept_id)
- departments (dept_id, dept_name)
- class_sections (section_id, instructor_id, seat_limit)
*/

select 
	i.instructor_id as instructor_code,
	i.instructor_name as instructor_name,
	dp.dept_name as dept_name,
	i.academic_rank as academic_rank,
	count(distinct cs.section_id) as section_count,
	sum(coalesce(cs.seat_limit,0)) as total_seat_capacity,
	case 
		when sum(coalesce(cs.seat_limit,0))>=100 then 'Heavy'
		when sum(coalesce(cs.seat_limit,0))>=60 then 'moderate'
		else 'Light'
	end as load_category
from instructors i
join departments dp
on i.dept_id=dp.dept_id
join class_sections cs
on cs.instructor_id=i.instructor_id
group by i.instructor_id,i.instructor_name,dp.dept_name,i.academic_rank
order by total_seat_capacity desc


/*
QUESTION 26
TOPIC: Multi-table JOIN, COUNT DISTINCT, WHERE, TOP WITH TIES
DIFFICULTY: Intermediate
QUESTION:
Find the most popular modules based on active registrations.
DISPLAY:
1. module_title
2. credit_units
3. dept_name
4. total_sections (distinct sections offered)
5. total_registrations (excluding 'Dropped')
6. avg_registrations_per_section (2 decimal places)
REQUIREMENTS:
1. Join modules, departments, class_sections, and registrations.
2. Exclude registrations with status 'Dropped'.
3. Return the top 5 modules by total_registrations DESC (include ties).
TABLES:
- modules (module_id, module_title, credit_units, dept_id)
- departments (dept_id, dept_name)
- class_sections (section_id, module_id)
- registrations (registration_id, section_id, registration_status)
*/


select top 5 with ties
module_title,
credit_units,
department_name,
total_sections,
total_registrations,
round(cast(total_registrations AS DECIMAL(10,2))/nullif(total_sections, 0),2) as avg_registrations_per_section
from  (
select
	module_title as module_title,
	m.credit_units as credit_units,
	d.dept_name as department_name,
	count(distinct cs.section_id ) as total_sections,
	count(r.registration_id)as total_registrations
from modules m
join departments d
on d.dept_id=m.dept_id
join class_sections cs
on cs.module_id=m.module_id
join registrations r
on r.section_id=cs.section_id
where  r.registration_status<>'Dropped'
group by module_title,credit_units,dept_name
) as pp
order by total_registrations desc