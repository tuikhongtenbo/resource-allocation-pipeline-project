# ASSIGNMENT BRIEF: Bronze → Silver → Gold Data Transformation & Power BI Modeling Project

## 1. Business Context

You are a member of the Data Analytics / BI team at a technology company that provides project deployment services to clients.
The company currently operates multiple:

- Projects
- Teams
- Employees
- Roles
- Skills
- Resource allocations
- Skill assessments

The current data is extracted from multiple operational systems and resides in raw / bronze layer form. This data:

- is not yet standardized
- contains formatting errors
- has inconsistent aliases / names
- may contain duplicates
- has columns stored as ranges rather than analytical grain
- is not yet ready for dashboard / reporting

**Your task** is to build a data transformation pipeline: `Bronze → Silver → Gold`, then build a semantic model / dashboard in Power BI.

**The ultimate goal** is to produce target tables that serve the following analytical needs:

- daily resource allocation status
- skill gap by project
- staffing by team / project
- utilization / over-allocation
- project requirement readiness

## 2. Assignment Objectives

Students must complete the following objectives:

- **Objective 1 — Bronze ingestion**: Retrieve raw data from Google Sheets / the provided data source.
- **Objective 2 — Silver transformation**: Cleanse, standardize, and prepare intermediate data:
  - parse dates
  - normalize text
  - remove duplicates
  - resolve aliases
  - split multi-value fields
  - validate business rules
- **Objective 3 — Gold modeling**: Build the correct target tables according to the analytical model.
- **Objective 4 — Power BI model & reporting**: Import the Gold layer into Power BI and build reports / dashboards with insights.

## 3. Data Source

Source data is provided in the Bronze layer via Google Sheets, including the following raw tables:

- `raw_employees`
- `raw_projects`
- `raw_project_status_history`
- `raw_teams`
- `raw_roles`
- `raw_skills_catalog`
- `raw_project_role_skill_req`
- `raw_project_allocations`
- `raw_employee_skill_assessment`
- `raw_employee_status_history`

*Note: Raw data is not a 1:1 match with the target schema. You need to design your own transform logic to arrive at the Gold model.*

## 4. Expected Gold / Target Model

You must build the following target tables:

**Dimension tables**

- `DIM_EMPLOYEE`
- `DIM_ROLE`
- `DIM_PROJECT`
- `DIM_TEAM`
- `DIM_SKILL`
- `DIM_DATE`

**Fact tables**

- `FACT_ALLOCATION`
- `FACT_SKILL_ASSESSMENT`

**Bridge / requirement table**

- `PROJECT_REQUIREMENT`

## 5. Target Schema Definition

### 5.1 DIM_EMPLOYEE

| Column | Description |
|---|---|
| `employee_id` | Surrogate key / unique key |
| `team_id` | Employee's current team |
| `full_name` | Employee full name |
| `department` | Standardized department |
| `rank` | Standardized rank |
| `status` | Standardized current status |

### 5.2 DIM_ROLE

| Column | Description |
|---|---|
| `role_id` | Unique key |
| `role_name` | Standardized role name |
| `category` | Standardized category |

### 5.3 DIM_PROJECT

| Column | Description |
|---|---|
| `project_id` | Unique key |
| `project_name` | Standardized project name |
| `status` | Current / latest status |

### 5.4 DIM_TEAM

| Column | Description |
|---|---|
| `team_id` | Unique key |
| `parent_team_id` | Parent team, if applicable |
| `team_name` | Team name |
| `team_type` | Standardized team type |

### 5.5 DIM_SKILL

| Column | Description |
|---|---|
| `skill_id` | Unique key |
| `skill_name` | Standardized skill name |
| `category` | Standardized category |
| `is_project_required` | Standardized boolean flag |

### 5.6 DIM_DATE

| Column | Description |
|---|---|
| `date_id` | Date |
| `year` | Year |
| `month` | Month |
| `week` | ISO week |

### 5.7 PROJECT_REQUIREMENT

| Column | Description |
|---|---|
| `project_id` | Project key |
| `role_id` | Role key |
| `skill_id` | Skill key |

*This data must be transformed from `raw_project_role_skill_req`, where skills may be stored as multi-value strings.*

### 5.8 FACT_SKILL_ASSESSMENT

