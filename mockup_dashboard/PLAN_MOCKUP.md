# 📊 PLAN MOCKUP DASHBOARD — Project Resource & Skill Analytics

---

## 1. Tổng quan Data Model (Gold Layer)

### 1.1 Dimension Tables

| Bảng            | Vai trò chính | Cột chính                                               |
| ---------------- | --------------- | --------------------------------------------------------- |
| `DIM_EMPLOYEE` | Nhân viên     | employee_id, team_id, full_name, department, rank, status |
| `DIM_PROJECT`  | Dự án         | project_id, project_name, status                          |
| `DIM_TEAM`     | Nhóm/phòng    | team_id, parent_team_id, team_name, team_type             |
| `DIM_ROLE`     | Vai trò        | role_id, role_name, category                              |
| `DIM_SKILL`    | Kỹ năng       | skill_id, skill_name, category, is_project_required       |
| `DIM_DATE`     | Lịch           | date_id, year, month, week                                |

### 1.2 Fact Tables

| Bảng                     | Grain                                                             | Vai trò                                                  |
| ------------------------- | ----------------------------------------------------------------- | --------------------------------------------------------- |
| `FACT_ALLOCATION`       | 1 row = 1 employee × 1 project × 1 role × 1 ngày              | Phân bổ nhân sự theo ngày (hours_per_day)            |
| `FACT_SKILL_ASSESSMENT` | 1 row = 1 employee × 1 skill × 1 project × 1 ngày đánh giá | Đánh giá kỹ năng (proficiency_level, required_level) |

### 1.3 Bridge Table

| Bảng                   | Vai trò                                                                         |
| ----------------------- | -------------------------------------------------------------------------------- |
| `PROJECT_REQUIREMENT` | Yêu cầu kỹ năng theo role của từng project (project_id, role_id, skill_id) |

### 1.4 Relationship Diagram (tóm tắt)

```
DIM_EMPLOYEE ──┐
DIM_PROJECT ───┤── FACT_ALLOCATION ──── DIM_DATE
DIM_ROLE ──────┘

DIM_EMPLOYEE ──┐
DIM_SKILL ─────┤── FACT_SKILL_ASSESSMENT ── DIM_DATE
DIM_PROJECT ───┘

DIM_PROJECT ───┐
DIM_ROLE ──────┤── PROJECT_REQUIREMENT
DIM_SKILL ─────┘

DIM_EMPLOYEE ──── DIM_TEAM (via team_id)
DIM_TEAM ──────── DIM_TEAM (self-ref via parent_team_id)
```

---

## 2. Thiết kế Màu sắc & Concept

### 2.1 Màu chính: **Steel Teal Blue**

Dựa trên phong cách 3 dashboard mẫu (tông xanh lá đậm / teal), tôi chọn **một màu chính duy nhất** là **Steel Teal Blue** — vừa chuyên nghiệp, vừa dễ đọc trên nền trắng và nền tối.

| Thành phần                    | Mã màu    | Mô tả                                                      |
| ------------------------------- | ----------- | ------------------------------------------------------------ |
| **Primary** (màu chính) | `#1B7F79` | Steel Teal — tiêu đề, header bar, icon chính, highlight |
| **Primary Dark**          | `#145F5A` | Hover state, selected tab, border accent                     |
| **Primary Light**         | `#A8D8D4` | Nền card nhạt, background accent, fill phụ                |
| **Background**            | `#F5F7FA` | Nền tổng thể dashboard (gần trắng, nhẹ xám)           |
| **Card Background**       | `#FFFFFF` | Nền từng card/chart container                              |
| **Text Primary**          | `#1E293B` | Text chính (tiêu đề, số liệu lớn)                     |
| **Text Secondary**        | `#64748B` | Text phụ (label, subtitle)                                  |
| **Border / Divider**      | `#E2E8F0` | Viền card, divider                                          |
| **Positive / Good**       | `#10B981` | Xanh lá — chỉ số tốt, đạt yêu cầu                   |
| **Warning**               | `#F59E0B` | Vàng cam — cảnh báo, gần ngưỡng                       |
| **Negative / Alert**      | `#EF4444` | Đỏ — over-allocation, skill gap lớn, anomaly             |

### 2.2 Concept Dashboard

**Tên dashboard**: `RESOURCE ALLOCATION ANALYTICS`

**Phong cách**:

