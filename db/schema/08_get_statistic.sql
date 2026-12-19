set search_path to saltykov_food, exts, public;
create or replace function get_statistic()
returns table (
    restaurant_name varchar,
    best_product_name varchar,
    total_amount numeric,
    avg_amount numeric,
    best_user varchar
)
language sql
as $$
    with delivered as (
        select o.order_id, o.restaurant_id, o.client_id, o.total_amount
        from "ORDER" o
        where o.status = 'доставлен'
    ),
    rest_agg as (
        select d.restaurant_id, sum(d.total_amount) total_amount, avg(d.total_amount) avg_amount
        from delivered d group by d.restaurant_id
    ),
    prod_agg as (
        select d.restaurant_id, os.product_id, sum(os.quantity) qty
        from delivered d
        join ORDER_STRUCTURE os on os.order_id = d.order_id
        group by d.restaurant_id, os.product_id
    ),
    best_prod as (
        select distinct on (restaurant_id) restaurant_id, product_id
        from prod_agg order by restaurant_id, qty desc, random()
    ),
    client_agg as (
        select d.restaurant_id, d.client_id, count(*) cnt
        from delivered d group by d.restaurant_id, d.client_id
    ),
    best_client as (
        select distinct on (restaurant_id) restaurant_id, client_id
        from client_agg order by restaurant_id, cnt desc, random()
    )
    select r.restaurant_name,
           p.product_name,
           ra.total_amount,
           ra.avg_amount,
           c.login
    from RESTAURANT r
    left join rest_agg ra on ra.restaurant_id = r.restaurant_id
    left join best_prod bp on bp.restaurant_id = r.restaurant_id
    left join PRODUCT p on p.product_id = bp.product_id
    left join best_client bc on bc.restaurant_id = r.restaurant_id
    left join CLIENT c on c.client_id = bc.client_id;
$$;