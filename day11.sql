/*
Question 34
Topic: LEFT, RIGHT, CAST, CONCAT, JOIN, GROUP BY
Difficulty: Intermediate
Question
Summarize class sections per academic term with extracted year parts.
Display
1. term_label (term_name + ' - ' + academic_year)
2. start_year (first 4 characters of academic_year as INT)
3. end_year (last 4 characters of academic_year as INT)
4. total_sections
5. total_seats (sum of seat_limit)
Requirements
1. Join academic_terms and class_sections.
2. Group by term_name and academic_year.
3. Order by start_year ASC, term_name ASC.
Tables
- academic_terms (term_id, term_name, academic_year)
- class_sections (section_id, term_id, seat_limit)
*/

select 
	concat(at.term_name,' - ',at.academic_year) as term_label,
	cast(left(at.academic_year,4) as int) as start_year,
	cast(right(at.academic_year,4) as int) as end_year,
	count(cs.section_id) as total_sections,
	sum(cs.seat_limit) as total_seats
from academic_terms at
join class_sections cs
on cs.term_id=at.term_id
group by concat(at.term_name,' - ',at.academic_year),
	cast(left(at.academic_year,4) as int),
	cast(right(at.academic_year,4) as int)
order by start_year asc,term_label asc

/*
Question 35
Topic: LIKE, wildcards, LOWER, JOIN
Difficulty: Intermediate
Question
Find learners whose names match specific patterns.
Display
1. learner_id
2. full_name
3. program_name
4. match_reason
Requirements
1. Include learners whose first_name starts with 'A' OR last_name ends with 'a' (case-insensitive using
LOWER).
2. match_reason: 'First name starts with A', 'Last name ends with a', or 'Both'.
3. Join learners and degree_programs.
4. Order by full_name ASC.
Tables
- learners (learner_id, first_name, last_name, program_id)
- degree_programs (program_id, program_name)
*/

select 
	l.learner_id,
	lower(concat(l.first_name,' ',l.last_name)) as full_name,
	dp.program_name,
	case
		when lower(l.first_name) like 'a%' and lower(l.last_name) like '%a' then 'Both'
		when lower(l.first_name) like 'a%' then 'First name starts with A'
		when lower(l.last_name) like '%a' then 'Last name ends with a'
	end match_reason
from learners l
join degree_programs dp
on dp.program_id=l.program_id
where lower(l.first_name) like 'a%' or lower(l.last_name) like '%a'


/*
Question 36
Topic: LEFT, CONCAT, GROUP BY, HAVING
Difficulty: Intermediate
Question
Find initials that are shared by more than one learner.
Display
1. initials (first letter of first_name + first letter of last_name, UPPERCASE)
2. total_learners
3. learner_list_count_by_program (number of distinct programs these learners belong to)
Requirements
1. Join learners and degree_programs.
2. Group by initials.
3. Show only initials with more than 1 learner, ordered by total_learners DESC, then initials ASC.
Tables
- learners (learner_id, first_name, last_name, program_id)
- degree_programs (program_id, program_name)
*/

select 
	upper(concat(left(l.first_name,1),left(l.last_name,1))) as initials,
	count(l.learner_id) as total_learners,
	count(distinct dp.program_id) as learner_list_count_by_program
from learners l
join degree_programs dp
on dp.program_id=l.program_id
group by upper(concat(left(l.first_name,1),left(l.last_name,1)))
having count(l.learner_id)>1
order by total_learners desc, initials asc	

/*
Question 37
Topic: CHARINDEX, SUBSTRING, LEN, JOIN, COALESCE
Difficulty: Intermediate
Question
Analyze grant award names and who received them.
Display
1. award_name
2. first_word (text before the first space)
3. name_length
4. recipient_name (first_name + ' ' + last_name)
5. masked_name (first letter of first_name + '****' + last letter of last_name)
6. award_status (show 'Not Recorded' if NULL)
Requirements
1. Join grant_awards and learners.
2. Order by name_length DESC, then recipient_name ASC.
Tables
- grant_awards (award_id, learner_id, award_name, award_status)
- learners (learner_id, first_name, last_name
*/

select 
	ga.award_name,
	case 
		when CHARINDEX(' ',ga.award_name)=0 then ga.award_name
		else left(ga.award_name,charindex(' ',ga.award_name)-1)
	end as first_word,
	len(ga.award_name) as name_length,
	concat(l.first_name,' ',l.last_name) as recipient_name,
	concat(left(l.first_name,1),'****',right(l.last_name,1)) as masked_name,
	coalesce(ga.award_status,'Not Recorded') as award_status
from grant_awards ga
join learners l
on l.learner_id=ga.learner_id
order by name_length desc,recipient_name asc