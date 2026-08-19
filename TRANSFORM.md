# TRANSFORM.md — Resource Allocation Analytics Fabric Medallion Architecture

## 1. Scope

This document designs the transformation pipeline for the Resource Allocation Analytics project on Microsoft Fabric using the selected pattern:

> Pattern 2 — Bronze and Silver are Lakehouses, Gold is a Data Warehouse. Business users access curated data through the Gold Warehouse endpoint.

The pipeline transforms raw source tables into curated Gold dimensional models for Power BI reporting:

- workforce / employee overview
- daily resource allocation
- project staffing
- utilization and over-allocation
- skill assessment and skill gap
- project requirement readiness

---

## 2. Fabric Architecture

```text
Source CSV / Google Sheets / Excel
        |
        v
LH_RAA_BRONZE  -- raw lakehouse
        |
        | Dataflow Gen2 / Fabric Pipeline / Notebook
        v
LH_RAA_SILVER  -- cleaned, standardized, validated lakehouse
        |
        | Notebook / SQL / Pipeline copy
        v
WH_RAA_GOLD    -- data warehouse, star schema, Power BI endpoint
        |
        v
Power BI Semantic Model + Dashboard
```

---

## 3. Recommended Fabric Items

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

For a small assignment, one workspace is acceptable. For production-style governance, keep Engineering and Analytics workspaces separate.

---

## 4. Repository / Submission Structure

```text
resource-allocation-analytics/
├── 00_requirements/
│   ├── REQUIREMENTS.md
│   └── Resource_Allocation_Codebook.xlsx
│
├── 01_bronze_reference/
│   ├── raw_employees.csv
│   ├── raw_employee_status_history.csv
│   ├── raw_employee_skill_assessment.csv
│   ├── raw_projects.csv
│   ├── raw_project_allocations.csv
│   ├── raw_project_role_skill_req.csv
│   ├── raw_project_status_history.csv
│   ├── raw_roles.csv
│   ├── raw_teams.csv
│   └── raw_skills_catalog.csv
│
├── 02_silver_output/
│   ├── slv_employees_clean.csv
│   ├── slv_employee_status_history_clean.csv
│   ├── slv_employee_current_status.csv
│   ├── slv_projects_clean.csv
│   ├── slv_project_status_history_clean.csv
│   ├── slv_project_current_status.csv
│   ├── slv_roles_clean.csv
│   ├── slv_teams_clean.csv
│   ├── slv_skills_clean.csv
│   ├── slv_project_requirement_split.csv
│   ├── slv_allocation_clean.csv
│   ├── slv_allocation_daily.csv
│   ├── slv_skill_assessment_clean.csv
│   ├── slv_date.csv
│   ├── slv_map_skill_alias.csv
│   ├── slv_dq_issues.csv
│   ├── slv_date_format_issues.csv
│   └── slv_dq_summary.csv
│
├── 03_gold_output/
│   ├── DIM_EMPLOYEE.csv
│   ├── DIM_ROLE.csv
│   ├── DIM_PROJECT.csv
│   ├── DIM_TEAM.csv
│   ├── DIM_SKILL.csv
│   ├── DIM_DATE.csv
│   ├── PROJECT_REQUIREMENT.csv
│   ├── FACT_ALLOCATION.csv
│   └── FACT_SKILL_ASSESSMENT.csv
│
├── 04_transformation_scripts/
│   ├── silver_transform.ipynb
│   ├── gold_transform.sql
│   └── dq_checks.sql
│
├── 05_powerbi/
│   └── resource_allocation_dashboard.pbix
│
├── 06_documentation/
│   ├── TRANSFORM.md
│   └── DATA_MODEL.md
│
└── 07_presentation/
    └── resource_allocation_summary.pptx
```

---

## 5. Bronze Layer Design — `LH_RAA_BRONZE`

### 5.1 Objective

Bronze stores source data in raw form. It is used for lineage, reproducibility, and reprocessing.

