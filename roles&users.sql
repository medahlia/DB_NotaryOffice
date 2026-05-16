-- адмін
CREATE ROLE admin_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_role;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_role;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO admin_role;

ALTER ROLE admin_role LOGIN;

CREATE USER admin_user WITH PASSWORD 'admin_user_pass';
GRANT admin_role TO admin_user;

--нотаріус
CREATE ROLE notary_role;
GRANT SELECT, INSERT, UPDATE ON Client, Agreement, Service_cell TO notary_role;

ALTER ROLE notary_role LOGIN;

CREATE USER notary_user WITH PASSWORD 'notary_user_pass';
GRANT notary_role TO notary_user;
 
--клієнт
CREATE ROLE client_role;
GRANT SELECT ON Notary, Agreement, Service, Discount TO client_role;

ALTER ROLE client_role LOGIN;

CREATE USER client_user WITH PASSWORD 'client_user_pass';
GRANT client_role TO client_user;