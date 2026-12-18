# University Research Laboratory & Experiment Management System

A complete relational database system built in **MySQL 8.0** (`university_research_lab`) to manage end-to-end university laboratory operations, research projects, personnel, experiments, scientific equipment scheduling, biological/chemical inventory, empirical results, external funding grants, and scholarly publications.

**Author:** Rahi Gupta  
**Roll No.:** 2510992939  
**Section:** G-8  
**Tech Stack:** MySQL 8.0 (`utf8mb4`, InnoDB), SQL (DDL, DML, DQL, Stored Programs)

---

## Table of Contents
- [Overview & Scope](#overview--scope)
- [Project Phases](#project-phases)
- [Database Schema (24 Tables)](#database-schema-24-tables)
- [Phase 4 Stored Programs](#phase-4-stored-programs)
- [How to Run](#how-to-run)

---

## Overview & Scope

Inspired functionally by real-world Laboratory Information Management Systems (**LabWare LIMS** and **STARLIMS**), this system models laboratory and research workflows without duplicating unrelated campus administration.

- **Included:** Research projects and team assignments, faculty supervision, graduate assistant tracking, laboratory facilities and biosafety levels (`BSL-1` to `BSL-4`), experiment trials, conflict-free equipment allocations, biological samples, hazardous chemical usage, empirical results, funding grants, and publications/authorship.
- **Excluded:** Student admissions, tuition/fees, hostels, library management, general HR/payroll/leave, and university exams/grading.

---

## Project Phases

### Phase 1 — Case Study & Requirements
- Defined system scope, target users (researchers, research assistants, faculty supervisors, lab coordinators), **12 core entities**, relationship cardinalities, composite/multivalued/derived attribute considerations, and **22 business rules**.

### Phase 2 — E-R Modeling & Relational Mapping
- Modeled **18 individual Chen-notation ER diagrams** and a **unified ER diagram**.
- Implemented a **total, disjoint specialization hierarchy** (`RESEARCH_PERSONNEL` → `RESEARCHER`, `SUPERVISOR`, `RESEARCH_ASSISTANT`), **7 associative entities**, and the existence-dependent weak entity `EXPERIMENT_RESULT`.
- Mapped the conceptual design into **22 relational tables** with explicit `ON DELETE CASCADE` / `ON DELETE RESTRICT` rules and **5 derived-attribute queries** (project duration, experiment runtime, cumulative funding, equipment maintenance countdown, and personnel age).

### Phase 3 — Normalization (1NF → BCNF/4NF) & SQL Verification
- Consolidated all **62 attributes** into a Universal Relation (`RESEARCH_LAB_UR`) with **29 functional dependencies (`F1`–`F29`)** and formally proved candidate keys.
- Normalized step-by-step through **1NF, 2NF, 3NF, BCNF, and 4NF** into **22 tables**.
- Populated all 22 tables with sample records and verified integrity using constraint-violation tests (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK`) and verification/JOIN queries (`Q1`–`Q7`).

### Phase 4 — Applied Stored Programs & Automation
- Added 2 audit/reporting tables (`LAB_AUDIT_LOG`, `RESEARCHER_WORKLOAD_REPORT`) and **8 MySQL 8.0 stored programs** with structured exception handling (`NOT FOUND`, Error `1452`, `SQLEXCEPTION` with `GET DIAGNOSTICS`, and `SIGNAL SQLSTATE '45000'`).

---

## Database Schema (24 Tables)

| Category | Tables |
| :--- | :--- |
| **Personnel & Specialization** | `RESEARCH_PERSONNEL`, `PERSONNEL_PHONE`, `RESEARCHER`, `RESEARCHER_SPECIALIZATION`, `SUPERVISOR`, `RESEARCH_ASSISTANT` |
| **Facilities & Projects** | `LABORATORY`, `RESEARCH_PROJECT`, `PROJECT_ASSIGNMENT` |
| **Experiments & Resources** | `EXPERIMENT`, `EQUIPMENT`, `EQUIPMENT_ALLOCATION`, `SAMPLE`, `SAMPLE_USAGE`, `CHEMICAL_MATERIAL`, `MATERIAL_USAGE`, `EXPERIMENT_RESULT`, `ASSISTANT_ALLOCATION` |
| **Funding & Publications** | `FUNDING`, `PROJECT_FUNDING`, `RESEARCH_PUBLICATION`, `PUBLICATION_AUTHORSHIP` |
| **Audit & Reporting (Phase 4)** | `LAB_AUDIT_LOG`, `RESEARCHER_WORKLOAD_REPORT` |

---

## Phase 4 Stored Programs

| Type | Name | Automated Business Logic |
| :--- | :--- | :--- |
| **Cursor 1** | `sp_audit_funding_utilization_cursor` | Audits each grant's disbursed total vs. `TotalGrantAmount` and logs risk alerts (`INFO` / `WARNING` / `CRITICAL`) to `LAB_AUDIT_LOG`. |
| **Cursor 2** | `sp_evaluate_researcher_workload_cursor` | Aggregates active projects, weekly hours, and led experiments per active researcher against the **50 hrs/week** ceiling (BR-06) into `RESEARCHER_WORKLOAD_REPORT`. |
| **Procedure 1** | `sp_record_sample_consumption` | Atomically validates experiment/sample state with `FOR UPDATE` row locks, logs `SAMPLE_USAGE`, deducts `QuantityAvailable`, auto-marks depleted samples as `'Consumed'`, and writes an audit entry. |
| **Procedure 2** | `sp_complete_experiment_workflow` | Enforces `Running` status, chronological `EndTime >= StartTime`, and mandatory recorded results (BR-15) before completing an experiment and releasing reserved/in-progress equipment. |
| **Function 1** | `fn_calc_grant_utilization_pct` | Returns inline grant utilization percentage (`DECIMAL(6,2)`) with missing-ID and zero-division guards. |
| **Function 2** | `fn_check_lab_biosafety_compliance` | Verifies laboratory operational status, biosafety level (`BSL-1` to `BSL-4`), and active researcher capacity inline in `SELECT` queries. |
| **Trigger 1** | `trg_before_equipment_allocation_guard` | `BEFORE INSERT` guard on `EQUIPMENT_ALLOCATION` blocking invalid windows, `Under_Maintenance`/`Retired` equipment, non-operational labs, and overlapping timeslots. |
| **Trigger 2** | `trg_after_experiment_status_audit` | `AFTER UPDATE` guard on `EXPERIMENT` blocking illegal status reversions (`Completed` → `Running`, `Cancelled` → `Running`/`Completed`), auto-cancelling equipment bookings on cancellation, and logging transitions. |

---

## How to Run

1. Open **MySQL Workbench** or the **MySQL 8.0 CLI**.
2. Run the unified script `researchlab.sql`:
   ```sql
   SOURCE /path/to/researchlab.sql;
   ```
   *(Or open `researchlab.sql` in MySQL Workbench and click **Execute All**.)*
3. **Demoing Intentional Error Tests:**  
   Phase 3's 8 constraint-violation tests and Trigger error tests (`Trigger 1 Test A` and `Trigger 2 Test B`) are commented out inside `researchlab.sql` so the full script executes cleanly top-to-bottom. Uncomment and run any individual test statement to demonstrate MySQL engine error enforcement (`1048`, `1062`, `1451`, `1452`, `3819`, `1644`).
