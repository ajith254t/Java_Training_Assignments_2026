-- set 1 - retail sales reporting
-- 1. top 5 products by revenue
select
p.product_id,
p.product_name,
sum(oi.quantity * oi.unit_price) as total_revenue
from products p
join order_items oi on p.product_id = oi.product_id
join orders o on oi.order_id = o.order_id
where o.order_status in ('completed', 'delivered')
group by p.product_id, p.product_name
order by total_revenue desc
limit 5;

-- 2. month-wise sales
select
date_format(o.order_date, '%y-%m') as order_month,
count(distinct o.order_id) as total_orders,
sum(oi.quantity * oi.unit_price) as monthly_sales
from orders o
join order_items oi on o.order_id = oi.order_id
group by date_format(o.order_date, '%y-%m')
order by order_month;

-- 3. customers with more than three orders (having)
select
c.customer_id,
c.first_name,
c.last_name,
count(o.order_id) as order_count
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name
having count(o.order_id) > 3
order by order_count desc;

-- 4. average basket value per city
select
c.city,
round(avg(order_total), 2) as avg_basket_value
from customers c
join (
select
o.order_id,
o.customer_id,
sum(oi.quantity * oi.unit_price) as order_total
from orders o
join order_items oi on o.order_id = oi.order_id
group by o.order_id, o.customer_id
) order_totals on c.customer_id = order_totals.customer_id
group by c.city
order by avg_basket_value desc;

-- 5. orders without payment (left join)
select
o.order_id,
o.customer_id,
o.order_date,
o.order_status
from orders o
left join payments pay on o.order_id = pay.order_id
where pay.payment_id is null;

-- 6. customers with no orders
select
c.customer_id,
c.first_name,
c.last_name,
c.email
from customers c
left join orders o on c.customer_id = o.customer_id
where o.order_id is null;

-- 7. product-category revenue share
select
p.category,
sum(oi.quantity * oi.unit_price) as category_revenue,
round((sum(oi.quantity * oi.unit_price) / sum(sum(oi.quantity * oi.unit_price)) over ()) * 100, 2) as revenue_share_pct
from products p
join order_items oi on p.product_id = oi.product_id
group by p.category
order by category_revenue desc;

-- 8. day with the highest sales
select
date(o.order_date) as sales_day,
sum(oi.quantity * oi.unit_price) as daily_sales
from orders o
join order_items oi on o.order_id = oi.order_id
group by date(o.order_date)
order by daily_sales desc
limit 1;

-- 9. customer-friendly output (string, date, and math functions)
select
c.customer_id,
upper(concat(c.first_name, ' ', c.last_name)) as customer_name_caps,
date_format(min(o.order_date), '%b %d, %y') as first_order_formatted,
datediff(curdate(), max(o.order_date)) as days_since_last_order,
round(sum(oi.quantity * oi.unit_price), 2) as total_spent_rounded
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
group by c.customer_id, c.first_name, c.last_name;

-- 10. null behaviour in count(*), count(col), sum, and avg
select
count(*) as total_rows,
count(pay.amount_paid) as non_null_payments,
sum(pay.amount_paid) as sum_of_payments,
avg(pay.amount_paid) as avg_ignoring_nulls,
round(sum(ifnull(pay.amount_paid, 0)) / count(*), 2) as avg_treating_null_as_zero
from payments pay;




-- set 2 - insurance policy reporting
-- 1. policies expiring in the next 30 days
select
p.policy_id,
p.policy_number,
c.first_name,
c.last_name,
p.expiry_date,
datediff(p.expiry_date, curdate()) as days_left
from policies p
join customers c on p.customer_id = c.customer_id
where p.policy_status = 'active'
and p.expiry_date between curdate() and date_add(curdate(), interval 30 day)
order by p.expiry_date;

-- 2. premium per product
select
pr.product_id,
pr.product_name,
sum(pm.premium_amount) as total_premium
from products pr
join policies p on pr.product_id = p.product_id
join premiums pm on p.policy_id = pm.policy_id
group by pr.product_id, pr.product_name
order by total_premium desc;

-- 3. customers with more than one active policy
select
c.customer_id,
c.first_name,
c.last_name,
count(p.policy_id) as active_policy_count
from customers c
join policies p on c.customer_id = p.customer_id
where p.policy_status = 'active'
group by c.customer_id, c.first_name, c.last_name
having count(p.policy_id) > 1
order by active_policy_count desc;

-- 4. claim ratio per product
select
pr.product_id,
pr.product_name,
coalesce(sum(cl.claim_amount), 0) as total_claims,
coalesce(sum(pm.premium_amount), 0) as total_premiums,
round((coalesce(sum(cl.claim_amount), 0) / nullif(sum(pm.premium_amount), 0)) * 100, 2) as claim_ratio_pct
from products pr
left join policies p on pr.product_id = p.product_id
left join premiums pm on p.policy_id = pm.policy_id
left join claims cl on p.policy_id = cl.policy_id
group by pr.product_id, pr.product_name
order by claim_ratio_pct desc;

-- 5. policies without claims
select
p.policy_id,
p.policy_number,
p.customer_id,
p.policy_status
from policies p
left join claims cl on p.policy_id = cl.policy_id
where cl.claim_id is null;

-- 6. average premium by age band
select
case
when timestampdiff(year, c.date_of_birth, curdate()) < 25 then 'under 25'
when timestampdiff(year, c.date_of_birth, curdate()) between 25 and 34 then '25-34'
when timestampdiff(year, c.date_of_birth, curdate()) between 35 and 49 then '35-49'
when timestampdiff(year, c.date_of_birth, curdate()) between 50 and 64 then '50-64'
else '65+'
end as age_band,
round(avg(pm.premium_amount), 2) as avg_premium
from customers c
join policies p on c.customer_id = p.customer_id
join premiums pm on p.policy_id = pm.policy_id
group by age_band
order by avg_premium desc;

