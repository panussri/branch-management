-- Branch Management System Schema
-- PostgreSQL

CREATE SCHEMA IF NOT EXISTS auth;
CREATE SCHEMA IF NOT EXISTS org;
CREATE SCHEMA IF NOT EXISTS data;
CREATE SCHEMA IF NOT EXISTS config;

-- 1. Authentication & Users
CREATE TABLE auth.users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'viewer', -- 'admin', 'manager', 'viewer'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Organization Hierarchy
CREATE TABLE org.regions (
    region_id SERIAL PRIMARY KEY,
    slug VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    manager_name VARCHAR(100)
);

CREATE TABLE org.areas (
    area_id SERIAL PRIMARY KEY,
    region_id INT REFERENCES org.regions(region_id),
    slug VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    manager_name VARCHAR(100)
);

CREATE TABLE org.branches (
    branch_code VARCHAR(10) PRIMARY KEY,
    area_id INT REFERENCES org.areas(area_id), 
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    location_lat DECIMAL(9,6),
    location_lng DECIMAL(9,6)
);

-- 3. Branch Facts (Static/Slow Changing)
CREATE TABLE org.branch_facts (
    branch_code VARCHAR(10) PRIMARY KEY REFERENCES org.branches(branch_code),
    address TEXT,
    opening_date DATE,
    square_footage DECIMAL(10,2),
    facility_type VARCHAR(50), -- 'Standalone', 'Mall', 'Kiosk'
    counter_count INT
);

-- 4. Temporal Data (Snapshots)
CREATE TABLE data.snapshots (
    snapshot_id VARCHAR(20) PRIMARY KEY, -- e.g., '2024-Q1'
    period_name VARCHAR(50) NOT NULL,
    frozen_at TIMESTAMP NOT NULL,
    is_locked BOOLEAN DEFAULT TRUE
);

-- 5. Branch Measurements (Performance)
CREATE TABLE data.branch_measurements (
    measurement_id SERIAL PRIMARY KEY,
    snapshot_id VARCHAR(20) REFERENCES data.snapshots(snapshot_id),
    branch_code VARCHAR(10) REFERENCES org.branches(branch_code),
    
    -- Metrics
    total_sales DECIMAL(15,2) DEFAULT 0,
    target_sales DECIMAL(15,2) DEFAULT 0,
    cost_total DECIMAL(15,2) DEFAULT 0,
    net_profit DECIMAL(15,2) DEFAULT 0,
    transaction_volume INT DEFAULT 0,
    nps_score DECIMAL(5,2),
    
    -- Derived/Captured from Facts for point-in-time accuracy
    headcount_actual INT DEFAULT 0,
    
    UNIQUE(snapshot_id, branch_code)
);

-- 6. Workforce (Employees)
CREATE TABLE org.employees (
    employee_id VARCHAR(20) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    citizen_id VARCHAR(20),
    hire_date DATE,
    education_level VARCHAR(50)
);

CREATE TABLE org.employee_assignments (
    assignment_id SERIAL PRIMARY KEY,
    snapshot_id VARCHAR(20) REFERENCES data.snapshots(snapshot_id),
    employee_id VARCHAR(20) REFERENCES org.employees(employee_id),
    branch_code VARCHAR(10) REFERENCES org.branches(branch_code),
    
    role_title VARCHAR(50) NOT NULL, -- 'Manager', 'Teller', etc.
    has_insurance_license BOOLEAN DEFAULT FALSE,
    has_investment_license BOOLEAN DEFAULT FALSE,
    
    UNIQUE(snapshot_id, employee_id) -- Employee can only be in one place per snapshot
);

-- 7. View Configurations
CREATE TABLE config.view_presets (
    preset_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES auth.users(user_id),
    name VARCHAR(100) NOT NULL,
    is_public BOOLEAN DEFAULT FALSE,
    
    -- JSON Configurations for UI
    column_config JSONB DEFAULT '[]', -- [{field: 'sales', width: 100, pinned: false}]
    sort_config JSONB DEFAULT '{}',   -- {field: 'sales', direction: 'desc'}
    filter_config JSONB DEFAULT '{}', -- {operator: 'AND', rules: []}
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX idx_area_region ON org.areas(region_id);
CREATE INDEX idx_branch_area ON org.branches(area_id);
CREATE INDEX idx_measurements_snapshot ON data.branch_measurements(snapshot_id);
CREATE INDEX idx_measurements_branch ON data.branch_measurements(branch_code);
CREATE INDEX idx_assignments_snapshot ON org.employee_assignments(snapshot_id);