| Column | Description |
|---|---|
| `assessment_id` | Unique key |
| `employee_id` | Employee key |
| `skill_id` | Skill key |
| `project_id` | Project key |
| `date_id` | Assessment date |
| `proficiency_level` | Current assessment level 1–5 |
| `required_level` | Required level 1–5 |

*`required_level` may not be directly available in the raw data; you need to derive it from requirement data if needed.*

### 5.9 FACT_ALLOCATION

| Column | Description |
|---|---|
| `allocation_id` | Unique key |
| `employee_id` | Employee key |
| `project_id` | Project key |
| `role_id` | Role key |
| `date_id` | Daily grain |
| `hours_per_day` | Number of working hours per day |

*This is the most important table. Raw allocation is stored at date-range grain (`from_date`, `to_date`, `allocation_pct`). You need to transform it to daily grain.*

## 6. Bronze Layer Characteristics

Bronze data may contain the following issues:

### 6.1 Data quality issues

- Duplicate rows
- Missing values
- Invalid values
- Inconsistent casing
- Inconsistent category values

### 6.2 Date issues

- Multiple date formats in the same column
- Data that may be difficult to parse

### 6.3 Alias / synonym issues

Examples:

- Power BI, PowerBI, PBI
- Data Analyst, DA
- Business Analyst, BA
- On Hold, on hold
- Data, Data Dept, Analytics, BI & Data

### 6.4 Grain mismatch

- Allocation is stored as a date range, not daily grain
- Requirements are stored as multiple skills in a single field

### 6.5 Business logic issues

- Allocation overlapping
- Allocation > 100%
- Project / status inconsistency
- Proficiency level outside the valid range
- Resigned employees still having active allocations

## 7. Required Transformation Approach

### 7.1 Bronze → Silver

You need to create the Silver layer based on the following principles:

- Standardized schema
- Cleaned values
- Normalized formats
- Deduplicated records
- Validated business rules
- Columns ready for modeling

**Minimum requirements for Silver:**

- Normalize dates to a single consistent format
- Normalize text: `status`, `role name`, `department`, `skill name`, `team type`
- Handle duplicates
- Split multi-skill fields into multiple rows
- Normalize booleans
- Handle invalid level values
- Create clear business keys

### 7.2 Silver → Gold

You need to:

- Build appropriate surrogate / business keys
- Build dimension tables
- Build fact tables
- Ensure relationships are correct
- Ensure each fact table has a clearly defined grain

## 8. Key Transformation Requirement: Allocation Explosion

**Raw source:** `raw_project_allocations`
Key columns: `employee_code`, `project_code`, `role_code`, `allocation_pct`, `from_date`, `to_date`

**Gold target:** `FACT_ALLOCATION`
Key columns: `employee_id`, `project_id`, `role_id`, `date_id`, `hours_per_day`

**Required logic:**
You must:

- Parse `from_date`, `to_date`
- Validate `from_date <= to_date`
- Explode each allocation range into individual daily rows
- Apply business rules for the daily grain

**Recommended business rule:**
Count only working days (Monday through Friday)
`hours_per_day = 8 * allocation_pct / 100`
Examples:

- 50% allocation → 4 hours/day
- 100% allocation → 8 hours/day

**Extra challenge:**
If an employee has multiple allocations on the same day:

- You may keep them as-is to analyze over-allocation
- Or add an `over_allocated_flag` in Silver if desired.
  *In Gold, FACT_ALLOCATION must still be output at daily grain.*

## 9. Suggested Silver Tables

You are free to design the Silver layer yourself. Suggestions:

- `silver_employees_clean`
- `silver_projects_clean`
- `silver_project_current_status`
- `silver_roles_clean`
- `silver_skills_clean`
- `silver_teams_clean`
- `silver_project_requirement_split`
- `silver_allocation_daily`
- `silver_skill_assessment_clean`
- `silver_date`

*You are not required to use exactly these names, but you must clearly explain your design.*

## 10. Business Rules to Consider

### 10.1 Employee

`status` must be normalized to one of the valid values: `Active`, `Bench`, `On Leave`, `Resigned`

### 10.2 Project

`status` must be normalized to the valid set: `Planning`, `Active`, `On Hold`, `Completed`

### 10.3 Proficiency

`proficiency_level` is valid in the range 1–5. If the raw value is outside this range, you must handle and explain the treatment.

### 10.4 Requirement

Required skills must be correctly split from the raw string. Duplicate requirements must be removed.