- **Clean Grid Layout**: Mỗi page chia thành lưới (grid) rõ ràng, card bo góc nhẹ (border-radius 8px), có shadow nhẹ
- **KPI Cards hàng đầu**: Mỗi page mở đầu bằng 1 hàng KPI cards nổi bật (số lớn + label + icon)
- **Header bar cố định**: Nền `#1B7F79`, chữ trắng, logo trái, tiêu đề giữa, ngày cập nhật phải
- **Navigation bar dưới cùng**: Nằm giữa, phía dưới — hiển thị các tab page, tab active có nền đậm hơn
- **Bảng biểu sử dụng conditional formatting**: gradient màu từ xanh → vàng → đỏ
- **Tooltip / drillthrough**: các chart cho phép click để xem chi tiết

### 2.3 Layout tổng quát (áp dụng cho mọi page)

```
┌─────────────────────────────────────────────────────────┐
│  🏢 LOGO    RESOURCE ALLOCATION ANALYTICS    📅    │ ← Header bar (#1B7F79)
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐          │ ← KPI Cards row
│  │ KPI1 │ │ KPI2 │ │ KPI3 │ │ KPI4 │ │ KPI5 │          │
│  └──────┘ └──────┘ └──────┘ └──────┘ └──────┘          │
│                                                         │
│  ┌───────────────────┐ ┌───────────────────┐            │ ← Main charts area
│  │                   │ │                   │            │    (2 cột hoặc linh hoạt)
│  │   Chart 1         │ │   Chart 2         │            │
│  │                   │ │                   │            │
│  └───────────────────┘ └───────────────────┘            │
│                                                         │
│  ┌───────────────────┐ ┌───────────────────┐            │ ← Secondary charts
│  │   Chart 3         │ │   Chart 4         │            │
│  │                   │ │                   │            │
│  └───────────────────┘ └───────────────────┘            │
│                                                         │
│        [ Overview | Allocation | Skill Gap |            │ ← Navigation bar
│          Staffing | Data Quality ]                      │    (giữa, dưới cùng)
└─────────────────────────────────────────────────────────┘
```

---

## 3. Các Pages chính & Mục đích

Dashboard gồm **5 pages**, được xác định dựa trên 4 nhóm câu hỏi phân tích trong Requirements + 1 page bonus:

| # | Page Name              | Mục đích chính                                                                                           | Bảng chính sử dụng                                                             |
| - | ---------------------- | ------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------- |
| 1 | **Overview**     | Cái nhìn tổng quan toàn bộ tổ chức: nhân sự, project, allocation, skill health                      | Tất cả các bảng DIM + FACT                                                     |
| 2 | **Allocation**   | Phân tích chi tiết phân bổ nhân sự: ai làm gì, bao nhiêu giờ, ở đâu, over-allocation           | FACT_ALLOCATION + DIM_EMPLOYEE, DIM_PROJECT, DIM_ROLE, DIM_DATE                    |
| 3 | **Skill Gap**    | Đánh giá khoảng cách kỹ năng: skill nào thiếu, project nào chưa ready, employee nào cần improve | FACT_SKILL_ASSESSMENT + PROJECT_REQUIREMENT + DIM_SKILL, DIM_PROJECT, DIM_EMPLOYEE |
| 4 | **Staffing**     | Phân tích cơ cấu nhân sự theo project/team/role: ai ở đâu, thiếu gì, cấu trúc tổ chức         | DIM_EMPLOYEE, DIM_TEAM, DIM_PROJECT, DIM_ROLE + FACT_ALLOCATION                    |
| 5 | **Data Quality** | *(Bonus)* Báo cáo anomaly: over-allocation, resigned-but-allocated, inactive-project allocation          | FACT_ALLOCATION + DIM_EMPLOYEE, DIM_PROJECT + anomaly flags                        |

### 3.1 Mô tả chi tiết mục đích từng Page

#### 📌 Page 1: Overview

> **"Toàn cảnh tổ chức trong 1 cái nhìn"**

Trang đầu tiên khi mở dashboard. Người dùng nhanh chóng nắm được:

- Tổng nhân sự, phân bố trạng thái (Active/Bench/On Leave/Resigned)
- Tổng project, phân bố trạng thái (Active/Planning/On Hold/Completed)
- Tổng giờ phân bổ
- Skill health tổng quan (avg proficiency vs required)
- Trend allocation theo thời gian

#### 📌 Page 2: Allocation

> **"Ai đang làm gì, bao nhiêu giờ, có bị quá tải không?"**

Trả lời các câu hỏi:

