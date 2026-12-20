set search_path to saltykov_food, exts, public;

create or replace procedure insert_test_data(value int)
language plpgsql
as $$
declare
    v_now timestamp := localtimestamp;
    v_start timestamp := date_trunc('month', current_date - interval '5 months');

    v_streets text[] := array[
        'Ленина', 'Советская', 'Мира', 'Гагарина', 'Пушкина',
        'Кирова', 'Победы', 'Юбилейная', 'Садовая', 'Лесная'
    ];
    v_names text[] := array[
        'Иванов', 'Петров', 'Сидоров', 'Кузнецов', 'Смирнов',
        'Попов', 'Лебедев', 'Козлов', 'Новиков', 'Морозов'
    ];
    v_first text[] := array[
        'Иван', 'Пётр', 'Сергей', 'Алексей', 'Дмитрий',
        'Андрей', 'Максим', 'Николай', 'Роман', 'Егор'
    ];
    v_patr text[] := array[
        'Иванович', 'Петрович', 'Сергеевич', 'Алексеевич', 'Дмитриевич',
        'Андреевич', 'Максимович', 'Николаевич', 'Романович', 'Егорович'
    ];
    v_cats text[] := array[
        'Пицца', 'Суши', 'Бургеры', 'Десерты', 'Напитки',
        'Салаты', 'Гриль', 'Паста', 'Завтраки', 'Супы'
    ];
    v_rest text[] := array[
        'Пиццерия', 'Суши-бар', 'Бургер-хаус', 'Сладкоежка', 'Кофейня',
        'Салатная', 'Мангал', 'Паста-хаус', 'Утро', 'Супница'
    ];
    v_prod text[] := array[
        'Маргарита', 'Филадельфия', 'Чизбургер', 'Тирамису', 'Капучино',
        'Цезарь', 'Стейк', 'Карбонара', 'Овсянка', 'Борщ'
    ];

    v_payment_types payment_type[] := enum_range(null::payment_type);
    v_rest_statuses restaurant_status[] := enum_range(null::restaurant_status);
    v_product_statuses product_status[] := enum_range(null::product_status);
    v_order_statuses order_status[] := enum_range(null::order_status);
    v_pay_statuses pay_status[] := enum_range(null::pay_status);
    v_payment_statuses payment_status[] := enum_range(null::payment_status);
    v_courier_statuses courier_status[] := enum_range(null::courier_status);
    v_entity_types entity_type[] := enum_range(null::entity_type);

    v_rest_addresses uuid[] := array[]::uuid[];
    v_client_addresses uuid[] := array[]::uuid[];
    v_client_ids uuid[] := array[]::uuid[];
    v_courier_ids uuid[] := array[]::uuid[];
    v_category_ids uuid[] := array[]::uuid[];
    v_restaurant_ids uuid[] := array[]::uuid[];

    v_id uuid;
    v_order_id uuid;
    v_order_ts timestamp;
    v_delivery_ts timestamp;
    v_order_amount numeric;
    v_commission numeric;
    v_total numeric;
    v_coef numeric;
    v_new_coef numeric;
    v_delivered int;
    v_commission_sum numeric;
    v_month date;
    v_year int;
    v_mon int;
    i int;
    j int;
