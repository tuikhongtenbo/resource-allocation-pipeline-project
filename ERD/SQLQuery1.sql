-- ============================================================
--  Allocation Management
--  Database : Microsoft SQL Server (T-SQL)
--  Created  : 2026-06-15
--  Tables   : EMPLOYEES, PROJECTS, SKILL_CATALOGS,
--             FACT_ALLOCATION, EMPLOYEE_SKILLS_MANAGEMENT,
--             PROJECT_SKILL_NEEDS
-- ============================================================



-- ============================================================
-- reverse FK order to avoid constraint errors
-- ============================================================
IF OBJECT_ID('dbo.V_ALLOCATION_METRICS',       'V') IS NOT NULL DROP VIEW   dbo.V_ALLOCATION_METRICS;
IF OBJECT_ID('dbo.PROJECT_SKILL_NEEDS',        'U') IS NOT NULL DROP TABLE  dbo.PROJECT_SKILL_NEEDS;
IF OBJECT_ID('dbo.EMPLOYEE_SKILLS_MANAGEMENT', 'U') IS NOT NULL DROP TABLE  dbo.EMPLOYEE_SKILLS_MANAGEMENT;
IF OBJECT_ID('dbo.FACT_ALLOCATION',            'U') IS NOT NULL DROP TABLE  dbo.FACT_ALLOCATION;
IF OBJECT_ID('dbo.SKILL_CATALOGS',             'U') IS NOT NULL DROP TABLE  dbo.SKILL_CATALOGS;
IF OBJECT_ID('dbo.PROJECTS',                   'U') IS NOT NULL DROP TABLE  dbo.PROJECTS;
IF OBJECT_ID('dbo.EMPLOYEES',                  'U') IS NOT NULL DROP TABLE  dbo.EMPLOYEES;
GO

-- ============================================================
--  TABLE: EMPLOYEES
-- ============================================================
CREATE TABLE dbo.EMPLOYEES (
    id          INT           NOT NULL IDENTITY(1,1),
    name        NVARCHAR(100) NOT NULL,
    department  NVARCHAR(50)  NULL,
    role        NVARCHAR(50)  NULL,      
    team        NVARCHAR(50)  NULL,      
    job_rank    NVARCHAR(20)  NULL,      

    CONSTRAINT PK_EMPLOYEES PRIMARY KEY (id),

    CONSTRAINT CK_EMPLOYEES_job_rank CHECK (
        job_rank IN ('Intern','Fresher','Junior','Mid','Senior','Lead','PM')
        OR job_rank IS NULL
    )
);
GO

-- ============================================================
-- TABLE: PROJECTS
-- ============================================================
CREATE TABLE dbo.PROJECTS (
    id          INT           NOT NULL IDENTITY(1,1),
    name        NVARCHAR(100) NOT NULL,
    status      NVARCHAR(20)  NULL,      
    rank        TINYINT       NULL,      
    team_size   INT           NULL,      

    start_date  DATE          NULL,
    end_date    DATE          NULL,

    CONSTRAINT PK_PROJECTS PRIMARY KEY (id),

    CONSTRAINT CK_PROJECTS_status CHECK (
        status IN ('Active','On Hold','Completed','Cancelled') OR status IS NULL
    ),
     
    CONSTRAINT CK_PROJECTS_dates CHECK (
        end_date IS NULL OR start_date IS NULL OR end_date >= start_date
    ),
     
    CONSTRAINT CK_PROJECTS_team_size CHECK (
        team_size IS NULL OR team_size > 0
    )
);
GO

-- ============================================================
--  TABLE: SKILL_CATALOGS
-- ============================================================
CREATE TABLE dbo.SKILL_CATALOGS (
    id      INT           NOT NULL IDENTITY(1,1),
    name    NVARCHAR(100) NOT NULL,
    type    NVARCHAR(30)  NULL,                 
    role    NVARCHAR(50)  NULL,            

    CONSTRAINT PK_SKILL_CATALOGS      PRIMARY KEY (id),
    CONSTRAINT UQ_SKILL_CATALOGS_name UNIQUE (name),

    CONSTRAINT CK_SKILL_CATALOGS_type CHECK (
        type IN ('Technical','Soft Skill','Domain','Tool','Language') OR type IS NULL
    )
);
GO

