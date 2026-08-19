-- STAGING TABLES FOR DIMENSION MERGE
-- Schema stg must already exist before running this script.

DROP TABLE IF EXISTS stg.STG_DIM_PROJECT;
DROP TABLE IF EXISTS stg.STG_DIM_EMPLOYEE;
DROP TABLE IF EXISTS stg.STG_DIM_SKILL;
DROP TABLE IF EXISTS stg.STG_DIM_ROLE;
DROP TABLE IF EXISTS stg.STG_DIM_TEAM;
DROP TABLE IF EXISTS stg.STG_DIM_DATE;
GO

CREATE TABLE stg.STG_DIM_PROJECT (
    project_version_sk BIGINT NOT NULL,
    project_id VARCHAR(50) NOT NULL,
    project_name VARCHAR(255),
    client_name VARCHAR(255),
    project_type VARCHAR(100),
    start_date DATE,
    planned_end_date DATE,
    status VARCHAR(50),
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    is_current BIT NOT NULL,
    version_number INT NOT NULL
);
GO

CREATE TABLE stg.STG_DIM_EMPLOYEE (
    employee_version_sk BIGINT NOT NULL,
    employee_id VARCHAR(50) NOT NULL,
    team_id VARCHAR(50),
    full_name VARCHAR(255),
    department VARCHAR(255),
    [rank] VARCHAR(100),
    hire_date DATE,
    end_date DATE,
    status VARCHAR(50),
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    is_current BIT NOT NULL,
    version_number INT NOT NULL
);
GO

CREATE TABLE stg.STG_DIM_SKILL (
    skill_id VARCHAR(50) NOT NULL,
    skill_name VARCHAR(255),
    category VARCHAR(255),
    skill_alias_group VARCHAR(255)
);
GO

CREATE TABLE stg.STG_DIM_ROLE (
    role_id VARCHAR(50) NOT NULL,
    role_name VARCHAR(255),
    category VARCHAR(255)
);
GO

CREATE TABLE stg.STG_DIM_TEAM (
    team_id VARCHAR(50) NOT NULL,
    parent_team_id VARCHAR(50),
    team_name VARCHAR(255),
    team_type VARCHAR(100)
);
GO

CREATE TABLE stg.STG_DIM_DATE (
    date_id INT NOT NULL,
    date_value DATE,
    date_key INT,
    date_format VARCHAR(10),
    [year] INT,
    [month] INT,
    month_number VARCHAR(2),
    year_month_number VARCHAR(10),
    year_month_short VARCHAR(20),
    year_month VARCHAR(6),
    month_name_short VARCHAR(20),
    month_name_long VARCHAR(20),
    month_name VARCHAR(20),
    day_of_week_number INT,
    day_of_week INT,
    day_of_week_name VARCHAR(20),
    day_name VARCHAR(20),
    day_of_week_short VARCHAR(10),
    week_of_year INT,
    [week] INT,
    [quarter] INT,
    quarter_label VARCHAR(2),
    year_quarter VARCHAR(10),
    is_weekend BIT,
    is_working_day BIT,
    today_local VARCHAR(32)
);
GO