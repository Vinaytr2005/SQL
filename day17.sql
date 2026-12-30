/*
QUESTION 60
TOPIC: AVG/MIN/MAX/COUNT OVER (PARTITION BY), JOIN, IS NOT NULL, ROUND
DIFFICULTY: Intermediate
QUESTION:
Compare every learner's score with the statistics of the same evaluation.
DISPLAY:
1. learner_id
2. module_title
3. evaluation_name
4. obtained_score
5. evaluation_avg_score (average score of that evaluation, 2 decimal places)
6. evaluation_max_score (highest score of that evaluation)
7. diff_from_avg (obtained_score - evaluation_avg_score, 2 decimal places)
8. learners_in_evaluation (count of learners who have a score in that evaluation)
REQUIREMENTS:
1. Join marks, evaluations, class_sections, and modules.
2. Ignore rows where obtained_score IS NULL.
3. Include only evaluation_name IN ('Midterm', 'Final Exam') and learner_id BETWEEN 1001 AND 1012.
4. Use PARTITION BY evaluation_id in every window function.
5. Order by module_title ASC, evaluation_name ASC, obtained_score DESC.
TABLES:
- marks (mark_id, evaluation_id, learner_id, obtained_score, submission_date)
- evaluations (evaluation_id, section_id, evaluation_name, max_score)
- class_sections (section_id, module_id)
- modules (module_id, module_title)
*/

select 
	m.learner_id,
	md.module_title,
	e.evaluation_name,
	m.obtained_score,
	round(avg(m.obtained_score) over(partition by e.evaluation_id),2) as evaluation_avg_score,
	max(e.max_score) over(partition by e.evaluation_id) as evaluation_max_score,
	round(m.obtained_score-avg(m.obtained_score) over(partition by e.evaluation_id),2) as diff_from_avg,
	count(m.learner_id) over(partition by e.evaluation_id) as learners_in_evaluation
from marks m
join evaluations e
on e.evaluation_id=m.evaluation_id
join class_sections csec
on csec.section_id=e.section_id
join modules md
on md.module_id=csec.module_id
where (m.obtained_score is not null) and (e.evaluation_name in ('Midterm', 'Final Exam')) and (m.learner_id between 1001 and 1012)
order by module_title asc,evaluation_name asc, obtained_score desc

/*
QUESTION 61
TOPIC: SUM(CASE ...) OVER (PARTITION BY ... ORDER BY ...), running count, percentage, JOIN
DIFFICULTY: Intermediate
QUESTION:
Track how absences build up for each learner across class sessions.
DISPLAY:
1. learner_id
2. session_date
3. attendance_status
4. running_absences (number of 'Absent' records of that learner up to this session)
5. total_absences (total 'Absent' records of that learner)
6. running_absence_percent (running_absences * 100.0 / sessions logged so far, 1 decimal place)
REQUIREMENTS:
1. Join attendance_logs and class_sessions.
2. Include only learner_id BETWEEN 1001 AND 1008.
3. Use SUM with CASE inside the window function to count absences, and COUNT(*) OVER for sessions logged so far.
4. Use PARTITION BY learner_id ORDER BY session_date, session_id with ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW for the running values.
5. Order by learner_id ASC, session_date ASC, session_id ASC.
TABLES:
- attendance_logs (attendance_id, session_id, learner_id, attendance_status)
- class_sessions (session_id, section_id, session_date)
*/

select 
	al.learner_id,
	cs.session_date,
	al.attendance_status,
	sum(case
    when al.attendance_status = 'Absent' then 1
    else 0
	end) over (
    partition by al.learner_id
    order by cs.session_date, cs.session_id
    rows between unbounded preceding and current row
	) as running_absences,
	sum(case when al.attendance_status='Absent' then 1 else 0 end ) over(
	partition by al.learner_id )as total_absences,
	count(*) over(partition by al.learner_id
    order by cs.session_date, cs.session_id
    rows between unbounded preceding and current row
	) as sessions_logged_so_far,
	round(
    sum(case
    when al.attendance_status = 'Absent' then 1
    else 0
	end) over (
    partition by al.learner_id
    order by cs.session_date, cs.session_id
    rows between unbounded preceding and current row
	) * 100.0 / count(*) over(partition by al.learner_id
    order by cs.session_date, cs.session_id
    rows between unbounded preceding and current row
	),
    1
) as running_absence_percent
from attendance_logs al
join class_sessions cs
on cs.session_id=al.session_id
where (al.learner_id between 1001 and 1008)
order by learner_id asc, session_date asc,cs.session_id asc



/*
QUESTION 62
TOPIC: COUNT() OVER (PARTITION BY)
DIFFICULTY: Beginner

QUESTION:
Display every learner along with the total number of learners enrolled in their degree program.

DISPLAY:
1. learner_id
2. first_name
3. last_name
4. program_id
5. program_learner_count

REQUIREMENTS:
1. Use COUNT() OVER (PARTITION BY).
2. Do not use GROUP BY.
3. Include all learners.
4. Order by program_id ASC, learner_id ASC.

TABLES:
- learners (learner_id, first_name, last_name, program_id)
*/

select 
	learner_id,
	first_name,
	last_name,
	program_id,
	count(learner_id) over(partition by program_id)
from learners
order by program_id asc, learner_id asc