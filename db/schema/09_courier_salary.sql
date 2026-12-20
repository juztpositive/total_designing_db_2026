set search_path to saltykov_food, exts, public;
create or replace procedure courier_salary()
language plpgsql
as $$
declare
    v_year int := extract(year from current_date)::int;
    v_mon int := extract(month from current_date)::int;
    v_courier record;
    v_delivered int;
    v_sum numeric;
    v_salary numeric;
    v_new_coef numeric;
begin
    for v_courier in select courier_id, coefficient, status from courier loop
        select count(*), coalesce(sum(commission), 0)
        into v_delivered, v_sum
        from "order"
        where courier_id = v_courier.courier_id
          and status = 'доставлен'
          and date_trunc('month', order_timestamp) = date_trunc('month', current_date);

        v_salary := round(v_courier.coefficient * v_sum, 2);

        insert into courier_pay (year, month, courier_id, amount, coefficient_used)
        values (v_year, v_mon, v_courier.courier_id, v_salary, v_courier.coefficient)
        on conflict (year, month, courier_id) do update
        set amount = excluded.amount,
            coefficient_used = excluded.coefficient_used;

        v_new_coef := case
            when v_delivered <= 150 then 0.1
            when v_delivered <= 250 then 0.2
            when v_delivered <= 500 then 0.3
            else 0.5
        end;

        if v_courier.status <> 'уволен' then
            update courier set coefficient = v_new_coef
            where courier_id = v_courier.courier_id;
        end if;
    end loop;
end;
$$;