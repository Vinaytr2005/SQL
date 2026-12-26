/*
QUESTION 49
TOPIC: ISNULL, COALESCE, CONVERT, DATEDIFF, IS NULL, CASE
DIFFICULTY: Beginner
QUESTION:
Show learner details with missing birth dates replaced by readable values.
DISPLAY:
1. learner_id
2. full_name (first_name + ' ' + last_name)
3. dob_text (date_of_birth in dd-mm-yyyy format, 'Not Available' if NULL)
4. age_in_years (DATEDIFF in years from date_of_birth to today, 0 if NULL)
5. record_status ('Incomplete' if date_of_birth IS NULL, else 'Complete')
REQUIREMENTS:
1. Use the learners table only.
2. Include only learners whose learner_id BETWEEN 1001 AND 1035.
3. Order by learner_id ASC.
TABLES:
- learners (learner_id, first_name, last_name, date_of_birth, admission_date)
*/


select 
	learner_id,
	concat(first_name,' ',last_name) as full_name,
	coalesce(format(date_of_birth,'dd-mm-yyyy'),'Not Available') as dob_text,
	coalesce(datediff(year,date_of_birth,getdate()),0) as age_in_years,
	case 
		when date_of_birth is null then 'Incomplete'
		else 'Complete'
	end as record_status
from learners 
where learner_id between 1001 and 1035
order by learner_id asc


/*
QUESTION 50
TOPIC: ISNULL, COALESCE, CONVERT, ROUND, JOIN, CASE
DIFFICULTY: Beginner
QUESTION:
Show the marks of every evaluation with missing scores and missing submission dates handled.
DISPLAY:
1. mark_id
2. learner_id
3. obtained_score_clean (obtained_score, 0 if NULL)
4. percentage (obtained_score_clean * 100.0 / max_score, 2 decimal places)
5. submission_text (submission_date in dd-mm-yyyy format, 'Not Submitted' if NULL)
6. score_status ('Missing Score' if obtained_score IS NULL, else 'Scored')
REQUIREMENTS:
1. Join marks and evaluations.
2. Include only marks whose mark_id BETWEEN 40001 AND 40600 and whose evaluation_name IN ('Midterm', 'Final Exam').
3. Order by mark_id ASC.
TABLES:
- marks (mark_id, evaluation_id, learner_id, obtained_score, submission_date)
- evaluations (evaluation_id, section_id, evaluation_name, max_score)
*/

select 
	m.mark_id,
	m.learner_id,
	coalesce(m.obtained_score,0) as obtained_score_clean,
	round(coalesce(m.obtained_score,0)*100.0/e.max_score,2) as percentage,
	coalesce(format(m.submission_date,'dd-mm-yyyy'),'Not Submitted') as submission_text,
	case
		when m.obtained_score is null then 'Missing Score'
		else 'Scored'
	end score_status
from marks m
join evaluations e
on e.evaluation_id=m.evaluation_id
where (m.mark_id between 40001 and 40600 ) and (e.evaluation_name in ('Midterm', 'Final Exam'))
order by m.mark_id asc


/*
QUESTION 51
TOPIC: LEFT JOIN, COALESCE, SUM, COUNT, GROUP BY, HAVING
DIFFICULTY: Intermediate
QUESTION:
Show grant funding for every degree program, including learners who never received a grant.
DISPLAY:
1. program_name
2. total_learners (distinct count of learners)
3. learners_with_grant (distinct count of learners who have a grant)
4. total_amount (sum of award_amount, 0 if NULL, 2 decimal places)
5. avg_amount_per_learner (total_amount / total_learners, 2 decimal places)
REQUIREMENTS:
1. Join degree_programs, learners, and grant_awards (keep learners without grants).
2. Group by program_name.
3. Show only programs having 5 or more learners.
4. Order by total_amount DESC, then program_name ASC.
TABLES:
- degree_programs (program_id, program_name)
- learners (learner_id, program_id)
- grant_awards (award_id, learner_id, award_name, award_amount)
*/

select 
	dp.program_name,
	count(distinct l.learner_id) as total_learners,
	count(distinct ga.learner_id) as learners_with_grant,
	round(coalesce(sum(ga.award_amount),0),2) as total_amount,
	round(coalesce(sum(ga.award_amount),0)/count(distinct l.learner_id),2) as avg_amount_per_learner
from degree_programs dp
join learners l
on l.program_id=dp.program_id
left join grant_awards ga
on ga.learner_id=l.learner_id
group by dp.program_name
having count(distinct l.learner_id)>=5
order by total_amount desc,program_name asc

/*
QUESTION 52
TOPIC: IS NULL, IS NOT NULL, CASE inside SUM, NULLIF, JOIN, GROUP BY, HAVING
DIFFICULTY: Intermediate
QUESTION:
Prepare a data quality report showing missing birth dates for every department.
DISPLAY:
1. dept_name
2. total_learners
3. dob_available (count of learners where date_of_birth IS NOT NULL)
4. dob_missing (count of learners where date_of_birth IS NULL)
5. missing_percent (dob_missing * 100.0 / NULLIF(total_learners, 0), 2 decimal places)
REQUIREMENTS:
1. Join learners, degree_programs, and departments.
2. Use SUM with CASE to count available and missing dates.
3. Group by dept_name and show only departments having dob_missing greater than 0.
4. Order by missing_percent DESC.
TABLES:
- learners (learner_id, first_name, last_name, date_of_birth, program_id)
- degree_programs (program_id, program_name, dept_id)
- departments (dept_id, dept_name)
*/

select 
	d.dept_name,
	count(distinct l.learner_id) as total_learners,
	sum(case 
		when date_of_birth is not null then 1
		else 0
	end) as dob_available,
	sum(case 
		when date_of_birth is null then 1
		else 0
	end) as dob_missing,
	round(sum(case when date_of_birth is null then 1 else 0 end) * 100.0 /nullif(count(distinct l.learner_id),0),2) as missing_percent
from learners l
join degree_programs dp
on l.program_id=dp.program_id
join departments d
on d.dept_id=dp.dept_id
group by d.dept_name
having sum(case 
		when date_of_birth is null then 1 else 0
	end) >0
order by missing_percent desc