- Tổng giờ allocate theo project / employee / role
- Allocation theo tháng/tuần (trend)
- Nhân sự nào bị over-allocated (> 8h/ngày)
- Department nào đóng góp nhiều nguồn lực nhất
- Project nào đang sử dụng nhiều nguồn lực nhất

#### 📌 Page 3: Skill Gap

> **"Project nào thiếu kỹ năng? Skill nào là bottleneck?"**

Trả lời các câu hỏi:

- Skill gap = required_level - proficiency_level
- Top skills có gap lớn nhất
- Project nào có gap lớn nhất (readiness thấp nhất)
- Employee nào có nhiều skill gap
- Skill nào được yêu cầu nhiều nhất (từ PROJECT_REQUIREMENT)
- Mức độ readiness của từng project theo kỹ năng

#### 📌 Page 4: Staffing

> **"Cơ cấu tổ chức và phân bổ nhân sự theo project/team"**

Trả lời các câu hỏi:

- Số employee theo department, rank
- Team hierarchy (main team → sub-team)
- Mỗi project đang có bao nhiêu người
- Cơ cấu role theo project
- Project nào thiếu resource theo requirement
- Bench/Active/Leave distribution

---

## 4. Metrics / KPIs chi tiết cho từng Page

### 4.1 Page: Overview

| #  | Metric Name                            | Công thức DAX (tóm tắt)                             | Loại hiển thị    |
| -- | -------------------------------------- | ------------------------------------------------------- | ------------------- |
| 1  | **Total Employees**              | `COUNTROWS(DIM_EMPLOYEE)`                             | KPI Card            |
| 2  | **Active Employees**             | `CALCULATE(COUNTROWS(DIM_EMPLOYEE), status="Active")` | KPI Card            |
| 3  | **Total Projects**               | `COUNTROWS(DIM_PROJECT)`                              | KPI Card            |
| 4  | **Active Projects**              | `CALCULATE(COUNTROWS(DIM_PROJECT), status="Active")`  | KPI Card            |
| 5  | **Total Allocated Hours**        | `SUM(FACT_ALLOCATION[hours_per_day])`                 | KPI Card            |
| 6  | **Avg Proficiency**              | `AVERAGE(FACT_SKILL_ASSESSMENT[proficiency_level])`   | KPI Card            |
| 7  | **Avg Required Level**           | `AVERAGE(FACT_SKILL_ASSESSMENT[required_level])`      | Subtitle trong card |
| 8  | **Employee Status Distribution** | Count by status                                         | Donut / Stacked Bar |
| 9  | **Project Status Distribution**  | Count by status                                         | Donut / Stacked Bar |
| 10 | **Allocation Trend (Monthly)**   | SUM hours_per_day by month                              | Line Chart          |

### 4.2 Page: Allocation

| #  | Metric Name                        | Công thức DAX (tóm tắt)                           | Loại hiển thị         |
| -- | ---------------------------------- | ----------------------------------------------------- | ------------------------ |
| 1  | **Total Allocated Hours**    | `SUM(FACT_ALLOCATION[hours_per_day])`               | KPI Card                 |
| 2  | **Avg Hours per Employee**   | `DIVIDE(SUM(hours), DISTINCTCOUNT(employee_id))`    | KPI Card                 |
| 3  | **Over-allocated Count**     | Count employees có tổng hours > 8 trong cùng ngày | KPI Card (đỏ nếu > 0) |
| 4  | **Allocation by Project**    | SUM hours_per_day GROUP BY project                    | Bar Chart                |
| 5  | **Allocation by Role**       | SUM hours_per_day GROUP BY role                       | Bar Chart                |
| 6  | **Allocation by Employee**   | SUM hours_per_day GROUP BY employee                   | Table / Bar              |
| 7  | **Allocation Trend**         | SUM hours_per_day by month/week                       | Line/Area Chart          |
| 8  | **Allocation by Department** | SUM hours_per_day by department                       | Stacked Bar              |
| 9  | **Over-allocated Employees** | List employees with daily total > 8h                  | Table (conditional)      |

### 4.3 Page: Skill Gap

