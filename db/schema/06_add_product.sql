set search_path to saltykov_food, exts, public;
create or replace procedure add_product(
    p_restaurant_id uuid,
    p_product_category_id uuid,
    p_product_name varchar,
    p_price numeric,
    p_rating numeric default null,
    p_status product_status default 'доступно',
    p_description text default null,
    p_photo_url text default null
)
language plpgsql
as $$
begin
    if not exists (select 1 from RESTAURANT where restaurant_id = p_restaurant_id) then
        raise exception 'Ресторан % не существует', p_restaurant_id;
    end if;
    if not exists (select 1 from PRODUCT_CATEGORY where product_category_id = p_product_category_id) then
        raise exception 'Категория % не существует', p_product_category_id;
    end if;
    if p_price < 0 then
        raise exception 'Цена не может быть отрицательной: %', p_price;
    end if;
    if p_rating is not null and (p_rating < 0 or p_rating > 5) then
        raise exception 'Рейтинг должен быть от 0 до 5: %', p_rating;
    end if;

    insert into PRODUCT (product_id, product_name, product_category_id, price,
                         restaurant_id, photo_url, rating, status, description)
    values (exts.uuid_generate_v4(), p_product_name, p_product_category_id, p_price,
            p_restaurant_id, p_photo_url, p_rating, p_status, p_description);
end;
$$;