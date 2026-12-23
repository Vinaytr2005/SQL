/*
QUESTION 43
TOPIC: JOIN, WHERE, IN, BETWEEN, LIKE, GROUP BY, HAVING, TOP, String functions, Number functions, Date functions
DIFFICULTY: Advanced
QUESTION:
Prepare a program-wise learner summary for selected cohorts.
DISPLAY:
1. program_code (first 3 letters of program_name in UPPERCASE + '-' + length of program_name without spaces)
2. dept_name
3. total_learners (distinct count of learners)
4. total_cohorts (distinct count of cohort_year)
5. avg_age_years (average of DATEDIFF in years from date_of_birth to today, 1 decimal place)
6. first_admission (earliest admission_date in the format dd-MMM-yyyy)
7. last_admission_month_end (EOMONTH of latest admission_date)
REQUIREMENTS:
1. Join learners, degree_programs, and departments.
2. Include only learners whose cohort_year is BETWEEN 2023 AND 2025 and learner_status IN ('Active', 'Graduated').
3. Exclude learners whose last_name LIKE 'S%' and ignore rows where date_of_birth is NULL.
4. Group by program_name and dept_name, and keep only groups having 2 or more learners.
5. Return only the TOP 5 rows ordered by total_learners DESC, then program_code ASC.
TABLES:
- learners (learner_id, first_name, last_name, date_of_birth, admission_date, program_id, cohort_year, learner_status)
- degree_programs (program_id, program_name, dept_id)
- departments (dept_id, dept_name)
*/


select top 5
	concat(upper(left(dp.program_name,3)),'-',len(replace(dp.program_name,' ',''))) as program_code,
	d.dept_name as department_name,
	count(distinct l.learner_id) as total_learners,
	count(distinct l.cohort_year) as total_cohorts,
	cast(avg(datediff(year,l.date_of_birth,getdate())) as decimal(10,1)) as avg_age_years,
	format(min(l.admission_date),'dd-MMM-yyyy') as first_admission,
	eomonth(max(l.admission_date)) as last_admission_month_end
from learners l
join degree_programs dp
on l.program_id=dp.program_id
join departments d
on dp.dept_id=d.dept_id
where (l.cohort_year between 2023 and 2025) 
and (l.learner_status='Active' or l.learner_status='Graduated') 
and (l.last_name not like 'S%') 
and l.date_of_birth is not null
group by dp.program_name,d.dept_name
having count(distinct l.learner_id)>=2
order by total_learners desc,program_code asc


/*
QUESTION 44
TOPIC: JOIN, WHERE, IN, BETWEEN, LIKE, NOT, GROUP BY, HAVING, TOP, Number functions, String functions, Date functions
DIFFICULTY: Advanced
QUESTION:
Prepare a grant funding report by program and award type.
DISPLAY:
1. program_name
2. award_name
3. total_awards
4. total_amount
5. avg_amount (ROUND to 1 decimal place)
6. deduction_amount (5.5 percent of total_amount, 2 decimal places)
7. net_in_thousands (CEILING of (total_amount - deduction_amount) / 1000)
8. first_award_month (DATENAME month of the earliest award_date)
9. last_award_month_end (EOMONTH of the latest award_date)
REQUIREMENTS:
1. Join grant_awards, learners, and degree_programs.
2. Include only awards whose award_status IN ('Disbursed', 'Approved') and award_amount BETWEEN 10000 AND 40000.
3. Include only award_name values that LIKE '%Grant%' OR LIKE '%Scholarship%'.
4. Group by program_name and award_name, and keep only groups having total_amount greater than 20000.
5. Return only the TOP 8 rows ordered by total_amount DESC, then program_name ASC.
TABLES:
- grant_awards (award_id, learner_id, award_name, award_amount, award_date, award_status)
- learners (learner_id, program_id)
- degree_programs (program_id, program_name)
*/

select top 8
	dp.program_name,
	ga.award_name as award_name,
	count(distinct ga.award_id) as total_award,
	sum(ga.award_amount) as total_amount,
	round(avg(ga.award_amount), 1) as avg_amount,
	round(sum(ga.award_amount)*0.055,2) as deduction_amount,
	ceiling((sum(ga.award_amount)-sum(ga.award_amount)*0.055)/1000.0) as net_in_thousands,
	datename(month,min(ga.award_date)) as first_award_month,
	eomonth(max(ga.award_date)) as last_award_month_end
from grant_awards ga
join learners l
on l.learner_id=ga.learner_id
join degree_programs dp
on dp.program_id=l.program_id
where (ga.award_status in ('Disbursed', 'Approved')) 
and (ga.award_amount between 10000 and 40000)
and (ga.award_name like '%Grant%' or ga.award_name like '%Scholarship%')
group by dp.program_name,
	ga.award_name
having sum(ga.award_amount)>20000
order by total_amount desc, program_name asc

/*
QUESTION 45
TOPIC: JOIN, WHERE, IN, BETWEEN, NOT LIKE, IS NOT NULL, GROUP BY, HAVING, TOP, Number functions, String functions, Date functions
DIFFICULTY: Advanced
QUESTION:
Prepare an exam performance report by module and evaluation type.
DISPLAY:
1. module_code (first 3 letters of module_title in UPPERCASE + '-' + LEN of module_title)
2. module_title
3. evaluation_name
4. total_submissions
5. avg_percentage (obtained_score * 100.0 / max_score, 2 decimal places)
6. highest_score
7. lowest_score
8. score_range (ABS of highest_score - lowest_score)
9. first_submission_month (DATENAME month of the earliest submission_date)
REQUIREMENTS:
1. Join marks, evaluations, class_sections, and modules.
2. Ignore rows where obtained_score IS NULL.
3. Include only evaluation_name IN ('Midterm', 'Final Exam') and submission_date BETWEEN '2024-10-01' AND '2024-12-31'.
4. Exclude modules whose module_title LIKE '%Analytics%'.
5. Group by module_title and evaluation_name, and keep only groups having 5 or more submissions and avg_percentage greater than 40.
6. Return only the TOP 10 rows ordered by avg_percentage DESC, then module_title ASC.
TABLES:
- marks (mark_id, evaluation_id, learner_id, obtained_score, submission_date)
- evaluations (evaluation_id, section_id, evaluation_name, max_score)
- class_sections (section_id, module_id)
- modules (module_id, module_title)
*/

select top 10
	concat(upper(left(md.module_title,3)),'-',len(replace(md.module_title,' ',''))) as module_code,
	md.module_title,
	e.evaluation_name,
	count(m.mark_id) as total_submissions,
	round(avg(m.obtained_score*100.0/e.max_score),2) as avg_percentage,
	max(m.obtained_score) as highest_score,
	min(m.obtained_score) as lowest_score,
	ABS(max(m.obtained_score) - min(m.obtained_score))  as score_range,
	datename(month,min(m.submission_date)) as first_submission_month
from marks m
join evaluations e
on m.evaluation_id=e.evaluation_id
join class_sections cs
on cs.section_id=e.section_id
join modules md
on md.module_id=cs.module_id
where (m.obtained_score is not null)
and (e.evaluation_name in ('Midterm', 'Final Exam'))
and m.submission_date between '2024-10-01' and '2024-12-31'
and md.module_title not like '%Analytics%'
group by concat(upper(left(md.module_title,3)),'-',len(replace(md.module_title,' ',''))),
module_title,evaluation_name
having count(m.mark_id)>=5 and avg(m.obtained_score*100.0/e.max_score)>40
order by avg_percentage desc,module_title asc