| #  | Metric Name                           | Công thức DAX (tóm tắt)                                         | Loại hiển thị    |
| -- | ------------------------------------- | ------------------------------------------------------------------- | ------------------- |
| 1  | **Avg Skill Gap**               | `AVG(required_level - proficiency_level)`                         | KPI Card            |
| 2  | **Skill Gap Count**             | Count rows where required > proficiency                             | KPI Card            |
| 3  | **Project Readiness Ratio**     | `DIVIDE(COUNT(proficiency >= required), COUNT(all requirements))` | KPI Card (%)        |
| 4  | **Most Required Skills**        | Count skill_id in PROJECT_REQUIREMENT                               | KPI Card / Bar      |
| 5  | **Skill Gap by Project**        | AVG gap GROUP BY project                                            | Clustered Bar       |
| 6  | **Skill Gap by Employee**       | AVG gap GROUP BY employee                                           | Bar / Table         |
| 7  | **Top Missing Skills**          | Skills với gap cao nhất, sorted                                   | Horizontal Bar      |
| 8  | **Readiness by Project**        | % skills đạt yêu cầu per project                                | Stacked Bar / Gauge |
| 9  | **Proficiency vs Required**     | Scatter/Grouped bar so sánh 2 levels                               | Grouped Bar         |
| 10 | **Skill Category Distribution** | Count by skill category                                             | Donut               |

### 4.4 Page: Staffing

| #  | Metric Name                            | Công thức DAX (tóm tắt)           | Loại hiển thị |
| -- | -------------------------------------- | ------------------------------------- | ---------------- |
| 1  | **Total Employees**              | `COUNTROWS(DIM_EMPLOYEE)`           | KPI Card         |
| 2  | **Bench Employees**              | `CALCULATE(COUNT, status="Bench")`  | KPI Card         |
| 3  | **Active Employees**             | `CALCULATE(COUNT, status="Active")` | KPI Card         |
| 4  | **Teams Count**                  | `COUNTROWS(DIM_TEAM)`               | KPI Card         |
| 5  | **Employee by Department**       | Count GROUP BY department             | Bar Chart        |
| 6  | **Employee by Rank**             | Count GROUP BY rank                   | Bar Chart        |
| 7  | **Team Hierarchy**               | Tree / decomposition tree             | Treemap / Table  |
| 8  | **Headcount by Project**         | DISTINCTCOUNT employee per project    | Bar Chart        |
| 9  | **Role Distribution by Project** | Count by role per project             | Stacked Bar      |
| 10 | **Employee Status Distribution** | Count by status                       | Donut            |
| 11 | **Project Resource Gap**         | Required roles vs actual allocated    | Grouped Bar      |

---

## 5. Layout chi tiết từng Page (mô tả vị trí biểu đồ)

