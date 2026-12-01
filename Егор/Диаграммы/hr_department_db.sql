-- ============================================================================
-- База данных информационной системы «Отдел кадров»
-- Студент: Аксенов Егор Олегович (группа ИК-31/9)
-- Стандартный DDL-скрипт (PostgreSQL / ANSI SQL) для импорта в Visual Paradigm:
-- Tools -> DB -> Reverse Database... -> DDL
-- ============================================================================

CREATE TABLE department (
    ID_department SERIAL PRIMARY KEY,
    Title         VARCHAR(120) NOT NULL,
    Phone         VARCHAR(25),
    Location      VARCHAR(100)
);
COMMENT ON TABLE department IS 'Структурное подразделение предприятия';

CREATE TABLE position (
    ID_position   SERIAL PRIMARY KEY,
    Title         VARCHAR(120)   NOT NULL,
    Base_salary   NUMERIC(12, 2) NOT NULL CHECK (Base_salary > 0),
    Requirements  VARCHAR(255)
);
COMMENT ON TABLE position IS 'Должность штатного расписания';

CREATE TABLE employee (
    ID_employee   SERIAL PRIMARY KEY,
    FIO           VARCHAR(150) NOT NULL,
    Passport_data VARCHAR(30)  NOT NULL UNIQUE,
    Snils         VARCHAR(20)  NOT NULL UNIQUE,
    Inn           VARCHAR(20)  NOT NULL UNIQUE,
    Birth_date    DATE         NOT NULL,
    Phone         VARCHAR(25)  NOT NULL,
    Status        VARCHAR(30)  NOT NULL DEFAULT 'Работает',
    ID_department INTEGER      NOT NULL REFERENCES department(ID_department) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_position   INTEGER      NOT NULL REFERENCES position(ID_position)     ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE employee IS 'Сотрудник (личное дело)';

CREATE TABLE employment_contract (
    ID_contract     SERIAL PRIMARY KEY,
    Contract_number VARCHAR(30)    NOT NULL UNIQUE,
    Sign_date       DATE           NOT NULL DEFAULT CURRENT_DATE,
    Start_date      DATE           NOT NULL,
    Salary          NUMERIC(12, 2) NOT NULL CHECK (Salary > 0),
    Contract_type   VARCHAR(40)    NOT NULL DEFAULT 'Бессрочный',
    ID_employee     INTEGER        NOT NULL REFERENCES employee(ID_employee) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE employment_contract IS 'Трудовой договор сотрудника';

CREATE TABLE personnel_order (
    ID_order     SERIAL PRIMARY KEY,
    Order_number VARCHAR(30)  NOT NULL UNIQUE,
    Order_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    Order_type   VARCHAR(50)  NOT NULL,
    Status       VARCHAR(30)  NOT NULL DEFAULT 'Утверждён',
    Legal_ground VARCHAR(255),
    ID_employee  INTEGER      NOT NULL REFERENCES employee(ID_employee) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE personnel_order IS 'Кадровый приказ (приём, перевод, увольнение, отпуск)';

CREATE TABLE vacation (
    ID_vacation   SERIAL PRIMARY KEY,
    Vacation_type VARCHAR(50) NOT NULL DEFAULT 'Ежегодный оплачиваемый',
    Start_date    DATE        NOT NULL,
    End_date      DATE        NOT NULL,
    Days_count    INTEGER     NOT NULL CHECK (Days_count > 0),
    Status        VARCHAR(30) NOT NULL DEFAULT 'Предоставлен',
    ID_employee   INTEGER     NOT NULL REFERENCES employee(ID_employee) ON UPDATE CASCADE ON DELETE RESTRICT,
    ID_order      INTEGER     NOT NULL REFERENCES personnel_order(ID_order) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE vacation IS 'Учёт отпуска сотрудника';

CREATE TABLE timesheet (
    ID_timesheet   SERIAL PRIMARY KEY,
    Month_year     VARCHAR(20) NOT NULL,
    Hours_worked   INTEGER     NOT NULL DEFAULT 0 CHECK (Hours_worked >= 0),
    Days_worked    INTEGER     NOT NULL DEFAULT 0 CHECK (Days_worked >= 0),
    Absences_count INTEGER     NOT NULL DEFAULT 0 CHECK (Absences_count >= 0),
    ID_employee    INTEGER     NOT NULL REFERENCES employee(ID_employee) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE timesheet IS 'Табель учёта рабочего времени (форма Т-13)';
