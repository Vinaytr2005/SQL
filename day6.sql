/*
QUESTION 22
TOPIC: CASE, ROUND, DATEDIFF, GETDATE, JOIN, GROUP BY
DIFFICULTY: Intermediate
QUESTION:
Summarize active learner enrollment tenure and grant funding by degree program.
DISPLAY:
1. program_name
2. total_learners (distinct count of learners)
3. avg_enrollment_months (average months from enrollment_date to today, 1 decimal place)
4. total_grant_amount (sum of grant amounts, NULL as 0, 2 decimal places)
5. funding_tier ('High Funding' >= 50000, 'Moderate Funding' 15000-49999.99, 'Low Funding' < 15000)
REQUIREMENTS:
1. Join degree_programs, learners, and grant_awards (keep learners without grants).
2. Filter for status = 'Active'.
3. Group by program_name and order by total_grant_amount DESC.
TABLES:
- degree_programs (program_id, program_name)
- learners (learner_id, program_id, enrollment_date, status)
- grant_awards (award_id, learner_id, amount)
*/


select
    dp.program_name,
    count(distinct l.learner_id) as total_learners,
    round(avg(cast(datediff(month, l.admission_date, getdate()) as float)), 1) as avg_enrollment_months,
    round(coalesce(sum(ga.award_amount), 0), 2) as total_grant_amount,
    case 
        when round(coalesce(sum(ga.award_amount), 0), 2) >= 50000 then 'High Funding'
        when round(coalesce(sum(ga.award_amount), 0), 2) between 15000 and 49999.99 then 'Moderate Funding'
        else 'Low Funding'
    end as funding_tier
from degree_programs dp
join learners l
    on l.program_id = dp.program_id
left join grant_awards ga
    on ga.learner_id = l.learner_id
where l.learner_status = 'active'
group by dp.program_name
order by total_grant_amount desc;



/*
QUESTION 23
TOPIC: String functions (CONCAT, UPPER, LEFT, LEN), LIKE, JOIN, GROUP BY, HAVING
DIFFICULTY: Intermediate
QUESTION:
Generate a formatted directory of instructors and their class load based on your schema.
DISPLAY:
1. instructor_code (first 3 letters of instructor_name in UPPERCASE + '-' + instructor_id)
2. full_name (trimmed instructor_name)
3. dept_name
4. section_count (total distinct class sections taught)
REQUIREMENTS:
1. Join instructors, departments, and class_sections (using dept_id).
2. Group by instructor_id, instructor_name, and dept_name.
3. Show only instructors teaching 2 or more class sections, ordered by section_count DESC.
TABLES:
- instructors (instructor_id, instructor_name, email, dept_id)
- departments (dept_id, dept_name)
- class_sections (section_id, instructor_id)
*/

select 
    concat(upper(left(i.instructor_name,3)),'-',i.instructor_id) as instructor_code,
    trim(i.instructor_name) as full_name,
    d.dept_name as department_name,
    count(distinct cs.section_id) as section_count
from instructors i
join departments d
on i.dept_id=d.dept_id
join class_sections cs
on cs.instructor_id=i.instructor_id
group by concat(upper(left(i.instructor_name,3)),'-',i.instructor_id),
    i.instructor_name,
    d.dept_name
having count(distinct cs.section_id)>=2
order by section_count desc