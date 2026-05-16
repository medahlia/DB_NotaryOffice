select * from agreement
select * from discount_cell
select * from discount
select * from client
select * from service_cell

--1) Створити наступні запити:
--a. запит з використанням функції COUNT
-- запит підраховує кількість нотаріусів для кожної унікальної 
--спеціалізації та виводить результат у двох стовпцях: "specialization" і "number_of_notaries"
SELECT specialization, COUNT(*) AS number_of_notaries
FROM Notary
GROUP BY specialization;

--b. запит з використанням функції SUM;
-- запит повертає визначення сумарної суми всіх угод
SELECT SUM(amount_money) AS total_amount
FROM Agreement;

--c. запит з використанням групування по декільком стовпцям;
-- запит підраховує кількість угод для кожного клієнта та нотаріуса
SELECT Client.client_id, Client.full_name AS client_name, Notary.notary_id, Notary.full_name AS notary_name, COUNT(Agreement.agreement_id) AS total_agreements
FROM Client
JOIN Agreement ON Client.client_id = Agreement.client_id
JOIN Notary ON Agreement.notary_id = Notary.notary_id
GROUP BY Client.client_id, Client.full_name, Notary.notary_id, Notary.full_name;

--d. запит з використанням умови відбору груп HAVING;
-- запит виводить інформацію про клієнтів та нотаріусів, у яких є щонайменше дві угоди
SELECT
    Client.client_id,
    Client.full_name AS client_name,
    Notary.notary_id,
    Notary.full_name AS notary_name,
    COUNT(Agreement.agreement_id) AS total_agreements
FROM
    Client
JOIN
    Agreement ON Client.client_id = Agreement.client_id
JOIN
    Notary ON Agreement.notary_id = Notary.notary_id
GROUP BY
    Client.client_id, Client.full_name, Notary.notary_id, Notary.full_name
HAVING
    COUNT(Agreement.agreement_id) >= 2;

--e. запит з використанням HAVING без GROUP BY;
-- запит поверне всю інформацію про клієнтів, які підписали угоди на загальну суму більше 1000
SELECT c.*
FROM Client c
WHERE (
    SELECT SUM(a.amount_money::numeric)
    FROM Agreement a
    WHERE a.client_id = c.client_id
    HAVING SUM(a.amount_money::numeric) > 1000
) IS NOT NULL;

--f. запит з використанням функцій row_number() over ….;
-- запит створює вираз, який присвоює кожній угоді унікальний номер рядка (row_num) в порядку спадання за обсягом грошей
SELECT
    agreement_id,
    amount_money,
    ROW_NUMBER() OVER (ORDER BY amount_money DESC) AS row_num
FROM
    Agreement;
	
--g. запит з використанням сортування по декільком стовпцям;
-- запит вибирає дані про угоди з таблиці Agreement та сортує їх спочатку 
--за датою підписання у зростаючому порядку, а потім за обсягом грошей у зменшувальному порядку
SELECT
    agreement_id,
    signing_date,
    amount_money
FROM
    Agreement
ORDER BY
    signing_date ASC,  -- Сортування за датою підписання у зростаючому порядку
    amount_money DESC; -- Сортування за сумою у зменшувальному порядку

--h. запити згідно варіанту завдання.
--а) За минулий місяць якому клієнту була надана найбільша знижка.
-- Запит для знаходження клієнта з найбільшою знижкою за минулий місяць
SELECT 
    Client.client_id,
    Client.full_name,
    MAX(Discount.percentage) AS max_discount_percentage
FROM 
    Client
JOIN 
    Agreement ON Client.client_id = Agreement.client_id
JOIN 
    Discount_cell ON Agreement.agreement_id = Discount_cell.agreement_id
JOIN 
    Discount ON Discount_cell.discount_id = Discount.discount_id
WHERE 
    DATE_TRUNC('month', Agreement.signing_date) = DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month')
GROUP BY 
    Client.client_id, Client.full_name
ORDER BY 
    max_discount_percentage DESC
LIMIT 1;


--б) Визначить у договорі якого клієнта за минулий квартал була найбільша
--кількість послуг (за кількістю, а не за загальною сумою).
-- Визначення угоди того клієнта, у якого за минулий квартал була найбільша кількість послуг
WITH LastQuarter AS (
    SELECT
        DATE_TRUNC('quarter', NOW() - INTERVAL '3 months') AS start_date,
        DATE_TRUNC('quarter', NOW()) AS end_date
)
SELECT
    a.agreement_id,
    a.client_id,
    c.full_name AS client_name,
    COUNT(sc.service_id) AS service_count
FROM
    Agreement a
JOIN
    Service_cell sc ON a.agreement_id = sc.agreement_id
JOIN
    Service s ON sc.service_id = s.service_id
JOIN
    Client c ON a.client_id = c.client_id
JOIN
    LastQuarter lq ON a.signing_date >= lq.start_date AND a.signing_date < lq.end_date
GROUP BY
    a.agreement_id, a.client_id, c.full_name
ORDER BY
    service_count DESC
LIMIT 1;

--2) Робота з представленнями (view):
--a. створити представлення, котре містить дані з декількох таблиць;
-- створюється представлення з назвою AgreementDetails, яке об'єднує дані з таблиць Agreement, Client та Notary
CREATE VIEW AgreementDetails AS
SELECT
    a.agreement_id,
    a.signing_date,
    a.amount_money,
    a.description,
    a.commission,
    c.full_name AS client_name,
    n.full_name AS notary_name
FROM
    Agreement a
JOIN
    Client c ON a.client_id = c.client_id
JOIN
    Notary n ON a.notary_id = n.notary_id;
	
select * from AgreementDetails

DROP VIEW IF EXISTS AgreementDetails;

--b. створити представлення, котре містить дані з декількох таблиць та використовує представлення, котре створене в п.a;
-- створюється нове представлення, яке використовує AgreementDetails та Discount
CREATE VIEW ExtAgreementDetails AS
SELECT
    ad.*,
    d.name_discount,
    d.percentage AS discount_percentage
FROM
    AgreementDetails ad
JOIN
    Discount_cell dc ON ad.agreement_id = dc.agreement_id
JOIN
    Discount d ON dc.discount_id = d.discount_id;

select * from ExtAgreementDetails

DROP VIEW IF EXISTS ExtAgreementDetails;

--c. модифікувати представлення з використанням команди ALTER VIEW
-- перейменування представлення ExtAgreementDetails на більш інформативну ExtendedAgreementDetails
ALTER VIEW ExtAgreementDetails RENAME TO ExtendedAgreementDetails;















