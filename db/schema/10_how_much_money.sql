set search_path to saltykov_food, exts, public;
create or replace view how_much_money as
with recursive bounds as (
    select date_trunc('month', min(order_timestamp))::date min_month,
           date_trunc('month', max(order_timestamp))::date max_month
    from "order" where status = 'доставлен'
),
months as (
    select min_month m from bounds
    union all
    select (m + interval '1 month')::date from months, bounds where m < max_month
),
order_agg as (
    select date_trunc('month', order_timestamp)::date m,
           sum(order_amount) sum_no_commission,
           sum(total_amount) sum_with_commission
    from "order" where status = 'доставлен'
    group by 1
),
pay_agg as (
    select make_date(year, month, 1) m, sum(amount) courier_pay
    from courier_pay group by 1
),
joined as (
    select months.m year_month,
           coalesce(oa.sum_no_commission, 0) sum_no_commission,
           coalesce(oa.sum_with_commission, 0) sum_with_commission,
           coalesce(oa.sum_with_commission, 0) - coalesce(oa.sum_no_commission, 0) commission,
           coalesce(pa.courier_pay, 0) courier_pay
    from months
    left join order_agg oa on oa.m = months.m
    left join pay_agg pa on pa.m = months.m
)
select to_char(year_month, 'YYYY-MM') year_month,
       sum_no_commission,
       sum_with_commission,
       commission,
       lag(commission) over (order by year_month) prev_commission,
       commission - lag(commission) over (order by year_month) commission_diff,
       courier_pay,
       commission - courier_pay net_profit
from joined;