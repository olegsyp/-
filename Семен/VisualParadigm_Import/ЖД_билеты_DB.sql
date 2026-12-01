-- ============================================================================
-- База данных информационной системы «Учет продаж железнодорожных билетов»
-- Стандартный DDL-скрипт (PostgreSQL / ANSI SQL) для импорта в Visual Paradigm:
-- Tools -> DB -> Reverse Database... -> DDL
-- Автор: Воронин Семен Дмитриевич (группа ИК-31/9, РГГУ Домодедово 2026)
-- ============================================================================

-- 1. Справочник должностей персонала
CREATE TABLE position (
    ID_position   SERIAL PRIMARY KEY,
    Title         VARCHAR(100) NOT NULL,
    Salary        NUMERIC(12, 2) NOT NULL CHECK (Salary >= 0),
    Comment       TEXT
);
COMMENT ON TABLE position IS 'Должность';

-- 2. Сотрудники билетного центра и вокзала
CREATE TABLE employee (
    ID_employee   SERIAL PRIMARY KEY,
    FCs           VARCHAR(150) NOT NULL,
    Phone_number  VARCHAR(30)  NOT NULL,
    Mail          VARCHAR(120),
    ID_position   INTEGER NOT NULL REFERENCES position(ID_position) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE employee IS 'Сотрудник';

-- 3. Пассажиры (физические лица)
CREATE TABLE passenger (
    ID_passenger             SERIAL PRIMARY KEY,
    FCs                      VARCHAR(150) NOT NULL,
    Passport_series_number   VARCHAR(30)  NOT NULL UNIQUE,
    Phone_number             VARCHAR(30)  NOT NULL,
    Date_of_birth            DATE         NOT NULL
);
COMMENT ON TABLE passenger IS 'Пассажир';

-- 4. Подвижной состав (поезда)
CREATE TABLE train (
    ID_train         SERIAL PRIMARY KEY,
    Train_number     VARCHAR(20)  NOT NULL UNIQUE,
    Train_type       VARCHAR(60)  NOT NULL,
    Total_carriages  INTEGER      NOT NULL CHECK (Total_carriages > 0)
);
COMMENT ON TABLE train IS 'Поезд';

-- 5. Расписание рейсов (маршруты)
CREATE TABLE route_trip (
    ID_trip              SERIAL PRIMARY KEY,
    Departure_station    VARCHAR(100)   NOT NULL,
    Destination_station  VARCHAR(100)   NOT NULL,
    Departure_time       TIMESTAMP      NOT NULL,
    Arrival_time         TIMESTAMP      NOT NULL,
    Base_price           NUMERIC(10, 2) NOT NULL CHECK (Base_price >= 0),
    ID_train             INTEGER        NOT NULL REFERENCES train(ID_train) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Arrival_time > Departure_time)
);
COMMENT ON TABLE route_trip IS 'Рейс';

-- 6. Места в вагонах поезда
CREATE TABLE carriage_seat (
    ID_seat          SERIAL PRIMARY KEY,
    Carriage_number  INTEGER     NOT NULL CHECK (Carriage_number > 0),
    Seat_number      INTEGER     NOT NULL CHECK (Seat_number > 0),
    Carriage_type    VARCHAR(50) NOT NULL,
    ID_train         INTEGER     NOT NULL REFERENCES train(ID_train) ON UPDATE CASCADE ON DELETE CASCADE,
    UNIQUE (ID_train, Carriage_number, Seat_number)
);
COMMENT ON TABLE carriage_seat IS 'Место в вагоне';

-- 7. Оформленные проездные документы (билеты)
CREATE TABLE ticket (
    ID_ticket        SERIAL PRIMARY KEY,
    Ticket_number    VARCHAR(40)    NOT NULL UNIQUE,
    Purchase_time    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Price            NUMERIC(10, 2) NOT NULL CHECK (Price >= 0),
    Payment_method   VARCHAR(40)    NOT NULL,
    Status           VARCHAR(30)    NOT NULL DEFAULT 'Оформлен',
    ID_trip          INTEGER        NOT NULL REFERENCES route_trip(ID_trip)     ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_seat          INTEGER        NOT NULL REFERENCES carriage_seat(ID_seat)  ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_passenger     INTEGER        NOT NULL REFERENCES passenger(ID_passenger) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_employee      INTEGER        NOT NULL REFERENCES employee(ID_employee)   ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE (ID_trip, ID_seat)
);
COMMENT ON TABLE ticket IS 'Билет';
