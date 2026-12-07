-- ============================================================================
-- База данных: ИС «Учёт пассажирских перевозок автовокзала»
-- СУБД: PostgreSQL 15+ (3НФ, 7 сущностей)
-- Автор: Ораков Нурсултан Расулович (группа ИК-31/9)
-- ============================================================================

CREATE TABLE position (
    position_id   SERIAL PRIMARY KEY,
    title         VARCHAR(80) NOT NULL UNIQUE,
    access_level  SMALLINT NOT NULL CHECK (access_level BETWEEN 1 AND 5),
    base_salary   NUMERIC(10, 2) NOT NULL CHECK (base_salary > 0)
);

CREATE TABLE employee (
    employee_id   SERIAL PRIMARY KEY,
    position_id   INTEGER NOT NULL REFERENCES position(position_id) ON UPDATE CASCADE,
    full_name     VARCHAR(120) NOT NULL,
    login         VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone         VARCHAR(20) NOT NULL
);

CREATE TABLE route (
    route_id        SERIAL PRIMARY KEY,
    route_number    VARCHAR(20) NOT NULL UNIQUE,
    departure_point VARCHAR(100) NOT NULL,
    arrival_point   VARCHAR(100) NOT NULL,
    distance_km     INTEGER NOT NULL CHECK (distance_km > 0),
    base_fare       NUMERIC(10, 2) NOT NULL CHECK (base_fare > 0)
);

CREATE TABLE bus (
    bus_id        SERIAL PRIMARY KEY,
    plate_number  VARCHAR(20) NOT NULL UNIQUE,
    model         VARCHAR(80) NOT NULL,
    seat_capacity SMALLINT NOT NULL CHECK (seat_capacity BETWEEN 8 AND 80),
    carrier_name  VARCHAR(120) NOT NULL,
    status        VARCHAR(30) NOT NULL DEFAULT 'Исправен'
                  CHECK (status IN ('Исправен', 'В рейсе', 'ТО', 'Списан'))
);

CREATE TABLE passenger (
    passenger_id     SERIAL PRIMARY KEY,
    full_name        VARCHAR(120) NOT NULL,
    document_number  VARCHAR(30) NOT NULL UNIQUE,
    phone            VARCHAR(20),
    benefit_category VARCHAR(50) NOT NULL DEFAULT 'Без льготы'
);

CREATE TABLE trip (
    trip_id         SERIAL PRIMARY KEY,
    route_id        INTEGER NOT NULL REFERENCES route(route_id) ON UPDATE CASCADE,
    bus_id          INTEGER NOT NULL REFERENCES bus(bus_id) ON UPDATE CASCADE,
    dispatcher_id   INTEGER NOT NULL REFERENCES employee(employee_id) ON UPDATE CASCADE,
    platform_number SMALLINT NOT NULL CHECK (platform_number BETWEEN 1 AND 30),
    departure_dt    TIMESTAMP NOT NULL,
    arrival_dt      TIMESTAMP NOT NULL,
    status          VARCHAR(30) NOT NULL DEFAULT 'По плану'
                    CHECK (status IN ('По плану', 'Продажа', 'Посадка', 'В пути', 'Выполнен', 'Отменён')),
    CHECK (arrival_dt > departure_dt)
);

CREATE TABLE ticket (
    ticket_id      SERIAL PRIMARY KEY,
    trip_id        INTEGER NOT NULL REFERENCES trip(trip_id) ON DELETE RESTRICT,
    passenger_id   INTEGER NOT NULL REFERENCES passenger(passenger_id) ON DELETE RESTRICT,
    cashier_id     INTEGER NOT NULL REFERENCES employee(employee_id) ON UPDATE CASCADE,
    seat_number    SMALLINT NOT NULL CHECK (seat_number > 0),
    fare_amount    NUMERIC(10, 2) NOT NULL CHECK (fare_amount >= 0),
    baggage_places SMALLINT NOT NULL DEFAULT 0 CHECK (baggage_places >= 0),
    payment_method VARCHAR(20) NOT NULL CHECK (payment_method IN ('Наличные', 'Карта', 'СБП')),
    sold_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status         VARCHAR(20) NOT NULL DEFAULT 'Оплачен'
                   CHECK (status IN ('Бронь', 'Оплачен', 'Посажен', 'Возврат')),
    UNIQUE (trip_id, seat_number)
);

CREATE INDEX idx_trip_departure ON trip(departure_dt, status);
CREATE INDEX idx_ticket_trip ON ticket(trip_id, status);
CREATE INDEX idx_passenger_doc ON passenger(document_number);
