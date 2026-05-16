CREATE TABLE IF NOT EXISTS Client (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(225) NOT NULL,
    kind_of_activity VARCHAR(225), --вид діяльності
    address VARCHAR(225),
    phone_number VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS Notary (
    notary_id SERIAL PRIMARY KEY,
    full_name VARCHAR(225) NOT NULL,
    specialization VARCHAR(225),
    phone_number VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS Agreement (
    agreement_id SERIAL PRIMARY KEY,
    signing_date DATE NOT NULL, --дата підписання
    amount_money MONEY NOT NULL,
    description TEXT NOT NULL, --опис угоди
    commission DOUBLE PRECISION,
    client_id SERIAL,
    notary_id SERIAL,
    FOREIGN KEY (client_id) REFERENCES Client(client_id),
    FOREIGN KEY (notary_id) REFERENCES Notary(notary_id)
);



CREATE TABLE IF NOT EXISTS Discount (
    discount_id SERIAL PRIMARY KEY,
    name_discount VARCHAR(25),
    percentage DOUBLE PRECISION NOT NULL
);

CREATE TABLE IF NOT EXISTS Discount_cell (
	agreement_id serial,
    discount_id serial,
    PRIMARY KEY (agreement_id, discount_id),
    FOREIGN KEY (agreement_id) REFERENCES Agreement(agreement_id),
    FOREIGN KEY (discount_id) REFERENCES Discount(discount_id)
);

CREATE TABLE IF NOT EXISTS Service (
    service_id SERIAL PRIMARY KEY,
    name_service VARCHAR(50) NOT NULL,
    description VARCHAR(225),
    price MONEY NOT NULL
);

CREATE TABLE IF NOT EXISTS Service_cell (
    agreement_id SERIAL,
    service_id SERIAL,
    PRIMARY KEY (agreement_id, service_id),
    FOREIGN KEY (agreement_id) REFERENCES Agreement(agreement_id),
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
);