Bronze should not apply business transformation. Only technical ingestion metadata should be added.

### 5.2 Bronze File Structure

```text
LH_RAA_BRONZE
└── Files
    └── bronze
        └── raw
            ├── raw_employees.csv
            ├── raw_employee_status_history.csv
            ├── raw_employee_skill_assessment.csv
            ├── raw_projects.csv
            ├── raw_project_allocations.csv
            ├── raw_project_role_skill_req.csv
            ├── raw_project_status_history.csv
            ├── raw_roles.csv
            ├── raw_teams.csv
            └── raw_skills_catalog.csv
```

### 5.3 Bronze Tables

```text
brz_raw_employees
brz_raw_employee_status_history
brz_raw_employee_skill_assessment
brz_raw_projects
brz_raw_project_allocations
brz_raw_project_role_skill_req
brz_raw_project_status_history
brz_raw_roles
brz_raw_teams
brz_raw_skills_catalog
brz_ingestion_audit
```

### 5.4 Bronze Metadata Columns

Add these columns if the source is ingested into managed Bronze tables:

```text
_source_system
_source_file
_source_table
_ingested_at
_batch_id
_row_number_in_file
_raw_hash
```

---

## 6. Silver Layer Design — `LH_RAA_SILVER`

### 6.1 Objective

Silver prepares data for Gold modeling:

- parse mixed date formats
- trim and normalize strings
- standardize aliases
- resolve business keys
- remove duplicates
- split multi-value fields
- validate business rules
- create daily allocation grain
- create DQ/anomaly outputs

### 6.2 Silver File / Table Structure

```text
LH_RAA_SILVER
├── Tables
│   ├── slv_employees_clean
│   ├── slv_employee_status_history_clean
│   ├── slv_employee_current_status
│   ├── slv_projects_clean
│   ├── slv_project_status_history_clean
│   ├── slv_project_current_status
│   ├── slv_roles_clean
│   ├── slv_teams_clean
│   ├── slv_skills_clean
│   ├── slv_project_requirement_split
│   ├── slv_allocation_clean
│   ├── slv_allocation_daily
│   ├── slv_skill_assessment_clean
│   ├── slv_date
│   ├── slv_map_skill_alias
│   ├── slv_dq_issues
│   ├── slv_date_format_issues
│   └── slv_dq_summary
│
└── Files
    └── silver
        ├── output
        ├── dq
        ├── rejected_records
        └── checkpoints
```

---

## 7. Common Preprocessing Rules

### 7.1 Missing Value Rules

Treat the following as missing:

```text
"", "nan", "none", "null", "n/a", "na", "-", "--", "unknown", "tbd"
```

### 7.2 Text Rules

For string columns:

```text
- trim leading/trailing spaces
- collapse multiple spaces into one space
- preserve Vietnamese names in full_name
- standardize business categorical values using alias maps
```

### 7.3 Code / Key Rules

For business key columns:

```text
employee_code, project_code, role_code, team_code, skill_code
→ trim
→ uppercase
→ validate against related master table
```

### 7.4 Date Rules

Supported raw formats:

```text
dd/mm/yyyy
yyyy-mm-dd 00:00:00
ISO-like strings
```

All parsed dates are normalized to date-level timestamp.

Invalid required dates are written to:

```text
slv_date_format_issues
```

### 7.5 Duplicate Rules

Silver removes duplicate business keys using deterministic `drop_duplicates`, while logging duplicate cases to:

```text
slv_dq_issues
```

### 7.6 Alias Rules

Core alias standardization:

```text
Employee status:
ACTIVE / active / Active  -> Active
Leave / On Leave          -> On Leave
Bench                     -> Bench
Resigned                  -> Resigned

Project status:
PLANNING / Planning       -> Planning
In Progress / Active      -> Active
on hold / On Hold         -> On Hold
Done / Completed          -> Completed

Department:
Analytics / BI & Data / Data -> Data
engineering / Engineering    -> Engineering
QA / Quality Assurance       -> QA

Role:
DE -> Data Engineer
DA -> Data Analyst
BA -> Business Analyst
PM -> Project Manager

Skill:
PowerBI / PBI / Power BI     -> Power BI
Excel / MS Excel             -> MS Excel
Jira / Atlassian Jira        -> Atlassian Jira
Node / NodeJS / Node.js      -> NodeJS
React / ReactJS / React.js   -> React.js
Apache Spark / Spark         -> Spark
Apache Airflow / Airflow     -> Airflow
GitHub / Git                 -> Git
Scrum / Agile Scrum          -> Agile
Dot Net / .NET / C# .NET     -> C# .NET
```

---

## 8. Silver Table Transformation Design

## 8.1 `raw_employees` → `slv_employees_clean`

### Grain

```text
1 row per employee_code
```

### Column Rules

| Source Column | Silver Column | Rule |
|---|---|---|
| employee_code | employee_code | trim, uppercase |
| full_name | full_name | trim, collapse spaces, keep accents |
| department_raw | department | map aliases to standardized department |
| rank_raw | rank | map `Middle` to `Mid-Level`, keep valid rank |
| home_team_code | home_team_code | trim, uppercase, validate against teams |
| hire_date | hire_date | parse mixed date |
| end_date | end_date | parse mixed date, optional |
| employment_status_raw | employment_status | map to Active / Bench / On Leave / Resigned |
| status history | status | latest status from status history if available |

### DQ Checks

```text
MISSING_DEPARTMENT
UNKNOWN_EMPLOYMENT_STATUS
UNKNOWN_HOME_TEAM_CODE
END_DATE_BEFORE_HIRE_DATE
DUPLICATE_BUSINESS_KEY
```

---

## 8.2 `raw_employee_status_history` → `slv_employee_status_history_clean`, `slv_employee_current_status`

### Grain

```text
slv_employee_status_history_clean: 1 row per employee_code / status / effective_from
slv_employee_current_status:       1 row per employee_code
```

### Rules

```text
- parse effective_from
- standardize status
- validate employee_code exists in raw_employees
- current status = latest effective_from per employee_code
- update slv_employees_clean.status using current status
```

### DQ Checks

```text
UNKNOWN_EMPLOYEE_STATUS
ORPHAN_EMPLOYEE_CODE
DUPLICATE_BUSINESS_KEY
```

---

## 8.3 `raw_employee_skill_assessment` → `slv_skill_assessment_clean`

### Grain

```text
1 row per assessment_ref
```

### Column Rules

| Source Column | Silver Column | Rule |
|---|---|---|
| assessment_ref | assessment_ref | trim |
| employee_code | employee_code | trim, uppercase, validate employee |
| project_code | project_code | trim, uppercase, validate project |
| skill_name_raw | skill_code, skill_name_std | map skill alias using catalog + manual alias map |
| assessed_on | assessed_on | parse mixed date |
| proficiency_level_raw | proficiency_level | numeric, valid range 1–5 |

### Derived Columns

```text
required_level = derived from slv_project_requirement_split by project_code + skill_code
skill_gap      = required_level - proficiency_level
is_gap         = skill_gap > 0
```

If multiple roles in the same project require the same skill, use:

```text
required_level = MAX(min_required_level) by project_code + skill_code
```

### DQ Checks

```text
ORPHAN_EMPLOYEE_CODE
ORPHAN_PROJECT_CODE
UNKNOWN_SKILL_ALIAS
INVALID_PROFICIENCY_LEVEL
MISSING_REQUIRED_LEVEL
```

---

## 8.4 `raw_projects` → `slv_projects_clean`

### Grain

```text
1 row per project_code
```

### Rules

```text
- trim project_name_raw -> project_name
- standardize project_type title case
- parse start_date
- parse planned_end_date
- latest status is filled from project status history
```

### DQ Checks

```text
PROJECT_END_BEFORE_START
DUPLICATE_BUSINESS_KEY
```

