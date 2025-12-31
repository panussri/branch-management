# ATLAS: Branch Management System

## 1. Context & Mission
**Mission:** To empower the sales leadership team to efficiently manage, review, and optimize the distribution of over 1000 branches across Thailand through a 3-layer hierarchical structure.

**Core Value Proposition:**
- **Visibility:** Aggregated performance metrics from Branch to Region levels.
- **Agility:** "On-the-fly" simulation of organizational structure changes (e.g., reassigning branches) against static performance snapshots.

## 2. Domain Model

### 2.1 The Hierarchy
The organization is structured in a strict tree:
1.  **Region** (Top Level)
    -   Has 1 `Region Manager`.
    -   Contains multiple `Areas`.
2.  **Area** (Mid Level)
    -   Has 1 `Area Manager`.
    -   Contains multiple `Branches`.
    -   Belongs to 1 `Region`.
3.  **Branch** (Leaf Level)
    -   Location-based entity.
    -   Contains multiple `Employees`.
    -   Belongs to 1 `Area`.

### 2.2 Temporal Data Structures
-   **Performance Window:** A specific time interval (e.g., Q1 2024) where metrics are collected.
-   **Snapshot:** A static, immutable record of the state (metrics + hierarchy) at the end of a Performance Window.
-   **Simulation (The "Sandpit"):** A mutable overlay on top of a Snapshot.
    -   Allows "What-If" analysis.
    -   Users can move Branches between Areas or Areas between Regions.
    -   Metrics automatically re-aggregate based on the new structure.

### 2.3 Data Stratification: Facts vs. Measurements
We strictly separate *what a branch is* (Fact) from *how it performed* (Measurement).

#### A. Branch Facts (The "Hardware")
*Static or slowly-changing attributes that describe the entity itself.*
*   **Storage:** `BranchFact` table.
*   **Examples:**
    *   Physical Size (Sq. Meters)
    *   Facility Type (Standalone vs. Mall)
    *   Opening Date
    *   Location (Coordinates, Address)
    *   Counter Count

#### B. Branch Measurements (The "Software" / Performance)
*Time-bound values tied to a specific Snapshot period.*
*   **Storage:** `BranchMeasurement` table (Time-Series / Snapshot-indexed).
*   **Examples:**
    *   **Financial:** Sales, Cost, Profit.
    *   **Operational:** Tx Volume, Wait Time Avg.
    *   **People:** Headcount, Absenteeism rate.

#### C. View Presets (The "Lens")
*   Users can define "Presets" to filter the vast ocean of metrics.
*   **Storage:** `ViewPreset` table (stores config as JSON).
*   **UI Interaction Schema:**
    *   **Visible Columns:** Ordered list of Metric IDs to display.
        *   *Properties:* `fieldId`, `width`, `isPinned`.
    *   **Sorting:** Default sort order (e.g., `Sales DESC`).
    *   **Filters:** Pre-saved criteria (e.g., `Headcount < 3` AND `Sales > 1M`).
    *   **Visualization Mode:** `Table` | `Heatmap` | `Card`.
*   **Example Use Case:**
    *   *Preset:* "Understaffed & High Volume"
    *   *Columns:* [Branch Name, Sales, Headcount]
    *   *Filter:* `Sales > 90th Percentile` AND `Headcount < 3`
    *   *Sort:* `Sales DESC`

### 2.4 Employee Data Stratification
Similarly, we separate the person from their momentary state.

#### A. Employee Facts (The "Person")
*Identity and permanent records.*
*   **Storage:** `EmployeeFact` table.
*   **Examples:**
    *   Employee ID, Name, Citizen ID.
    *   Original Hire Date.
    *   Education History.

#### B. Employee Snapshot Attributes (The "Assignment")
*Where they are and what they are doing in a specific timeframe.*
*   **Storage:** `EmployeeAssignment` table (Snapshot-indexed).
*   **Attributes:**
    *   **Assignment:** Assigned Branch ID (Crucial for hierarchy aggregation).
    *   **Role:** Current Position (e.g., "Branch Manager" vs "Teller").
    *   **Licensing:** Insurance/Investment License Status (Active/Expired *at that time*).
    *   **Performance:** Individual Scorecard (if applicable), Absenteeism Count.

## 3. Key Workflows
1.  **Quarterly Association Review:**
    -   View aggregated performance for the distinct quarter.
    -   Identify underperforming/overburdened areas.
    -   *New:* Balance **Revenue vs. Cost** to identify profitable vs. expensive areas.
    -   *New:* Analyze workforce capacity (e.g., "Show me Areas with high sales but low seniority").
2.  **Re-organization Simulation ("The Sandbox"):**
    -   **Metric Swapping:** User selects the "Optimization Metric" (e.g., Optimize for Sales vs. Optimize for Cost).
    -   **Impact Visualization:**
        -   Drag-and-drop branches to different areas.
        -   **Visual Feedback:** Immediate "Delta" highlights (e.g., Area A Sales: 10M -> <span style="color:red">8M</span>).
    -   **Change Request:**
        -   User must provide a **Rationale** (Comment) for the move.
        -   Submit "Simulation Plan" for review.
3.  **Approval Workflow:**
    -   Manager reviews the "Proposed State" vs "Current State".
    -   Approve: Becomes the effective hierarchy for the target Quarter.
    -   Reject: Returns to Sandbox for adjustment.

## 5. Strategic Value Additions (Proposed)
To deliver deeper value beyond simple reorganization:
1.  **Geospatial Intelligence:**
    -   *Problem:* Moving a branch to an Area 500km away allows aggregation but fails logistics.
    -   *Feature:* Visualize Areas on a Map. Warning if a Branch is physically too far from its Area center.
2.  **Trend Analysis (Velocity):**
    -   *Problem:* A snapshot is static. Is this Area growing or shrinking?
    -   *Feature:* "Velocity Indicators" showing Q-on-Q trend next to the static number.
3.  **Constraint Validation:**
    -   *Feature:* Auto-check business rules.
        -   "Area Manager cannot handle > 20 Branches."
        -   "Region must have at least 100M THB Total Sales."
