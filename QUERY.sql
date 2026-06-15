-- query 1
select match_id, fixture, base_ticket_price 
from matches 
where tournament_category = 'Champions League' AND match_status = 'Available';


-- query 2
select user_id, full_name, email
from users
where full_name ilike 'Tanvir%' OR full_name ilike '%Haque%';



-- query 3
select booking_id, user_id, match_id, coalesce(payment_status, 'Action Required') as systematic_status
from bookings
where payment_status is null;



-- query 4
select booking_id, full_name, fixture, total_cost
from bookings
inner join matches on bookings.match_id = matches.match_id
inner join users on bookings.user_id = users.user_id;



-- query 5
select u.user_id as user_id, full_name, b.booking_id
from users as u
left join bookings as b on u.user_id = b.user_id;



-- query 6
select booking_id, match_id, total_cost
from bookings
where total_cost > (
  select avg(total_cost)
  from bookings
);


-- query 7
select match_id, fixture, base_ticket_price
from matches
order by base_ticket_price desc
offset 1
limit 2;