---

## 8.5 `raw_project_status_history` → `slv_project_status_history_clean`, `slv_project_current_status`

### Grain

```text
slv_project_status_history_clean: 1 row per project_code / status / effective_from
slv_project_current_status:       1 row per project_code
```

### Rules

```text
- parse effective_from
- standardize project status
- current status = latest effective_from per project_code
- update slv_projects_clean.status
```

### DQ Checks

```text
UNKNOWN_PROJECT_STATUS
ORPHAN_PROJECT_CODE
DUPLICATE_BUSINESS_KEY
```

---

## 8.6 `raw_project_allocations` → `slv_allocation_clean`, `slv_allocation_daily`

### `slv_allocation_clean` Grain

```text
1 row per allocation_ref
```

### `slv_allocation_daily` Grain

```text
1 row per allocation_ref / employee_code / project_code / role_code / date_id
```

### Column Rules

| Source Column | Silver Column | Rule |
|---|---|---|
| allocation_ref | allocation_ref | trim |
| employee_code | employee_code | trim, uppercase, validate employee |
| project_code | project_code | trim, uppercase, validate project |
| role_code | role_code | trim, uppercase, validate role |
| allocation_pct | allocation_pct | numeric, must be > 0 |
| from_date | from_date | parse mixed date |
| to_date | to_date | parse mixed date |
| billing_type | billing_type | title case |
| allocation_note | allocation_note | trim |

### Required Allocation Explosion Rule

```text
1. Keep only valid ranges where from_date <= to_date.
2. Generate all dates from from_date to to_date.
3. Keep Monday–Friday only.
4. hours_per_day = 8 * allocation_pct / 100.
5. Keep overlapping allocations; do not aggregate away rows.
```

### Derived Columns

```text
hours_per_day
is_working_day
daily_total_hours_employee
over_allocated_flag = daily_total_hours_employee > 8
resigned_but_allocated_flag
inactive_project_allocation_flag
```

### DQ Checks

```text
INVALID_DATE_RANGE
INVALID_ALLOCATION_PCT
ALLOCATION_PCT_OVER_100
ORPHAN_EMPLOYEE_CODE
ORPHAN_PROJECT_CODE
ORPHAN_ROLE_CODE
OVER_ALLOCATED_EMPLOYEE_DAY
RESIGNED_BUT_ALLOCATED
INACTIVE_PROJECT_ALLOCATION
```

---

## 8.7 `raw_project_role_skill_req` → `slv_project_requirement_split`

### Grain

```text
1 row per project_code / role_code / skill_code
```

### Rules

```text
- split required_skills_raw by | ; , delimiters
- trim each skill token
- map skill alias to skill_code
- validate min_required_level in range 1–5
- deduplicate project_code + role_code + skill_code
```

### Example

```text
P001, R007, "Requirements Analysis|Communication|Atlassian Jira|Scrum", 4

becomes:
P001, R007, Requirements Analysis, 4
P001, R007, Communication, 4
P001, R007, Atlassian Jira, 4
P001, R007, Agile, 4    -- Scrum mapped to Agile
```

### DQ Checks

```text
ORPHAN_PROJECT_CODE
ORPHAN_ROLE_CODE
UNKNOWN_REQUIRED_SKILL_ALIAS
INVALID_REQUIRED_LEVEL
DUPLICATE_BUSINESS_KEY
```

---

## 8.8 `raw_roles` → `slv_roles_clean`

### Grain

```text
1 row per role_code
```

### Rules

```text
- trim and uppercase role_code
- standardize role_name_raw
- standardize category_raw
```

### DQ Checks

```text
UNKNOWN_ROLE_NAME_ALIAS
DUPLICATE_BUSINESS_KEY
```

---

## 8.9 `raw_teams` → `slv_teams_clean`

### Grain

```text
1 row per team_code
```

### Rules