### 10.5 Allocation

- `from_date <= to_date`
- Overlap is possible
- Allocation > 100% is possible
- You must explain how you handle these cases

### 10.6 Date dimension

`DIM_DATE` must cover the full date range present in the data.

## 11. Deliverables

The following components must be submitted:

### 11.1 Data transformation output

- Bronze source reference
- Silver datasets
- Gold datasets

### 11.2 Documentation

A document containing:

- Bronze → Silver → Gold pipeline architecture
- Assumptions
- Cleaning rules
- Standardization rules
- Business rules
- Data quality issues discovered
- How overlaps / invalid records are handled

### 11.3 Data model

- Relationship diagram of the Gold layer
- Grain explanation for each fact table

### 11.4 Power BI file

- Power BI model
- Measures
- Report pages

### 11.5 Presentation / summary

One slide deck or report summarizing the key insights

## 12. Required Report / Dashboard Content

At a minimum, the dashboard must answer the following question groups:

### 12.1 Resource Allocation

- Total allocated hours by project
- Allocation by employee
- Allocation by month / week
- Which employees are over-allocated

### 12.2 Project Staffing

- How many people are on each project
- Role composition by project
- Team size by project
- Which projects are under-resourced relative to requirements

### 12.3 Skill Assessment & Gap

- Which skills are required most frequently
- Skill gap by project
- Skill gap by employee
- Top missing skills
- Project readiness level by skill

### 12.4 Organizational View

- Employee count by department
- Employee count by rank
- Team hierarchy summary
- Bench / active / on leave / resigned distribution

## 13. Required Measures / KPIs

At a minimum, the following metrics must be present:

**Allocation KPIs**

- Total Allocated Hours
- Average Hours per Employee
- Utilization Rate
- Over-allocated Employee Count
- Allocation by Role
- Allocation by Project

**Skill KPIs**

- Average Proficiency
- Average Required Level
- Skill Gap
- Skill Gap Count
- Project Readiness Ratio

**Workforce KPIs**

- Total Employees
- Active Employees
- Bench Employees
- Employee Count by Department
- Employee Count by Rank

## 14. Expected Analytical Questions

The dashboard must be able to answer at least the following questions:

- Which project is consuming the most resources?
- Which role has the most allocated hours?
- Which employees are over-allocated?
- Which project has the largest skill gap?
- Which skill is the most common bottleneck across projects?
- Which department is contributing the most resources?
- Which project has high requirements but low proficiency levels?
- How many allocations occurred when the project was no longer active?
- How many cases exist where an employee has resigned but still has active allocations?
- Which projects have the lowest readiness ratio?

## 15. Technical Constraints / Recommendations

You may use:

- Fabric
- SQL
- Python / Pandas
- Power Query
- Excel / Sheets at a supporting level
- Power BI

**Recommendations:**

- Perform transformations in Dataflow Gen2 or Notebooks
- In Power BI, prioritize importing the Gold layer
- Document all assumptions clearly

## 16. Assessment Criteria / Rubric

- **16.1 Bronze → Silver Transformation — 25%**: Correct data parsing, well-standardized values, reasonable alias handling, correct deduplication, correct multi-value field splitting, clear quality checks.
- **16.2 Silver → Gold Modeling — 25%**: All target tables built, correct relationships, clear grain, solid dimension/fact logic, accurate daily allocation fact.
- **16.3 Data Quality & Business Rule Handling — 20%**: Data issues identified, inconsistencies handled, logic well-explained, validation checks thorough.
- **16.4 Power BI Model & DAX — 15%**: Optimized model, correct DAX, meaningful KPIs, reasonable time intelligence.
- **16.5 Dashboard & Storytelling — 15%**: Clear visuals, strong insights, business questions answered, professional layout.

## 17. Minimum Acceptance Criteria

A submission is considered minimally acceptable if it:

- Produces all Gold tables according to the target schema
- Builds FACT_ALLOCATION at daily grain
- Builds PROJECT_REQUIREMENT from the raw multi-value field
- Performs basic cleansing of skill / role / status aliases
- Includes a Power BI report with at least: 1 allocation page, 1 skill gap page, 1 workforce / project overview page

## 18. Bonus Points

Bonus points are awarded for:

- Building a clear, explicit alias mapping table
- Producing a separate data quality report
- Creating anomaly flags: over-allocation, resigned-but-allocated, invalid proficiency, inactive-project allocation
- Adding lineage documentation Bronze → Silver → Gold
- Dashboard features such as drillthrough / tooltip / decomposition tree / bookmarks
- Using a well-designed star schema and optimized model

## 19. Submission Format

Students submit:

- **Power BI file**: `.pbix`
- **Transformation scripts**: `.sql`, `.ipynb`, `.py`, or Power Query steps documentation
- **Output datasets**: Silver and Gold as CSV / Excel or database export
- **Documentation**: PDF / DOCX / Slides

## 20. Recommended Work Plan

- **Phase 1 — Understand raw data**: Review schema, identify issues, define assumptions
- **Phase 2 — Build Silver**: Clean and standardize, split and normalize, validate records
- **Phase 3 — Build Gold**: Build dimensions, build facts, test relationships
- **Phase 4 — Reporting**: Create KPIs, build dashboards, derive insights
- **Phase 5 — Final QA**: Validate totals, validate date expansion, validate key integrity

## 21. Hints

- **Hint 1**: Raw allocation cannot be loaded directly as the fact target. You need to explode the range into daily rows.
- **Hint 2**: Project requirements are stored as a string of multiple skills in a single cell. You need to split these into multiple rows.
- **Hint 3**: Skill assessments may contain skill alias names. You need to map aliases before joining to the skill dimension.
- **Hint 4**: Current employee / project status may need to be derived from the history table using the latest record.
- **Hint 5**: Not all raw data is clean or business-valid. You must explain your handling approach rather than ignoring issues.

## 22. Deliverable Structure Suggestion

You may submit using the following folder structure:

```text
├── 01_bronze_reference/
├── 02_silver_output/
├── 03_gold_output/
├── 04_transformation_scripts/
├── 05_powerbi/
├── 06_documentation/
└── 07_presentation/
```

## 23. Suggested Documentation Template

- **Section 1 — Overview**: Objectives, tools used
- **Section 2 — Source Data Review**: List of raw tables, data issues discovered
- **Section 3 — Transformation Logic**: Bronze → Silver, Silver → Gold
- **Section 4 — Data Model**: Table diagram, grain, relationships
- **Section 5 — KPI & Dashboard**: Metric definitions, report pages
- **Section 6 — Findings**: Key insights, data anomalies

## 24. Instructor Notes / Hidden Challenge Intent

This assignment is designed to evaluate not only dashboard-building ability, but also:

- Data wrangling
- Transformation design
- Data modeling
- Business logic thinking
- Handling imperfect raw data

*There is no single correct answer. What matters is: clear logic, reasonable assumptions, output at the correct grain, and a model usable for analysis.*

## 25. Final Task Summary

You must:

1. Retrieve raw Bronze data
2. Transform to Silver
3. Build Gold tables according to the target schema
4. Build the Power BI model
5. Create dashboards and insights
6. Document the entire process

---

## 26. Actual Implementation — Fabric Architecture

> **Pattern used:** Bronze and Silver are Lakehouses; Gold is a Fabric Data Warehouse.

```text
Source CSV / Google Sheets / Excel
        |
        v
LH_RAA_BRONZE  -- raw lakehouse (Dataflow Gen2 ingestion)
        |
        | Dataflow Gen2 → Fabric Pipeline → Notebook
        v
LH_RAA_SILVER  -- cleaned, standardized, validated lakehouse
        |
        | Notebook / SQL / Pipeline copy
        v
WH_RAA_GOLD    -- data warehouse (star schema, Power BI endpoint)
        |
        v
Power BI Semantic Model + Dashboard
```

### 26.1 Fabric Workspace Items

```text
Workspace: RAA_DEV_DATA_ENGINEERING
├── Lakehouse: LH_RAA_BRONZE
├── Lakehouse: LH_RAA_SILVER
├── Pipeline:  PL_RAA_INGEST_BRONZE
├── Notebook:  NB_RAA_BRONZE_TO_SILVER
├── Notebook:  NB_RAA_SILVER_TO_GOLD
└── Notebook:  NB_RAA_DQ_CHECKS

Workspace: RAA_DEV_ANALYTICS
├── Warehouse: WH_RAA_GOLD
├── Semantic Model: SM_RAA_POWERBI
└── Report: RPT_RAA_RESOURCE_ALLOCATION
```

---

## 27. Actual Silver Table Inventory

