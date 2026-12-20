set search_path to saltykov_food, exts, public;
create or replace procedure erase_test_data()
language plpgsql
as $$
begin
    delete from courier_pay;
    delete from review;
    delete from payment;
    delete from order_structure;
    delete from "order";
    delete from product;
    delete from product_category;
    delete from restaurant;
    delete from client_address;
    delete from client;
    delete from courier;
    delete from address;
end;
$$;