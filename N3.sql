select * from notary
select * from agreement
select * from discount_cell
select * from discount
select * from client
select * from service
select * from service_cell

--1. Створити запити для вибірки даних з використанням (разом 9 запитів):
--a. Найпростіших умов та операторів порівняння

--запит повертає всі дані про нотаріусів, які мають спеціалізацію в галузі нерухомості
SELECT * FROM Notary WHERE specialization = 'Real Estate';

--запит повертає всі дані про угоди з таблиці "Agreement", у яких дата підписання ('signing_date') є пізнішою за '2022-01-01'
SELECT * FROM Agreement WHERE signing_date > '2022-01-01';

--запит повертає всі дані про угоди з таблиці "Agreement", у яких комісія ('commission') менше або дорівнює 0.1
SELECT * FROM Agreement WHERE commission <= 0.1;

--b. Умов з використанням логічних операторів AND, OR та NOT та їх комбінацій

--запит повертає всі дані про угоди з таблиці "Agreement", 
--де ідентифікатор клієнта (client_id) рівний 11 і ідентифікатор нотаріуса (notary_id) також рівний 11
SELECT * FROM Agreement WHERE client_id = 11 AND notary_id = 11;

--запит повертає всі дані про угоди з таблиці "Agreement", 
--де ідентифікатор клієнта (client_id) рівний 10 або ідентифікатор нотаріуса (notary_id) рівний 20
SELECT * FROM Agreement WHERE client_id = 10 OR notary_id = 20;

--запит повертає всі дані про угоди з таблиці "Agreement", де значення стовпця "commission" не є нульовим (не є NULL)
SELECT * FROM Agreement WHERE NOT commission IS NULL;

--c. З використанням виразів над стовпцями, як в якості новостворених стовпців, так і умовах

--запит об'єднує дані з таблиць "Agreement", "Discount_cell" та "Discount", використовуючи оператори JOIN
--таблиця з ініційними сумами, відсотками знижки та сумами після застосування знижки для кожної угоди
SELECT
    Agreement.agreement_id,
    Agreement.amount_money AS initial_amount,
    Discount.percentage,
    Agreement.amount_money - (Agreement.amount_money * (Discount.percentage / 100)) AS total_amount
FROM
    Agreement
JOIN
    Discount_cell ON Agreement.agreement_id = Discount_cell.agreement_id
JOIN
    Discount ON Discount_cell.discount_id = Discount.discount_id;
	
--запит повертає ідентифікатор угоди (agreement_id), суму угоди (amount_money) та комісію (commission)
--з таблиці "Agreement" для тих угод, де сума угоди перевищує 1000.
SELECT agreement_id, amount_money, commission
FROM Agreement
WHERE amount_money > '1000'::money;

--d. Використання операторів:
--i. Приналежності множині

--запит повертає всі дані з таблиці "Discount_cell", 
--де ідентифікатор знижки (discount_id) знаходиться в множині значень (1, 2, 3)
SELECT * FROM Discount_cell WHERE discount_id IN (1, 2, 3);

--ii. Приналежності діапазону
--запит повертає всі дані з таблиці "Agreement", де значення комісії (commission)
--знаходиться в діапазоні між 5.0 і 7.5 включно
SELECT * FROM Agreement WHERE commission BETWEEN 5.0 AND 7.5;

--iii. Відповідності шаблону
--запит повертає всі дані з таблиці "Client", де повне ім'я клієнта (full_name) містить фразу "Aurora Byers"
SELECT * FROM Client WHERE full_name LIKE '%Aurora Byers%';

--iv. Перевірка на невизначене значення
--запит повертає всі дані з таблиці "Agreement", де значення комісії (commission) є невизначеним (NULL)
SELECT * FROM Agreement WHERE commission IS NULL;

--2. Створити запити з використанням підзапитів та з’єднань (разом 11 запитів) (в запитах повинні використовуватись 2 та більше таблиць):
--a. Використання підзапитів в рядку вибірки полів (у секції select) та вибірки з таблиць (у секції from)
--запит повертає два стовпці для кожного клієнта з таблиці "Client": full_name та number_of_agreements
--отримується кількість угод для кожного клієнта
SELECT full_name,
       (SELECT COUNT(*) FROM Agreement WHERE client_id = Client.client_id) AS number_of_agreements
FROM Client;
--запит повертає назви послуг та їхніх цін, де ціна перевищує на 50% середню ціну
SELECT name_service, price
FROM (
   SELECT name_service, price
   FROM Service
   WHERE price::numeric > (SELECT AVG(price::numeric) * 1.5 FROM Service)
) AS expensive_services;

--b. Використання підзапитів в умовах з конструкціями EXISTS, IN
--запит повертає всі угоди, у яких клієнт має знижку більше 10% (EXISTS):
SELECT *
FROM Agreement
WHERE EXISTS (
    SELECT 1
    FROM Discount_cell
    JOIN Discount ON Discount_cell.discount_id = Discount.discount_id
    WHERE Discount_cell.agreement_id = Agreement.agreement_id AND Discount.percentage > 10
);
--запит повертає всі дані з таблиці "Agreement", для яких існує принаймні одна угода в таблиці "Service_cell", 
--у якій є послуга з таблиці "Service", ціна якої знаходиться в діапазоні від 100 до 200
SELECT *
FROM Agreement
WHERE agreement_id IN (
   SELECT agreement_id
   FROM Service_cell
   WHERE service_id IN (
       SELECT service_id
       FROM Service
       WHERE price::numeric >= 100 AND price::numeric <= 200
   )
);

