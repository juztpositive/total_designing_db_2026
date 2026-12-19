# Протокол самопроверки

**Окружение:** PostgreSQL 15+, `saltykov_food`, роль `inspector`, дата 2026-12-20.

## A. Подготовка
- A.1 Восстановление бэкапа — без ошибок. OK
- A.2 `SET ROLE inspector` — `current_user = inspector`. OK

## B. FOOD-101: Структура
- B.1 Схема `saltykov_food` есть. OK
- B.2 `uuid-ossp` установлено в `exts`. OK
- B.3 13 таблиц (12 + `how_much_money`). OK
- B.4 Все ID `uuid`, кроме `payment.transaction_id` (внешний ID по BR-8.3). OK
- B.5 8 enum-типов по BR. OK
- B.6 14 FK (включая составной `order → client_address`). OK
- B.7 `client.password`: len=32, MD5. OK

## C. FOOD-102: `insert_test_data(10)`
- C.1 `erase_test_data()` — без ошибок. OK
- C.2 `insert_test_data(10)` — без ошибок. OK
- C.3 10/10/10/10, 50/50/50/50/50 (address=50, client=10, courier=10, product_category=10, restaurant=10, product=50, order=50, review=25, payment=50). OK
- C.4 10 ресторанных, 40 клиентских, 50 всего. OK
- C.5 Пустых строк нет (0). OK
- C.6 NULL где нельзя нет (0). OK
- C.7 Активных курьеров >= 1 (8). OK
- C.8 `courier_pay.amount = expected_amount`. OK
- C.9 10 повторных вызовов без ошибок. OK

## D. Бизнес-правила на данных
- D.1 Все FK валидны (0 orphans). OK
- D.2 `total_amount >= 1000` (0 нарушений). OK
- D.3 `commission = 10%` (0 нарушений). OK
- D.4 `total_amount = order_amount + commission` (0). OK
- D.5 `delivery_timestamp >= order_timestamp` (0). OK
- D.6 `order.address_id` принадлежит клиенту (0). OK
- D.7 Блюда из одного ресторана (0). OK
- D.8 Ровно одна успешная оплата (0). OK
- D.9 `payment.amount = total_amount` (0). OK
- D.10 Дубликатов в `client_address` нет. OK
- D.11 Дубликатов в `order_structure` нет. OK
- D.12 `work_end > work_start` (0). OK
- D.13 `dismissal_date >= hire_date` (0). OK
- D.14 `rating = expected` (0 расхождений). OK

## E. Функции и процедуры
- E.1 `add_product` — +1 строка. OK
- E.2 `add_product` на несуществующий ресторан — ошибка P0001. OK
- E.3 `rating_change` INSERT — рейтинг пересчитан. OK
- E.4 `rating_change` DELETE — рейтинг пересчитан. OK
- E.5 `get_statistic()` — 5 колонок, по строке на ресторан. OK
- E.6 `courier_salary()` — коэффициенты обновлены (кроме уволенных), запись за месяц есть. OK
- E.7 Повторный `courier_salary()` — без дубликата. OK

## F. how_much_money
- F.1 8 колонок контракта. OK
- F.2 Все месяцы от первого доставленного до последнего. OK
- F.3 Месяцы без заказов присутствуют. OK
- F.4 Формулы `commission`, `commission_diff`, `net_profit` верны. OK

## G. Права inspector
- G.1 `USAGE` и `CREATE` на схему — true. OK
- G.2 `SELECT/INSERT/UPDATE/DELETE` на все таблицы. OK
- G.3 `information_schema.tables` — 13. OK
- G.4 `pg_catalog.pg_tables` — 13. OK
- G.5 Все процедуры/функции под inspector без `permission denied`. OK

## H. Оптимизация get_statistic
- H.1 EXPLAIN (избыточные подзапросы): два SubPlan. OK
- H.2 EXPLAIN (один JOIN): Hash Join, быстрее. OK
- H.3 `EXPLAIN ANALYZE SELECT * FROM get_statistic()` — без LATERAL/лишних подзапросов. OK

## I. Очистка и повторная генерация
- I.1 `erase_test_data()` → все таблицы 0. OK
- I.2 Повторный `erase_test_data()` — без ошибок. OK
- I.3 `insert_test_data(10)` после очистки → `order = 50`. OK