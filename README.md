# Resource Allocation Analytics Pipeline

> **A production-style end-to-end Data Engineering project** built on Microsoft Fabric, implementing the Medallion Architecture (Bronze → Silver → Gold) to consolidate workforce, project and skill data into a unified analytical platform — powered by Power BI.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Data Landscape &amp; Tech Stack](#2-data-landscape--tech-stack)
3. [Source Ingestion](#3-source-ingestion)
4. [Medallion Architecture](#4-medallion-architecture)
   - [Bronze Layer](#41-bronze-layer)
   - [Silver Layer](#42-silver-layer)
   - [Gold Layer](#43-gold-layer)
5. [Data Model](#5-data-model)
6. [Data Quality](#6-data-quality)
7. [Semantic Layer](#7-semantic-layer)
8. [Dashboard](#8-dashboard)
9. [Project Tree](#9-project-tree)

---

## 1. Project Overview

### Background

Resource Allocation Analytics was developed to consolidate **employee, project, team, role, skill, resource allocation, and skill-assessment data** into a unified analytical pipeline. The original source data is distributed across multiple worksheets and exhibits typical operational-data issues:

- Inconsistent date formats (dd/MM/yyyy vs. yyyy-MM-dd vs. Excel serial numbers)
- Multiple aliases for the same value (e.g., `PowerBI / PBI / Power BI`, `DA / Data Analyst`)
- Potentially invalid reference keys and orphan records
- Multi-valued fields (skill requirements stored as pipe-separated strings)
- Allocations recorded at date-range grain rather than daily grain

The pipeline is intended to do more than move data from source files into Power BI. Its primary purpose is to establish a **consistent processing standard** across the team, preserve Employee and Project history through SCD Type 2, build facts at the correct grain, and isolate records that fail quality gates so that every issue remains traceable.

### Business Objectives

| # | Objective                                                                        |
| - | -------------------------------------------------------------------------------- |
| 1 | Monitor resource allocation by day, project, team, and role                      |
| 2 | Identify employees who are idle, fully utilized, or at risk of over-allocation   |
| 3 | Compare available skills with project and role requirements (skill gap analysis) |
| 4 | Support PM and HR teams in identifying suitable resources for staffing needs     |
| 5 | Preserve Employee and Project status history using SCD Type 2                    |
| 6 | Provide the Gold Warehouse as the single source of truth for reporting           |

### Technical Scope

```
Source / Excel  →  Dataflow Gen2  →  Bronze  →  Silver  →  Gold Warehouse  →  Semantic Model  →  Power BI
```

This project focuses on the **Data Engineering scope**: ingestion, table design, cleansing, business rules enforcement, SCD2 implementation, surrogate-key mapping, data quality tracking, and pipeline orchestration.

### Key Artifacts

| Category    | Artifact                           | Purpose                                                        |
| ----------- | ---------------------------------- | -------------------------------------------------------------- |
| Ingestion   | Dataflow Gen2`Ingest_Raw`        | Reads source files and writes raw tables to Bronze             |
| Processing  | Bronze-to-Silver pipeline          | Executes Silver standardization and DQ notebooks in sequence   |
| Processing  | Silver-to-Gold pipeline            | Builds Dimensions, Facts, Requirements, and Date tables        |
| Storage     | Fabric Lakehouse (Bronze + Silver) | Raw and cleaned data, DQ artifacts                             |
| Storage     | Fabric Warehouse (Gold)            | Curated analytical tables and staging tables for MERGE         |
| Consumption | Semantic Model                     | Business semantics and DAX measures for Power BI               |
| Reporting   | Power BI Dashboard                 | KPIs, staffing, utilization, skill-gap, and workforce insights |

---

## 2. Data Landscape & Tech Stack

### End-to-End Data Landscape

![Data Landscape — from source systems to endpoint users](image/data_landscape.png)

The landscape is organized into four logical zones:

| Zone        | Artifact                          | Responsibility                                                                                    |
| ----------- | --------------------------------- | ------------------------------------------------------------------------------------------------- |
| Source      | Excel workbook / raw sheets       | Employees, Projects, Status History, Teams, Roles, Skills, Requirements, Allocations, Assessments |
| Ingestion   | Dataflow Gen2                     | Reads source, applies technical data types, publishes raw tables to Bronze                        |
| Bronze      | Fabric Lakehouse`LH_RAA_BRONZE` | Retains source data in near-original state for replay and reconciliation                          |
| Silver      | Fabric Lakehouse`LH_RAA_SILVER` | Standardizes keys, aliases, data types; detects DQ issues                                         |
| Gold        | Fabric Warehouse`WH_RAA_GOLD`   | Dimensional model, SCD2, bridge, Fact, PK/FK metadata                                             |
| Consumption | Semantic Model                    | Relationships, DAX measures, business semantics                                                   |
| Report      | Power BI                          | KPIs, staffing, utilization, skill-gap, workforce insights                                        |

### Tech Stack

| Layer                       | Technology                                   |
| --------------------------- | -------------------------------------------- |
| Cloud Platform              | Microsoft Fabric                             |
| Ingestion                   | Dataflow Gen2                                |
| Processing (Bronze→Silver) | Fabric Notebooks (PySpark / Python / Pandas) |
| Processing (Silver→Gold)   | Fabric Notebooks + SQL                       |
| Storage — Bronze/Silver    | Fabric Lakehouse (Delta Lake)                |
| Storage — Gold             | Fabric Data Warehouse                        |
| Semantic Model              | Power BI Semantic Model (DAX)                |
| Dashboard                   | Power BI Report                              |
| Source Data                 | Excel / Google Sheets (CSV export)           |
| Version Control             | Git                                          |

### Pipeline Processing Flow

![Master pipeline — Ingest_Raw → Bronze_to_Silver → Silver_to_Gold → Semantic Model Refresh](image/medalion_pipeline.png)

The master pipeline executes **sequentially** based on dependencies. Each layer starts only after the upstream layer completes. This design establishes clear quality gates:

- Ingestion failures do not propagate to Silver
- Silver failures are not published to Gold
- Semantic Model refresh begins only after Gold load completes

---

## 3. Source Ingestion

### Data Sources

The source is an Excel workbook containing raw and reference tables. It is a **batch source** with no streaming requirement.

| Raw Table                         | Source Rows | Content                                                             |
| --------------------------------- | ----------- | ------------------------------------------------------------------- |
| `raw_roles`                     | 12          | Role and category master data                                       |
| `raw_skills_catalog`            | 30          | Skill, category, and alias-group master data                        |
| `raw_projects`                  | 24          | Project snapshot and planned dates                                  |
| `raw_project_status_history`    | 50          | Project status history by`effective_from`                         |
| `raw_teams`                     | 97          | Team hierarchy and source-level Project association                 |
| `raw_project_role_skill_req`    | 90          | Project/Role requirements with skills stored as multi-valued fields |
| `raw_employees`                 | 220         | Employee snapshot and employment attributes                         |
| `raw_employee_status_history`   | 281         | Employee status history                                             |
| `raw_project_allocations`       | 393         | Allocation ranges from`from_date` to `to_date`                  |
| `raw_employee_skill_assessment` | 1,572       | Skill assessments by assessment date                                |

### Dataflow Gen2 — Ingest_Raw

Dataflow Gen2 serves as the **ingestion layer**. Its purpose is to move source data into Bronze with minimal transformation. No business rules are applied during ingestion.

![Dataflow Gen2 — Ingest_Raw](image/ingest_raw_dataflow.png)

#### Date-Column Handling

Source date columns appear in multiple representations. In Dataflow Gen2, these columns are converted using **Changed Column Type with Locale** to ensure stable downstream processing:

| Table                             | Date Column                          | Target Type |
| --------------------------------- | ------------------------------------ | ----------- |
| `raw_projects`                  | `start_date`, `planned_end_date` | Date        |
| `raw_project_status_history`    | `effective_from`                   | Date        |
| `raw_employees`                 | `hire_date`, `end_date`          | Date        |
| `raw_employee_status_history`   | `effective_from`                   | Date        |
| `raw_project_allocations`       | `from_date`, `to_date`           | Date        |
| `raw_employee_skill_assessment` | `assessed_on`                      | Date        |

> **Note:** This type-conversion does not replace date validation in Silver. Silver reparses and normalizes values to detect invalid dates and route them to DQ.

---

## 4. Medallion Architecture

### 4.1 Bronze Layer

Bronze is the **source-data zone** used for replay and reconciliation. Data in this layer retains the business meaning of the source. Bronze does **not** apply alias mapping, assign surrogate keys, expand allocation ranges, or build SCD2 dimensions.

![Bronze Lakehouse — raw-table and file/table zones](image/bronze_layer.png)

#### Bronze Table Inventory

| Table                             | Grain                    | Business Key / Description                                           |
| --------------------------------- | ------------------------ | -------------------------------------------------------------------- |
| `raw_roles`                     | 1 role                   | `role_code`; raw role name and category                            |
| `raw_skills_catalog`            | 1 skill                  | `skill_code`; skill name, category, required flag, alias group     |
| `raw_projects`                  | 1 project                | `project_code`; project attributes and planned lifecycle dates     |
| `raw_project_status_history`    | 1 project-status event   | `project_code` + status + effective date                           |
| `raw_teams`                     | 1 team                   | `team_code`; parent team and source project code                   |
| `raw_project_role_skill_req`    | 1 source requirement row | Project + Role; skill list stored in multi-valued field              |
| `raw_employees`                 | 1 employee               | `employee_code`; organizational attributes and employment snapshot |
| `raw_employee_status_history`   | 1 employee-status event  | `employee_code` + status + effective date                          |
| `raw_project_allocations`       | 1 allocation range       | `allocation_ref`; employee/project/role + date range               |
| `raw_employee_skill_assessment` | 1 assessment event       | `assessment_ref`; employee/project/skill/date                      |

#### Bronze Metadata Columns (added during ingestion)

```
_source_system    _source_file    _source_table
_ingested_at      _batch_id       _row_number_in_file    _raw_hash
```

---

### 4.2 Silver Layer

Silver receives raw tables from Bronze and applies **technical standardization and business rules**. Each notebook produces two logical outputs: a **clean table** and **DQ records**. Problematic rows remain traceable; each issue is assigned a code and severity.

![Silver pipeline — notebook sequence for raw-table standardization](image/silver_layer.png)

#### Silver Table Inventory

| Silver Table                          | Grain                              | Source                                              |
| ------------------------------------- | ---------------------------------- | --------------------------------------------------- |
| `slv_employees_clean`               | 1 row per`employee_code`         | `raw_employees` + `raw_employee_status_history` |
| `slv_employee_status_history_clean` | 1 row per employee / status / date | `raw_employee_status_history`                     |
| `slv_employee_current_status`       | 1 row per employee                 | derived (latest status)                             |
| `slv_projects_clean`                | 1 row per`project_code`          | `raw_projects`                                    |
| `slv_project_status_history_clean`  | 1 row per project / status / date  | `raw_project_status_history`                      |
| `slv_project_current_status`        | 1 row per project                  | derived (latest status)                             |
| `slv_roles_clean`                   | 1 row per`role_code`             | `raw_roles`                                       |
| `slv_teams_clean`                   | 1 row per`team_code`             | `raw_teams`                                       |
| `slv_skills_clean`                  | 1 row per`skill_code`            | `raw_skills_catalog`                              |
| `slv_map_skill_alias`               | 1 row per alias key                | derived                                             |
| `slv_project_requirement_split`     | 1 row per project / role / skill   | `raw_project_role_skill_req`                      |
| `slv_allocation_range_clean`        | 1 row per`allocation_ref`        | `raw_project_allocations`                         |
| `slv_allocation_daily`              | 1 row per allocation / date        | exploded from range                                 |
| `slv_skill_assessment_clean`        | 1 row per`assessment_ref`        | `raw_employee_skill_assessment`                   |
| `slv_date`                          | 1 row per calendar date            | generated                                           |
| `slv_dq_issues`                     | 1 row per DQ issue                 | generated                                           |
| `slv_date_format_issues`            | 1 row per invalid date             | generated                                           |
| `slv_dq_summary`                    | aggregated DQ count                | generated                                           |

#### Shared Cleansing Functions

Silver notebooks share utility functions defined in `configs_func.ipynb`:

| Function                    | Purpose                                            |
| --------------------------- | -------------------------------------------------- |
| `normalize_code`          | Standardizes business codes before joins           |
| `clean_string_series`     | Trims and normalizes text                          |
| `map_alias_series`        | Maps aliases to canonical values                   |
| `parse_mixed_date_series` | Parses multiple date representations               |
| `append_problem`          | Assigns a DQ code and severity to problematic rows |
| `mark_duplicate_problem`  | Flags duplicates at the defined business grain     |

#### Alias Standardization Examples

| Raw Value                        | Canonical Value             |
| -------------------------------- | --------------------------- |
| `ACTIVE / active`              | `Active`                  |
| `In Progress`                  | `Active` (project status) |
| `on hold / On Hold`            | `On Hold`                 |
| `Done / Completed`             | `Completed`               |
| `Analytics / BI & Data / Data` | `Data`                    |
| `DE / Data Engineer`           | `Data Engineer`           |
| `DA / Data Analyst`            | `Data Analyst`            |
| `PowerBI / PBI / Power BI`     | `Power BI`                |
| `Jira / Atlassian Jira`        | `Atlassian Jira`          |
| `Scrum / Agile Scrum`          | `Agile`                   |

#### Key Allocation Explosion Logic (Silver)

Raw allocation is stored as date ranges. Silver explodes each range to **daily grain** (Monday–Friday only):

```
hours_per_day = 8 × allocation_pct / 100

Example:
  50% allocation → 4 hours/day
  100% allocation → 8 hours/day
```

Derived anomaly flags:

- `over_allocated_flag` — daily total hours > 8
- `resigned_but_allocated_flag` — employee is Resigned but still has allocation
- `inactive_project_allocation_flag` — project is not Active

#### Business Rules Executed in Silver

| Rule          | Table             | Implementation                                                                                   |
| ------------- | ----------------- | ------------------------------------------------------------------------------------------------ |
| BR-PRO-01     | Project           | If`start_date > planned_end_date`, swap the two dates                                          |
| BR-ALLOC-01   | Allocation        | If`from_date > to_date`, swap the two source dates                                             |
| BR-ALLOC-02   | Allocation        | If project has no Active`effective_from`, remove row from clean output and record in DQ        |
| Quality gates | All Silver tables | Assign DQ codes for missing keys, orphan references, invalid dates, unmapped aliases, duplicates |

---

### 4.3 Gold Layer

Gold is the **curated layer** that directly serves the Semantic Model. It is a Fabric Data Warehouse (`WH_RAA_GOLD`) with two schemas:

- **`gold`** — Dimension, Fact, bridge, and analytical tables
- **`stg`** — Temporary staging tables for Dimension MERGE operations

![Silver-to-Gold pipeline — notebook sequence for building the Warehouse](image/gold_layer.png)

![Fabric Warehouse — Gold and staging schemas](image/warehouse.png)

#### Gold Table Inventory

| Gold Table                | Source Silver Table                      | Grain                                      |
| ------------------------- | ---------------------------------------- | ------------------------------------------ |
| `DIM_EMPLOYEE` (SCD2)   | `slv_employees_clean` + status history | 1 SCD2 version per employee                |
| `DIM_PROJECT` (SCD2)    | `slv_projects_clean` + status history  | 1 SCD2 version per project                 |
| `DIM_ROLE`              | `slv_roles_clean`                      | 1 row per role                             |
| `DIM_TEAM`              | `slv_teams_clean`                      | 1 row per team                             |
| `DIM_SKILL`             | `slv_skills_clean`                     | 1 row per skill                            |
| `DIM_DATE`              | `slv_date`                             | 1 row per calendar date (26 columns)       |
| `PROJECT_REQUIREMENT`   | `slv_project_requirement_split`        | 1 row per project-version × role × skill |
| `FACT_ALLOCATION`       | `slv_allocation_daily`                 | 1 row per allocation × working date       |
| `FACT_SKILL_ASSESSMENT` | `slv_skill_assessment_clean`           | 1 row per assessment event                 |

#### SCD Type 2 — DIM_EMPLOYEE

| Column                        | Description                                        |
| ----------------------------- | -------------------------------------------------- |
| `employee_version_sk`       | Deterministic BIGINT surrogate key (SHA-256 based) |
| `employee_id`               | Business key from`employee_code`                 |
| `team_id`                   | From`home_team_code`; must exist in `DIM_TEAM` |
| `full_name`                 | Canonical employee name                            |
| `department`                | Department after alias mapping                     |
| `rank`                      | Canonicalized rank                                 |
| `hire_date`                 | Adjusted by BR-EMP-01 if needed                    |
| `end_date`                  | Set by BR-EMP-02 to latest Resigned effective date |
| `status`                    | Status corresponding to version at`valid_from`   |
| `valid_from` / `valid_to` | SCD2 version boundaries                            |
| `is_current`                | TRUE for latest version                            |
| `version_number`            | Sequential version number within each employee     |

#### Business Rules Executed in Gold

| Rule        | Table                 | Primary Processing                                                   |
| ----------- | --------------------- | -------------------------------------------------------------------- |
| BR-EMP-01   | DIM_EMPLOYEE          | If first Active date < hire date, adjust hire date                   |
| BR-EMP-02   | DIM_EMPLOYEE          | If Resigned status exists, set end date to latest Resigned date      |
| BR-PRO-02   | DIM_PROJECT           | Set start date to first Active effective date                        |
| BR-PRO-03   | DIM_PROJECT           | Backdate Planning events that are after Active to Active − 1 day    |
| BR-PRO-04   | DIM_PROJECT           | Move On Hold / Completed before Active to Active + 1 day             |
| BR-PRO-05   | DIM_PROJECT           | Use latest Completed date as end boundary; otherwise use planned end |
| BR-ASSES-01 | FACT_SKILL_ASSESSMENT | Adjust assessment date to hire/end-date boundaries                   |
| BR_ASSES-02 | FACT_SKILL_ASSESSMENT | Map Employee SCD2 SK by assessment date                              |
| BR_ASSES-03 | FACT_SKILL_ASSESSMENT | Map Project SCD2 SK; handle before-Planning / after-Completed        |
| BR-ALLOC-03 | FACT_ALLOCATION       | Adjust allocation start/end to Project and Employee lifecycles       |
| BR-ALLOC-04 | FACT_ALLOCATION       | Expand to daily grain, remove weekends, map SCD2 SKs                 |
| BR-ALLOC-05 | FACT_ALLOCATION       | Retain allocations during Project On Hold periods                    |

#### Surrogate Key Algorithm

```
SK = SHA256(namespace || business_key || valid_from)[0:8] & (2^63 − 1)
```

The same business key and `valid_from` **always regenerate the same surrogate key**, making reruns idempotent.

---

## 5. Data Model

### Gold Dimensional Model

![Gold dimensional model — Semantic Model relationship diagram](image/data_model.png)

Gold is organized as a **star-schema-oriented model** with two primary Facts and one requirements bridge. Because Employee and Project are SCD2 dimensions, Facts join to them using the **version surrogate key** valid on the date of each Fact row.

### Table Grain

| Table                     | Grain                                                         |
| ------------------------- | ------------------------------------------------------------- |
| `DIM_EMPLOYEE`          | One historical version of an Employee                         |
| `DIM_PROJECT`           | One historical version of a Project                           |
| `DIM_TEAM`              | One Team                                                      |
| `DIM_ROLE`              | One Role                                                      |
| `DIM_SKILL`             | One canonical Skill                                           |
| `DIM_DATE`              | One calendar date                                             |
| `PROJECT_REQUIREMENT`   | One Project-version × Role × Skill requirement              |
| `FACT_ALLOCATION`       | One Allocation × one working date after lifecycle correction |
| `FACT_SKILL_ASSESSMENT` | One assessment event                                          |

### Relationship Matrix

| From                  | To           | Key                                            |
| --------------------- | ------------ | ---------------------------------------------- |
| FACT_ALLOCATION       | DIM_EMPLOYEE | `employee_version_sk`                        |
| FACT_ALLOCATION       | DIM_PROJECT  | `project_version_sk`                         |
| FACT_ALLOCATION       | DIM_ROLE     | `role_id`                                    |
| FACT_ALLOCATION       | DIM_DATE     | `date_id`                                    |
| FACT_SKILL_ASSESSMENT | DIM_EMPLOYEE | `employee_version_sk`                        |
| FACT_SKILL_ASSESSMENT | DIM_PROJECT  | `project_version_sk`                         |
| FACT_SKILL_ASSESSMENT | DIM_SKILL    | `skill_id`                                   |
| FACT_SKILL_ASSESSMENT | DIM_DATE     | `date_id`                                    |
| PROJECT_REQUIREMENT   | DIM_PROJECT  | `project_version_sk`                         |
| PROJECT_REQUIREMENT   | DIM_ROLE     | `role_id`                                    |
| PROJECT_REQUIREMENT   | DIM_SKILL    | `skill_id`                                   |
| DIM_EMPLOYEE          | DIM_TEAM     | `team_id`                                    |
| DIM_TEAM              | DIM_TEAM     | `parent_team_id → team_id` (self-hierarchy) |

> **Key design principle:** `DIM_DATE` is shared (conformed) by both allocation and assessment dates. Report fields and relationships must be clearly named to distinguish `Allocation Date` from `Assessment Date` contexts.

---

## 6. Data Quality

### DQ Framework

The pipeline follows a core principle: **an invalid row must never disappear without an audit trail.**

Three outcomes are defined:

| Outcome                 | Description                                                                              |
| ----------------------- | ---------------------------------------------------------------------------------------- |
| ✅ Valid row            | Included in the clean or Gold output                                                     |
| ⚠️ Non-blocking issue | Retained and recorded as`WARN` in DQ                                                   |
| ❌ Quality gate failure | Withheld from downstream but retained in DQ; load fails if a model invariant is violated |

### Silver DQ Catalogue (Sample)

| Table       | DQ Code                                 | Meaning                                                        |
| ----------- | --------------------------------------- | -------------------------------------------------------------- |
| Employee    | `MISSING_EMPLOYEE_CODE`               | Employee business key is missing                               |
| Employee    | `MISSING_OR_UNMAPPED_DEPARTMENT`      | Department is blank or alias cannot be mapped                  |
| Employee    | `ORPHAN_HOME_TEAM_CODE`               | Employee's Team does not exist                                 |
| Employee    | `RAW_END_DATE_BEFORE_HIRE_DATE`       | Employment window is reversed; warning for review              |
| Project     | `MISSING_PROJECT_CODE`                | Project business key is missing                                |
| Team        | `SELF_PARENT_TEAM`                    | Team references itself as its parent                           |
| Skill       | `DUPLICATE_SKILL_ALIAS_KEY`           | Multiple Skills share the same alias key                       |
| Requirement | `REQUIRED_LEVEL_OUT_OF_RANGE`         | Required level is outside 1–5                                 |
| Assessment  | `PROFICIENCY_OUT_OF_RANGE`            | Proficiency is outside 1–5                                    |
| Allocation  | `ALLOCATION_PCT_OVER_100`             | Allocation exceeds 100%; retained for over-allocation analysis |
| Allocation  | `RAW_FROM_DATE_AFTER_TO_DATE_SWAPPED` | BR-ALLOC-01 corrected the date order; audit warning retained   |

### Gold Validation Controls

| Control                         | Meaning                                                                                                  |
| ------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Schema validation               | DataFrame must conform to`TABLE_SCHEMAS` before writing to Warehouse                                   |
| Primary/unique grain validation | Detects duplicates before SQL constraint metadata is created                                             |
| Silver contract checks          | Gold raises an error if a mandatory Silver business rule remains violated                                |
| SCD2 exact-one-match            | Each Fact date must match exactly one Employee and Project version                                       |
| SCD2 reason codes               | `BUSINESS_KEY_NOT_FOUND`, `BEFORE_FIRST_VERSION`, `AFTER_LAST_VERSION`, `MULTIPLE_VERSION_MATCH` |
| Allocation range rejects        | Stored as`dq_fact_allocation_range_rejects.csv`                                                        |
| Allocation SCD2 rejects         | Stored as`dq_fact_allocation_scd2_rejects.csv`                                                         |

---

## 7. Semantic Layer

The Semantic Model is the final standardization layer between the Gold Warehouse and Power BI reports. It provides:

- **Table relationships** using version surrogate keys for SCD2 dimensions
- **DAX measures** for KPIs across three analytical domains
- **Business semantics** for dimensions and calculated tables

### Key Measure Groups

#### Overview KPIs

| Measure                    | Description                                                      |
| -------------------------- | ---------------------------------------------------------------- |
| `Total Employees`        | Distinct count from DIM_EMPLOYEE                                 |
| `Active Employees`       | Employees with current Active status                             |
| `Total Projects`         | Distinct count from DIM_PROJECT                                  |
| `Active Projects`        | Projects with current Active status                              |
| `Idle Rate`              | Proportion of capacity-eligible employees with utilization < 25% |
| `Avg Employees/Project`  | Average workforce per project                                    |
| `Avg Hours per Employee` | Total allocated hours ÷ total employees                         |

#### Resource Allocation KPIs

| Measure                             | Description                                                                |
| ----------------------------------- | -------------------------------------------------------------------------- |
| `Total Allocated Hours`           | Sum of`hours_per_day` from FACT_ALLOCATION                               |
| `Busy Rate`                       | Ratio of busy hours (capped at 8h/day) to available capacity               |
| `Over-Allocated Count`            | Employee-days with more than 8 allocated hours                             |
| `Allocation Capacity Hours`       | Available capacity based on working employee-days                          |
| `Project Allocation Rate`         | Allocated hours vs. employee capacity per project                          |
| `Employee Count by Workload Band` | Distribution across Idle / Under-utilized / Well-utilized / Over-allocated |

#### Skill Gap KPIs

| Measure                       | Description                                                                              |
| ----------------------------- | ---------------------------------------------------------------------------------------- |
| `Employees with Skill Gaps` | Count of Active employees with at least one assessed required skill below required level |
| `Project Readiness Ratio`   | % of Project-Skill requirements where available proficiency meets required level         |
| `Assessment Coverage Ratio` | % of Project-Skill requirements with an available assessment                             |
| `Match Rate`                | % of Employee/Project/Role cases where >50% of skill requirements are met                |
| `Average Proficiency Level` | Mean assessed proficiency across skills                                                  |
| `Average Required Level`    | Mean required proficiency from PROJECT_REQUIREMENT                                       |
| `Skill Gap %`               | Gap between required and actual proficiency levels                                       |
| `Monthly Skill Gap Rate`    | Average assessment gap by month                                                          |

### Point-in-Time SCD2 Mapping

The `attach_scd2_key` function performs surrogate key lookup using:

```sql
fact_date >= valid_from AND fact_date <= valid_to
```

Rows with no match or multiple matches are separated with reason codes. Skill Assessment includes additional boundary fallbacks per business rules.

---

## 8. Dashboard

The dashboard comprises **three complementary pages** that allow users to move from management-level indicators to operational drivers and Employee/Project/Role/Skill-level detail.

### Overview Page

Overview is the report's entry point. It summarizes workforce size, the project portfolio, idle exposure, and average allocation intensity.

![Dashboard page — Overview](image/overview_page.png)

| Visual                                         | Measures Used                                      | Purpose                                                  |
| ---------------------------------------------- | -------------------------------------------------- | -------------------------------------------------------- |
| Idle Rate (KPI card)                           | `Idle Rate`; `Idle Employee Count`             | Proportion/count of employees with utilization below 25% |
| Total Employees (KPI card)                     | `Total Employees`; `Active Employees`          | Current employee population with Active subset           |
| Total Projects (KPI card)                      | `Total Projects`; `Active Projects`            | Current project portfolio with Active subset             |
| Avg Employees/Project (KPI card)               | `Avg Employees/Project`; `Employees in Period` | Average workforce per project                            |
| Avg Allocated Hours per Employee by Projects   | `Avg Hours per Employee`                         | Compares average hours per employee across projects      |
| Avg Allocated Hours per Employee by Department | `Avg Hours per Employee`                         | Shows how allocation varies across departments           |
| Avg Allocated Hours per Employee by Roles      | `Avg Hours per Employee`                         | Compares average hours across roles                      |
| Total Employees by Status                      | `Total Employees`                                | Current employee population by status                    |
| Total Projects by Status                       | `Total Projects`                                 | Project portfolio by operational status                  |

**Page Filters:** Month · Year · Department · Project · Role Name

---

### Resource Allocation Page

Resource Allocation provides an operational view of allocated demand against available capacity.

![Dashboard page — Resource Allocation](image/resource_allocation_page.png)

| Visual                                     | Measures Used                                                           | Purpose                                                                             |
| ------------------------------------------ | ----------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Busy Rate (KPI card)                       | `Busy Rate`                                                           | Ratio of busy hours (capped at 8h/day) to available capacity                        |
| Over-Allocated Count (KPI card)            | `Over-Allocated Count`                                                | Employee-days with more than 8 allocated hours                                      |
| Avg Hours per Project (KPI card)           | `Avg Hours per Project`                                               | Average allocated hours per project                                                 |
| Avg Hours per Employee (KPI card)          | `Avg Hours per Employee`                                              | Average allocated hours per current employee                                        |
| Monthly Allocation, Capacity & Utilization | `Total Allocated Hours`; `Allocation Capacity Hours`; `Busy Rate` | Compares monthly demand, capacity, and utilization                                  |
| Employee Workload Risk                     | `Employee Count by Workload Band`                                     | Distributes employees across Idle / Under-utilized / Well-utilized / Over-allocated |
| Department Workload Distribution           | `Employee Count by Workload Band`                                     | Compares workload bands across departments                                          |
| Project Staffing vs Allocation Intensity   | `Project Allocated Employee Count`; `Project Allocation Rate`       | Compares project staffing size vs. capacity utilization                             |
| Projects Allocated Hours by Billing Type   | `Total Allocated Hours`                                               | Breaks hours into Billable / Internal / Non-Billable                                |

**Page Filters:** Month · Year · Project

---

### Skill Gaps Page

Skill Gaps evaluates the ability of current Active employees to meet requirements for Active projects based on available assessments.

![Dashboard page — Skill Gaps](image/skill_gaps_page.png)

| Visual                                     | Measures Used                                                                                     | Purpose                                                                                      |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| Employees with Skill Gaps (KPI card)       | `Employees with Skill Gaps`                                                                     | Count of Active employees with at least one assessed required skill below the required level |
| Project Readiness Ratio (KPI card)         | `Project Readiness Ratio`                                                                       | % of Project-Skill requirements where available proficiency meets required level             |
| Assessment Coverage Ratio (KPI card)       | `Assessment Coverage Ratio`                                                                     | % of Project-Skill requirements with an available assessment                                 |
| Match Rate (KPI card)                      | `Match Rate`                                                                                    | % of Employee/Project/Role cases with >50% skill requirements met                            |
| Skill Gap % Trend by Month                 | `Monthly Skill Gap Rate`                                                                        | Tracks the average assessment gap by month                                                   |
| Employee Skill Gap Risk Map                | `Employee Assessment Coverage Ratio`; `Employee Skill Gap Rate`; `Employee Skill Gap Count` | Positions employees by coverage and gap rate; bubble = gap count; color = department         |
| Actual vs Target & Gap % by Skill Category | `Average Proficiency Level`; `Average Required Level`; `Skill Gap %`                        | Compares actual proficiency, required level, and gap by skill category                       |
| Employee, Project, Role & Skill Detail     | `Skill Gap %`; `Employee Skill Match Ratio`                                                   | Traces gaps and match levels at Employee/Project/Role/Skill level                            |

**Page Filters:** Month · Year · Project · Role · Skill

---

## 9. Project Tree

```
resource-allocation-pipeline-project/
│
├── 📂 dataset/                          # Source raw CSV files (Bronze reference)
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
├── 📂 notebooks/
│   ├── 📂 bronze_to_silver_fabric/      # Silver transformation notebooks
│   │   ├── configs_func.ipynb           # Shared utility functions
│   │   ├── 01. silver_employee.ipynb
│   │   ├── 02. silver_project.ipynb
│   │   ├── 03. silver_team.ipynb
│   │   ├── 04. silver_role.ipynb
│   │   ├── 05. silver_skills_catalog.ipynb
│   │   ├── 06. silver_role_skill_req.ipynb
│   │   ├── 07. silver_skill_assessment.ipynb
│   │   └── 08. silver_allocation.ipynb
│   │
│   ├── 📂 silver_to_gold_fabric/        # Gold modeling notebooks
│   │   ├── gold_configs_func.ipynb      # Shared Gold utility functions
│   │   ├── 01. gold_dim_role.ipynb
│   │   ├── 02. gold_dim_team.ipynb
│   │   ├── 03. gold_dim_employee.ipynb
│   │   ├── 04. gold_dim_project.ipynb
│   │   ├── 05. gold_dim_skill.ipynb
│   │   ├── 06. gold_project_requirement.ipynb
│   │   ├── 07. gold_fact_skill_assessment.ipynb
│   │   ├── 08. gold_fact_allocation.ipynb
│   │   └── 09. gold_dim_date.ipynb
│   │
│   ├── dataset_cols.ipynb               # Dataset column exploration
│   ├── eda.ipynb                        # Exploratory Data Analysis
│   └── sheets_reader.ipynb             # Google Sheets reader utility
│
├── 📂 gold_modeling/                    # SQL DDL scripts for Fabric Warehouse
│   ├── 01. create_gld_schema.sql
│   ├── 02. create_dim_tables_in_schema.sql
│   ├── 03. pk_creator.sql
│   ├── 04. fk_creator.sql
│   ├── 05. create_staging_schema.sql
│   ├── 06. create_stg_tables.sql
│   └── utils.sql.sql
│
├── 📂 ERD/                              # Data model diagrams
│   ├── erd.png
│   ├── main_erd.txt
│   ├── olap_erd.html
│   ├── SQLQuery1.sql
│   └── project_allocation.sql
│
├── 📂 mockup_dashboard/                 # Dashboard mockup designs
│   └── design/
│
├── 📂 fabric_logs/                      # Fabric pipeline and notebook logs
│
├── 📂 image/                            # Project documentation images
│   ├── data_landscape.png
│   ├── medalion_pipeline.png
│   ├── bronze_layer.png
│   ├── silver_layer.png
│   ├── gold_layer.png
│   ├── warehouse.png
│   ├── ingest_raw_dataflow.png
│   ├── data_model.png
│   ├── overview_page.png
│   ├── resource_allocation_page.png
│   └── skill_gaps_page.png
│
├── 📄 REQUIREMENTS.md                   # Project assignment requirements
├── 📄 TRANSFORM.md                      # Full transformation design document
├── 📄 README.md                         # This file
├── 📄 [FINAL] BA_Documentation.xlsx     # Business Analyst documentation
├── 📄 Resource_Allocation_Codebook.xlsx # Data codebook / data dictionary
├── 📄 .gitignore
└── 📄 LICENSE
```

---

## Business Assumptions

| #  | Assumption                                                                                             |
| -- | ------------------------------------------------------------------------------------------------------ |
| 1  | Working day = Monday to Friday                                                                         |
| 2  | Daily working capacity = 8 hours                                                                       |
| 3  | `hours_per_day = 8 × allocation_pct / 100`                                                          |
| 4  | Over-allocation is detected when employee total daily hours > 8                                        |
| 5  | `allocation_pct > 100` is not dropped automatically; flagged for DQ review                           |
| 6  | Invalid allocation date ranges are not exploded into daily rows                                        |
| 7  | Requirement multi-skill field is split by `                                                            |
| 8  | If the same project + skill is required by multiple roles,`required_level = MAX(min_required_level)` |
| 9  | Latest employee/project status is determined by`MAX(effective_from)`                                 |
| 10 | Resigned employees with allocation and inactive projects with allocation are retained but flagged      |

---

## Author

**Thang Pham Quoc** — ThangPQ23
*August 2026*

---

*Built with Microsoft Fabric · Power BI · Python · SQL*
