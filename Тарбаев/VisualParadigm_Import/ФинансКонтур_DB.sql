-- ============================================================================
-- База данных АБС «ФинансКонтур» (PostgreSQL, 3НФ)
-- Курсовой проект: Тарбаев Данила Сергеевич (гр. ИК-31/9, 2026)
-- ============================================================================

CREATE TABLE filials (
    id_filiala      SERIAL PRIMARY KEY,
    kod_bic         CHAR(9) NOT NULL UNIQUE,
    nazvanie        VARCHAR(150) NOT NULL,
    gorod           VARCHAR(80) NOT NULL,
    adres           VARCHAR(250) NOT NULL,
    telefon         VARCHAR(30) NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Активен'
        CHECK (status IN ('Активен', 'Приостановлен', 'Закрыт'))
);

CREATE TABLE roles_and_rights (
    id_roli         SERIAL PRIMARY KEY,
    nazvanie_roli   VARCHAR(100) NOT NULL UNIQUE,
    uroven_dostupa  SMALLINT NOT NULL CHECK (uroven_dostupa BETWEEN 1 AND 5),
    limit_operacii  NUMERIC(15, 2) NOT NULL DEFAULT 0.00 CHECK (limit_operacii >= 0),
    opisanie        TEXT
);

CREATE TABLE operators (
    id_operacionista SERIAL PRIMARY KEY,
    fio              VARCHAR(150) NOT NULL,
    tabelnyi_nomer   VARCHAR(20) NOT NULL UNIQUE,
    telefon          VARCHAR(30) NOT NULL,
    email            VARCHAR(120) NOT NULL UNIQUE,
    id_filiala       INTEGER NOT NULL REFERENCES filials(id_filiala) ON UPDATE CASCADE,
    id_roli          INTEGER NOT NULL REFERENCES roles_and_rights(id_roli) ON UPDATE CASCADE
);

CREATE TABLE counterparties (
    id_kontragenta   SERIAL PRIMARY KEY,
    naimenovanie     VARCHAR(200) NOT NULL,
    inn              VARCHAR(12) NOT NULL UNIQUE,
    kpp              VARCHAR(9),
    ogrn             VARCHAR(15),
    tip_lica         VARCHAR(10) NOT NULL CHECK (tip_lica IN ('ЮЛ', 'ИП', 'ФЛ')),
    uroven_riska     VARCHAR(20) NOT NULL DEFAULT 'Низкий'
        CHECK (uroven_riska IN ('Низкий', 'Средний', 'Высокий'))
);

CREATE TABLE settlement_accounts (
    id_scheta        SERIAL PRIMARY KEY,
    nomer_scheta     CHAR(20) NOT NULL UNIQUE,
    valyuta          CHAR(3) NOT NULL DEFAULT 'RUB',
    balans           NUMERIC(18, 2) NOT NULL DEFAULT 0.00 CHECK (balans >= 0),
    status_scheta    VARCHAR(25) NOT NULL DEFAULT 'Открыт'
        CHECK (status_scheta IN ('Открыт', 'Заблокирован', 'Закрыт')),
    data_otkrytiya   DATE NOT NULL DEFAULT CURRENT_DATE,
    id_kontragenta   INTEGER NOT NULL REFERENCES counterparties(id_kontragenta) ON UPDATE CASCADE,
    id_filiala       INTEGER NOT NULL REFERENCES filials(id_filiala) ON UPDATE CASCADE
);

CREATE TABLE payment_orders (
    id_porucheniya   SERIAL PRIMARY KEY,
    nomer_dokumenta  VARCHAR(30) NOT NULL UNIQUE,
    data_sozdaniya   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    summa            NUMERIC(18, 2) NOT NULL CHECK (summa > 0),
    naznachenie      VARCHAR(500) NOT NULL,
    status_platezha  VARCHAR(30) NOT NULL DEFAULT 'Создано'
        CHECK (status_platezha IN ('Создано', 'На проверке', 'Одобрено', 'Исполнено', 'Отклонено', 'Заблокировано')),
    id_scheta_otpr   INTEGER NOT NULL REFERENCES settlement_accounts(id_scheta) ON UPDATE CASCADE,
    id_operacionista INTEGER NOT NULL REFERENCES operators(id_operacionista) ON UPDATE CASCADE
);

CREATE TABLE ledger_entries (
    id_provodki      SERIAL PRIMARY KEY,
    data_provodki    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    schet_debeta     CHAR(20) NOT NULL,
    schet_kredita    CHAR(20) NOT NULL,
    summa            NUMERIC(18, 2) NOT NULL CHECK (summa > 0),
    osnovanie        VARCHAR(300) NOT NULL,
    id_porucheniya   INTEGER NOT NULL REFERENCES payment_orders(id_porucheniya) ON DELETE RESTRICT,
    id_operacionista INTEGER NOT NULL REFERENCES operators(id_operacionista) ON UPDATE CASCADE
);

CREATE TABLE finmonitoring_log (
    id_zapisi        SERIAL PRIMARY KEY,
    data_proverki    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    kod_115fz        VARCHAR(20) NOT NULL,
    podozritelnost   VARCHAR(20) NOT NULL CHECK (podozritelnost IN ('Низкая', 'Повышенная', 'Критическая')),
    reshenie         VARCHAR(30) NOT NULL CHECK (reshenie IN ('Одобрено', 'На доп. проверку', 'Заблокировано')),
    kommentarii      TEXT,
    id_porucheniya   INTEGER NOT NULL REFERENCES payment_orders(id_porucheniya) ON DELETE CASCADE,
    id_operacionista INTEGER NOT NULL REFERENCES operators(id_operacionista) ON UPDATE CASCADE
);

CREATE INDEX idx_accounts_kontragent ON settlement_accounts(id_kontragenta);
CREATE INDEX idx_payments_status ON payment_orders(status_platezha, data_sozdaniya);
CREATE INDEX idx_ledger_date ON ledger_entries(data_provodki);
CREATE INDEX idx_finmon_payment ON finmonitoring_log(id_porucheniya);
