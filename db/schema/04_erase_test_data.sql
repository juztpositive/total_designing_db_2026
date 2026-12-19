set search_path to saltykov_food, exts, public;
create or replace procedure erase_test_data()
language plpgsql
as $$
begin
    delete from COURIER_PAY;
    delete from REVIEW;
    delete from PAYMENT;
    delete from ORDER_STRUCTURE;
    delete from "ORDER";
    delete from PRODUCT;
    delete from PRODUCT_CATEGORY;
    delete from RESTAURANT;
    delete from CLIENT_ADDRESS;
    delete from CLIENT;
    delete from COURIER;
    delete from ADDRESS;
end;
$$;