set search_path to saltykov_food, exts, public;
create or replace procedure insert_test_data(value int)
language plpgsql
as $$
declare
    v_now timestamp := localtimestamp;
    v_start timestamp := v_now - interval '6 months';

    v_streets text[] := array['Ленина','Советская','Мира','Гагарина','Пушкина','Кирова','Победы','Юбилейная','Садовая','Лесная'];
    v_names text[] := array['Иванов','Петров','Сидоров','Кузнецов','Смирнов','Попов','Лебедев','Козлов','Новиков','Морозов'];
    v_first text[] := array['Иван','Пётр','Сергей','Алексей','Дмитрий','Андрей','Максим','Николай','Роман','Егор'];
    v_patr text[] := array['Иванович','Петрович','Сергеевич','Алексеевич','Дмитриевич','Андреевич','Максимович','Николаевич','Романович','Егорович'];
    v_cats text[] := array['Пицца','Суши','Бургеры','Десерты','Напитки','Салаты','Гриль','Паста','Завтраки','Супы'];
    v_rest text[] := array['Пиццерия','Суши-бар','Бургер-хаус','Сладкоежка','Кофейня','Салатная','Мангал','Паста-хаус','Утро','Супница'];
    v_prod text[] := array['Маргарита','Филадельфия','Чизбургер','Тирамису','Капучино','Цезарь','Стейк','Карбонара','Овсянка','Борщ'];

    v_types payment_type[] := enum_range(null::payment_type);
    v_pay_statuses payment_status[] := enum_range(null::payment_status);
    v_order_statuses order_status[] := enum_range(null::order_status);
    v_rest_statuses restaurant_status[] := enum_range(null::restaurant_status);
    v_prod_statuses product_status[] := enum_range(null::product_status);

    v_addr_rest uuid[] := array[]::uuid[];
    v_addr_client uuid[] := array[]::uuid[];
    v_client_ids uuid[] := array[]::uuid[];
    v_rest_ids uuid[] := array[]::uuid[];
    v_cat_ids uuid[] := array[]::uuid[];
    v_courier_ids uuid[] := array[]::uuid[];

    i int;
    j int;
    v_id uuid;
    v_cnt int;
    v_month date;
    v_year int;
    v_mon int;
    v_coef numeric;
    v_delivered int;
    v_sum numeric;
    v_salary numeric;
    v_new_coef numeric;
    v_order_amount numeric;
    v_commission numeric;
    v_total numeric;
    v_order_ts timestamp;
    v_delivery_ts timestamp;