```text
- trim and uppercase team_code
- trim and uppercase project_code
- trim and uppercase parent_team_code
- standardize team_type_raw
- derive is_root_team where parent_team_code is null
```

### DQ Checks

```text
ORPHAN_PROJECT_CODE
UNKNOWN_PARENT_TEAM_CODE
DUPLICATE_BUSINESS_KEY
```

---

## 8.10 `raw_skills_catalog` → `slv_skills_clean`, `slv_map_skill_alias`

### Grain

```text
slv_skills_clean:    1 row per skill_code
slv_map_skill_alias: 1 row per skill alias key
```

### Rules

```text
- trim and uppercase skill_code
- standardize skill_name_raw
- standardize skill_category_raw
- normalize is_project_required_raw to boolean
- create alias lookup from skill_name_raw, skill_alias_group, and manual aliases
```

### DQ Checks

```text
UNKNOWN_PROJECT_REQUIRED_BOOLEAN
DUPLICATE_BUSINESS_KEY
```

---

## 9. Silver Date Dimension — `slv_date`

### Grain

```text
1 row per date
```

### Coverage

`slv_date` must cover the minimum and maximum date across:

```text
employee hire/end dates
employee status history effective dates
project start/end dates
project status history effective dates
allocation from/to dates
allocation daily date_id
skill assessment assessed_on
```

### Columns

```text
date_id
date
year
quarter
month
month_name
year_month
week
iso_week
day_of_week
day_name
is_weekend
is_working_day
```

---

## 10. Data Quality Outputs

### 10.1 `slv_dq_issues`

Row-level issue log.

```text
table_name
issue_type
severity
row_index
description
related business keys
```

### 10.2 `slv_dq_summary`

Aggregated issue count.

```text
table_name
issue_type
severity
issue_count
```

### 10.3 `slv_date_format_issues`

Invalid date parsing log.

```text
table_name
column_name
row_index
raw_value
issue_type
severity
```

---

## 11. Silver-to-Gold Design — `WH_RAA_GOLD`

Gold is implemented as a Data Warehouse with dimensional schemas.

```text
WH_RAA_GOLD
├── stg
│   ├── stg_employees_clean
│   ├── stg_projects_clean
│   ├── stg_roles_clean
│   ├── stg_teams_clean
│   ├── stg_skills_clean
│   ├── stg_project_requirement_split
│   ├── stg_allocation_daily
│   ├── stg_skill_assessment_clean
│   └── stg_date
│
├── dim
│   ├── DIM_EMPLOYEE
│   ├── DIM_ROLE
│   ├── DIM_PROJECT
│   ├── DIM_TEAM
│   ├── DIM_SKILL
│   └── DIM_DATE
│
├── bridge
│   └── PROJECT_REQUIREMENT
│
├── fact
│   ├── FACT_ALLOCATION
│   └── FACT_SKILL_ASSESSMENT
│
├── dq
│   ├── DQ_ALLOCATION_ANOMALY
│   ├── DQ_SKILL_ASSESSMENT_ANOMALY
│   └── DQ_REFRESH_AUDIT
│
└── mart
    ├── vw_resource_allocation
    ├── vw_project_staffing
    ├── vw_skill_gap
    ├── vw_project_readiness
    └── vw_workforce_overview
```

---

## 12. Gold Target Mapping

| Gold Table | Source Silver Table | Grain |
|---|---|---|
| dim.DIM_EMPLOYEE | slv_employees_clean | 1 row per employee |
| dim.DIM_ROLE | slv_roles_clean | 1 row per role |
| dim.DIM_PROJECT | slv_projects_clean | 1 row per project |
| dim.DIM_TEAM | slv_teams_clean | 1 row per team |
| dim.DIM_SKILL | slv_skills_clean | 1 row per skill |
| dim.DIM_DATE | slv_date | 1 row per date |
| bridge.PROJECT_REQUIREMENT | slv_project_requirement_split | 1 row per project / role / skill |
| fact.FACT_ALLOCATION | slv_allocation_daily | 1 row per allocation / employee / project / role / date |
| fact.FACT_SKILL_ASSESSMENT | slv_skill_assessment_clean | 1 row per assessment / employee / project / skill / date |