-- ============================================================
--  TABLE: FACT_ALLOCATION
-- ============================================================
CREATE TABLE dbo.FACT_ALLOCATION (
    -- Keys
    Project_ID          INT           NOT NULL,
    Employee_ID         INT           NOT NULL,
    [From]              DATE          NOT NULL,    
    [To]                DATE          NULL,        
    -- Planned
    RA                  DECIMAL(5,2)  NOT NULL DEFAULT 100.00,
    -- Actual
    actual_hours        DECIMAL(6,2)  NULL,        
    actual_working_days INT           NULL,        
    total_working_days  INT           NULL,        

    -- PRIMARY KEY 
    CONSTRAINT PK_FACT_ALLOCATION
        PRIMARY KEY (Project_ID, Employee_ID, [From]),

    -- FOREIGN KEYS 
    CONSTRAINT FK_FACT_ALLOC_Project
        FOREIGN KEY (Project_ID)  REFERENCES dbo.PROJECTS(id),

    CONSTRAINT FK_FACT_ALLOC_Employee
        FOREIGN KEY (Employee_ID) REFERENCES dbo.EMPLOYEES(id),

    -- RA phải trong khoảng 0–100
    CONSTRAINT CK_FACT_ALLOC_RA
        CHECK (RA >= 0.00 AND RA <= 100.00),

    -- [To] phải sau hoặc bằng [From]
    CONSTRAINT CK_FACT_ALLOC_dates
        CHECK ([To] IS NULL OR [To] >= [From]),

    -- actual_hours >= 0
    CONSTRAINT CK_FACT_ALLOC_actual_hours
        CHECK (actual_hours IS NULL OR actual_hours >= 0),

    -- actual_working_days >= 0
    CONSTRAINT CK_FACT_ALLOC_actual_wdays
        CHECK (actual_working_days IS NULL OR actual_working_days >= 0),

    -- total_working_days >= 1 khi có giá trị
    CONSTRAINT CK_FACT_ALLOC_total_wdays
        CHECK (total_working_days IS NULL OR total_working_days >= 1),

    -- actual_working_days không được vượt total_working_days
    CONSTRAINT CK_FACT_ALLOC_wdays_logic
        CHECK (
            actual_working_days IS NULL
            OR total_working_days  IS NULL
            OR actual_working_days <= total_working_days
        ),

    -- actual_hours không được vượt actual_working_days * 24
    CONSTRAINT CK_FACT_ALLOC_hours_cap
        CHECK (
            actual_hours        IS NULL
            OR actual_working_days IS NULL
            OR actual_hours <= actual_working_days * 24.0
        )
);
GO

-- ============================================================
--  TABLE: EMPLOYEE_SKILLS_MANAGEMENT
-- ============================================================
CREATE TABLE dbo.EMPLOYEE_SKILLS_MANAGEMENT (
    id          INT NOT NULL IDENTITY(1,1),
    Employee_ID INT NOT NULL,
    Skill_ID    INT NOT NULL,

	-- PK
    CONSTRAINT PK_EMPLOYEE_SKILLS    PRIMARY KEY (id),

	-- Unique for two keys
    CONSTRAINT UQ_EMPLOYEE_SKILLS    UNIQUE (Employee_ID, Skill_ID),

	-- FK
    CONSTRAINT FK_EMPSKILLS_Employee FOREIGN KEY (Employee_ID) REFERENCES dbo.EMPLOYEES(id),
    CONSTRAINT FK_EMPSKILLS_Skill    FOREIGN KEY (Skill_ID)    REFERENCES dbo.SKILL_CATALOGS(id)
);
GO

-- ============================================================
--  TABLE: PROJECT_SKILL_NEEDS
-- ============================================================
CREATE TABLE dbo.PROJECT_SKILL_NEEDS (
    id          INT NOT NULL IDENTITY(1,1),
    Project_ID  INT NOT NULL,
    Skill_ID    INT NOT NULL,

	-- PK
    CONSTRAINT PK_PROJECT_SKILL_NEEDS PRIMARY KEY (id),

	--  TABLE: PROJECT_SKILL_NEEDS
    CONSTRAINT UQ_PROJECT_SKILL_NEEDS  UNIQUE (Project_ID, Skill_ID),

	-- PK
    CONSTRAINT FK_PROJSKILLS_Project   FOREIGN KEY (Project_ID) REFERENCES dbo.PROJECTS(id),
    CONSTRAINT FK_PROJSKILLS_Skill     FOREIGN KEY (Skill_ID)   REFERENCES dbo.SKILL_CATALOGS(id)
);
GO

-- ============================================================
--  INDEXING
-- ============================================================
-- FACT_ALLOCATION — join / filter / range scan
CREATE INDEX IX_FACT_ALLOC_Employee ON dbo.FACT_ALLOCATION (Employee_ID);
CREATE INDEX IX_FACT_ALLOC_Project  ON dbo.FACT_ALLOCATION (Project_ID);
CREATE INDEX IX_FACT_ALLOC_From     ON dbo.FACT_ALLOCATION ([From]);
CREATE INDEX IX_FACT_ALLOC_To       ON dbo.FACT_ALLOCATION ([To]) WHERE [To] IS NOT NULL;

-- EMPLOYEE_SKILLS_MANAGEMENT
CREATE INDEX IX_EMPSKILLS_Employee  ON dbo.EMPLOYEE_SKILLS_MANAGEMENT (Employee_ID);
CREATE INDEX IX_EMPSKILLS_Skill     ON dbo.EMPLOYEE_SKILLS_MANAGEMENT (Skill_ID);

-- PROJECT_SKILL_NEEDS
CREATE INDEX IX_PROJSKILLS_Project  ON dbo.PROJECT_SKILL_NEEDS (Project_ID);
CREATE INDEX IX_PROJSKILLS_Skill    ON dbo.PROJECT_SKILL_NEEDS (Skill_ID);

-- EMPLOYEES — bộ lọc phổ biến trên dashboard
CREATE INDEX IX_EMPLOYEES_dept      ON dbo.EMPLOYEES (department);
CREATE INDEX IX_EMPLOYEES_team      ON dbo.EMPLOYEES (team);
CREATE INDEX IX_EMPLOYEES_rank      ON dbo.EMPLOYEES (job_rank);

-- PROJECTS
CREATE INDEX IX_PROJECTS_status     ON dbo.PROJECTS (status);
CREATE INDEX IX_PROJECTS_rank       ON dbo.PROJECTS (rank);
GO