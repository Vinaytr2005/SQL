/*
QUESTION 24
TOPIC: CASE, SUM (conditional aggregation), ROUND, JOIN, GROUP BY
DIFFICULTY: Intermediate
QUESTION:
Summarize learner status distribution and retention for every degree program.
DISPLAY:
1. program_name
2. total_learners
3. active_learners
4. graduated_learners
5. on_leave_learners
6. withdrawn_learners
7. retention_rate (percentage of learners who are Active or Graduated, 1 decimal place)
REQUIREMENTS:
1. Join degree_programs and learners.
2. Use CASE inside SUM for the status counts (watch integer division).
3. Group by program_name and order by retention_rate DESC, then program_name ASC.
TABLES:
- degree_programs (program_id, program_name)
- learners (learner_id, program_id, learner_status)
*/

select 
	program_name,
	total_learners,
	active_learners,
	Graduated_learners,
	On_Leave_learners,
	Withdrawn_learners,
	round(((active_learners+Graduated_learners)*100)/total_learners,1) as retention_rate
from(
select
	dp.program_name as program_name,
	count(l.learner_status) as total_learners,
	sum(
	case
		when l.learner_status='Active' then 1
		else 0
	end
	) as active_learners,
	sum(
	case
		when l.learner_status='Graduated' then 1
		else 0
	end
	) as Graduated_learners,
	sum(
	case
		when l.learner_status='On Leave' then 1
		else 0
	end
	) as On_Leave_learners,
	sum(
	case
		when l.learner_status='Withdrawn' then 1
		else 0
	end
	) as Withdrawn_learners
from degree_programs dp
join learners l
on dp.program_id=l.program_id
group by dp.program_name
) as loi
order by retention_rate desc, program_name asc