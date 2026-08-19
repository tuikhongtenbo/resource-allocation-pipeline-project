DROP TABLE IF EXISTS gold.FACT_ALLOCATION;
DROP TABLE IF EXISTS gold.FACT_SKILL_ASSESSMENT;
DROP TABLE IF EXISTS gold.PROJECT_REQUIREMENT;

DROP TABLE IF EXISTS gold.DIM_EMPLOYEE;
DROP TABLE IF EXISTS gold.DIM_PROJECT;
DROP TABLE IF EXISTS gold.DIM_TEAM;
DROP TABLE IF EXISTS gold.DIM_ROLE;
DROP TABLE IF EXISTS gold.DIM_SKILL;
DROP TABLE IF EXISTS gold.DIM_DATE;
GO


-- DIMENSION SCD TYPE 2

CREATE TABLE gold.DIM_PROJECT (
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

CREATE TABLE gold.DIM_EMPLOYEE (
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

-- DIMENSION SCD TYPE 1

CREATE TABLE gold.DIM_SKILL (
    skill_id VARCHAR(50) NOT NULL,
    skill_name VARCHAR(255),
    category VARCHAR(255),
    skill_alias_group VARCHAR(255)
);
GO

CREATE TABLE gold.DIM_ROLE (
    role_id VARCHAR(50) NOT NULL,
    role_name VARCHAR(255),
    category VARCHAR(255)
);
GO

CREATE TABLE gold.DIM_TEAM (
    team_id VARCHAR(50) NOT NULL,
    parent_team_id VARCHAR(50),
    team_name VARCHAR(255),
    team_type VARCHAR(100)
);
GO

CREATE TABLE gold.DIM_DATE (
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


-- BRIDGE / FACT

CREATE TABLE gold.PROJECT_REQUIREMENT (
    project_requirement_sk BIGINT NOT NULL,
    project_version_sk BIGINT NOT NULL,
    project_id VARCHAR(50) NOT NULL,
    role_id VARCHAR(50) NOT NULL,
    skill_id VARCHAR(50) NOT NULL,
    min_required_level INT NOT NULL
);
GO

CREATE TABLE gold.FACT_ALLOCATION (
    allocation_id VARCHAR(50) NOT NULL,
    employee_version_sk BIGINT NOT NULL,
    employee_id VARCHAR(50) NOT NULL,
    project_version_sk BIGINT NOT NULL,
    project_id VARCHAR(50) NOT NULL,
    role_id VARCHAR(50) NOT NULL,
    date_id INT NOT NULL,
    allocation_pct DECIMAL(10, 2) NOT NULL,
    hours_per_day DECIMAL(10, 2) NOT NULL,
    billing_type VARCHAR(255),
    allocation_note VARCHAR(1000)
);
GO

CREATE TABLE gold.FACT_SKILL_ASSESSMENT (
    assessment_id VARCHAR(50) NOT NULL,
    employee_version_sk BIGINT NOT NULL,
    employee_id VARCHAR(50) NOT NULL,
    project_version_sk BIGINT NOT NULL,
    project_id VARCHAR(50) NOT NULL,
    skill_id VARCHAR(50) NOT NULL,
    assessed_on DATE NOT NULL,
    date_id INT NOT NULL,
    proficiency_level INT NOT NULL
);
GO