# 📊 PLAN MOCKUP DASHBOARD — Project Resource & Skill Analytics

---

## 1. Tổng quan Data Model (Gold Layer)

### 1.1 Dimension Tables
| Bảng | Vai trò chính | Cột chính |
|---|---|---|
| `DIM_EMPLOYEE` | Nhân viên | employee_id, team_id, full_name, department, rank, status |
| `DIM_PROJECT` | Dự án | project_id, project_name, status |
| `DIM_TEAM` | Nhóm/phòng | team_id, parent_team_id, team_name, team_type |
| `DIM_ROLE` | Vai trò | role_id, role_name, category |
| `DIM_SKILL` | Kỹ năng | skill_id, skill_name, category, is_project_required |
| `DIM_DATE` | Lịch | date_id, year, month, week |

### 1.2 Fact Tables
| Bảng | Grain | Vai trò |
|---|---|---|
| `FACT_ALLOCATION` | 1 row = 1 employee × 1 project × 1 role × 1 ngày | Phân bổ nhân sự theo ngày (hours_per_day) |
| `FACT_SKILL_ASSESSMENT` | 1 row = 1 employee × 1 skill × 1 project × 1 ngày đánh giá | Đánh giá kỹ năng (proficiency_level, required_level) |

### 1.3 Bridge Table
| Bảng | Vai trò |
|---|---|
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

| Thành phần | Mã màu | Mô tả |
|---|---|---|
| **Primary** (màu chính) | `#1B7F79` | Steel Teal — tiêu đề, header bar, icon chính, highlight |
| **Primary Dark** | `#145F5A` | Hover state, selected tab, border accent |
| **Primary Light** | `#A8D8D4` | Nền card nhạt, background accent, fill phụ |
| **Background** | `#F5F7FA` | Nền tổng thể dashboard (gần trắng, nhẹ xám) |
| **Card Background** | `#FFFFFF` | Nền từng card/chart container |
| **Text Primary** | `#1E293B` | Text chính (tiêu đề, số liệu lớn) |
| **Text Secondary** | `#64748B` | Text phụ (label, subtitle) |
| **Border / Divider** | `#E2E8F0` | Viền card, divider |
| **Positive / Good** | `#10B981` | Xanh lá — chỉ số tốt, đạt yêu cầu |
| **Warning** | `#F59E0B` | Vàng cam — cảnh báo, gần ngưỡng |
| **Negative / Alert** | `#EF4444` | Đỏ — over-allocation, skill gap lớn, anomaly |

### 2.2 Concept Dashboard