begin
    if value is null or value <= 0 then
        raise exception 'value must be greater than zero';
    end if;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();

        insert into address (address_id, street, house_number, apartment_office)
        values (
            v_id,
            v_streets[1 + ((i - 1) % array_length(v_streets, 1))],
            (i + 1)::text,
            case when i % 3 = 0 then null else i::text || 'А' end
        );

        v_rest_addresses := array_append(v_rest_addresses, v_id);
    end loop;

    for i in 1..(value * 4) loop
        v_id := exts.uuid_generate_v4();

        insert into address (address_id, street, house_number, apartment_office)
        values (
            v_id,
            v_streets[1 + ((i - 1) % array_length(v_streets, 1))],
            (100 + i)::text,
            case when i % 4 = 0 then null else i::text end
        );

        v_client_addresses := array_append(v_client_addresses, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();

        insert into client (client_id, login, password, phone_number)
        values (
            v_id,
            'client_' || substr(md5(random()::text), 1, 12),
            md5(random()::text),
            lpad(
                (1000000000 + floor(random() * 8999999999))::bigint::text,
                11,
                '0'
            )::char(11)
        );

        v_client_ids := array_append(v_client_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();

        insert into courier (
            courier_id, last_name, first_name, middle_name,
            phone_number, status, hire_date, dismissal_date, coefficient
        )
        values (
            v_id,
            v_names[1 + ((i - 1) % array_length(v_names, 1))],
            v_first[1 + ((i - 1) % array_length(v_first, 1))],
            v_patr[1 + ((i - 1) % array_length(v_patr, 1))],
            lpad(
                (1000000000 + floor(random() * 8999999999))::bigint::text,
                11,
                '0'
            )::char(11),
            v_courier_statuses[
                array_position(v_courier_statuses, 'свободен'::courier_status)
            ],
            (current_date - (180 + floor(random() * 180)::int))::date,
            null,
            0.1
        );

        v_courier_ids := array_append(v_courier_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();

        insert into product_category (product_category_id, product_category_name)
        values (
            v_id,
            v_cats[1 + ((i - 1) % array_length(v_cats, 1))] ||
            '_' || substr(md5(random()::text), 1, 6)
        );

        v_category_ids := array_append(v_category_ids, v_id);
    end loop;

    for i in 1..value loop
        v_id := exts.uuid_generate_v4();

        insert into restaurant (
            restaurant_id, restaurant_name, address_id,
            description, work_start, work_end,
            inn, ogrn, bank_account, rating, status
        )
        values (
            v_id,
            v_rest[1 + ((i - 1) % array_length(v_rest, 1))] ||
            '_' || substr(md5(random()::text), 1, 6),
            v_rest_addresses[i],
            'Тестовый ресторан ' || i,
            '09:00'::time,
            '22:00'::time,
            right('770000000000' || i::text, 12),
            right('1027700000000' || i::text, 13),
            right('40702810000000000000' || i::text, 20),
            null,
            v_rest_statuses[1]
        );

        v_restaurant_ids := array_append(v_restaurant_ids, v_id);
    end loop;

    for i in 1..(value * 5) loop
        v_id := exts.uuid_generate_v4();

        insert into product (
            product_id, product_name, product_category_id, price,
            restaurant_id, photo_url, rating, status, description
        )
        values (
            v_id,
            v_prod[1 + ((i - 1) % array_length(v_prod, 1))] || '_' || i,
            v_category_ids[1 + ((i - 1) % value)],
            (300 + ((i - 1) % 50) * 10)::numeric,
            v_restaurant_ids[1 + ((i - 1) % value)],
            case when i % 4 = 0 then null
                 else 'https://example.com/product/' || i end,
            null,
            v_product_statuses[1],
            'Тестовое блюдо ' || i
        );
    end loop;

    for i in 1..(value * 4) loop
        insert into client_address (client_id, address_id)
        values (
            v_client_ids[1 + ((i - 1) % value)],
            v_client_addresses[i]
        );
    end loop;

    for i in 1..(value * 5) loop
        v_order_id := exts.uuid_generate_v4();

        v_order_ts :=
            v_start +
            floor(random() * extract(epoch from (v_now - v_start))) *
            interval '1 second';

        v_delivery_ts :=
            v_order_ts +
            floor(random() * extract(epoch from (v_now - v_order_ts))) *
            interval '1 second';

        select sum(p.price * 2)
        into v_order_amount
        from (
            select price
            from product
            where restaurant_id = v_restaurant_ids[1 + ((i - 1) % value)]
            order by product_id
            limit 3
        ) p;

        v_commission := round(v_order_amount * 0.1, 2);
        v_total := v_order_amount + v_commission;

        insert into "order" (
            order_id, courier_id, client_id, address_id, restaurant_id,
            order_timestamp, delivery_timestamp,
            order_amount, commission, total_amount,
            status, pay_status, description
        )
        values (
            v_order_id,
            v_courier_ids[1 + ((i - 1) % value)],
            v_client_ids[1 + ((i - 1) % value)],
            v_client_addresses[1 + ((i - 1) % value)],
            v_restaurant_ids[1 + ((i - 1) % value)],
            v_order_ts,
            v_delivery_ts,
            v_order_amount,
            v_commission,
            v_total,
            v_order_statuses[
                array_position(v_order_statuses, 'доставлен'::order_status)
            ],
            v_pay_statuses[
                array_position(v_pay_statuses, 'оплачен'::pay_status)
            ],
            'Тестовый заказ ' || i
        );

        for j in 0..2 loop
            insert into order_structure (order_id, product_id, quantity)
            select
                v_order_id,
                p.product_id,
                2::numeric
            from product p
            where p.restaurant_id = v_restaurant_ids[1 + ((i - 1) % value)]
            order by p.product_id
            limit 1 offset j;
        end loop;

        insert into payment (
            payment_id, order_id, payment_type, amount,
            transaction_id, transaction_timestamp, status
        )
        values (
            exts.uuid_generate_v4(),
            v_order_id,
            v_payment_types[
                1 + ((i - 1) % array_length(v_payment_types, 1))
            ],
            v_total,
            'tx-' || substr(md5(random()::text || v_order_id::text), 1, 24),
            v_order_ts,
            v_payment_statuses[
                array_position(v_payment_statuses, 'успех'::payment_status)
            ]
        );

        insert into review (
            review_id, client_id, review_timestamp,
            entity_id, entity_type, order_id,
            description, photo_url, rating
        )
        values (
            exts.uuid_generate_v4(),
            v_client_ids[1 + ((i - 1) % value)],
            v_order_ts + (v_delivery_ts - v_order_ts) / 2,
            v_restaurant_ids[1 + ((i - 1) % value)],
            v_entity_types[
                array_position(v_entity_types, 'ресторан'::entity_type)
            ],
            v_order_id,
            'Тестовый отзыв ' || i,
            case when i % 4 = 0 then null
                 else 'https://example.com/review/' || i end,
            (1 + ((i - 1) % 5))::numeric
        );
    end loop;

    for i in 1..value loop
        v_coef := 0.1;

        for j in reverse 5..0 loop
            v_month := (
                date_trunc('month', current_date) - (j || ' months')::interval
            )::date;

            v_year := extract(year from v_month)::int;
            v_mon := extract(month from v_month)::int;

            select
                count(*),
                coalesce(sum(o.commission), 0)
            into
                v_delivered,
                v_commission_sum
            from "order" o
            where o.courier_id = v_courier_ids[i]
              and o.status = 'доставлен'
              and extract(year from o.order_timestamp) = v_year
              and extract(month from o.order_timestamp) = v_mon;

            insert into courier_pay (
                year, month, courier_id, amount, coefficient_used
            )
            values (
                v_year,
                v_mon,
                v_courier_ids[i],
                round(v_coef * v_commission_sum, 2),
                v_coef
            );

            v_new_coef := case
                when v_delivered <= 150 then 0.1
                when v_delivered <= 250 then 0.2
                when v_delivered <= 500 then 0.3
                else 0.5
            end;

            v_coef := v_new_coef;
        end loop;

        update courier
        set coefficient = v_coef
        where courier_id = v_courier_ids[i];
    end loop;
end;
$$;