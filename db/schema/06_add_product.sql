create or replace procedure saltykov_food.add_product(
    in p_restaurant_id uuid,
    in p_product_category_id uuid,
    in p_product_name varchar,
    in p_price numeric,
    in p_rating numeric default null,
    in p_status saltykov_food.product_status default 'доступно',
    in p_description text default null,
    in p_photo_url text default null,
    inout p_product_id uuid default null
)
language plpgsql
as $$
begin
    insert into saltykov_food.product (
        restaurant_id,
        product_category_id,
        product_name,
        price,
        rating,
        status,
        description,
        photo_url
    )
    values (
        p_restaurant_id,
        p_product_category_id,
        p_product_name,
        p_price,
        p_rating,
        p_status,
        p_description,
        p_photo_url
    )
    returning product_id into p_product_id;
end;
$$;