---

## 13. Gold Relationship Model

```text
DIM_TEAM 1 ─── * DIM_EMPLOYEE

DIM_EMPLOYEE 1 ─── * FACT_ALLOCATION
DIM_PROJECT  1 ─── * FACT_ALLOCATION
DIM_ROLE     1 ─── * FACT_ALLOCATION
DIM_DATE     1 ─── * FACT_ALLOCATION

DIM_EMPLOYEE 1 ─── * FACT_SKILL_ASSESSMENT
DIM_PROJECT  1 ─── * FACT_SKILL_ASSESSMENT
DIM_SKILL    1 ─── * FACT_SKILL_ASSESSMENT
DIM_DATE     1 ─── * FACT_SKILL_ASSESSMENT

DIM_PROJECT  1 ─── * PROJECT_REQUIREMENT
DIM_ROLE     1 ─── * PROJECT_REQUIREMENT
DIM_SKILL    1 ─── * PROJECT_REQUIREMENT
```

---

## 14. Refresh Strategy

| Layer | Recommended Load | Notes |
|---|---|---|
| Bronze | append by batch | keep raw history |
| Silver entity tables | full refresh or merge | acceptable full refresh for assignment |
| Silver allocation daily | rebuild affected ranges | full refresh is fine for sample data |
| Gold dimensions | MERGE / SCD Type 1 | current-state dimensions |
| Gold facts | delete-insert by date/batch | preserve target grain |
| DQ tables | append or overwrite by batch | overwrite is fine for assignment |

---

## 15. Notebook Implementation Notes

The updated `silver_transform.ipynb` implements:

```text
1. Utils and Tools
   - missing handling
   - string normalization
   - mixed date parser
   - alias mapping
   - row hash
   - DQ issue logging
   - date dimension builder
   - local/Fabric save helper

2. Raw Data Reader
   - reads all raw CSV files
   - builds early skill alias lookup

3. Data Preprocessing
   - raw_employees
   - raw_employee_status_history
   - raw_employee_skill_assessment
   - raw_projects
   - raw_project_allocations
   - raw_project_role_skill_req
   - raw_project_status_history
   - raw_roles
   - raw_teams
   - raw_skills_catalog

4. Validating Pre-processed Data
   - final allocation anomaly flags
   - date dimension
   - DQ summary

5. Ingest cleaned data to silver layer
   - exports Silver outputs as CSV
   - optional Fabric Delta save flag
```

---

## 16. Important Business Assumptions

```text
1. Working day = Monday to Friday.
2. Daily working capacity = 8 hours.
3. hours_per_day = 8 * allocation_pct / 100.
4. Over-allocation is detected when employee total daily hours > 8.
5. Allocation_pct > 100 is not dropped automatically; it is flagged for DQ review.
6. Invalid allocation date ranges are not exploded into daily rows.
7. Requirement multi-skill field is split by | ; , delimiters.
8. If the same project + skill is required by multiple roles, assessment required_level uses max required level.
9. Latest employee/project status is determined by max effective_from.
10. Resigned employees with allocation and inactive projects with allocation are retained but flagged.
```

---

## 17. Minimum Silver Outputs Required Before Gold

Before building Gold, these Silver outputs must be available:

```text
slv_employees_clean
slv_projects_clean
slv_roles_clean
slv_teams_clean
slv_skills_clean
slv_date
slv_project_requirement_split
slv_allocation_daily
slv_skill_assessment_clean
```

These directly support the required Gold target model:

```text
DIM_EMPLOYEE
DIM_ROLE
DIM_PROJECT
DIM_TEAM
DIM_SKILL
DIM_DATE
PROJECT_REQUIREMENT
FACT_ALLOCATION
FACT_SKILL_ASSESSMENT
```