begin
    for i in 1..value loop
        v_id := exts.uuid_generate_v4();
        insert into ADDRESS (address_id, street, house_number, apartment_office)
        values (v_id,
                v_streets[1 + ((i - 1) % array_length(v_streets, 1))],
                (1 + i)::text,
                case when i % 3 = 0 then null else (i::text || 'А') end);
        v_addr_rest := array_append(v_addr_rest, v_id);
    end loop;

    for i in 1..(value * 4) loop
        v_id := exts.uuid_generate_v4();
        insert into ADDRESS (address_id, street, house_number, apartment_office)
        values (v_id,
                v_streets[1 + ((i - 1) % array_length(v_streets, 1))],
                (100 + i)::text,
                case when i % 4 = 0 then null else i::text end);
        v_addr_client := array_append(v_addr_client, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();
        insert into CLIENT (client_id, login, password, phone_number)
        values (v_id,
                'client' || substr(md5(random()::text), 1, 10),
                md5(random()::text),
                lpad((1000000000 + (random() * 8999999999)::bigint % 9000000000)::text, 11, '0')::char(11));
        v_client_ids := array_append(v_client_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();
        insert into COURIER (courier_id, FIO, phone_number, status, hire_date,
                             dismissal_date, coefficient)
        values (v_id,
                v_names[1 + ((i - 1) % array_length(v_names, 1))] || ' ' ||
                v_first[1 + ((i - 1) % array_length(v_first, 1))] || ' ' ||
                v_patr[1 + ((i - 1) % array_length(v_patr, 1))],
                lpad((1000000000 + (random() * 8999999999)::bigint % 9000000000)::text, 11, '0')::char(11),
                case when i = 1 then 'свободен'::courier_status
                     when i % 5 = 0 then 'уволен'::courier_status
                     else (array['свободен','занят','на_доставке']::courier_status[])
                          [1 + ((i - 1) % 3)] end,
                (current_date - (i * 30))::date,
                case when i > 1 and i % 5 = 0 then (current_date - (i * 10))::date else null end,
                0.1);
        v_courier_ids := array_append(v_courier_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();
        insert into PRODUCT_CATEGORY (product_category_id, product_category_name)
        values (v_id, v_cats[1 + ((i - 1) % array_length(v_cats, 1))] || '_' || substr(md5(random()::text), 1, 6));
        v_cat_ids := array_append(v_cat_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();
        insert into RESTAURANT (restaurant_id, restaurant_name, address_id, description,
                                work_start, work_end, company_details, rating, status)
        values (v_id,
                v_rest[1 + ((i - 1) % array_length(v_rest, 1))] || ' ' || substr(md5(random()::text), 1, 6),
                v_addr_rest[i],
                'Описание ресторана ' || i,
                '09:00'::time,
                '22:00'::time,
                'ИНН ' || (1000000000 + i)::text,
                null,
                case when i = 1 then 'активен'::restaurant_status
                     else v_rest_statuses[1 + ((i - 1) % array_length(v_rest_statuses, 1))] end);
        v_rest_ids := array_append(v_rest_ids, v_id);
    end loop;

    for i in 1..(value * 5) loop
        v_id := exts.uuid_generate_v4();
        insert into PRODUCT (product_id, product_name, product_category_id, price,
                             restaurant_id, photo_url, rating, status, description)
        values (v_id,
                v_prod[1 + ((i - 1) % array_length(v_prod, 1))] || ' ' || i,
                v_cat_ids[1 + ((i - 1) % value)],
                (100 + ((i - 1) % 50) * 10)::numeric,
                v_rest_ids[1 + ((i - 1) % value)],
                case when i % 4 = 0 then null else 'https://example.com/photo' || i || '.jpg' end,
                null,
                v_prod_statuses[1 + ((i - 1) % array_length(v_prod_statuses, 1))],
                'Описание блюда ' || i);
    end loop;

    for i in 1..(value * 4) loop
        insert into CLIENT_ADDRESS (client_id, address_id)
        values (v_client_ids[1 + ((i - 1) % value)], v_addr_client[i])
        on conflict do nothing;
    end loop;

    for i in 1..(value * 5) loop
        v_id := exts.uuid_generate_v4();
        v_order_amount := (1000 + ((i - 1) % 40) * 100)::numeric;
        v_commission := round(v_order_amount * 0.1, 2);
        v_total := v_order_amount + v_commission;

        v_order_ts := v_start + (random() * extract(epoch from (v_now - v_start)) * interval '1 second');
        v_delivery_ts := case when i % 3 <> 0 then
            v_order_ts + (random() * extract(epoch from (v_now - v_order_ts)) * interval '1 second')
            else null end;

        insert into "ORDER" (order_id, courier_id, client_id, address_id, restaurant_id,
                             order_timestamp, delivery_timestamp, order_amount, commission,
                             total_amount, status, pay_status, description)
        values (v_id,
                v_courier_ids[1 + ((i - 1) % value)],
                v_client_ids[1 + ((i - 1) % value)],
                v_addr_client[1 + ((i - 1) % (value * 4))],
                v_rest_ids[1 + ((i - 1) % value)],
                v_order_ts,
                v_delivery_ts,
                v_order_amount,
                v_commission,
                v_total,
                case when i % 3 = 0 then 'отменён'::order_status else 'доставлен'::order_status end,
                case when i % 3 = 0 then 'ошибка'::pay_status else 'оплачен'::pay_status end,
                'Заказ ' || i);

        v_cnt := 1 + ((i - 1) % 3);
        for j in 1..v_cnt loop
            insert into ORDER_STRUCTURE (order_id, product_id, quantity)
            select v_id, p.product_id, (1 + (j % 3))::numeric
            from PRODUCT p
            where p.restaurant_id = v_rest_ids[1 + ((i - 1) % value)]
            order by p.product_id
            limit 1 offset (j - 1)
            on conflict do nothing;
        end loop;

        insert into PAYMENT (payment_id, order_id, payment_type, amount,
                             transaction_id, transaction_timestamp, status)
        values (exts.uuid_generate_v4(), v_id,
                v_types[1 + ((i - 1) % array_length(v_types, 1))],
                v_total,
                'tx-' || substr(md5(random()::text), 1, 16),
                v_start + (random() * extract(epoch from (v_now - v_start)) * interval '1 second'),
                case when i % 3 = 0 then 'ошибка'::payment_status else 'успех'::payment_status end);

        if i % 2 = 0 then
            insert into REVIEW (review_id, client_id, review_timestamp, entity_id,
                                entity_type, order_id, description, photo_url, rating)
            values (exts.uuid_generate_v4(),
                    v_client_ids[1 + ((i - 1) % value)],
                    v_start + (random() * extract(epoch from (v_now - v_start)) * interval '1 second'),
                    v_rest_ids[1 + ((i - 1) % value)],
                    'ресторан'::entity_type,
                    v_id,
                    'Отзыв на ресторан по заказу ' || i,
                    case when i % 4 = 0 then null else 'https://example.com/review' || i || '.jpg' end,
                    (1 + ((i - 1) % 5))::numeric);
        end if;
    end loop;

    for i in 1..value loop
        for j in 0..5 loop
            v_month := (date_trunc('month', current_date) - (j || ' months')::interval)::date;
            v_year := extract(year from v_month)::int;
            v_mon := extract(month from v_month)::int;

            select count(*), coalesce(sum(commission), 0)
            into v_delivered, v_sum
            from "ORDER"
            where courier_id = v_courier_ids[i]
              and status = 'доставлен'
              and date_trunc('month', order_timestamp) = v_month;

            select coalesce(
                (select coefficient_used from COURIER_PAY
                 where courier_id = v_courier_ids[i]
                   and year = v_year and month = v_mon),
                0.1)
            into v_coef;

            v_salary := round(v_coef * v_sum, 2);

            insert into COURIER_PAY (year, month, courier_id, amount, coefficient_used)
            values (v_year, v_mon, v_courier_ids[i], v_salary, v_coef)
            on conflict (year, month, courier_id) do update
            set amount = excluded.amount,
                coefficient_used = excluded.coefficient_used;

            v_new_coef := case
                when v_delivered <= 150 then 0.1
                when v_delivered <= 250 then 0.2
                when v_delivered <= 500 then 0.3
                else 0.5
            end;

            if j = 0 then
                update COURIER set coefficient = v_new_coef
                where courier_id = v_courier_ids[i]
                  and status <> 'уволен';
            end if;
        end loop;
    end loop;
end;
$$;