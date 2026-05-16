-- Database: NotaryOffice

-- DROP DATABASE IF EXISTS "NotaryOffice";

CREATE DATABASE "NotaryOffice"
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'C'
    LC_CTYPE = 'C'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;

GRANT TEMPORARY, CONNECT ON DATABASE "NotaryOffice" TO PUBLIC;

GRANT CREATE, CONNECT ON DATABASE "NotaryOffice" TO postgres;
GRANT TEMPORARY ON DATABASE "NotaryOffice" TO postgres WITH GRANT OPTION;

