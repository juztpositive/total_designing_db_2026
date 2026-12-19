set search_path to saltykov_food, exts, public;
create table ADDRESS (
	address_id uuid primary key default exts.uuid_generate_v4(),
	street varchar not null,
	house_number varchar not null,
	apartment_office varchar
);

create table CLIENT(
	client_id uuid primary key default exts.uuid_generate_v4(),
	login varchar not null unique,
	password varchar not null,
	phone_number char(11) not null unique
);

create table COURIER(
	courier_id uuid primary key default exts.uuid_generate_v4(),
	FIO varchar not null,
	phone_number char(11) not null unique,
	status courier_status not null default 'свободен',
	hire_date date not null,
	dismissal_date date,
	coefficient numeric not null default 0.1,
	check (coefficient between 0.1 and 0.5),
	check ((status = 'уволен' and dismissal_date is not null)
		or (status <> 'уволен' and dismissal_date is null))
);

create table PRODUCT_CATEGORY(
	product_category_id uuid primary key default exts.uuid_generate_v4(),
	product_category_name varchar not null unique
);

create table RESTAURANT (
	restaurant_id uuid primary key default exts.uuid_generate_v4(),
	restaurant_name varchar not null,
	address_id uuid not null unique,
	description text,
	work_start time not null,
	work_end time not null,
	company_details text,
	rating numeric,
	status restaurant_status not null default 'активен',
	foreign key (address_id) references ADDRESS(address_id),
	check (work_end > work_start),
	check (rating is null or (rating >= 0 and rating <= 5))
);

create table CLIENT_ADDRESS(
	client_id uuid,
	address_id uuid,
	primary key (client_id, address_id),
	foreign key (client_id) references CLIENT(client_id),
	foreign key (address_id) references ADDRESS(address_id)
);

create table PRODUCT(
	product_id uuid primary key default exts.uuid_generate_v4(),
	product_name varchar not null,
	product_category_id uuid not null,
	price numeric not null,
	restaurant_id uuid not null,
	photo_url text,
	rating numeric,
	status product_status not null default 'доступно',
	description text,
	foreign key (product_category_id) references PRODUCT_CATEGORY(product_category_id),
	foreign key (restaurant_id) references RESTAURANT(restaurant_id),
	check (price >= 0),
	check (rating is null or (rating >= 0 and rating <= 5))
);

create table "ORDER"(
	order_id uuid primary key default exts.uuid_generate_v4(),
	courier_id uuid,
	client_id uuid not null,
	address_id uuid not null,
	restaurant_id uuid not null,
	order_timestamp timestamp not null,
	delivery_timestamp timestamp,
	order_amount numeric not null,
	commission numeric not null,
	total_amount numeric not null,
	status order_status not null default 'создан',
	pay_status pay_status not null default 'ожидает',
	description text,
	foreign key (courier_id) references COURIER(courier_id),
	foreign key (client_id, address_id) references CLIENT_ADDRESS(client_id, address_id),
	foreign key (restaurant_id) references RESTAURANT(restaurant_id),
	check (order_amount >= 0),
	check (commission = order_amount * 0.1),
	check (total_amount = order_amount + commission),
	check (total_amount >= 1000),
	check (delivery_timestamp is null or delivery_timestamp >= order_timestamp)
);

create table REVIEW(
	review_id uuid primary key default exts.uuid_generate_v4(),
	client_id uuid not null,
	review_timestamp timestamp not null default now(),
	entity_id uuid not null,
	entity_type entity_type not null,
	order_id uuid not null,
	description text,
	photo_url text,
	rating numeric not null,
	foreign key (client_id) references CLIENT(client_id),
	foreign key (order_id) references "ORDER"(order_id),
	check (rating between 1 and 5),
	unique (order_id, entity_type, entity_id)
);

create table PAYMENT(
	payment_id uuid primary key default exts.uuid_generate_v4(),
	order_id uuid not null,
	payment_type payment_type not null,
	amount numeric not null,
	transaction_id varchar not null unique,
	transaction_timestamp timestamp not null,
	status payment_status not null default 'в_обработке',
	foreign key (order_id) references "ORDER"(order_id),
	check (amount >= 0)
);

create table ORDER_STRUCTURE(
	order_id uuid,
	product_id uuid,
	quantity numeric not null,
	primary key (order_id, product_id),
	foreign key (order_id) references "ORDER"(order_id),
	foreign key (product_id) references PRODUCT(product_id),
	check (quantity > 0)
);

create table COURIER_PAY(
	year int,
	month int,
	courier_id uuid,
	amount numeric not null,
	coefficient_used numeric not null,
	primary key (year, month, courier_id),
	foreign key (courier_id) references COURIER(courier_id),
	check (month between 1 and 12),
	check (amount >= 0),
	check (coefficient_used between 0.1 and 0.5)
);