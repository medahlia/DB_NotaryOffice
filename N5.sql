--1) Збережені процедури:

--a. запит для створення тимчасової таблиці через змінну типу TABLE
CREATE OR REPLACE PROCEDURE create_temp_table()
LANGUAGE PLPGSQL AS $$
BEGIN
	DROP TABLE IF EXISTS temp_table;
    -- cтворення тимчасової таблиці з одним стовпцем на основі таблиці Agreement
    CREATE TEMPORARY TABLE temp_table AS
	SELECT amount_money FROM Agreement;
    RAISE NOTICE 'Temporary table created: %', 'temp_table';
END;
$$;

CALL create_temp_table();

select * from temp_table;

--b. запит з використанням умовної конструкції IF
--процедура перевіряє, чи існує клієнт з вказаним client_id
CREATE OR REPLACE PROCEDURE CheckClientExists(p_client_id INT)
LANGUAGE PLPGSQL AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM Client WHERE client_id = p_client_id) THEN
        RAISE NOTICE 'Client with ID % exists.', p_client_id;
    ELSE
        RAISE NOTICE 'Client with ID % does not exist.', p_client_id;
    END IF;
END;
$$;

CALL CheckClientExists(25);

--c. запит з використанням циклу WHILE
CREATE OR REPLACE PROCEDURE insert_data()
LANGUAGE PLPGSQL AS $$
DECLARE
    counter INT := 1;
BEGIN
	-- вставка даних для таблиці Notary
    WHILE counter <= 5
    LOOP
        INSERT INTO Notary (full_name, specialization, phone_number)
        VALUES (
            'Notary' || counter,
            'Specialization' || counter,
            '111' || counter
        );
        counter := counter + 1;
    END LOOP;
END;
$$;

CALL insert_data();

select * from notary

--d. створення процедури без параметрів
CREATE OR REPLACE PROCEDURE GetAllAgreements()
LANGUAGE PLPGSQL AS $$
DECLARE
    agreement_record RECORD;
BEGIN
    -- Виведення всіх записів з таблиці Agreement
    FOR agreement_record IN (SELECT * FROM Agreement) LOOP
        RAISE NOTICE 'Agreement ID: %, Amount Money: %', agreement_record.agreement_id, agreement_record.amount_money;
    END LOOP;
END;
$$;

CALL GetAllAgreements();

--e. створення процедури з вхідним параметром
-- cтворення збереженої процедури для вставки нового клієнта
CREATE OR REPLACE PROCEDURE InsertClient(
    p_full_name VARCHAR(225),
    p_kind_of_activity VARCHAR(225),
    p_address VARCHAR(225),
    p_phone_number VARCHAR(20)
)
LANGUAGE PLPGSQL AS $$
BEGIN
    INSERT INTO Client (full_name, kind_of_activity, address, phone_number)
    VALUES (p_full_name, p_kind_of_activity, p_address, p_phone_number);
END;
$$;

CALL InsertClient('John Doe', 'Consulting', '123 Main St', '999-1234');

select * from client

--f. створення процедури з вхідним параметром та RETURN
--процедура повертає загальну суму угод для вказаного клієнта
CREATE OR REPLACE FUNCTION getAgreementAmount(clientId_param INT)
RETURNS MONEY 
LANGUAGE PLPGSQL AS $$
DECLARE
    totalAmount MONEY;
BEGIN
    SELECT SUM(amount_money) INTO totalAmount
    FROM Agreement
    WHERE client_id = clientId_param;
    RETURN totalAmount;
END;
$$;

SELECT getAgreementAmount(15);

--g. створення процедури оновлення даних в деякій таблиці БД
-- процедура виконує оновлення даних в таблиці Client
CREATE OR REPLACE PROCEDURE updateClientData(
    p_client_id INT,
    p_full_name VARCHAR(225),
    p_kind_of_activity VARCHAR(225),
    p_address VARCHAR(225),
    p_phone_number VARCHAR(20)
)
LANGUAGE PLPGSQL AS $$
BEGIN
    UPDATE Client
    SET
        full_name = p_full_name,
        kind_of_activity = p_kind_of_activity,
        address = p_address,
        phone_number = p_phone_number
    WHERE
        client_id = p_client_id;
END;
$$;

CALL updateClientData(
    8,
    'Нове ПІБ',
    'Новий вид діяльності',
    'Нова адреса',
    'Новий номер телефону'
);

select * from client

--h. створення процедури, в котрій робиться вибірка даних
--процедура для отримання інформації про угоди, сума яких знаходиться в певному діапазоні
CREATE OR REPLACE PROCEDURE GetAgreementsByAmountRange(
    min_amount MONEY,
    max_amount MONEY
)
LANGUAGE PLPGSQL AS $$
DECLARE
    agreement_record RECORD;
BEGIN
    FOR agreement_record IN
        SELECT * FROM Agreement
        WHERE amount_money BETWEEN min_amount AND max_amount
    LOOP
        RAISE NOTICE 'Agreement ID: %, Amount Money: %', agreement_record.agreement_id, agreement_record.amount_money;
    END LOOP;
END;
$$;

CALL GetAgreementsByAmountRange('100.00'::money, '2000.00'::money);

--2) Функції:

