set search_path to saltykov_food, exts, public;
create or replace function check_order_structure_restaurant()
returns trigger as $$
declare
	v_order_restaurant uuid;
	v_product_restaurant uuid;
begin
	select restaurant_id into v_order_restaurant from "ORDER" where order_id = new.order_id;
	select restaurant_id into v_product_restaurant from PRODUCT where product_id = new.product_id;
	if v_order_restaurant is distinct from v_product_restaurant then
		raise exception 'BR-7.3: блюдо % не из ресторана заказа %', new.product_id, new.order_id;
	end if;
	return new;
end;
$$ language plpgsql;

create trigger trg_order_structure_restaurant
before insert or update on ORDER_STRUCTURE
for each row execute function check_order_structure_restaurant();

create or replace function check_review_entity()
returns trigger as $$
begin
	if new.entity_type = 'блюдо' then
		if not exists (select 1 from PRODUCT where product_id = new.entity_id) then
			raise exception 'BR-9.1: блюдо % не существует', new.entity_id;
		end if;
	elsif new.entity_type = 'ресторан' then
		if not exists (select 1 from RESTAURANT where restaurant_id = new.entity_id) then
			raise exception 'BR-9.1: ресторан % не существует', new.entity_id;
		end if;
	elsif new.entity_type = 'заказ' then
		if not exists (select 1 from "ORDER" where order_id = new.entity_id) then
			raise exception 'BR-9.1: заказ % не существует', new.entity_id;
		end if;
	end if;
	return new;
end;
$$ language plpgsql;

create trigger trg_review_entity
before insert or update on REVIEW
for each row execute function check_review_entity();