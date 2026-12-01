-- ============================================================================
-- База данных информационной системы ветеринарной клиники «БиоВет»
-- Стандартный DDL-скрипт (PostgreSQL / ANSI SQL) для импорта в Visual Paradigm:
-- Tools -> DB -> Reverse Database... -> DDL
-- Студент: Ноздровский Максим Алексеевич (3 курс, группа ИК-31/9)
-- ============================================================================

CREATE TABLE position (
    ID_position   SERIAL PRIMARY KEY,
    Title         VARCHAR(100)   NOT NULL,
    Salary        NUMERIC(12, 2) NOT NULL CHECK (Salary >= 0),
    Comment       TEXT
);
COMMENT ON TABLE position IS 'Должность сотрудника клиники';

CREATE TABLE employee (
    ID_employee   SERIAL PRIMARY KEY,
    FCs           VARCHAR(150) NOT NULL,
    Phone_number  VARCHAR(30)  NOT NULL,
    Mail          VARCHAR(120),
    ID_position   INTEGER      NOT NULL REFERENCES position(ID_position) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE employee IS 'Сотрудник ветеринарной клиники';

CREATE TABLE owner (
    ID_owner             SERIAL PRIMARY KEY,
    FCs                  VARCHAR(150) NOT NULL,
    Phone_number         VARCHAR(30)  NOT NULL,
    Mail                 VARCHAR(120),
    Address              VARCHAR(200),
    Date_of_registration DATE         NOT NULL DEFAULT CURRENT_DATE
);
COMMENT ON TABLE owner IS 'Владелец животного (Клиент)';

CREATE TABLE pet (
    ID_pet        SERIAL PRIMARY KEY,
    Nickname      VARCHAR(80)  NOT NULL,
    Species       VARCHAR(60)  NOT NULL,
    Breed         VARCHAR(80),
    Gender        VARCHAR(20)  NOT NULL,
    Birth_date    DATE,
    Chip_number   VARCHAR(50)  UNIQUE,
    ID_owner      INTEGER      NOT NULL REFERENCES owner(ID_owner) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE pet IS 'Питомец (Пациент ветеринарной клиники)';

CREATE TABLE service (
    ID_service    SERIAL PRIMARY KEY,
    Title         VARCHAR(180)   NOT NULL,
    Category      VARCHAR(80)    NOT NULL,
    Base_price    NUMERIC(12, 2) NOT NULL CHECK (Base_price >= 0),
    Duration_min  INTEGER        NOT NULL CHECK (Duration_min > 0)
);
COMMENT ON TABLE service IS 'Ветеринарная услуга / процедура';

CREATE TABLE appointment (
    ID_appointment    SERIAL PRIMARY KEY,
    Appointment_date  TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Anamnesis         TEXT,
    Diagnosis         TEXT,
    Status            VARCHAR(40)    NOT NULL DEFAULT 'Ожидает приёма',
    Total_cost        NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (Total_cost >= 0),
    ID_pet            INTEGER        NOT NULL REFERENCES pet(ID_pet)         ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_employee       INTEGER        NOT NULL REFERENCES employee(ID_employee) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_service        INTEGER        NOT NULL REFERENCES service(ID_service)   ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE appointment IS 'Приём / Обращение в ветеринарную клинику';

CREATE TABLE payment (
    ID_payment      SERIAL PRIMARY KEY,
    Payment_date    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Amount          NUMERIC(12, 2) NOT NULL CHECK (Amount > 0),
    Payment_method  VARCHAR(40)    NOT NULL,
    Receipt_number  VARCHAR(50)    NOT NULL UNIQUE,
    Status          VARCHAR(40)    NOT NULL DEFAULT 'Оплачен',
    ID_appointment  INTEGER        NOT NULL REFERENCES appointment(ID_appointment) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_employee     INTEGER        NOT NULL REFERENCES employee(ID_employee)       ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE payment IS 'Платёж за ветеринарные услуги';
