# Обоснование ограничений

## Enum-типы

| Тип | Значения | BR |
|---|---|---|
| restaurant_status | 'активен', 'неактивен' | BR-4.3 |
| product_status | 'доступно', 'нет_в_наличии', 'архив' | BR-5.5 |
| courier_status | 'свободен', 'занят', 'на_доставке', 'уволен' | BR-6.2 |
| order_status | 'создан', 'готовится', 'в_доставке', 'доставлен', 'отменён' | BR-7.7 |
| pay_status | 'ожидает', 'оплачен', 'ошибка' | BR-7.9 |
| payment_status | 'успех', 'ошибка', 'в_обработке' | BR-8.2 |
| payment_type | 'карта', 'наличные', 'безнал' | BR-8.2 |
| entity_type | 'блюдо', 'ресторан', 'заказ' | BR-9.1 |

## Ловушки

### Ловушка 1: `payment` — неполная сущность

**Какие атрибуты добавил в `payment` и почему** (BR-8.2):

    payment_type, amount, transaction_id, transaction_timestamp, status —
    ровно то, что BR-8.2 требует для каждой попытки оплаты.

**Где хранится тип оплаты — `payment` или `order`** (BR-8.6):

    payment. BR-8.6: тип оплаты относится к попытке, а не к заказу.

### Ловушка 2: `order.address_id` — принадлежность клиенту (BR-7.4)

**Как обеспечено, что адрес доставки принадлежит клиенту:**

    Составной FK: order (client_id, address_id) → client_address (client_id, address_id).
    Гарантирует, что адрес принадлежит именно этому клиенту.

### Ловушка 3: `order_structure` — один ресторан в заказе (BR-7.3)

**Как обеспечено, что все блюда из `order.restaurant_id`:**

    Триггер trg_order_structure_restaurant: сверяет product.restaurant_id
    с order.restaurant_id, иначе RAISE EXCEPTION.

### Ловушка 4: `review` — полиморфизм (BR-9.1)

**Как реализована валидность `review.entity_id`:**

    Полиморфизм: entity_type + entity_id. FK невозможен (entity_id ссылается
    на PRODUCT / RESTAURANT / "ORDER"). Валидность — триггер trg_review_entity.

## CHECK-ограничения

| Таблица | Столбец | Условие | BR | Обоснование |
|---|---|---|---|---|
| courier | coefficient | between 0.1 and 0.5 | BR-6.4 | диапазон коэффициента |
| courier | status, dismissal_date | уволен ↔ dismissal_date is not null | BR-6.3 | уволенный обязан иметь дату увольнения |
| restaurant | work_start, work_end | work_end > work_start | BR-4.4 | закрытие позже открытия |
| restaurant | rating | 0..5 или NULL | BR-4.2, BR-9.7 | диапазон рейтинга; NULL если отзывов нет |
| product | price | price >= 0 | BR-5.3 | цена неотрицательна |
| product | rating | 0..5 или NULL | BR-5.4, BR-9.7 | диапазон рейтинга; NULL если отзывов нет |
| order | commission | = order_amount * 0.1 | BR-1.4 | комиссия 10% |
| order | total_amount | = order_amount + commission | BR-7.10 | общая сумма |
| order | total_amount | >= 1000 | BR-1.8, BR-7.11 | минимальная сумма заказа |
| order | delivery_timestamp | >= order_timestamp или NULL | BR-7.13 | доставка не раньше создания |
| review | rating | between 1 and 5 | BR-9.4 | диапазон рейтинга отзыва |
| order_structure | quantity | > 0 | BR-7.15 | количество положительное |
| courier_pay | month | between 1 and 12 | BR-10.2 | календарный месяц |
| courier_pay | amount | >= 0 | BR-10.4 | зарплата неотрицательна |
| courier_pay | coefficient_used | between 0.1 and 0.5 | BR-6.4, BR-10.2 | диапазон применённого коэффициента |

## UNIQUE-ограничения

| Таблица | Столбцы | BR | Обоснование |
|---|---|---|---|
| client | login | BR-2.2 | логин уникален |
| client | phone_number | BR-2.2 | телефон уникален |
| restaurant | address_id | BR-3.3 | два ресторана не делят адрес |
| payment | transaction_id | BR-8.3 | идентификатор транзакции уникален |
| review | order_id, entity_type, entity_id | BR-9.5 | не более одного отзыва на объект в заказе |

## FK-ограничения