**Tên dashboard**: `PROJECT RESOURCE & SKILL ANALYTICS`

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
│  🏢 LOGO    PROJECT RESOURCE & SKILL ANALYTICS    📅    │ ← Header bar (#1B7F79)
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

| # | Page Name | Mục đích chính | Bảng chính sử dụng |
|---|---|---|---|
| 1 | **Overview** | Cái nhìn tổng quan toàn bộ tổ chức: nhân sự, project, allocation, skill health | Tất cả các bảng DIM + FACT |
| 2 | **Allocation** | Phân tích chi tiết phân bổ nhân sự: ai làm gì, bao nhiêu giờ, ở đâu, over-allocation | FACT_ALLOCATION + DIM_EMPLOYEE, DIM_PROJECT, DIM_ROLE, DIM_DATE |
| 3 | **Skill Gap** | Đánh giá khoảng cách kỹ năng: skill nào thiếu, project nào chưa ready, employee nào cần improve | FACT_SKILL_ASSESSMENT + PROJECT_REQUIREMENT + DIM_SKILL, DIM_PROJECT, DIM_EMPLOYEE |
| 4 | **Staffing** | Phân tích cơ cấu nhân sự theo project/team/role: ai ở đâu, thiếu gì, cấu trúc tổ chức | DIM_EMPLOYEE, DIM_TEAM, DIM_PROJECT, DIM_ROLE + FACT_ALLOCATION |
| 5 | **Data Quality** | *(Bonus)* Báo cáo anomaly: over-allocation, resigned-but-allocated, inactive-project allocation | FACT_ALLOCATION + DIM_EMPLOYEE, DIM_PROJECT + anomaly flags |

### 3.1 Mô tả chi tiết mục đích từng Page

#### 📌 Page 1: Overview
> **"Toàn cảnh tổ chức trong 1 cái nhìn"**

Trang đầu tiên khi mở dashboard. Người dùng nhanh chóng nắm được:
- Tổng nhân sự, phân bố trạng thái (Active/Bench/On Leave/Resigned)
- Tổng project, phân bố trạng thái (Active/Planning/On Hold/Completed)
- Tổng giờ phân bổ, utilization rate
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

#### 📌 Page 4: Staffing
> **"Cơ cấu tổ chức và phân bổ nhân sự theo project/team"**

Trả lời các câu hỏi:
- Số employee theo department, rank
- Team hierarchy (main team → sub-team)
- Mỗi project đang có bao nhiêu người
- Cơ cấu role theo project
- Project nào thiếu resource theo requirement
- Bench/Active/Leave distribution
- Toàn bộ danh sách nhân sự với filter chi tiết

---

## 4. Metrics / KPIs chi tiết cho từng Page

### 4.1 Page: Overview

| # | Metric Name | Công thức DAX (tóm tắt) | Loại hiển thị |
|---|---|---|---|
| 1 | **Total Employees** | `COUNTROWS(DIM_EMPLOYEE)` | KPI Card |
| 2 | **Active Employees** | `CALCULATE(COUNTROWS(DIM_EMPLOYEE), status="Active")` | KPI Card |
| 3 | **Total Projects** | `COUNTROWS(DIM_PROJECT)` | KPI Card |
| 4 | **Active Projects** | `CALCULATE(COUNTROWS(DIM_PROJECT), status="Active")` | KPI Card |
| 5 | **Total Allocated Hours** | `SUM(FACT_ALLOCATION[hours_per_day])` | KPI Card |
| 6 | **Avg Proficiency** | `AVERAGE(FACT_SKILL_ASSESSMENT[proficiency_level])` | KPI Card |
| 7 | **Avg Required Level** | `AVERAGE(FACT_SKILL_ASSESSMENT[required_level])` | Subtitle trong card |
| 8 | **Employee Status Distribution** | Count by status | Donut / Stacked Bar |
| 9 | **Project Status Distribution** | Count by status | Donut / Stacked Bar |
| 10 | **Allocation Trend (Monthly)** | SUM hours_per_day by month | Line Chart |

### 4.2 Page: Allocation

| # | Metric Name | Công thức DAX (tóm tắt) | Loại hiển thị |
|---|---|---|---|
| 1 | **Total Allocated Hours** | `SUM(FACT_ALLOCATION[hours_per_day])` | KPI Card |
| 2 | **Avg Hours per Employee** | `DIVIDE(SUM(hours), DISTINCTCOUNT(employee_id))` | KPI Card |
| 3 | **Utilization Rate** | `DIVIDE(SUM(hours), [Max Capacity Hours])` × 100 | KPI Card (%) |
| 4 | **Over-allocated Count** | Count employees có tổng hours > 8 trong cùng ngày | KPI Card (đỏ nếu > 0) |
| 5 | **Allocation by Project** | SUM hours_per_day GROUP BY project | Bar Chart |
| 6 | **Allocation by Role** | SUM hours_per_day GROUP BY role | Bar Chart |
| 7 | **Allocation by Employee** | SUM hours_per_day GROUP BY employee | Table / Bar |
| 8 | **Allocation Trend** | SUM hours_per_day by month/week | Line/Area Chart |
| 9 | **Allocation by Department** | SUM hours_per_day by department | Stacked Bar |
| 10 | **Over-allocated Employees** | List employees with daily total > 8h | Table (conditional) |

### 4.3 Page: Skill Gap

| # | Metric Name | Công thức DAX (tóm tắt) | Loại hiển thị |
|---|---|---|---|
| 1 | **Avg Skill Gap** | `AVG(required_level - proficiency_level)` | KPI Card |
| 2 | **Skill Gap Count** | Count rows where required > proficiency | KPI Card |
| 3 | **Project Readiness Ratio** | `DIVIDE(COUNT(proficiency >= required), COUNT(all requirements))` | KPI Card (%) |
| 4 | **Most Required Skills** | Count skill_id in PROJECT_REQUIREMENT | KPI Card / Bar |
| 5 | **Skill Gap by Project** | AVG gap GROUP BY project | Clustered Bar |
| 6 | **Skill Gap by Employee** | AVG gap GROUP BY employee | Bar / Table |
| 7 | **Top Missing Skills** | Skills với gap cao nhất, sorted | Horizontal Bar |
| 8 | **Readiness by Project** | % skills đạt yêu cầu per project | Stacked Bar / Gauge |
| 9 | **Proficiency vs Required** | Scatter/Grouped bar so sánh 2 levels | Grouped Bar |
| 10 | **Skill Category Distribution** | Count by skill category | Donut |

### 4.4 Page: Staffing

| # | Metric Name | Công thức DAX (tóm tắt) | Loại hiển thị |
|---|---|---|---|
| 1 | **Total Employees** | `COUNTROWS(DIM_EMPLOYEE)` | KPI Card |
| 2 | **Bench Employees** | `CALCULATE(COUNT, status="Bench")` | KPI Card |
| 3 | **Active Employees** | `CALCULATE(COUNT, status="Active")` | KPI Card |
| 4 | **Teams Count** | `COUNTROWS(DIM_TEAM)` | KPI Card |
| 5 | **Employee by Department** | Count GROUP BY department | Bar Chart |
| 6 | **Employee by Rank** | Count GROUP BY rank | Bar Chart |
| 7 | **Team Hierarchy** | Tree / decomposition tree | Treemap / Table |
| 8 | **Headcount by Project** | DISTINCTCOUNT employee per project | Bar Chart |
| 9 | **Role Distribution by Project** | Count by role per project | Stacked Bar |
| 10 | **Employee Status Distribution** | Count by status | Donut |
| 11 | **Project Resource Gap** | Required roles vs actual allocated | Grouped Bar |



---

## 5. Layout chi tiết từng Page (mô tả vị trí biểu đồ)

> **Nguyên tắc thiết kế đa dạng:** Mỗi page có pattern layout khác nhau — tránh lặp lại cùng cấu trúc 5-card + 2-cột chart. Một số page dùng Left Sidebar KPI, một page dùng toàn bảng, một page dùng 3 cột, v.v.

---

### 5.1 Page: Overview — *Dạng "Executive Summary"*
**Pattern**: Header KPI strip (ngang) + Main content (2 cột)

```
┌──────────────────────────────────────────────────────────────────────┐
│  🏢  PROJECT RESOURCE & SKILL ANALYTICS          Updated: Jun 2026  │
├──────────────────────────────────────────────────────────────────────┤
│  [◉ Overview]  [Allocation]  [Skill Gap]  [Staffing]   ← Top Tabs   │
│  Filter: [Slicer Year ▼]  [Slicer Status ▼]                         │
├──────────────────────────────────────────────────────────────────────┤
│ ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐│
│ │👥 45     │  │✅ 32     │  │📁 12     │  │⏱️ 12.4K  │  │📊 3.2    ││
│ │Total Emp │  │Active Emp│  │Projects  │  │Alloc Hrs │  │Avg Prof. ││
│ └──────────┘  └──────────┘  └──────────┘  └──────────┘  └──────────┘│
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌───────────────────────────────────────────────────────────────┐   │
│  │  📈 Allocation Trend by Month (Area Chart)                   │   │
│  │  Stacked by Project — thấy xu hướng theo thời gian           │   │
│  └───────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌────────────────────────┐  ┌────────────────────────────────────┐  │
│  │  📊 Employee Status    │  │  📊 Project Status                 │  │
│  │     Donut Chart        │  │     Donut Chart                    │  │
│  │  Active/Bench/OnLeave  │  │  Active/Planning/OnHold/Completed  │  │
│  └────────────────────────┘  └────────────────────────────────────┘  │
│                                                                      │
│  ┌────────────────────────┐  ┌────────────────────────────────────┐  │
│  │  🏆 Top 5 Projects by  │  │  📊 Avg Proficiency vs Required    │  │
│  │     Hours (Hbar)       │  │     (Clustered Bar)                │  │
│  └────────────────────────┘  └────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────┘
```

**Giải thích bố cục:**
- **KPI Strip (5 cards)**: ngang hàng trên cùng — hiển thị nhanh 5 metrics cốt lõi
- **Main area**:
  - Hàng 1: Area chart full-width → trend allocation theo tháng
  - Hàng 2: 2 Donut charts ngang nhau → employee status / project status
  - Hàng 3: Horizontal bar (top 5 projects) + Clustered bar (proficiency vs required)

---

### 5.2 Page: Allocation — *Dạng "3-Zone Focus"*
**Pattern**: Left sidebar KPI + Right main content + Full Table dưới cùng

```
┌──────────────────────────────────────────────────────────────────────┐
│  🏢  ALLOCATION ANALYSIS                         Updated: Jun 2026  │
├─────────────────────┬────────────────────────────────────────────────┤
│   [Month Range ▼]   │  [Overview]  [◉ Allocation]  [Skill Gap]      │
│   [Project ▼]       │              [Staffing]  ← Top Nav Tabs       │
├─────────────┬───────┴────────────────────────────────────────────────┤
│             │                                                        │
│  ┌────────┐ │  ┌──────────────────────────────────────────────────┐  │
│  │⏱️12.4K │ │  │  📈 ALLOCATION TREND — Stacked Area by Project   │  │
│  │Total   │ │  │  Thấy ngay project nào chiếm nhiều giờ và xu     │  │
│  │Hrs     │ │  │  hướng biến đổi                                  │  │
│  └────────┘ │  └──────────────────────────────────────────────────┘  │
│  ┌────────┐ │                                                        │
│  │📊 78%  │ │  ┌────────────────────┐  ┌────────────────────────┐    │
│  │Util.   │ │  │  📊 Hours by       │  │  📊 Hours by Role      │    │
│  │Rate    │ │  │     Project (HBar) │  │     (Horizontal Bar)   │    │
│  └────────┘ │  │  Click → drill-    │  │  Sorted desc, color    │    │
│  ┌────────┐ │  │  through           │  │  by category           │    │
│  │📊 6.2h │ │  └────────────────────┘  └────────────────────────┘    │
│  │Avg/Emp │ │                                                        │
│  └────────┘ │  ┌──────────────────────────────────────────────────┐  │
│  ┌────────┐ │  │  🔴 BẢNG CHI TIẾT OVER-ALLOCATED EMPLOYEES      │  │
│  │🔴 5 ng.│ │  │  Employee | Dept | Date | Hrs | Projects         │  │
│  │Over-al.│ │  │  [Conditional Format: đỏ nếu > 8h]               │  │
│  └────────┘ │  └──────────────────────────────────────────────────┘  │
└─────────────┴────────────────────────────────────────────────────────┘
```

**Giải thích bố cục:**
- **Left sidebar (~20% width)**: 4 KPI cards xếp dọc bên trái
- **Right main area (~80% width)**: 
  - Hàng 1: Full-width Area Chart (focal point)
  - Hàng 2: 2 Bar Charts (by project & by role)
  - Hàng 3: Bảng over-allocated (table chi tiết dưới cùng bên phải)

---

### 5.3 Page: Skill Gap — *Dạng "Matrix + Heatmap Focus"*
**Pattern**: Left panel filter + right 3-section dọc, emphasis vào bảng matrix

```
┌──────────────────────────────────────────────────────────────────────┐
│  🏢  SKILL GAP ANALYSIS                          Updated: Jun 2026  │
├──────────────────────────────────────────────────────────────────────┤
│  [Overview]  [Allocation]  [◉ Skill Gap]  [Staffing]  ← Top Tabs   │
│  ⚠️ Note: Skill data as-of [Jun 2026 ▼] | Allocation Period: [▼]    │
├────────────────┬─────────────────────────────────────────────────────┤
│                │                                                     │
│  FILTERS       │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐   │
│  ──────────    │  │📊 Avg Gap   │ │📊 Readiness │ │🔢 Gap Count │   │
│  [Project ▼]   │  │   -0.6      │ │   72%       │ │    28       │   │
│  [Skill Cat ▼] │  └─────────────┘ └─────────────┘ └─────────────┘   │
│  [Role ▼]      │                                                     │
│                │  ┌──────────────────────────────────────────────┐   │
│  LEGEND        │  │  📊 PROJECT READINESS — Stacked 100% Bar    │   │
│  ──────────    │  │                                              │   │
│  🟢 Met        │  │  X: Project Name                            │   │
│  🔴 Not Met    │  │  Green = % skills đạt | Red = % skills thiếu│   │
│  🟡 Partial    │  │  Sorted by readiness % ASC (thấp nhất trước)│   │
│                │  └──────────────────────────────────────────────┘   │
│                │                                                     │
│                │  ┌──────────────────┐  ┌───────────────────────┐   │
│                │  │ 📊 Top Skills    │  │ 📋 SKILL-EMPLOYEE GAP │   │
│                │  │   with Gap       │  │    MATRIX (Table)     │   │
│                │  │ [Hbar — đỏ grad] │  │                       │   │
│                │  │  Skill | Gap Val │  │ Employee | Skill |    │   │
│                │  │                  │  │ Profic | Required |   │   │
│                │  │                  │  │ Gap | Status          │   │
│                │  │                  │  │ [Cond. Format cells]  │   │
│                │  │                  │  │  đỏ=gap lớn, xanh=ok │   │
│                │  └──────────────────┘  └───────────────────────┘   │
└────────────────┴─────────────────────────────────────────────────────┘
```

**Giải thích bố cục:**
- **Left panel (15% width)**: Filter + legend — giữ cố định, giúp user lọc nhanh
- **Right main area (85% width)**:
  - Hàng 1: Chỉ **3 KPI cards** (bỏ bớt, giữ cái cốt lõi: gap, readiness, count)
  - Hàng 2: Stacked 100% Bar cho **Project Readiness** — full width để thấy rõ từng project
  - Hàng 3: 2 phần đặc biệt:
    - **Trái**: Top skills with gap (horizontal bar ngắn)
    - **Phải**: **Bảng Matrix** Employee × Skill với conditional formatting — đây là điểm nhấn duy nhất của page này
- **⚠️ Dual slicer**: Tách biệt "Skill data as-of date" và "Allocation Period" — tránh nhầm lẫn cross-filter

---

### 5.4 Page: Staffing — *Dạng "Full Directory Table"*
**Pattern**: Toàn bộ phần dưới là bảng danh sách nhân sự, phần trên là 3 biểu đồ nhỏ gọn

```
┌──────────────────────────────────────────────────────────────────────┐
│  🏢  STAFFING & ORGANIZATION                     Updated: Jun 2026  │
├──────────────────────────────────────────────────────────────────────┤
│  [Overview]  [Allocation]  [Skill Gap]  [◉ Staffing]  ← Top Tabs   │
│  Filter: [Dept ▼]  [Rank ▼]  [Status ▼]  [Team ▼]  [Project ▼]     │
├──────────────────────────────────────────────────────────────────────┤
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐                             │
│  │👥 45 │  │✅ 32 │  │🪑  5 │  │🏢  6 │                             │
│  │Total │  │Active│  │Bench │  │Teams │                             │
│  └──────┘  └──────┘  └──────┘  └──────┘                             │
├──────────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────────┐  │
│  │  📊 By Dept      │  │  📊 By Rank      │  │  📊 Status Donut  │  │
│  │  [Vbar compact]  │  │  [Vbar compact]  │  │  [Mini donut]     │  │
│  │  Dev/QA/BA/PM    │  │  Jr/Mid/Sr/Lead  │  │ Active|Bench|...  │  │
│  └──────────────────┘  └──────────────────┘  └────────────────────┘  │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  📋 DANH SÁCH NHÂN VIÊN — EMPLOYEE DIRECTORY (Full Table)           │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐    │
│  │ # │ Full Name │ Department │ Rank │ Team │ Status │ Projects│    │
│  ├───┼───────────┼────────────┼──────┼──────┼────────┼─────────┤    │
│  │ 1 │ Nguyen A  │ Dev        │ Lead │ T-01 │ Active │ P1, P2  │    │
│  │ 2 │ Tran B    │ QA         │ Mid  │ T-02 │ Bench  │ —       │    │
│  │ 3 │ Le C      │ BA         │ Sr   │ T-01 │ Active │ P1      │    │
│  │...│ ...       │ ...        │ ...  │ ...  │ ...    │ ...     │    │
│  └──────────────────────────────────────────────────────────────┘    │
│  [Có thể sort tất cả cột | Search by name | Export CSV button]      │
│  Conditional format: Status cột — xanh=Active, cam=Bench, đỏ=Resign │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘
```

**Giải thích bố cục:**
- **Phần trên**: Chỉ 4 KPI cards + 3 biểu đồ nhỏ gọn (3 cột đều nhau) — summary nhanh
- **Phần dưới (chiếm ~55% height)**: **Bảng danh sách nhân viên đầy đủ** — user có thể filter, sort, tìm kiếm
  - Cột Projects hiển thị list project employee đang được assign
  - Conditional format theo Status
  - Support export
- **5 filter chính**: Dept, Rank, Status, Team, Project — nằm ngang dưới top nav
- Đây là page duy nhất dùng toàn bảng như focal point — khác hoàn toàn 3 page kia

---

## 6. Tổng hợp các câu hỏi phân tích và Page tương ứng

| # | Câu hỏi phân tích | Page trả lời |
|---|---|---|
| 1 | Project nào đang sử dụng nhiều nguồn lực nhất? | Overview, Allocation |
| 2 | Role nào đang được allocate nhiều giờ nhất? | Allocation |
| 3 | Employee nào đang bị over-allocated? | Allocation |
| 4 | Project nào có skill gap lớn nhất? | Skill Gap |
| 5 | Skill nào là bottleneck phổ biến nhất giữa các project? | Skill Gap |
| 6 | Department nào đang đóng góp nhiều nguồn lực nhất? | Allocation, Staffing |
| 7 | Project nào có requirement cao nhưng mức proficiency thấp? | Skill Gap |
| 8 | Employee nào đã resigned nhưng vẫn còn allocation? | Allocation (table, cờ flag) |
| 9 | Những project nào có tỷ lệ readiness thấp nhất? | Skill Gap |
| 10 | Toàn bộ danh sách nhân sự, ai ở team nào, status gì? | Staffing (full table) |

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
│  🏢  PROJECT RESOURCE & SKILL ANALYTICS          Updated: Jun 2026  │  ← Header (#145F5A, Bold)
├──────────────────────────────────────────────────────────────────────┤
│  [◉ Overview]  [Allocation]  [Skill Gap]  [Staffing]                │  ← Top Tab Bar
│  (tab active: nền #1B7F79, text Bold White; inactive: text #64748B)  │
├──────────────────────────────────────────────────────────────────────┤
│  ... nội dung page ...                                               │
```

| Trạng thái Tab | Màu nền | Màu text | Font |
|---|---|---|---|
| Active | `#1B7F79` | `#FFFFFF` | **SemiBold** |
| Hover | `#A8D8D4` | `#1E293B` | Regular |
| Inactive | Transparent / `#F5F7FA` | `#64748B` | Regular |
| Bottom border indicator | `#1B7F79` (3px) | — | — |

---

## 8. Slicer / Filter chiến lược — Tránh Cross-Filter Sai

> ⚠️ **Bẫy quan trọng**: FACT_ALLOCATION là dữ liệu lịch sử theo ngày. FACT_SKILL_ASSESSMENT thường là snapshot tại thời điểm đánh giá. Nếu dùng chung 1 slicer date sẽ khiến Skill Gap chart trống hoặc sai khi filter tháng không có assessment data.

### Giải pháp: Tách 2 loại slicer date

| Slicer | Áp dụng cho | Ghi chú |
|---|---|---|
| **Allocation Period** `[Month ▼]` | FACT_ALLOCATION | Lọc giờ allocation theo khoảng thời gian |
| **Skill As-of Date** `[Jun 2026 ▼]` | FACT_SKILL_ASSESSMENT | Snapshot date của assessment — thường chỉ có 1–2 điểm dữ liệu |

### Bảng filter đầy đủ theo page:

| Slicer | Overview | Allocation | Skill Gap | Staffing |
|---|---|---|---|---|
| **Allocation Period** (Year/Month) | ✅ | ✅ | ❌ | ❌ |
| **Skill As-of Date** | ✅ (display only) | ❌ | ✅ | ❌ |
| **Project** | ✅ | ✅ | ✅ | ✅ |
| **Department** | ✅ | ✅ | ✅ | ✅ |
| **Employee Status** | ✅ | ❌ | ❌ | ✅ |
| **Project Status** | ✅ | ✅ | ❌ | ✅ |
| **Skill Category** | ❌ | ❌ | ✅ | ❌ |
| **Role** | ❌ | ✅ | ✅ | ✅ |
| **Rank** | ❌ | ❌ | ❌ | ✅ |
| **Team** | ❌ | ❌ | ❌ | ✅ |

---

## 9. Custom Tooltip Design

> 💡 **Pro-tip**: Không dùng tooltip mặc định. Thiết kế Custom Tooltip page trong Power BI để cung cấp mini-dashboard khi hover.

### Tooltip cho từng loại visual:

| Visual | Khi hover vào | Custom Tooltip hiển thị |
|---|---|---|
| **Allocation by Project** (bar) | Tên project | Tổng giờ \| Số nhân sự \| % Over-allocated \| Top 3 roles |
| **Skill Gap by Project** (bar) | Tên project | Avg gap \| Readiness % \| Top 3 skills thiếu |
| **Employee row** (table) | Tên employee | Department \| Rank \| Status \| Current projects \| Avg proficiency |
| **Skill bar** (top skills gap) | Tên skill | Gap value \| Số projects cần skill \| Số employees có skill |
| **Date axis** (trend chart) | Tháng cụ thể | Tổng giờ tháng đó \| Project có giờ cao nhất \| % thay đổi so tháng trước |

---

## 10. Typography & Component Style

| Thành phần | Chi tiết |
|---|---|
| **Font chính** | Segoe UI (Power BI default) hoặc Inter |
| **Tiêu đề page** | 18–20px, **Bold**, #1E293B |
| **KPI Number** | 28–32px, **Bold**, #1E293B |
| **KPI Label** | 11–12px, Regular, #64748B |
| **Chart Title** | 13–14px, **SemiBold**, #1E293B |
| **Axis Label** | 10–11px, Regular, #64748B |
| **Card** | Nền #FFFFFF, border 1px #E2E8F0, border-radius 8px, shadow: 0 1px 3px rgba(0,0,0,0.08) |
| **Header Bar** | Nền `#145F5A` (Primary Dark), text #FFFFFF **Bold**, height 48px |
| **Top Tab Active** | Nền `#1B7F79`, text #FFFFFF **SemiBold**, border-radius 4px 4px 0 0 |
| **Top Tab Inactive** | Nền `#F5F7FA`, text #64748B Regular |

> ⚠️ **Color Contrast Note**: Text trên nền `#1B7F79` PHẢI dùng **Bold hoặc SemiBold** để đạt chuẩn WCAG AA. Với text nhỏ hơn 14px trên nền teal, chuyển sang nền `#145F5A` (đậm hơn) để đảm bảo contrast ratio ≥ 4.5:1.

---

## 11. Checklist trước khi Design mockup

- [x] Xác nhận bảng màu chính: `#1B7F79` Steel Teal (header dùng `#145F5A`)
- [x] Xác nhận 4 pages: Overview, Allocation, Skill Gap, Staffing
- [x] Mỗi page có layout pattern khác nhau (sidebar KPI / strip KPI / filter panel / full table)
- [x] Navigation: **Top Tabs** thay vì Bottom Nav
- [x] Slicer date tách biệt: Allocation Period ≠ Skill As-of Date
- [x] Custom Tooltip design cho các visual chính
- [x] Font trên nền teal: luôn Bold/SemiBold (WCAG AA)
- [ ] Tạo mockup visual (ảnh hoặc Power BI draft)
- [ ] Import Gold layer vào Power BI và kết nối relationships
