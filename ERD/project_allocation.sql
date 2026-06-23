-- ============================================================
--  HR Resource Management — Schema & Metrics
--  Database : Microsoft SQL Server (T-SQL)
--  Created  : 2026-06-15
--  Tables   : EMPLOYEES, PROJECTS, SKILL_CATALOGS,
--             FACT_ALLOCATION, EMPLOYEE_SKILLS_MANAGEMENT,
--             PROJECT_SKILL_NEEDS
--  Views    : V_ALLOCATION_METRICS
-- ============================================================


-- ============================================================
--  DROP  (reverse FK order to avoid constraint errors)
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
--  Lưu thông tin cơ bản của nhân viên.
--  job_rank : mức seniority, dùng trong logic phân loại & dashboard.
-- ============================================================
CREATE TABLE dbo.EMPLOYEES (
    id          INT           NOT NULL IDENTITY(1,1),
    name        NVARCHAR(100) NOT NULL,
    department  NVARCHAR(50)  NULL,
    role        NVARCHAR(50)  NULL,     -- Vị trí: Backend Dev, Designer, PM ...
    team        NVARCHAR(50)  NULL,     -- Squad / team trực thuộc
    job_rank    NVARCHAR(20)  NULL,     -- Seniority level

    CONSTRAINT PK_EMPLOYEES PRIMARY KEY (id),

    -- Chỉ nhận các giá trị đã định nghĩa
    CONSTRAINT CK_EMPLOYEES_job_rank CHECK (
        job_rank IN ('Intern','Fresher','Junior','Mid','Senior','Lead','Principal','PM')
        OR job_rank IS NULL
    )
);
GO


-- ============================================================
--  TABLE: PROJECTS
--  rank      : độ ưu tiên dự án (1 = cao nhất)
--  team_size : headcount kế hoạch (tham chiếu để kiểm tra over/under staff)
-- ============================================================
CREATE TABLE dbo.PROJECTS (
    id          INT           NOT NULL IDENTITY(1,1),
    name        NVARCHAR(100) NOT NULL,
    status      NVARCHAR(20)  NULL,     -- Active | On Hold | Completed | Cancelled
    rank        TINYINT       NULL,     -- Priority rank (1 = highest)
    team_size   INT           NULL,     -- Planned headcount

    start_date  DATE          NULL,
    end_date    DATE          NULL,

    CONSTRAINT PK_PROJECTS PRIMARY KEY (id),

    CONSTRAINT CK_PROJECTS_status CHECK (
        status IN ('Active','On Hold','Completed','Cancelled') OR status IS NULL
    ),
    -- end_date phải sau start_date nếu cả 2 đều có giá trị
    CONSTRAINT CK_PROJECTS_dates CHECK (
        end_date IS NULL OR start_date IS NULL OR end_date >= start_date
    ),
    -- team_size phải hợp lý
    CONSTRAINT CK_PROJECTS_team_size CHECK (
        team_size IS NULL OR team_size > 0
    )
);
GO


-- ============================================================
--  TABLE: SKILL_CATALOGS
--  Master list các kỹ năng trong tổ chức.
--  UQ trên name để tránh trùng lặp (VD: "ReactJS" vs "React.js").
-- ============================================================
CREATE TABLE dbo.SKILL_CATALOGS (
    id      INT           NOT NULL IDENTITY(1,1),
    name    NVARCHAR(100) NOT NULL,
    type    NVARCHAR(30)  NULL,         -- Technical | Soft Skill | Domain | Tool | Language
    role    NVARCHAR(50)  NULL,         -- Role chủ yếu dùng skill này

    CONSTRAINT PK_SKILL_CATALOGS      PRIMARY KEY (id),
    CONSTRAINT UQ_SKILL_CATALOGS_name UNIQUE (name),

    CONSTRAINT CK_SKILL_CATALOGS_type CHECK (
        type IN ('Technical','Soft Skill','Domain','Tool','Language') OR type IS NULL
    )
);
GO