| Таблица | Столбцы | → Таблица | BR | Обоснование |
|---|---|---|---|---|
| restaurant | address_id | address(address_id) | BR-3.3 | у ресторана один адрес |
| client_address | client_id | client(client_id) | BR-2.4 | адреса клиента |
| client_address | address_id | address(address_id) | BR-2.4 | адрес может быть у нескольких клиентов |
| product | product_category_id | product_category(product_category_id) | BR-5.1 | блюдо в одной категории |
| product | restaurant_id | restaurant(restaurant_id) | BR-5.1 | блюдо из одного ресторана |
| order | courier_id | courier(courier_id) | BR-7.5 | доставку выполняет курьер |
| order | client_id, address_id | client_address(client_id, address_id) | BR-7.4 | адрес клиента заказа (см. ловушку 2) |
| order | restaurant_id | restaurant(restaurant_id) | BR-7.2 | заказ из одного ресторана |
| review | client_id | client(client_id) | BR-9.2 | отзыв клиента |
| review | order_id | order(order_id) | BR-9.2 | отзыв по заказу |
| payment | order_id | order(order_id) | BR-8.1 | попытки оплаты заказа |
| order_structure | order_id | order(order_id) | BR-7.14 | позиции заказа |
| order_structure | product_id | product(product_id) | BR-7.14 | позиция — блюдо |
| courier_pay | courier_id | courier(courier_id) | BR-10.2 | зарплата курьера |

## NOT NULL (только бизнес-обязательные)

| Таблица | Столбец | BR | Обоснование |
|---|---|---|---|
| address | street, house_number | BR-3.1 | адрес = улица + дом |
| client | login, password, phone_number | BR-2.1 | регистрация по логину, паролю, телефону |
| courier | FIO, phone_number, status, hire_date, coefficient | BR-6.1 | атрибуты курьера |
| restaurant | restaurant_name, address_id, work_start, work_end, status | BR-4.1, BR-4.4 | атрибуты и график ресторана |
| product | product_name, product_category_id, price, restaurant_id, status | BR-5.1, BR-5.2 | атрибуты блюда |
| order | client_id, address_id, restaurant_id, order_timestamp, order_amount, commission, total_amount, status, pay_status | BR-7.1, BR-7.2, BR-7.4, BR-7.6, BR-7.8, BR-7.10 | обязательные атрибуты заказа |
| review | client_id, review_timestamp, entity_id, entity_type, order_id, rating | BR-9.2, BR-9.3, BR-9.4 | обязательные атрибуты отзыва |
| payment | order_id, payment_type, amount, transaction_id, transaction_timestamp, status | BR-8.2 | обязательные атрибуты попытки оплаты |
| order_structure | quantity | BR-7.15 | количество обязательно |
| courier_pay | amount, coefficient_used | BR-10.2 | сумма и коэффициент обязательны |

## NULL (осознанно разрешено)

| Таблица | Столбец | BR | Почему NULL |
|---|---|---|---|
| address | apartment_office | BR-3.2 | квартира/офис необязательна |
| restaurant | description | BR-4.1 | не требуется обязательно |
| restaurant | company_details | BR-4.5 | реквизиты могут меняться |
| restaurant | rating | BR-9.7 | NULL, если отзывов нет |
| product | photo_url | BR-5.6 | фото необязательно |
| product | rating | BR-9.7 | NULL, если отзывов нет |
| product | description | BR-5.2 | не требуется обязательно |
| order | courier_id | BR-7.5 | курьер может быть не назначен |
| order | delivery_timestamp | BR-7.12 | заполняется при статусе 'доставлен' |
| order | description | — | не требуется обязательно |
| courier | dismissal_date | BR-6.3 | у работающего курьера отсутствует |
| review | description | BR-9.3 | не требуется обязательно |
| review | photo_url | BR-9.3 | фото необязательно |

## DEFAULT и GENERATED

| Таблица | Столбец | Что | Обоснование |
|---|---|---|---|
| все | *_id (PK) | default exts.uuid_generate_v4() | BR-11.1 |
| courier | coefficient | default 0.1 | BR-6.5 |
| courier | status | default 'свободен' | BR-6.2 |
| restaurant | status | default 'активен' | BR-4.3 |
| product | status | default 'доступно' | BR-5.5 |
| order | status | default 'создан' | BR-7.7 |
| order | pay_status | default 'ожидает' | BR-7.9, BR-8.7 |
| review | review_timestamp | default now() | BR-9.3 |
| payment | status | default 'в_обработке' | BR-8.2 |

`commission` и `total_amount` — обычные поля с CHECK, не GENERATED, потому что BR-7.10 задаёт формулы, но не запрещает явное заполнение.

## Нормализация (3НФ)

    1НФ: атрибуты атомарны.
    2НФ: неключевые атрибуты зависят от полного PK (составные PK: client_address,
    order_structure, courier_pay).
    3НФ: транзитивных зависимостей нет; справочники product_category и address
    вынесены, M:N клиент—адрес — в client_address.

    Особые случаи:
    - order.commission, order.total_amount — вычисляемые, оставлены полями с CHECK (BR-1.4, BR-7.10).
    - product.rating, restaurant.rating — агрегаты, поддерживаются триггером rating_change (BR-9.6, BR-9.7); осознанная денормализация.
    - review.entity_id + entity_type — полиморфизм, не нарушает 3НФ (см. ловушку 4).
    - order.address_id — принадлежность клиенту через составной FK (см. ловушку 2).
    - order_structure — один ресторан в заказе через триггер (см. ловушку 3).