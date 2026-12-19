set search_path to saltykov_food, exts, public;
create or replace function rating_change()
returns trigger
language plpgsql
as $$
declare
    v_entity_id uuid;
    v_entity_type entity_type;
begin
    if tg_op = 'DELETE' then
        v_entity_id := old.entity_id;
        v_entity_type := old.entity_type;
    elsif tg_op = 'UPDATE' then
        if old.entity_type = 'блюдо' and old.entity_id <> new.entity_id then
            update PRODUCT set rating = (
                select round(avg(rating), 2) from REVIEW
                where entity_type = 'блюдо' and entity_id = old.entity_id
            ) where product_id = old.entity_id;
        elsif old.entity_type = 'ресторан' and old.entity_id <> new.entity_id then
            update RESTAURANT set rating = (
                select round(avg(rating), 2) from REVIEW
                where entity_type = 'ресторан' and entity_id = old.entity_id
            ) where restaurant_id = old.entity_id;
        end if;
        v_entity_id := new.entity_id;
        v_entity_type := new.entity_type;
    else
        v_entity_id := new.entity_id;
        v_entity_type := new.entity_type;
    end if;

    if v_entity_type = 'блюдо' then
        update PRODUCT set rating = (
            select round(avg(rating), 2) from REVIEW
            where entity_type = 'блюдо' and entity_id = v_entity_id
        ) where product_id = v_entity_id;
    elsif v_entity_type = 'ресторан' then
        update RESTAURANT set rating = (
            select round(avg(rating), 2) from REVIEW
            where entity_type = 'ресторан' and entity_id = v_entity_id
        ) where restaurant_id = v_entity_id;
    end if;

    return null;
end;
$$;

create trigger trg_rating_change
after insert or update or delete on REVIEW
for each row execute function rating_change();