-- 7. monthly new policies
select
date_format(p.start_date, '%y-%m') as start_month,
count(p.policy_id) as new_policies
from policies p
group by date_format(p.start_date, '%y-%m')
order by start_month;

-- 8. top-5 agents by premium
select
a.agent_id,
a.agent_name,
sum(pm.premium_amount) as total_agent_premium
from agents a
join policies p on a.agent_id = p.agent_id
join premiums pm on p.policy_id = pm.policy_id
group by a.agent_id, a.agent_name
order by total_agent_premium desc
limit 5;

-- 9. age bands and masked policy numbers (date_add, datediff, case, concat, substring)
select
p.policy_id,
concat(repeat('*', greatest(char_length(p.policy_number) - 4, 0)), right(p.policy_number, 4)) as masked_policy_number,
concat(substring(p.policy_number, 1, 2), '****', substring(p.policy_number, char_length(p.policy_number) - 1, 2)) as alt_masked_policy,
datediff(date_add(p.start_date, interval 1 year), p.start_date) as one_year_span_days,
case
when floor(datediff(curdate(), c.date_of_birth) / 365.25) < 30 then 'young adult'
when floor(datediff(curdate(), c.date_of_birth) / 365.25) < 55 then 'mid career'
else 'senior'
end as customer_age_band
from policies p
join customers c on p.customer_id = c.customer_id;

-- 10. products with claim ratio above 60 percent (group by + having)
select
pr.product_id,
pr.product_name,
sum(cl.claim_amount) as total_claims,
sum(pm.premium_amount) as total_premiums,
round((sum(cl.claim_amount) / nullif(sum(pm.premium_amount), 0)) * 100, 2) as claim_ratio_pct
from products pr
join policies p on pr.product_id = p.product_id
join premiums pm on p.policy_id = pm.policy_id
join claims cl on p.policy_id = cl.policy_id
group by pr.product_id, pr.product_name
having (sum(cl.claim_amount) / nullif(sum(pm.premium_amount), 0)) * 100 > 60
order by claim_ratio_pct desc;

-- 11. cross join example (e.g., product x age band or reporting matrix)
select
pr.product_name,
ab.age_band
from products pr
cross join (
select 'under 25' as age_band
union all
select '25-34'
union all
select '35-49'
union all
select '50-64'
union all
select '65+'
) ab
order by pr.product_name, ab.age_band;




-- set 3 - telecom usage and billing
-- 1. total call minutes per plan
select
pl.plan_id,
pl.plan_name,
sum(cr.call_duration_minutes) as total_call_minutes
from plans pl
join subscribers s on pl.plan_id = s.plan_id
join call_records cr on s.subscriber_id = cr.subscriber_id
group by pl.plan_id, pl.plan_name
order by total_call_minutes desc;

-- 2. subscribers exceeding their data limit
select
s.subscriber_id,
s.full_name,
pl.plan_name,
pl.data_limit_gb,
sum(u.data_used_gb) as total_data_used_gb
from subscribers s
join plans pl on s.plan_id = pl.plan_id
join data_usage u on s.subscriber_id = u.subscriber_id
group by s.subscriber_id, s.full_name, pl.plan_name, pl.data_limit_gb
having sum(u.data_used_gb) > pl.data_limit_gb
order by total_data_used_gb desc;

-- 3. month-wise revenue
select
date_format(i.invoice_date, '%y-%m') as billing_month,
count(i.invoice_id) as invoice_count,
sum(i.total_amount) as monthly_revenue
from invoices i
where i.payment_status in ('paid', 'settled')
group by date_format(i.invoice_date, '%y-%m')
order by billing_month;

-- 4. invoices overdue by more than 15 days
select
i.invoice_id,
i.subscriber_id,
s.full_name,
i.due_date,
i.total_amount,
datediff(curdate(), i.due_date) as days_overdue
from invoices i
join subscribers s on i.subscriber_id = s.subscriber_id
where i.payment_status <> 'paid'
and i.due_date < date_sub(curdate(), interval 15 day)
order by days_overdue desc;

-- 5. subscribers with no usage
select
s.subscriber_id,
s.full_name,
s.circle,
s.plan_id
from subscribers s
left join call_records cr on s.subscriber_id = cr.subscriber_id
left join data_usage u on s.subscriber_id = u.subscriber_id
where cr.call_id is null
and u.usage_id is null;

-- 6. arpu (average revenue per user) by circle
select
s.circle,
count(distinct s.subscriber_id) as total_subscribers,
round(sum(i.total_amount) / nullif(count(distinct s.subscriber_id), 0), 2) as arpu
from subscribers s
left join invoices i on s.subscriber_id = i.subscriber_id
group by s.circle
order by arpu desc;

-- 7. plan popularity
select
pl.plan_id,
pl.plan_name,
count(s.subscriber_id) as subscriber_count
from plans pl
left join subscribers s on pl.plan_id = s.plan_id
group by pl.plan_id, pl.plan_name
order by subscriber_count desc;

-- 8. top-10 data consumers
select
s.subscriber_id,
s.full_name,
s.circle,
sum(u.data_used_gb) as total_data_gb
from subscribers s
join data_usage u on s.subscriber_id = u.subscriber_id
group by s.subscriber_id, s.full_name, s.circle
order by total_data_gb desc
limit 10;

-- 9. format invoice numbers and calculate due-date status (string & date functions)
select
i.invoice_id,
concat('inv-', lpad(cast(i.invoice_id as char), 6, '0'), '-', date_format(i.invoice_date, '%y%m')) as formatted_invoice_no,
i.due_date,
datediff(i.due_date, curdate())