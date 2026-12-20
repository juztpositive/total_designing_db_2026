set search_path to saltykov_food, exts, public;
create table address (
	address_id uuid primary key default exts.uuid_generate_v4(),
	street varchar not null,
	house_number varchar not null,
	apartment_office varchar
);

create table client(
	client_id uuid primary key default exts.uuid_generate_v4(),
	login varchar not null unique,
	password varchar not null,
	phone_number char(11) not null unique
);

create table courier(
	courier_id uuid primary key default exts.uuid_generate_v4(),
	last_name varchar not null,
	first_name varchar not null,
	middle_name varchar,
	phone_number char(11) not null unique,
	status courier_status not null default 'свободен',
	hire_date date not null,
	dismissal_date date,
	coefficient numeric(2,1) not null default 0.1,
	check (coefficient between 0.1 and 0.5),
	check ((status = 'уволен' and dismissal_date is not null)
		or (status <> 'уволен' and dismissal_date is null))
);

create table product_category(
	product_category_id uuid primary key default exts.uuid_generate_v4(),
	product_category_name varchar not null unique
);

create table restaurant(
	restaurant_id uuid primary key default exts.uuid_generate_v4(),
	restaurant_name varchar not null,
	address_id uuid not null unique,
	description text,
	work_start time not null,
	work_end time not null,
	inn varchar(12) not null,
	ogrn varchar(13) not null,
	bank_account varchar(20) not null,
	rating numeric(2,1),
	status restaurant_status not null default 'активен',
	foreign key (address_id) references address(address_id),
	check (work_end > work_start),
	check (rating is null or (rating >= 0 and rating <= 5))
);

create table client_address(
	client_id uuid,
	address_id uuid,
	primary key (client_id, address_id),
	foreign key (client_id) references client(client_id),
	foreign key (address_id) references address(address_id)
);

create table product(
	product_id uuid primary key default exts.uuid_generate_v4(),
	product_name varchar not null,
	product_category_id uuid not null,
	price numeric(10,2) not null,
	restaurant_id uuid not null,
	photo_url text,
	rating numeric(2,1),
	status product_status not null default 'доступно',
	description text,
	foreign key (product_category_id) references product_category(product_category_id),
	foreign key (restaurant_id) references restaurant(restaurant_id),
	check (price >= 0),
	check (rating is null or (rating >= 0 and rating <= 5))
);

create table "order"(
	order_id uuid primary key default exts.uuid_generate_v4(),
	courier_id uuid,
	client_id uuid not null,
	address_id uuid not null,
	restaurant_id uuid not null,
	order_timestamp timestamp not null,
	delivery_timestamp timestamp,
	order_amount numeric(12,2) not null,
	commission numeric(12,2) not null,
	total_amount numeric(12,2) not null,
	status order_status not null default 'создан',
	pay_status pay_status not null default 'ожидает',
	description text,
	foreign key (courier_id) references courier(courier_id),
	foreign key (client_id, address_id) references client_address(client_id, address_id),
	foreign key (restaurant_id) references restaurant(restaurant_id),
	check (order_amount >= 0),
	check (commission = order_amount * 0.1),
	check (total_amount = order_amount + commission),
	check (total_amount >= 1000),
	check (delivery_timestamp is null or delivery_timestamp >= order_timestamp)
);

create table review(
	review_id uuid primary key default exts.uuid_generate_v4(),
	client_id uuid not null,
	review_timestamp timestamp not null default now(),
	entity_id uuid not null,
	entity_type entity_type not null,
	order_id uuid not null,
	description text,
	photo_url text,
	rating numeric(2,1) not null,
	foreign key (client_id) references client(client_id),
	foreign key (order_id) references "order"(order_id),
	check (rating between 1 and 5),
	unique (order_id, entity_type, entity_id)
);

create table payment(
	payment_id uuid primary key default exts.uuid_generate_v4(),
	order_id uuid not null,
	payment_type payment_type not null,
	amount numeric(12,2) not null,
	transaction_id varchar not null unique,
	transaction_timestamp timestamp not null,
	status payment_status not null default 'в_обработке',
	foreign key (order_id) references "order"(order_id),
	check (amount >= 0)
);

create table order_structure(
	order_id uuid,
	product_id uuid,
	quantity numeric(10,2) not null,
	primary key (order_id, product_id),
	foreign key (order_id) references "order"(order_id),
	foreign key (product_id) references product(product_id),
	check (quantity > 0)
);

create table courier_pay(
	year int,
	month int,
	courier_id uuid,
	amount numeric(12,2) not null,
	coefficient_used numeric(2,1) not null,
	primary key (year, month, courier_id),
	foreign key (courier_id) references courier(courier_id),
	check (month between 1 and 12),
	check (amount >= 0),
	check (coefficient_used between 0.1 and 0.5)
);