The following Silver tables were actually built in `LH_RAA_SILVER`:

| Silver Table | Grain | Source Raw Table |
|---|---|---|
| `slv_employees_clean` | 1 row per employee_code | `raw_employees` + `raw_employee_status_history` |
| `slv_employee_status_history_clean` | 1 row per employee / status / effective_from | `raw_employee_status_history` |
| `slv_employee_current_status` | 1 row per employee_code (latest status) | derived |
| `slv_projects_clean` | 1 row per project_code | `raw_projects` |
| `slv_project_status_history_clean` | 1 row per project / status / effective_from | `raw_project_status_history` |
| `slv_project_current_status` | 1 row per project_code (latest status) | derived |
| `slv_roles_clean` | 1 row per role_code | `raw_roles` |
| `slv_teams_clean` | 1 row per team_code | `raw_teams` |
| `slv_skills_clean` | 1 row per skill_code | `raw_skills_catalog` |
| `slv_map_skill_alias` | 1 row per alias key | derived |
| `slv_project_requirement_split` | 1 row per project / role / skill | `raw_project_role_skill_req` |
| `slv_allocation_range_clean` | 1 row per allocation_ref | `raw_project_allocations` |
| `slv_allocation_daily` | 1 row per allocation / date (daily grain) | exploded from `slv_allocation_range_clean` |
| `slv_skill_assessment_clean` | 1 row per assessment_ref | `raw_employee_skill_assessment` |
| `slv_date` | 1 row per calendar date | generated |
| `slv_dq_issues` | 1 row per DQ issue event | generated |
| `slv_date_format_issues` | 1 row per invalid date | generated |
| `slv_dq_summary` | aggregated DQ count | generated |

---

## 28. Actual Gold Table Inventory & Warehouse Structure

The Gold layer (`WH_RAA_GOLD`) is a Fabric Data Warehouse with two schemas:

```text
WH_RAA_GOLD
├── gold (schema)
│   ├── dim
│   │   ├── DIM_EMPLOYEE   (SCD Type 2)
│   │   ├── DIM_PROJECT    (SCD Type 2)
│   │   ├── DIM_ROLE
│   │   ├── DIM_TEAM
│   │   ├── DIM_SKILL
│   │   └── DIM_DATE
│   ├── bridge
│   │   └── PROJECT_REQUIREMENT
│   ├── fact
│   │   ├── FACT_ALLOCATION
│   │   └── FACT_SKILL_ASSESSMENT
│   ├── dq
│   │   ├── DQ_ALLOCATION_ANOMALY
│   │   ├── DQ_SKILL_ASSESSMENT_ANOMALY
│   │   └── DQ_REFRESH_AUDIT
│   └── mart
│       ├── vw_resource_allocation
│       ├── vw_project_staffing
│       ├── vw_skill_gap
│       ├── vw_project_readiness
│       └── vw_workforce_overview
└── stg (schema)  -- staging tables for MERGE operations
    ├── STG_DIM_EMPLOYEE
    ├── STG_DIM_PROJECT
    ├── STG_DIM_ROLE
    ├── STG_DIM_TEAM
    ├── STG_DIM_SKILL
    ├── STG_PROJECT_REQUIREMENT
    ├── STG_FACT_ALLOCATION
    └── STG_FACT_SKILL_ASSESSMENT
```

### 28.1 Gold Target Mapping

| Gold Table | Source Silver Table | Grain |
|---|---|---|
| `DIM_EMPLOYEE` | `slv_employees_clean` + status history | 1 SCD2 version per employee |
| `DIM_ROLE` | `slv_roles_clean` | 1 row per role |
| `DIM_PROJECT` | `slv_projects_clean` + status history | 1 SCD2 version per project |
| `DIM_TEAM` | `slv_teams_clean` | 1 row per team |
| `DIM_SKILL` | `slv_skills_clean` | 1 row per skill |
| `DIM_DATE` | `slv_date` | 1 row per date |
| `PROJECT_REQUIREMENT` | `slv_project_requirement_split` | 1 row per project-version / role / skill |
| `FACT_ALLOCATION` | `slv_allocation_daily` | 1 row per allocation / date |
| `FACT_SKILL_ASSESSMENT` | `slv_skill_assessment_clean` | 1 row per assessment event |

---

## 29. Notebook Structure (Actual Implementation)

