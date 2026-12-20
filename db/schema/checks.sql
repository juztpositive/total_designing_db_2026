SET search_path TO saltykov_food, exts, public;
call erase_test_data();
call insert_test_data(10);
select * from get_statistic();
call courier_salary();
select * from how_much_money;