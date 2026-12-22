/*
question 38
topic: round, ceiling, floor, cast, join
difficulty: beginner

question:
convert each evaluation's scores into percentages and round them in different ways.

display:
1. evaluation_name
2. module_title
3. max_score
4. weight_percentage
5. weighted_marks_out_of_100
6. rounded_up
7. rounded_down

requirements:
1. join evaluations, class_sections, and modules.
2. use distinct so each evaluation_name and module_title combination appears only once.
3. order by weighted_marks_out_of_100 desc, then module_title asc.

tables:
- evaluations (evaluation_id, section_id, evaluation_name, max_score, weight_percentage)
- class_sections (section_id, module_id)
- modules (module_id, module_title)
*/

select
    evaluation_name,
    module_title,
    max_score,
    weight_percentage,
    weighted_marks_out_of_100,
    ceiling(t.weighted_marks_out_of_100) as rounded_up,
    floor(t.weighted_marks_out_of_100) as rounded_down
from (
    select distinct
        e.evaluation_name,
        m.module_title,
        e.max_score,
        e.weight_percentage,
        round(
            cast(e.max_score as decimal(10,2)) * e.weight_percentage / 100,
            2
        ) as weighted_marks_out_of_100
    from evaluations e
    join class_sections cs
        on e.section_id = cs.section_id
    join modules m
        on m.module_id = cs.module_id
) t
order by weighted_marks_out_of_100 desc, module_title asc;


/*
question 39
topic: round, ceiling, floor
difficulty: beginner

question:
show the weighted marks of every evaluation and round them in different ways.

display:
1. evaluation_id
2. evaluation_name
3. max_score
4. weight_percentage
5. weighted_marks
6. rounded_up
7. rounded_down

requirements:
1. use the evaluations table only.
2. order by weighted_marks desc, then evaluation_id asc.

tables:
- evaluations (evaluation_id, section_id, evaluation_name, max_score, weight_percentage)
*/

select
    evaluation_id,
    evaluation_name,
    max_score,
    weight_percentage,
    weighted_marks,
    ceiling(weighted_marks) as rounded_up,
    floor(weighted_marks) as rounded_down
from (
    select
        evaluation_id,
        evaluation_name,
        max_score,
        weight_percentage,
        round(
            cast(max_score as decimal(10,2)) * weight_percentage / 100,
            2
        ) as weighted_marks
    from evaluations
) t
order by weighted_marks desc, evaluation_id asc;


/*
question 40
topic: abs, sign, round
difficulty: beginner

question:
compare each obtained score with half of the maximum score.

display:
1. mark_id
2. obtained_score
3. max_score
4. half_of_max
5. difference
6. absolute_difference
7. result_sign

requirements:
1. join marks and evaluations.
2. ignore rows where obtained_score is null.
3. order by absolute_difference desc.

tables:
- marks (mark_id, evaluation_id, learner_id, obtained_score)
- evaluations (evaluation_id, max_score)
*/

select
    m.mark_id,
    m.obtained_score,
    e.max_score,
    round(
        cast(e.max_score as decimal(10,2)) / 2,
        2
    ) as half_of_max,
    round(
        m.obtained_score - cast(e.max_score as decimal(10,2)) / 2,
        2
    ) as difference,
    abs(
        round(
            m.obtained_score - cast(e.max_score as decimal(10,2)) / 2,
            2
        )
    ) as absolute_difference,
    sign(
        m.obtained_score - cast(e.max_score as decimal(10,2)) / 2
    ) as result_sign
from marks m
join evaluations e
    on e.evaluation_id = m.evaluation_id
where m.obtained_score is not null
order by absolute_difference desc;


/*
question 41
topic: modulo (%), ceiling, power, sqrt
difficulty: intermediate

question:
split class section seats into batches of 25 and calculate extra number values.

display:
1. section_code
2. seat_limit
3. full_batches
4. leftover_seats
5. total_batches_needed
6. seats_squared
7. seats_square_root

requirements:
1. use the class_sections table only.
2. show only sections where leftover_seats > 0.
3. order by seat_limit desc.

tables:
- class_sections (section_id, module_id, section_code, seat_limit)
*/

select
    section_code,
    seat_limit,
    seat_limit / 25 as full_batches,
    seat_limit % 25 as leftover_seats,
    ceiling(seat_limit / 25.0) as total_batches_needed,
    power(seat_limit, 2) as seats_squared,
    round(sqrt(cast(seat_limit as float)), 2) as seats_square_root
from class_sections
where seat_limit % 25 > 0
order by seat_limit desc;


/*
question 42
topic: round, ceiling, floor, coalesce
difficulty: intermediate

question:
calculate the deduction and net amount for every grant award.

display:
1. award_id
2. award_name
3. award_amount (null as 0)
4. deduction_amount (5.5 percent of award_amount, 2 decimal places)
5. net_amount (award_amount - deduction_amount, 2 decimal places)
6. net_in_thousands_rounded_up
7. net_in_thousands_rounded_down

requirements:
1. use the grant_awards table only.
2. be careful with integer division.
3. order by net_amount desc.

tables:
- grant_awards (award_id, learner_id, award_name, award_amount, award_status)
*/

select
    award_id,
    award_name,
    coalesce(award_amount, 0) as award_amount,
    round(
        coalesce(award_amount, 0) * 0.055,
        2
    ) as deduction_amount,
    round(
        coalesce(award_amount, 0) -
        (coalesce(award_amount, 0) * 0.055),
        2
    ) as net_amount,
    ceiling(
        (coalesce(award_amount, 0) -
        (coalesce(award_amount, 0) * 0.055)) / 1000.0
    ) as net_in_thousands_rounded_up,
    floor(
        (coalesce(award_amount, 0) -
        (coalesce(award_amount, 0) * 0.055)) / 1000.0
    ) as net_in_thousands_rounded_down
from grant_awards
order by net_amount desc;