> **Nguyên tắc thiết kế đa dạng:** Mỗi page có pattern layout khác nhau — tránh lặp lại cùng một cấu trúc thiết kế. Cách bố trí này đã được hiện thực hóa trong các mockup HTML nằm ở thư mục [design](file:///E:/Study/SAC/Task_projects/resource-allocation-pipeline-project/mockup_dashboard/design).

---

### 5.1 Page: Overview — *Dạng "Executive Summary"*

Mockup thiết kế: [overview.html](file:///E:/Study/SAC/Task_projects/resource-allocation-pipeline-project/mockup_dashboard/design/overview.html)

**Bố cục tổng quan:**

- **Header Bar**: Tiêu đề "RESOURCE ALLOCATION ANALYTICS", subtitle "Enterprise Dashboard · Overview" ở góc trái, ngày cập nhật "Jun 2026" ở góc phải.
- **Top Tab Navigation**: Dãy tab điều hướng ngang gồm `Overview` (active), `Allocation`, `Skill Gap`, `Staffing`.
- **Filter Bar**: Nằm ngang bên dưới navigation, gồm slicer chọn `Year` (2026/2025), `Month` (All), `Project Status` (All) và `Emp Status` (All).
- **KPI Strip (Hàng trên cùng)**: Grid 6 cột chứa 6 thẻ KPI chính:
  1. `Total Employees` (45)
  2. `Active` (32) — highlight xanh lá (`pos`)
  3. `On Bench` (5) — highlight vàng (`warn`)
  4. `Projects Active` (8 / 12)
  5. `Total Alloc Hrs` (12.4K) — màu teal
  6. `Avg Proficiency` (3.2 / 5, Subtitle: Required avg: 3.8)
- **Main Area (Chia 2 cột chính lệch nhau: Cột Trái rộng | Cột Phải hẹp 210px)**:
  - **Cột Trái (Main Charts)**:
    - **Hàng 1 (Grid chia tỷ lệ 3:2)**:
      - *Trái (60%)*: Biểu đồ Area Chart (`#chartAvgAlloc`) `Avg Allocation Hours by Month` hiển thị trend số giờ phân bổ trung bình.
      - *Phải (40%)*: Biểu đồ Treemap (`#chartAllocDept`) `Total Alloc by Department`.
    - **Hàng 2 (Grid 2 thẻ song song)**:
      - *Trái*: Biểu đồ Horizontal Bar Chart (`#chartTopProj`) `Top 5 Projects by Hours` hiển thị số giờ của top 5 dự án.
      - *Phải*: Biểu đồ Horizontal Bar Chart (`#chartSkillsReq`) `Top 5 Skills Required`.
  - **Cột Phải (2 Donut Charts xếp chồng dọc)**:
    - *Donut trên*: Biểu đồ Donut Chart (`#chartEmpDonut`) `Employee Status` phân bổ nhân sự (Active, Bench, On Leave, Resigned) dùng 4 tông màu phân biệt.
    - *Donut dưới*: Biểu đồ Donut Chart (`#chartProjDonut`) `Project Status` phân bổ dự án (Active, Planning, On Hold, Completed).

---

### 5.2 Page: Allocation — *Dạng "3-Zone Focus"*

Mockup thiết kế: [allocation.html](file:///E:/Study/SAC/Task_projects/resource-allocation-pipeline-project/mockup_dashboard/design/allocation.html)

**Bố cục tổng quan:**

- **Header Bar & Top Tabs**: Giống trang Overview, với tab `Allocation` được active.
- **Filter Bar**: Slicer chọn `Allocation Period` (Jan – Jun 2026) tách biệt, ngăn cách bằng thanh chia với các filter `Project`, `Department`, `Role`.
- **Main Layout (Chia 2 cột dọc: Cột KPI trái 155px | Cột nội dung phải rộng)**:
  - **Cột Trái (Sidebar KPI dọc)**: Chứa 3 thẻ KPI xếp chồng đứng:
    1. `Total Alloc Hrs` (12,480) — màu teal nổi bật.
    2. `Avg Hrs / Emp / Day` (6.2h, Subtitle: Max: 8h).
    3. `Over-Allocated` (5 emp) — highlight đỏ (`danger` / `neg`) cảnh báo.
  - **Cột Phải (Nội dung chính)**:
    - **Row 1**: Biểu đồ Stacked Area Chart lớn (`#chartTrend`) `Allocation Trend by Month — Stacked by Project` hiển thị trend số giờ của từng dự án theo tháng (Jan - Jun) với hiệu ứng tooltip hiển thị chi tiết (ví dụ: Jun 2026 - Alpha CRM: 800h, 12 emp, 2 over-allocated).
    - **Row 2**: Grid chia tỉ lệ (38% Trái | 62% Phải):
      - *Trái*: Biểu đồ Horizontal Bar Chart (`#chartByProj`) `Hours by Project` hiển thị phân bổ giờ làm việc theo dự án, cho phép click để xem chi tiết.
      - *Phải*: Biểu đồ Grouped Horizontal Bar Chart (`#chartByRole`) `Hours by Role — Category Color` phân nhóm vai trò và tô màu theo nhóm chuyên môn (Technical, Management, Analysis).
    - **Row 3**: Grid chia 2 bảng dữ liệu song song (50% Trái | 50% Phải):
      - *Trái*: Bảng `Allocation by Employee` liệt kê danh sách nhân viên, bộ phận, tổng số giờ phân bổ trong kỳ, các dự án đang tham gia và trạng thái hiện tại.
      - *Phải*: Bảng `Over-Allocated Employees — Conditional Format` tự động highlight các dòng có nhân viên bị quá tải bằng màu nền (Màu đỏ `tbl-row-red` cho > 8h/ngày, màu vàng `tbl-row-warn` cho mức 7-8h/ngày cận quá tải).

---

### 5.3 Page: Skill Gap — *Dạng "Matrix + Heatmap Focus"*

Mockup thiết kế: [skill_gap.html](file:///E:/Study/SAC/Task_projects/resource-allocation-pipeline-project/mockup_dashboard/design/skill_gap.html)

**Bố cục tổng quan:**

- **Header Bar & Top Tabs**: Giống các trang khác, với tab `Skill Gap` được active.
- **Dual Slicer Note**: Dòng thông báo màu vàng trên cùng giúp phân tách rõ ràng snapshot dữ liệu kỹ năng (`Skill As-of Date` - ví dụ Jun 2026) với khoảng thời gian phân bổ (`Allocation Period` - ví dụ Jan - Jun 2026).
- **Main Layout (Chia 2 cột dọc: Cột Filter trái 165px | Cột nội dung phải rộng)**:
  - **Cột Trái (Sidebar Filter & Legend)**:
    - *Panel 1 (Filters)*: Danh sách dropdown chọn nhanh Project, Skill Category, Role, Department.
    - *Panel 2 (Gap Legend)*: Giải thích các mức gap tương ứng với màu sắc heatmap (Met: xanh lá, Partial: vàng cam, At-risk: cam nhạt, Critical: đỏ).
    - *Card 3 (Skill Distribution)*: Biểu đồ Donut Chart nhỏ (`#chartSkillCat`) hiển thị cơ cấu kỹ năng theo nhóm danh mục (Technical, Management, Analysis, Tools).
  - **Cột Phải (Nội dung chính)**:
    - **Row 1**: Grid 3 thẻ KPI nằm ngang:
      1. `Avg Skill Gap` (-0.6, Subtitle: Required 3.8 vs Actual 3.2) — highlight đỏ (`danger` / `neg`).
      2. `Project Readiness` (72%) — màu teal.
      3. `Total Gap Count` (28) — highlight vàng (`warn`).
    - **Row 2**: Biểu đồ Combo Chart (`#chartProjCombo`) `Proficiency (Bar) vs Required Level (Line) — by Project` so sánh thực tế và yêu cầu trung bình của các dự án, có đường giới hạn nét đứt `Min Required` ở mốc 3.5.
    - **Row 3**: Grid chia tỉ lệ (33% Trái | 67% Phải):
      - *Trái*: Biểu đồ Horizontal Bar Chart (`#chartTopGap`) `Top Skills with Gap` hiển thị các kỹ năng thiếu hụt nhiều nhất, tô màu theo gradient đỏ từ đậm đến nhạt và có đường nét đứt `Risk threshold` ở mức 1.
      - *Phải*: Bảng `Skill–Employee Gap Matrix` đóng vai trò là một Heatmap thu nhỏ. Cột `Gap` được định dạng có màu nền trực quan dựa trên mức độ thiếu hụt kỹ năng của từng nhân viên đối với kỹ năng tương ứng (xanh lá `mx-ok` cho Met, cam `mx-mid` cho Partial, cam nhạt `mx-hi` cho At-risk, đỏ `mx-crit` cho Critical).

---

### 5.4 Page: Staffing — *Dạng "Full Directory Table Focus"*

Mockup thiết kế: [staffing.html](file:///E:/Study/SAC/Task_projects/resource-allocation-pipeline-project/mockup_dashboard/design/staffing.html)

**Bố cục tổng quan:**

- **Header Bar & Top Tabs**: Giống các trang khác, với tab `Staffing` được active.
- **Filter Bar**: Dãy slicer nằm ngang gồm Department, Rank, Status, Team, Project và **thanh tìm kiếm trực quan** (`🔍 Search employee…`) nằm ở góc phải để lọc nhanh danh sách.
- **Main Layout (Chia 3 tầng dọc)**:
  - **Row 1 (KPI Mini Strip)**: Grid 4 cột hiển thị tóm tắt:
    1. `Total Employees` (45)
    2. `Active` (32) — highlight xanh lá (`pos`)
    3. `On Bench` (5) — highlight vàng (`warn`)
    4. `Teams` (6)
  - **Row 2 (Hàng Charts nhỏ phụ trợ)**: Grid 3 cột đều nhau (`1fr 1fr 1fr`):
    - *Cột 1*: Biểu đồ Vertical Bar Chart compact (`#chartDept`) `Headcount by Department` hiển thị số lượng nhân sự theo phòng ban.
    - *Cột 2*: Biểu đồ Vertical Bar Chart compact (`#chartRank`) `Headcount by Rank` hiển thị số lượng nhân sự theo cấp bậc (Junior, Mid, Senior, Lead) chuyển sắc độ màu Steel Teal tăng dần.
    - *Cột 3*: Biểu đồ Treemap Chart (`#chartTreemap`) `Headcount by Project` thể hiện quy mô nhân lực của từng dự án dưới dạng các khối màu diện tích.
  - **Row 3 (Focal Point - Bảng Directory Full-width)**: Bảng `Employee Directory — Full List` chiếm toàn bộ chiều rộng bên dưới:
    - Bảng hỗ trợ cuộn dọc (`overflow-y: auto`), cho phép sort theo từng tiêu đề cột và có nút `Export CSV`.
    - Cột thông tin chi tiết: `#`, `Full Name`, `Department`, `Rank` (hiển thị tag), `Team`, `Status` (tô màu badge theo trạng thái), `Current Projects` (dạng tag dự án), `Alloc Hrs` (giờ phân bổ thực tế, tự động highlight đỏ nếu quá tải hoặc cam nếu cận quá tải).

---

## 6. Tổng hợp các câu hỏi phân tích và Page tương ứng

| #  | Câu hỏi phân tích                                           | Page trả lời               |
| -- | --------------------------------------------------------------- | ---------------------------- |
| 1  | Project nào đang sử dụng nhiều nguồn lực nhất?          | Overview, Allocation         |
| 2  | Role nào đang được allocate nhiều giờ nhất?             | Allocation                   |
| 3  | Employee nào đang bị over-allocated?                         | Allocation                   |
| 4  | Project nào có skill gap lớn nhất?                          | Skill Gap                    |
| 5  | Skill nào là bottleneck phổ biến nhất giữa các project?  | Skill Gap                    |
| 6  | Department nào đang đóng góp nhiều nguồn lực nhất?     | Allocation, Staffing         |
| 7  | Project nào có requirement cao nhưng mức proficiency thấp? | Skill Gap                    |
| 8  | Employee nào đã resigned nhưng vẫn còn allocation?        | Allocation (table, cờ flag) |
| 9  | Những project nào có tỷ lệ readiness thấp nhất?          | Skill Gap                    |
| 10 | Toàn bộ danh sách nhân sự, ai ở team nào, status gì?    | Staffing (full table)        |

---

## 7. Navigation Bar — Top Tabs (Enterprise UX)

> **Quyết định thiết kế**: Chuyển từ Bottom Nav sang **Top Tabs** ngay dưới Header bar.

### Lý do:

- Dashboard chủ yếu xem trên Desktop/Màn hình lớn
- Enterprise SaaS chuẩn (Power BI Service, Tableau, Admin panels) dùng Top Tabs
- Bottom Nav chỉ tối ưu cho Mobile / Tablet / Kiosk
- Top Tabs giúp user thấy ngay context page mình đang ở, không cần scroll xuống

### Thiết kế Top Tab Bar:

```
┌──────────────────────────────────────────────────────────────────────┐
│  🏢  RESOURCE ALLOCATION ANALYTICS          Updated: Jun 2026  │  ← Header (#145F5A, Bold)
├──────────────────────────────────────────────────────────────────────┤
│  [◉ Overview]  [Allocation]  [Skill Gap]  [Staffing]                │  ← Top Tab Bar
│  (tab active: nền #1B7F79, text Bold White; inactive: text #64748B)  │
├──────────────────────────────────────────────────────────────────────┤
│  ... nội dung page ...                                               │
```

| Trạng thái Tab        | Màu nền                | Màu text   | Font               |
| ----------------------- | ------------------------ | ----------- | ------------------ |
| Active                  | `#1B7F79`              | `#FFFFFF` | **SemiBold** |
| Hover                   | `#A8D8D4`              | `#1E293B` | Regular            |
| Inactive                | Transparent /`#F5F7FA` | `#64748B` | Regular            |
| Bottom border indicator | `#1B7F79` (3px)        | —          | —                 |

---

## 8. Slicer / Filter chiến lược — Tránh Cross-Filter Sai

> ⚠️ **Bẫy quan trọng**: FACT_ALLOCATION là dữ liệu lịch sử theo ngày. FACT_SKILL_ASSESSMENT thường là snapshot tại thời điểm đánh giá. Nếu dùng chung 1 slicer date sẽ khiến Skill Gap chart trống hoặc sai khi filter tháng không có assessment data.

### Giải pháp: Tách 2 loại slicer date

| Slicer                                       | Áp dụng cho         | Ghi chú                                                                 |
| -------------------------------------------- | --------------------- | ------------------------------------------------------------------------ |
| **Allocation Period** `[Month ▼]`   | FACT_ALLOCATION       | Lọc giờ allocation theo khoảng thời gian                             |
| **Skill As-of Date** `[Jun 2026 ▼]` | FACT_SKILL_ASSESSMENT | Snapshot date của assessment — thường chỉ có 1–2 điểm dữ liệu |

### Bảng filter đầy đủ theo page:

| Slicer                                   | Overview          | Allocation | Skill Gap | Staffing |
| ---------------------------------------- | ----------------- | ---------- | --------- | -------- |
| **Allocation Period** (Year/Month) | ✅                | ✅         | ❌        | ❌       |
| **Skill As-of Date**               | ✅ (display only) | ❌         | ✅        | ❌       |
| **Project**                        | ✅                | ✅         | ✅        | ✅       |
| **Department**                     | ✅                | ✅         | ✅        | ✅       |
| **Employee Status**                | ✅                | ❌         | ❌        | ✅       |
| **Project Status**                 | ✅                | ✅         | ❌        | ✅       |
| **Skill Category**                 | ❌                | ❌         | ✅        | ❌       |
| **Role**                           | ❌                | ✅         | ✅        | ✅       |
| **Rank**                           | ❌                | ❌         | ❌        | ✅       |
| **Team**                           | ❌                | ❌         | ❌        | ✅       |

---

## 9. Custom Tooltip Design

> 💡 **Pro-tip**: Không dùng tooltip mặc định. Thiết kế Custom Tooltip page trong Power BI để cung cấp mini-dashboard khi hover.

### Tooltip cho từng loại visual:

| Visual                                | Khi hover vào  | Custom Tooltip hiển thị                                                             |
| ------------------------------------- | --------------- | ------------------------------------------------------------------------------------- |
| **Allocation by Project** (bar) | Tên project    | Tổng giờ\| Số nhân sự \| % Over-allocated \| Top 3 roles                         |
| **Skill Gap by Project** (bar)  | Tên project    | Avg gap\| Readiness % \| Top 3 skills thiếu                                          |
| **Employee row** (table)        | Tên employee   | Department\| Rank \| Status \| Current projects \| Avg proficiency                    |
| **Skill bar** (top skills gap)  | Tên skill      | Gap value\| Số projects cần skill \| Số employees có skill                        |
| **Date axis** (trend chart)     | Tháng cụ thể | Tổng giờ tháng đó\| Project có giờ cao nhất \| % thay đổi so tháng trước |

---

## 10. Typography & Component Style

| Thành phần               | Chi tiết                                                                               |
| -------------------------- | --------------------------------------------------------------------------------------- |
| **Font chính**      | Segoe UI (Power BI default) hoặc Inter                                                 |
| **Tiêu đề page**  | 18–20px,**Bold**, #1E293B                                                        |
| **KPI Number**       | 28–32px,**Bold**, #1E293B                                                        |
| **KPI Label**        | 11–12px, Regular, #64748B                                                              |
| **Chart Title**      | 13–14px,**SemiBold**, #1E293B                                                    |
| **Axis Label**       | 10–11px, Regular, #64748B                                                              |
| **Card**             | Nền #FFFFFF, border 1px #E2E8F0, border-radius 8px, shadow: 0 1px 3px rgba(0,0,0,0.08) |
| **Header Bar**       | Nền`#145F5A` (Primary Dark), text #FFFFFF **Bold**, height 48px                |
| **Top Tab Active**   | Nền`#1B7F79`, text #FFFFFF **SemiBold**, border-radius 4px 4px 0 0             |
| **Top Tab Inactive** | Nền`#F5F7FA`, text #64748B Regular                                                   |

> ⚠️ **Color Contrast Note**: Text trên nền `#1B7F79` PHẢI dùng **Bold hoặc SemiBold** để đạt chuẩn WCAG AA. Với text nhỏ hơn 14px trên nền teal, chuyển sang nền `#145F5A` (đậm hơn) để đảm bảo contrast ratio ≥ 4.5:1.

---

## 11. Checklist trước khi Design mockup

- [X] Xác nhận bảng màu chính: `#1B7F79` Steel Teal (header dùng `#145F5A`)
- [X] Xác nhận 4 pages: Overview, Allocation, Skill Gap, Staffing
- [X] Mỗi page có layout pattern khác nhau (sidebar KPI / strip KPI / filter panel / full table)
- [X] Navigation: **Top Tabs** thay vì Bottom Nav
- [X] Slicer date tách biệt: Allocation Period ≠ Skill As-of Date
- [X] Custom Tooltip design cho các visual chính
- [X] Font trên nền teal: luôn Bold/SemiBold (WCAG AA)
- [ ] Tạo mockup visual (ảnh hoặc Power BI draft)
- [ ] Import Gold layer vào Power BI và kết nối relationships