--c. Декартовий добуток
--запит вибирає всі стовпці з таблиці Service та всі стовпці з таблиці Agreement і об'єднує їх усі можливі комбінації
SELECT *
FROM (SELECT * FROM Service) AS s, (SELECT * FROM Agreement) AS a;

--d. З’єднання декількох таблиць за рівністю
--запит виводить інформацію про угоди разом з пов'язаними з ними клієнтами та нотаріусами
SELECT *
FROM Agreement
JOIN Client ON Agreement.client_id = Client.client_id
JOIN Notary ON Agreement.notary_id = Notary.notary_id;

--e. З’єднання декількох таблиць за рівністю та умовою відбору
--запит повертає ім'я клієнта (full_name) та опис угоди (description) для угод, у яких використовується знижка більше 10%
SELECT Client.full_name, Agreement.description
FROM Client
JOIN Agreement ON Client.client_id = Agreement.client_id
JOIN Discount_cell ON Agreement.agreement_id = Discount_cell.agreement_id
JOIN Discount ON Discount_cell.discount_id = Discount.discount_id
WHERE Discount.percentage > 10;

--f. Внутрішнього з’єднання
--запит повертає інформацію про угоди разом з інформацією про клієнтів і нотаріусів, які їх підписали
SELECT Agreement.agreement_id, Agreement.signing_date, Agreement.amount_money, Agreement.description,
       Agreement.commission, Client.full_name AS client_name, Notary.full_name AS notary_name
FROM Agreement
INNER JOIN Client ON Agreement.client_id = Client.client_id
INNER JOIN Notary ON Agreement.notary_id = Notary.notary_id;

--g. Лівого зовнішнього з’єднання
--запит виводить всі угоди та знижки, якщо вони існують, в іншому випадку вивести тільки угоди
SELECT Agreement.agreement_id, Agreement.amount_money, Discount.name_discount, Discount.percentage
FROM Agreement
LEFT JOIN Discount_cell ON Agreement.agreement_id = Discount_cell.agreement_id
LEFT JOIN Discount ON Discount_cell.discount_id = Discount.discount_id;

--h. Правого зовнішнього з’єднання
--запит повертає знижки, для яких є відповідна угода, та відповідні дані з обох таблиць
SELECT Agreement.agreement_id, Agreement.amount_money, Discount.name_discount, Discount.percentage
FROM Agreement
RIGHT JOIN Discount_cell ON Agreement.agreement_id = Discount_cell.agreement_id
RIGHT JOIN Discount ON Discount_cell.discount_id = Discount.discount_id;

--i. Об’єднання запитів
--запит об'єднує дані з таблиці Agreement, де amount_money більше 1000, та дані з таблиці Discount_cell. 
--Об'єднані дані виводяться як один результат, і для полів, які відсутні в кожному окремому запиті, встановлюється значення NULL
SELECT agreement_id, amount_money AS agreement_amount, NULL AS percentage
FROM Agreement
WHERE CAST(amount_money AS NUMERIC) > 1000
UNION
SELECT agreement_id, NULL AS amount_money, NULL AS percentage
FROM Discount_cell;

--а) Визначить послуги, котрі не надавались клієнтам в поточному місяці.
-- визначення поточного місяця та року
WITH current_month_year AS (
    SELECT
        EXTRACT(MONTH FROM CURRENT_DATE) AS current_month,
        EXTRACT(YEAR FROM CURRENT_DATE) AS current_year
)
-- запит для визначення послуг, які не надавались клієнтам у поточному місяці та році
SELECT
    s.service_id,
    s.name_service
FROM
    Service s
WHERE
    NOT EXISTS (
        SELECT 1
        FROM
            Service_cell sc
            JOIN Agreement a ON sc.agreement_id = a.agreement_id
            JOIN current_month_year cmy ON TRUE
        WHERE
            sc.service_id = s.service_id
            AND EXTRACT(MONTH FROM a.signing_date) = cmy.current_month
            AND EXTRACT(YEAR FROM a.signing_date) = cmy.current_year
    );


--б) Визначить клієнтів, у яких в минулому році надавались послуги по як 
--по виданню довіреностей, так і оформленню купівлі нерухомості.
SELECT DISTINCT c.client_id, c.full_name
FROM Client c
JOIN Agreement a ON c.client_id = a.client_id
JOIN Notary n ON a.notary_id = n.notary_id
JOIN Service_cell sc ON a.agreement_id = sc.agreement_id
JOIN Service s ON sc.service_id = s.service_id
WHERE (s.name_service = 'Issuance of power of attorney' OR s.name_service = 'Registration of real estate purchase')
  AND EXTRACT(YEAR FROM a.signing_date) = EXTRACT(YEAR FROM CURRENT_DATE) - 1;












