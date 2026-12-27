/*
QUESTION 53
TOPIC: NULLIF, COALESCE, CASE, GROUP BY, SUM, COUNT
DIFFICULTY: Intermediate
QUESTION:
Group grant awards by a cleaned status where 'Pending' and NULL are treated as the same thing.
DISPLAY:
1. clean_status (COALESCE of NULLIF(award_status, 'Pending') and 'Awaiting Decision')
2. total_awards
3. total_amount
4. avg_amount (2 decimal places)
5. first_award_date (earliest award_date in the format dd-MMM-yyyy)
REQUIREMENTS:
1. Use the grant_awards table only.
2. Group by the cleaned status.
3. Order by total_amount DESC.
TABLES:
- grant_awards (award_id, learner_id, award_name, award_amount, award_date, award_status)
*/

select 
	coalesce(nullif(award_status,'Pending'),'Awaiting Decision') as clean_status,
	count(award_id) as total_awards,
	sum(award_amount) as total_amount,
	round(avg(award_amount),2) as avg_amount,
	format(min(award_date),'dd-MMM-yyy') as first_award_date
from grant_awards
group by coalesce(nullif(award_status,'Pending'),'Awaiting Decision')
order by total_amount desc


/*
QUESTION 54
TOPIC: NULLIF (divide by zero), LEFT JOIN, COALESCE, ROUND, GROUP BY, HAVING
DIFFICULTY: Intermediate
QUESTION:
Calculate seat utilization for every class section without getting a divide by zero error.
DISPLAY:
1. section_code
2. seat_limit
3. active_registrations (count of registrations whose status is not 'Dropped')
4. utilization_percent (active_registrations * 100.0 / NULLIF(seat_limit, 0), 0 if NULL, 1 decimal place)
5. free_seats (seat_limit - active_registrations)
REQUIREMENTS:
1. Join class_sections and registrations (keep sections with no registrations).
2. Count a registration as active only when registration_status <> 'Dropped'.
3. Group by section_code and seat_limit.
4. Order by utilization_percent DESC, then section_code ASC.
TABLES:
- class_sections (section_id, module_id, section_code, seat_limit)
- registrations (registration_id, learner_id, section_id, registration_status)
*/

select 
	cs.section_code,
	cs.seat_limit,
	count(case	
		when r.registration_status <> 'Dropped' then 1
	end)active_registrations,
	coalesce(round(count(case	
		when r.registration_status <> 'Dropped' then 1
	end)*100.0/nullif(seat_limit,0),1),0) as utilization_percent,
	cs.seat_limit-count(case	
		when r.registration_status <> 'Dropped' then 1
	end) as free_seats
from class_sections cs
left join registrations r
on cs.section_id=r.section_id
group by section_code,seat_limit
order by utilization_percent desc, section_code asc

-------------------------------------WINDOW FUNCTION-------------------------------------

/*
QUESTION 55
TOPIC: SUM() OVER (), COUNT() OVER (), AVG() OVER (), ROUND
DIFFICULTY: Beginner
QUESTION:
Show every grant award next to the overall totals of all awards.
DISPLAY:
1. award_id
2. award_name
3. award_amount
4. total_all_awards (sum of award_amount across all rows)
5. avg_all_awards (average award_amount across all rows, 2 decimal places)
6. percent_of_total (award_amount * 100.0 / total_all_awards, 2 decimal places)
REQUIREMENTS:
1. Use the grant_awards table only.
2. Use window functions with an empty OVER () so every row is kept.
3. Order by award_amount DESC, then award_id ASC.
TABLES:
- grant_awards (award_id, learner_id, award_name, award_amount, award_date, award_status
*/

select 
    award_id,
    award_name,
    award_amount,
    sum(award_amount) over() as total_all_awards,
    round(avg(award_amount) over(),2) as avg_all_awards,
    round(award_amount*100.0/sum(award_amount) over(),2) as percent_of_total
from grant_awards
order by award_amount desc,award_id asc

/*
QUESTION 56
TOPIC: COUNT() OVER (PARTITION BY), JOIN, ROUND
DIFFICULTY: Beginner
QUESTION:
Show every learner along with the size of their program and its share of all learners.
DISPLAY:
1. learner_id
2. full_name (first_name + ' ' + last_name)
3. program_name
4. learners_in_program (count of learners in the same program)
5. total_learners (count of all learners)
6. program_share_percent (learners_in_program * 100.0 / total_learners, 2 decimal places)
REQUIREMENTS:
1. Join learners and degree_programs.
2. Use COUNT() OVER (PARTITION BY ...) and COUNT() OVER ().
3. Order by program_name ASC, learner_id ASC.
TABLES:
- learners (learner_id, first_name, last_name, program_id)
- degree_programs (program_id, program_name)
*/

select 
	l.learner_id,
	l.first_name + ' ' +l.last_name as full_name,
	dp.program_name,
	count(l.learner_id) over(partition by dp.program_name) as learners_in_program,
	count(l.learner_id) over() as total_learners,
	round(count(l.learner_id) over(partition by dp.program_name)*100.0/count(l.learner_id) over(),2) as program_share_percent
from learners l
join degree_programs dp
on dp.program_id=l.program_id
order by program_name asc, learner_id asc

/*
QUESTION 57
TOPIC: SUM() OVER (ORDER BY), AVG() OVER (ORDER BY), COUNT() OVER (ORDER BY), ROWS UNBOUNDED PRECEDING
DIFFICULTY: Intermediate
QUESTION:
Show a running total, running average and running count of grant awards in the order they were given.
DISPLAY:
1. award_id
2. award_date
3. award_amount
4. running_total
5. running_avg (2 decimal places)
6. running_count
REQUIREMENTS:
1. Use the grant_awards table only.
2. Use ORDER BY award_date, award_id inside every OVER clause.
3. Write the frame explicitly as ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.
4. Order the final result by award_date ASC, award_id ASC.
TABLES:
- grant_awards (award_id, learner_id, award_name, award_amount, award_date, award_status)
*/

select 
	award_id,
	award_date,
	award_amount,
	sum(award_amount) over(order by award_date, award_id rows between unbounded preceding and current row) as running_total,
	round(avg(award_amount) over(order by award_date, award_id rows between unbounded preceding and current row),2) as running_average,
	count(award_id) over(order by award_date, award_id rows between unbounded preceding and current row) running_count
from grant_awards 
order by award_id asc, award_date asc