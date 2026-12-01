-- ============================================================================
-- База данных информационной системы «ОтчётКонтур»
-- (ИС формирования отчётных документов предприятия)
-- Стандартный DDL-скрипт (PostgreSQL / ANSI SQL) для импорта в Visual Paradigm:
-- Tools -> DB -> Reverse Database... -> DDL
-- ============================================================================

CREATE TABLE department (
    ID_department  SERIAL PRIMARY KEY,
    Name           VARCHAR(150) NOT NULL,
    Code           VARCHAR(30)  NOT NULL UNIQUE
);
COMMENT ON TABLE department IS 'Подразделение';

CREATE TABLE position (
    ID_position    SERIAL PRIMARY KEY,
    Title          VARCHAR(120) NOT NULL,
    Access_level   INTEGER      NOT NULL DEFAULT 1 CHECK (Access_level BETWEEN 1 AND 5)
);
COMMENT ON TABLE position IS 'Должность';

CREATE TABLE employee (
    ID_employee    SERIAL PRIMARY KEY,
    Full_name      VARCHAR(150) NOT NULL,
    Email          VARCHAR(120) NOT NULL UNIQUE,
    Phone          VARCHAR(30),
    ID_department  INTEGER NOT NULL REFERENCES department(ID_department) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_position    INTEGER NOT NULL REFERENCES position(ID_position)     ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE employee IS 'Сотрудник';

CREATE TABLE report_template (
    ID_template    SERIAL PRIMARY KEY,
    Template_name  VARCHAR(180) NOT NULL,
    Format         VARCHAR(20)  NOT NULL DEFAULT 'PDF',
    Version        VARCHAR(20)  NOT NULL DEFAULT '1.0'
);
COMMENT ON TABLE report_template IS 'Шаблон отчёта';

CREATE TABLE report_period (
    ID_period      SERIAL PRIMARY KEY,
    Period_name    VARCHAR(80) NOT NULL UNIQUE,
    Start_date     DATE        NOT NULL,
    End_date       DATE        NOT NULL,
    Status         VARCHAR(30) NOT NULL DEFAULT 'Открыт',
    CHECK (End_date >= Start_date)
);
COMMENT ON TABLE report_period IS 'Отчётный период';

CREATE TABLE report_document (
    ID_document    SERIAL PRIMARY KEY,
    Doc_number     VARCHAR(40)  NOT NULL UNIQUE,
    Created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status         VARCHAR(40)  NOT NULL DEFAULT 'Черновик',
    File_path      VARCHAR(255),
    ID_template    INTEGER NOT NULL REFERENCES report_template(ID_template) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_period      INTEGER NOT NULL REFERENCES report_period(ID_period)     ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_employee    INTEGER NOT NULL REFERENCES employee(ID_employee)        ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE report_document IS 'Отчётный документ';

CREATE TABLE approval_record (
    ID_approval    SERIAL PRIMARY KEY,
    Step_number    INTEGER     NOT NULL CHECK (Step_number >= 1),
    Decision       VARCHAR(30) NOT NULL,
    Comment        TEXT,
    Decision_date  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ID_document    INTEGER NOT NULL REFERENCES report_document(ID_document) ON UPDATE CASCADE ON DELETE CASCADE,
    ID_employee    INTEGER NOT NULL REFERENCES employee(ID_employee)        ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE approval_record IS 'История согласования';
