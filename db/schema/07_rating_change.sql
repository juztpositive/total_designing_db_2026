set search_path to saltykov_food, exts, public;

create or replace function rating_change()
returns trigger
language plpgsql
as $$
declare
    v_entity_id uuid;
    v_entity_type entity_type;
begin
    if tg_op = 'DELETE'
       or (tg_op = 'UPDATE' and
           (old.entity_type, old.entity_id) is distinct from
           (new.entity_type, new.entity_id)) then

        v_entity_id := old.entity_id;
        v_entity_type := old.entity_type;

        if v_entity_type = 'блюдо' then
            update product
            set rating = (
                select round(avg(rating), 2)
                from review
                where entity_type = 'блюдо' and entity_id = v_entity_id
            )
            where product_id = v_entity_id;

        elsif v_entity_type = 'ресторан' then
            update restaurant
            set rating = (
                select round(avg(rating), 2)
                from review
                where entity_type = 'ресторан' and entity_id = v_entity_id
            )
            where restaurant_id = v_entity_id;
        end if;
    end if;

    if tg_op <> 'DELETE' then
        v_entity_id := new.entity_id;
        v_entity_type := new.entity_type;

        if v_entity_type = 'блюдо' then
            update product
            set rating = (
                select round(avg(rating), 2)
                from review
                where entity_type = 'блюдо' and entity_id = v_entity_id
            )
            where product_id = v_entity_id;

        elsif v_entity_type = 'ресторан' then
            update restaurant
            set rating = (
                select round(avg(rating), 2)
                from review
                where entity_type = 'ресторан' and entity_id = v_entity_id
            )
            where restaurant_id = v_entity_id;
        end if;
    end if;

    return null;
end;
$$;

create trigger trg_rating_change
after insert or update or delete on review
for each row execute function rating_change();