### 29.1 Bronze → Silver Notebooks

Located in `notebooks/bronze_to_silver_fabric/`:

| Notebook | Purpose |
|---|---|
| `configs_func.ipynb` | Shared utility functions: normalize_code, clean_string_series, map_alias_series, parse_mixed_date_series, append_problem, mark_duplicate_problem |
| `01. silver_employee.ipynb` | Transform raw_employees + raw_employee_status_history → slv_employees_clean |
| `02. silver_project.ipynb` | Transform raw_projects + raw_project_status_history → slv_projects_clean |
| `03. silver_team.ipynb` | Transform raw_teams → slv_teams_clean |
| `04. silver_role.ipynb` | Transform raw_roles → slv_roles_clean |
| `05. silver_skills_catalog.ipynb` | Transform raw_skills_catalog → slv_skills_clean + slv_map_skill_alias |
| `06. silver_role_skill_req.ipynb` | Transform raw_project_role_skill_req → slv_project_requirement_split |
| `07. silver_skill_assessment.ipynb` | Transform raw_employee_skill_assessment → slv_skill_assessment_clean |
| `08. silver_allocation.ipynb` | Transform raw_project_allocations → slv_allocation_range_clean + slv_allocation_daily |

### 29.2 Silver → Gold Notebooks

Located in `notebooks/silver_to_gold_fabric/`:

| Notebook | Purpose |
|---|---|
| `gold_configs_func.ipynb` | Shared Gold utility: TABLE_SCHEMAS, merge_upsert_dimension, stable_bigint SK, attach_scd2_key, validation helpers |
| `01. gold_dim_role.ipynb` | Build DIM_ROLE |
| `02. gold_dim_team.ipynb` | Build DIM_TEAM |
| `03. gold_dim_employee.ipynb` | Build DIM_EMPLOYEE (SCD2) with BR-EMP-01/02 |
| `04. gold_dim_project.ipynb` | Build DIM_PROJECT (SCD2) with BR-PRO-02/03/04/05 |
| `05. gold_dim_skill.ipynb` | Build DIM_SKILL |
| `06. gold_project_requirement.ipynb` | Build PROJECT_REQUIREMENT (split + alias mapping) |
| `07. gold_fact_skill_assessment.ipynb` | Build FACT_SKILL_ASSESSMENT with SCD2 PIT mapping |
| `08. gold_fact_allocation.ipynb` | Build FACT_ALLOCATION (daily explosion + SCD2 PIT mapping) |
| `09. gold_dim_date.ipynb` | Build DIM_DATE (26 calendar columns) |

### 29.3 Gold Modeling SQL Scripts

Located in `gold_modeling/`:

| Script | Purpose |
|---|---|
| `01. create_gld_schema.sql` | Create `gold` schema in Warehouse |
| `02. create_dim_tables_in_schema.sql` | DDL for all DIM and FACT tables |
| `03. pk_creator.sql` | Define primary key constraints (NOT ENFORCED) |
| `04. fk_creator.sql` | Define foreign key constraints (NOT ENFORCED) |
| `05. create_staging_schema.sql` | Create `stg` schema |
| `06. create_stg_tables.sql` | DDL for staging tables |
| `utils.sql.sql` | Utility SQL queries |

---

## 30. Business Rules Reference Table

Business rules are derived from `[FINAL] BA_Documentation.xlsx`, sheet `04. FR_BusinessRules`.

### 30.1 Project Group

| Rule ID | Layer | Category | Condition | Resolution |
|---|---|---|---|---|
| **BR-PRO-01** | Bronze → Silver | Business Rule | `start_date > planned_end_date` | Swap `start_date` and `planned_end_date` |
| **BR-PRO-02** | Silver → Gold | Business Rule | Project `start_date` is later than the first `In Progress` effective date | Set `start_date = effective_from (In Progress)` |
| **BR-PRO-03** | Silver → Gold | Business Rule | `Planning` effective date is after `In Progress` | Set Planning date = In Progress − 1 day |
| **BR-PRO-04** | Silver → Gold | Business Rule | `On Hold` or `Completed` effective date is before `In Progress` | Set that status date = In Progress + 1 day |
| **BR-PRO-05** (Case 1) | Silver → Gold | Business Rule | Project has been `Completed` | Set `end_date = effective_from (Completed)` |
| **BR-PRO-05** (Case 2) | Silver → Gold | Business Rule | Project has not been `Completed` | Set `end_date = planned_end_date` |