-- ============================================================
--  TABLE: FACT_ALLOCATION  (Bảng sự kiện phân bổ nguồn lực)
--
--  ── PLANNED (do PM nhập khi khởi tạo allocation) ──────────
--  RA               : Resource Allocation % kế hoạch (0–100)
--                     VD: RA = 80 → PM kỳ vọng nhân sự dành 80% thời gian
--
--  ── ACTUAL (do nhân sự / system log theo tuần/tháng) ──────
--  actual_hours     : Tổng giờ thực tế làm dự án trong kỳ [From→To]
--  actual_working_days : Số ngày nhân sự thực tế đi làm trong kỳ
--                        (loại trừ nghỉ phép, nghỉ lễ)
--  total_working_days  : Tổng ngày làm việc tiêu chuẩn của kỳ
--                        (tính từ lịch, cache lại để query nhanh)
--
--  ── FORMULA ───────────────────────────────────────────────
--  % allocation = (actual_hours / 8) * (actual_working_days / total_working_days) * 100
--  Idle         = % allocation < 25
--  Variance     = RA - % allocation  (+ = underperform, - = overperform)
--
--  ── PK tổng hợp ───────────────────────────────────────────
--  (Project_ID, Employee_ID, [From]) ngăn duplicate trong cùng kỳ.
-- ============================================================
CREATE TABLE dbo.FACT_ALLOCATION (
    -- Keys
    Project_ID          INT           NOT NULL,
    Employee_ID         INT           NOT NULL,
    [From]              DATE          NOT NULL,   -- Đầu kỳ phân bổ  (phần của PK)
    [To]                DATE          NULL,       -- Cuối kỳ; NULL = đang còn hiệu lực

    -- Planned
    RA                  DECIMAL(5,2)  NOT NULL DEFAULT 100.00,

    -- Actual
    actual_hours        DECIMAL(6,2)  NULL,       -- Tổng giờ thực tế trên dự án trong kỳ
    actual_working_days INT           NULL,       -- Ngày thực tế đi làm trong kỳ
    total_working_days  INT           NULL,       -- Ngày làm việc chuẩn của kỳ (cached)

    -- ── PRIMARY KEY ─────────────────────────────────────────
    CONSTRAINT PK_FACT_ALLOCATION
        PRIMARY KEY (Project_ID, Employee_ID, [From]),

    -- ── FOREIGN KEYS ────────────────────────────────────────
    CONSTRAINT FK_FACT_ALLOC_Project
        FOREIGN KEY (Project_ID)  REFERENCES dbo.PROJECTS(id),

    CONSTRAINT FK_FACT_ALLOC_Employee
        FOREIGN KEY (Employee_ID) REFERENCES dbo.EMPLOYEES(id),

    -- ── CHECK: PLANNED ──────────────────────────────────────
    -- RA phải trong khoảng 0–100
    CONSTRAINT CK_FACT_ALLOC_RA
        CHECK (RA >= 0.00 AND RA <= 100.00),

    -- [To] phải sau hoặc bằng [From]
    CONSTRAINT CK_FACT_ALLOC_dates
        CHECK ([To] IS NULL OR [To] >= [From]),

    -- ── CHECK: ACTUAL ────────────────────────────────────────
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
    -- (tối đa lý thuyết: làm suốt 24h / ngày)
    CONSTRAINT CK_FACT_ALLOC_hours_cap
        CHECK (
            actual_hours        IS NULL
            OR actual_working_days IS NULL
            OR actual_hours <= actual_working_days * 24.0
        )
);
GO


-- ============================================================
--  TABLE: EMPLOYEE_SKILLS_MANAGEMENT  (Employee <-> Skill)
--  UQ ngăn duplicate cặp (nhân viên, kỹ năng).
-- ============================================================
CREATE TABLE dbo.EMPLOYEE_SKILLS_MANAGEMENT (
    id          INT NOT NULL IDENTITY(1,1),
    Employee_ID INT NOT NULL,
    Skill_ID    INT NOT NULL,

    CONSTRAINT PK_EMPLOYEE_SKILLS    PRIMARY KEY (id),
    CONSTRAINT UQ_EMPLOYEE_SKILLS    UNIQUE (Employee_ID, Skill_ID),
    CONSTRAINT FK_EMPSKILLS_Employee FOREIGN KEY (Employee_ID) REFERENCES dbo.EMPLOYEES(id),
    CONSTRAINT FK_EMPSKILLS_Skill    FOREIGN KEY (Skill_ID)    REFERENCES dbo.SKILL_CATALOGS(id)
);
GO


-- ============================================================
--  TABLE: PROJECT_SKILL_NEEDS  (Project <-> Required Skill)
--  UQ ngăn duplicate cặp (dự án, kỹ năng).
-- ============================================================
CREATE TABLE dbo.PROJECT_SKILL_NEEDS (
    id          INT NOT NULL IDENTITY(1,1),
    Project_ID  INT NOT NULL,
    Skill_ID    INT NOT NULL,

    CONSTRAINT PK_PROJECT_SKILL_NEEDS PRIMARY KEY (id),
    CONSTRAINT UQ_PROJECT_SKILL_NEEDS  UNIQUE (Project_ID, Skill_ID),
    CONSTRAINT FK_PROJSKILLS_Project   FOREIGN KEY (Project_ID) REFERENCES dbo.PROJECTS(id),
    CONSTRAINT FK_PROJSKILLS_Skill     FOREIGN KEY (Skill_ID)   REFERENCES dbo.SKILL_CATALOGS(id)
);
GO


