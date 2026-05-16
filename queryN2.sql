-- d. Зміни в структурах таблиць
-- 1. Зміна типу даних стовпця
ALTER TABLE Client 
ALTER COLUMN phone_number TYPE VARCHAR(30);

select * from notary
-- 2. Додавання нового стовпця
ALTER TABLE Notary 
ADD COLUMN experience SMALLINT;

-- 3. Зміна назви стовпця
ALTER TABLE Agreement 
RENAME COLUMN amount_money TO total_amount;

-- 4. Додавання обмеження UNIQUE
ALTER TABLE Discount 
ADD CONSTRAINT unique_name UNIQUE(name_discount);

-- 5. Зміна значення за замовчуванням
ALTER TABLE Price 
ALTER COLUMN price SET DEFAULT 0;

-- 6. Додавання зовнішнього ключа 
ALTER TABLE Discount_cell
ADD CONSTRAINT fk_discount_agreement
FOREIGN KEY (agreement_id) REFERENCES Agreement(agreement_id);

-- 7. 
ALTER TABLE Agreement
ALTER COLUMN commission SET NOT NULL;

-- 8.
CREATE TABLE Report (
   report_id SERIAL PRIMARY KEY,
   month SMALLINT NOT NULL,
);
ALTER TABLE Reports
ADD CONSTRAINT check_month_range CHECK (month >= 1 AND month <= 12);
DROP TABLE Reports



-- e. Видалення окремих елементів таблиць/обмежень або самих таблиць
-- 1. Видалення стовпця
ALTER TABLE Notary
DROP COLUMN experience;

-- 2. Видалення обмеження
ALTER TABLE Discount
DROP CONSTRAINT unique_name;

-- 3. Видалення рядка
DELETE FROM Agreement
WHERE agreement_id = 98;

-- 4. Видалення всіх рядків
TRUNCATE TABLE Service_cell;

TRUNCATE TABLE Discount CASCADE;


-- 5. Видалення таблиці
DROP TABLE IF EXISTS Discount;

-- 6. видалення вимогу NOT NULL
ALTER TABLE Agreement
ALTER COLUMN commission DROP NOT NULL;

-- 7. видалення зовнішного ключа
ALTER TABLE Discount_cell
DROP CONSTRAINT IF EXISTS fk_discount_agreement;