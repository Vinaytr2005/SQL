/*
QUESTION 27
TOPIC: AVG, ROUND, CONCAT, CASE, JOIN, GROUP BY, NULL handling
DIFFICULTY: Intermediate
QUESTION:
Calculate each learner's overall performance percentage and assign a grade band.
DISPLAY:
1. learner_id
2. full_name (first_name + ' ' + last_name)
3. program_name
4. evaluations_attempted (count of marks with a non-NULL score)
5. avg_percentage (average of obtained_score / max_score * 100, 2 decimal places)
6. grade_band ('A' >= 80, 'B' 65-79.99, 'C' 50-64.99, 'D' < 50)
REQUIREMENTS:
1. Join learners, degree_programs, marks, and evaluations.
2. Ignore marks where obtained_score is NULL.
3. Order by avg_percentage DESC.
TABLES:
- learners (learner_id, first_name, last_name, program_id)
- degree_programs (program_id, program_name)
- marks (mark_id, evaluation_id, learner_id, obtained_score)
- evaluations (evaluation_id, max_score)
*/
with learner_performance as (
select
	l.learner_id,
	concat(l.first_name,' ',l.last_name) as full_name,
	dp.program_name as program_name,
	count(m.obtained_score) as evaluations_attempted,
	avg((m.obtained_score * 100.0) / e.max_score) as avg_percentage
from learners l
join degree_programs dp
on dp.program_id=l.program_id
join marks m
on m.learner_id=l.learner_id
join evaluations e
on m.evaluation_id=e.evaluation_id
group by l.learner_id,
	concat(l.first_name,' ',l.last_name),
	dp.program_name
)
select
    *,
    case
        when avg_percentage >= 80 then 'A'
        when avg_percentage >= 65 then 'B'
        when avg_percentage >= 50 then 'C'
        else 'D'
    end as grade_band
from learner_performance
order by avg_percentage desc;




/*
QUESTION 28
TOPIC: Conditional aggregation, HAVING, CAST, JOIN
DIFFICULTY: Intermediate
QUESTION:
Identify learners at risk because of low attendance.
DISPLAY:
1. learner_id
2. full_name
3. total_sessions_logged
4. sessions_attended ('Present' and 'Late' both count as attended)
5. attendance_percentage (1 decimal place)
6. risk_flag ('Critical' < 60, 'Warning' 60-74.99)
REQUIREMENTS:
1. Join learners and attendance_logs.
2. Show only learners with attendance_percentage below 75.
3. Order by attendance_percentage ASC.
TABLES:
- learners (learner_id, first_name, last_name)
- attendance_logs (attendance_id, session_id, learner_id, attendance_status)
*/

with learner_attendance as (
    select
        l.learner_id,
        concat(l.first_name, ' ', l.last_name) as full_name,
        count(al.session_id) as total_sessions_logged,
        sum(
            case
                when al.attendance_status in ('Present', 'Late')
                then 1
                else 0
            end
        ) as sessions_attended
    from learners l
    join attendance_logs al
        on l.learner_id = al.learner_id
    group by
        l.learner_id,
        concat(l.first_name, ' ', l.last_name)
),
attendance_summary as (
    select
        *,
        round(
            cast(sessions_attended * 100.0 as decimal(10,2))
            / nullif(total_sessions_logged, 0), 1
        ) as attendance_percentage
    from learner_attendance
)
select
    learner_id,
    full_name,
    total_sessions_logged,
    sessions_attended,
    attendance_percentage,
    case
        when attendance_percentage < 60 then 'Critical'
        when attendance_percentage < 75 then 'Warning'
    end as risk_flag
from attendance_summary
where attendance_percentage < 75
order by attendance_percentage asc;
