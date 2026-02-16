-- PersonDemo Database Schema
-- PowerBuilder Sample Application

CREATE TABLE person (
    person_id       BIGINT       NOT NULL PRIMARY KEY,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    email           VARCHAR(100),
    phone           VARCHAR(20),
    date_of_birth   DATE,
    street_address  VARCHAR(200),
    city            VARCHAR(100),
    state_code      CHAR(2),
    zip_code        VARCHAR(10),
    notes           VARCHAR(500),
    active_flag     CHAR(1)      NOT NULL DEFAULT 'Y',
    created_date    DATE         NOT NULL,
    modified_date   DATE,
    CONSTRAINT chk_active CHECK (active_flag IN ('Y', 'N'))
);

CREATE TABLE id_sequence (
    table_name  VARCHAR(50)  NOT NULL PRIMARY KEY,
    id          BIGINT       NOT NULL DEFAULT 1
);

CREATE INDEX idx_person_name ON person (last_name, first_name);
CREATE INDEX idx_person_email ON person (email);
CREATE INDEX idx_person_active ON person (active_flag);

-- Seed data
INSERT INTO id_sequence (table_name, id) VALUES ('person', 100);

INSERT INTO person (person_id, first_name, last_name, email, phone, date_of_birth, city, state_code, zip_code, active_flag, created_date)
VALUES (1, 'John', 'Doe', 'john.doe@example.com', '5551234567', '1985-03-15', 'New York', 'NY', '10001', 'Y', '2024-01-01');

INSERT INTO person (person_id, first_name, last_name, email, phone, date_of_birth, city, state_code, zip_code, active_flag, created_date)
VALUES (2, 'Jane', 'Smith', 'jane.smith@example.com', '5559876543', '1990-07-22', 'Los Angeles', 'CA', '90001', 'Y', '2024-01-01');

INSERT INTO person (person_id, first_name, last_name, email, phone, date_of_birth, city, state_code, zip_code, active_flag, created_date)
VALUES (3, 'Bob', 'Wilson', 'bob.wilson@example.com', '5555551234', '1978-11-30', 'Chicago', 'IL', '60601', 'Y', '2024-01-15');