### 30.2 Employee Group

| Rule ID | Layer | Category | Condition | Resolution |
|---|---|---|---|---|
| **BR-EMP-01** | Silver → Gold | Business Rule | `effective_from (Active) < hire_date` | Set `hire_date = effective_from (Active)` |
| **BR-EMP-02** | Silver → Gold | Business Rule | `end_date ≠ effective_from (last Resigned)` | Set `end_date = effective_from (last Resigned)` |

### 30.3 Allocation Group

| Rule ID | Layer | Category | Condition | Resolution |
|---|---|---|---|---|
| **BR-ALLOC-01** | Bronze → Silver | Business Rule | `from_date > to_date` | Swap `from_date` and `to_date` |
| **BR-ALLOC-02** | Bronze → Silver | Business Rule | Project has no Active `effective_from` (Planning only) | Filter out the allocation row; record in DQ |
| **BR-ALLOC-03** (Case 1) | Silver → Gold | Business Rule | Allocation starts before Project `start_date` | Set `from_date = project.start_date` |
| **BR-ALLOC-03** (Case 2) | Silver → Gold | Business Rule | Allocation starts before employee Active date | Set `from_date = employee_status_history.effective_from (Active)` |
| **BR-ALLOC-03** (Case 3) | Silver → Gold | Business Rule | Allocation ends after employee `end_date` (Resigned) | Set `to_date = employee_status_history.effective_from (Resigned)` |
| **BR-ALLOC-03** (Case 4) | Silver → Gold | Business Rule | Allocation ends after Project `Completed` date | Adjust `to_date` to Project Completed date |
| **CO-ALLOC-01** | Silver → Gold | Technical Rule | Derive valid allocation start | `start_date_explode = MAX(project.start_date, employee Active date, allocation.from_date)` |
| **CO-ALLOC-02** | Silver → Gold | Technical Rule | Derive valid allocation end | `to_date_explode = MIN(employee.end_date, project Completed date, allocation.to_date)` |
| **CO-ALLOC-03** | Silver → Gold | Technical Rule | After adjustment, `from_date > to_date` | Filter out the row |
| **BR-ALLOC-04** (Case 1) | Silver → Gold | Business Rule | Expand allocation from range to daily | Create one record per day in `[from_date, to_date]` |
| **BR-ALLOC-04** (Case 2) | Silver → Gold | Business Rule | Employee not active on that date | Skip — do not create fact row |
| **BR-ALLOC-04** (Case 3) | Silver → Gold | Business Rule | Project not active on that date | Skip — do not create fact row |
| **BR-ALLOC-05** | Silver → Gold | Business Rule | Project status = `On Hold` on allocation date | Retain — still create fact row |

### 30.4 Skill Assessment Group

| Rule ID | Layer | Category | Condition | Resolution |
|---|---|---|---|---|
| **BR-ASSES-01** (Case 1) | Silver → Gold | Business Rule | `assessed_on < employee.hire_date` | Set `assessed_on = hire_date` |
| **BR-ASSES-01** (Case 2) | Silver → Gold | Business Rule | `assessed_on > employee Resigned date` | Set `assessed_on = Resigned date − 1` |
| **CO-ASSES-01** | Silver → Gold | Technical Rule | Assessment within employment period | Retain in `fact_skill_assessment`; no need for allocation overlap |
| **CO-ASSES-02** | Silver → Gold | Technical Rule | `assessed_on ≥ employee.end_date (Resigned)` | Set `assessed_on = employee.end_date` |
| **BR_ASSES-02** (Case 1) | Silver → Gold | Business Rule | `assessed_on` within Employee active window | Map to Employee version active at `assessed_on` |
| **BR_ASSES-02** (Case 2) | Silver → Gold | Business Rule | `assessed_on` before Employee's first Active date | Map to first Active Employee SCD2 version |
| **BR_ASSES-03** (Case 1) | Silver → Gold | Business Rule | `assessed_on` within Project lifecycle | Map to Project version active at `assessed_on` |
| **BR_ASSES-03** (Case 2) | Silver → Gold | Business Rule | `assessed_on` before Project `Planning` date | Map to Planning version |
| **BR_ASSES-03** (Case 3) | Silver → Gold | Business Rule | `assessed_on` after Project `Completed` date | Map to Completed version |