-- ============================================================
--  INDEXES  (tối ưu performance cho dashboard queries)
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


-- ============================================================
--  VIEW: V_ALLOCATION_METRICS
--
--  Tính sẵn toàn bộ chỉ số allocation cho dashboard:
--    pct_allocation  : % thực tế  = (actual_hours/8) * (act_days/tot_days) * 100
--    variance_pct    : RA - pct_allocation  (+ underperform / - overperform)
--    is_idle         : 1 nếu pct_allocation < 25, 0 nếu không
--    allocation_status : nhãn trực quan (Bench / Idle / Under / On-Track / Overloaded)
-- ============================================================
-- GO
-- CREATE OR ALTER VIEW dbo.V_ALLOCATION_METRICS AS

-- -- CTE tính pct_allocation 1 lần, dùng lại cho variance / idle / status
-- WITH cte AS (
--     SELECT
--         fa.Project_ID,
--         fa.Employee_ID,
--         fa.[From],
--         fa.[To],
--         fa.RA,
--         fa.actual_hours,
--         fa.actual_working_days,
--         fa.total_working_days,

--         -- pct_allocation (NULL nếu thiếu data)
--         CASE
--             WHEN fa.actual_hours        IS NULL
--               OR fa.actual_working_days IS NULL
--               OR fa.total_working_days  IS NULL
--               OR fa.total_working_days  = 0
--             THEN NULL
--             ELSE ROUND(
--                     (fa.actual_hours / 8.0)
--                     * (CAST(fa.actual_working_days AS DECIMAL(10,4))
--                        / fa.total_working_days)
--                     * 100.0
--                  , 2)
--         END AS pct_alloc
--     FROM dbo.FACT_ALLOCATION fa
-- )
-- SELECT
--     Project_ID,
--     Employee_ID,
--     [From],
--     [To],

--     RA                                      AS pct_planned,
--     pct_alloc                               AS pct_allocation,

--     -- Variance: dương → nhân sự đang làm ít hơn kế hoạch
--     CASE WHEN pct_alloc IS NULL THEN NULL
--          ELSE ROUND(RA - pct_alloc, 2)
--     END                                     AS variance_pct,

--     -- Idle flag
--     CASE WHEN pct_alloc IS NULL THEN NULL
--          WHEN pct_alloc < 25.0  THEN 1
--          ELSE 0
--     END                                     AS is_idle,

--     -- Status label
--     CASE
--         WHEN pct_alloc IS NULL  THEN 'No Data'
--         WHEN pct_alloc =  0     THEN 'Bench'
--         WHEN pct_alloc <  25.0  THEN 'Idle'
--         WHEN pct_alloc <  80.0  THEN 'Under'
--         WHEN pct_alloc <= 110.0 THEN 'On-Track'
--         ELSE                         'Overloaded'
--     END                                     AS allocation_status,

--     actual_hours,
--     actual_working_days,
--     total_working_days

-- FROM cte;
-- GO


-- -- ============================================================
-- --  QUICK VERIFY
-- -- ============================================================
-- SELECT
--     t.name          AS table_name,
--     COUNT(c.name)   AS column_count
-- FROM sys.tables  t
-- JOIN sys.columns c ON c.object_id = t.object_id
-- WHERE t.schema_id = SCHEMA_ID('dbo')
--   AND t.name IN (
--         'EMPLOYEES','PROJECTS','SKILL_CATALOGS',
--         'FACT_ALLOCATION','EMPLOYEE_SKILLS_MANAGEMENT','PROJECT_SKILL_NEEDS'
--       )
-- GROUP BY t.name
-- ORDER BY t.name;
-- GO


-- ============================================================
--  POWER BI VIEWS (OLAP LAYER)
--  LƯU Ý: Không cần tạo Role-Playing Dimensions (duplicate views) ở đây.
--  Power BI sẽ import trực tiếp 1 bảng SKILL_CATALOGS.
--  Lỗi Circular Dependency (Ambiguous Path) sẽ được giải quyết tại 
--  Data Model của Power BI bằng cách thiết lập:
--    1. 100% Single Direction Filter (Dim -> Bridge / Fact)
--    2. Dim_Employee -> FACT_ALLOCATION = INACTIVE (để bẻ vòng lặp vô hướng)
--    3. Dùng CROSSFILTER / TREATAS / USERELATIONSHIP trong DAX khi cần.
-- ============================================================

