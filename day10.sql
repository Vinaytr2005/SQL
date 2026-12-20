/*
QUESTION 29
TOPIC: CONCAT, UPPER, LOWER
DIFFICULTY: Beginner
QUESTION:
Generate university email IDs and display names for all learners.
DISPLAY:
1. learner_id
2. full_name (first_name + ' ' + last_name)
3. email_id (lowercase first_name + '.' + lowercase last_name + '@university.edu')
4. display_name (last_name in UPPERCASE + ', ' + first_name)
REQUIREMENTS:
1. Use CONCAT for all text joining.
2. Order by last_name ASC, first_name ASC.
TABLES:
- learners (learner_id, first_name, last_name)
*/

select 
	learner_id,
	concat(first_name,' ',last_name) as full_name,
	concat(lower(first_name),'.',lower(last_name),'@university.edu') as email_id,
	concat(upper(last_name),', ',first_name) as display_name
from learners
order by last_name asc, first_name asc


/*
Question 30
Topic: LEN, CASE, JOIN
Difficulty: Beginner
Question
Classify modules by how long their titles are.
Display
1. module_title
2. dept_name
3. title_length
4. title_category ('Long' > 20 characters, 'Medium' 12-20, 'Short' < 12)
Requirements
1. Join modules and departments.
2. Order by title_length DESC, then module_title ASC.
Tables
- modules (module_id, module_title, dept_id)
- departments (dept_id, dept_name)
*/

select 
	m.module_title,
	d.dept_name,
	LEN(m.module_title) as title_length,
	case
		when LEN(m.module_title) >20 then 'Long'
		when LEN(m.module_title)>=12 then 'Medium'
		else 'Short'
	end as title_category
from modules m
join departments d
on d.dept_id=m.dept_id
order by title_length desc, module_title  asc


/*
Question 31
Topic: LEFT, RIGHT, CAST, JOIN
Difficulty: Beginner
Question
Break class section codes into their parts.
Display
1. section_code
2. code_prefix (first 3 characters)
3. section_number (last 3 characters converted to INT)
4. module_title
5. seat_limit
Requirements
1. Join class_sections and modules.
2. Show only sections whose section_number is even.
3. Order by section_number ASC.
Tables
- class_sections (section_id, module_id, section_code, seat_limit)
- modules (module_id, module_title)
*/

select 
	cs.section_code,
	left(cs.section_code,3) as code_prefix,
	cast(right(cs.section_code,3) as int) as section_number,
	m.module_title,
	cs.seat_limit
from class_sections cs
join modules m
on cs.module_id=m.module_id
where cast(right(cs.section_code,3) as int)%2=0
order by section_number asc


/*
Question 32
Topic: SUBSTRING, CHARINDEX, JOIN
Difficulty: Intermediate
Question
Split each instructor's name into first name and last name.
Display
1. instructor_id
2. instructor_name
3. first_name (text before the space)
4. last_name (text after the space)
5. dept_name
Requirements
1. Use CHARINDEX to find the space and SUBSTRING (or LEFT/RIGHT) to split.
2. Join instructors and departments.
3. Order by last_name ASC.
Tables
- instructors (instructor_id, instructor_name, dept_id)
- departments (dept_id, dept_name)
*/

select 
	i.instructor_id,
	i.instructor_name,
	left(i.instructor_name,charindex(' ',i.instructor_name)-1) as first_name,
	substring(i.instructor_name,charindex(' ',i.instructor_name)+1) as last_name,
	d.dept_name as department_name
from instructors i
join departments d
on d.dept_id=i.dept_id	
order by last_name asc

/*
Question 33
Topic: REPLACE, UPPER, LEN, GROUP BY
Difficulty: Intermediate
Question
Create program codes and count the learners in each program.
Display
1. program_name
2. program_code (UPPERCASE program_name with spaces replaced by '_')
3. short_name (program_name with 'Data Science' replaced by 'DS' and 'Computer Science' replaced by
'CS')
4. name_length_without_spaces (LEN of program_name after removing spaces)
5. total_learners
Requirements
1. Join degree_programs and learners (keep programs with no learners).
2. Group by program_name.
3. Order by total_learners DESC.
Tables
- degree_programs (program_id, program_name)
- learners (learner_id, program_id)
*/

select 
	dp.program_name,
	upper(replace(dp.program_name,' ','_')) as program_code,
	replace(replace(dp.program_name,'Data Science','DS'),'Computer Science','CS') as short_name,
	len(replace(dp.program_name,' ','')) as name_length_without_spaces,
	count(distinct l.learner_id) as total_learners
from degree_programs dp
left join learners l
on l.program_id=dp.program_id
group by dp.program_name,
	upper(replace(dp.program_name,' ','_')),
	replace(replace(dp.program_name,'Data Science','DS'),'Computer Science','CS'),
	len(replace(dp.program_name,' ',''))
order by total_learners desc