--a. створити функцію, котра повертає деяке скалярне значення
--повертає кількість угод для вказаного клієнта
CREATE OR REPLACE FUNCTION GetAgreementCountForClient(p_client_id INT)
RETURNS INTEGER AS $$
DECLARE
    agreement_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO agreement_count
    FROM Agreement
    WHERE client_id = p_client_id;
    RETURN agreement_count;
END;
$$ LANGUAGE PLPGSQL;

SELECT GetAgreementCountForClient(11) AS agreement_count;

--b. створити функцію, котра повертає таблицю з динамічним набором стовпців
DROP FUNCTION dynamic_table_function

CREATE OR REPLACE FUNCTION dynamic_table_function()
RETURNS TABLE (
    client_full_name VARCHAR(225),
    client_kind_of_activity VARCHAR(225),
    client_address VARCHAR(225),
    client_phone_number VARCHAR(20)
) AS $$
BEGIN
    RETURN QUERY SELECT 
        full_name AS client_full_name, 
        kind_of_activity AS client_kind_of_activity, 
        address AS client_address, 
        phone_number AS client_phone_number 
    FROM Client;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM dynamic_table_function();

--c. створити функцію, котра повертає таблицю заданої структури
DROP FUNCTION select_service_data

--функція повертає дані про типи послуг та їх кількість
CREATE OR REPLACE FUNCTION select_service_data()
RETURNS TABLE (
    service_name VARCHAR(50),
    service_count BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.name_service,
        COUNT(sc.service_id) AS service_count
    FROM
        Service s
    LEFT JOIN
        Service_cell sc ON s.service_id = sc.service_id
    LEFT JOIN
        Agreement a ON sc.agreement_id = a.agreement_id
    GROUP BY
        s.name_service;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM select_service_data();

--3) Робота з курсорами:
--a. створити курсор;
--b. відкрити курсор;
--c. вибірка даних, робота з курсорами.
--функція для виведення інформації про угоди та їх знижки
CREATE OR REPLACE FUNCTION process_agreements()
RETURNS VOID AS $$
DECLARE
    cur_agreement CURSOR FOR
        SELECT * FROM Agreement;
    rec_agreement Agreement%ROWTYPE;
    discount_exists BOOLEAN;
BEGIN
    OPEN cur_agreement;
    LOOP
        FETCH cur_agreement INTO rec_agreement;
        EXIT WHEN NOT FOUND;
        SELECT EXISTS (
            SELECT 1
            FROM Discount_cell
            WHERE agreement_id = rec_agreement.agreement_id
        ) INTO discount_exists;
        IF discount_exists THEN
            RAISE NOTICE 'Agreement ID: %, Description: %, Discount Applied', rec_agreement.agreement_id, rec_agreement.description;
        ELSE
            RAISE NOTICE 'Agreement ID: %, Description: %, No Discount Applied', rec_agreement.agreement_id, rec_agreement.description;
        END IF;
    END LOOP;
    CLOSE cur_agreement;
END;
$$ LANGUAGE plpgsql;

DO $$ 
BEGIN 
    PERFORM process_agreements(); 
END $$;

--4) Робота з тригерами:

--a. створити тригер, котрий буде спрацьовувати при видаленні даних;
--Функція перевіряє, чи ціна послуги більше за 1000. Якщо так, то вона видасть виняток (RAISE EXCEPTION),
--інакше буде видалено відповідний рядок з таблиці Service
select * from service

CREATE OR REPLACE FUNCTION check_and_delete_service()
RETURNS TRIGGER AS $$
BEGIN
    IF (OLD.price > '$500'::money) THEN
        RAISE EXCEPTION 'Ціна послуги перевищує 500. Неможливо видалити рядок з таблиці Service.';
    ELSE
        DELETE FROM Service WHERE service_id = OLD.service_id;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS before_delete_service_trigger ON Service;

CREATE TRIGGER before_delete_service_trigger
BEFORE DELETE ON Service
FOR EACH ROW
EXECUTE FUNCTION check_and_delete_service();

DELETE FROM Service WHERE service_id = 1;

--b. створити тригер, котрий буде спрацьовувати при модифікації даних
--c. створити тригер, котрий буде спрацьовувати при додаванні даних
--Функція перевіряє, чи ціна послуги більше за 1000. Якщо так, то вона видасть виняток (RAISE EXCEPTION),
--інакше запит буде виконано успішно
CREATE OR REPLACE FUNCTION check_service_price()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.price > '$1000'::MONEY THEN
        RAISE EXCEPTION 'Ціна послуги не може бути більше 1000';
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_service_price_trigger
BEFORE INSERT OR UPDATE ON Service
FOR EACH ROW
EXECUTE FUNCTION check_service_price();

DROP TRIGGER IF EXISTS check_service_price_trigger ON Service;

--так як ціна (800) менше 1000, операція вставки пройде успішно
INSERT INTO Service (name_service, description, price)
VALUES ('Legal ', 'Pro', 800);

--тригер викине виняток, оскільки ціна (1200) більше 1000
INSERT INTO Service (name_service, description, price)
VALUES ('Real Estate Contract', 'Drafting and review', 10000);

UPDATE Service SET price = 1200 WHERE service_id = 3;



