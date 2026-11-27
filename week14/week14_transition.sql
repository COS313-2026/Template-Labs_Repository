-- ==============================================================================
-- COS313: Week 14 Database Transition Script
-- Domain: Youth Sports Equipment Operations & Inventory Governance
-- Engine: PostgreSQL 18 (sports_db)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- PHASE 0: Ensure Base Relational Schema & Seed Data Exist
-- (Self-heals if Codespace container is fresh or post-NoSQL break)
-- ------------------------------------------------------------------------------

-- Ensure master_registration_dump exists
CREATE TABLE IF NOT EXISTS master_registration_dump (
    registration_id INT,
    email VARCHAR(255),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    birthdate DATE,
    parent_email VARCHAR(255),
    assigned_role VARCHAR(50),
    team_name VARCHAR(100),
    age_group VARCHAR(20),
    fee_amount NUMERIC(10,2),
    payment_status VARCHAR(50),
    gear_item VARCHAR(100),
    gear_size VARCHAR(20),
    gear_quantity INT,
    registered_at TIMESTAMP
);

-- If master_registration_dump has fewer than 100 rows, reload from CSV if running in Codespaces
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM master_registration_dump) < 100 THEN
        BEGIN
            -- Attempt client-side copy if running interactively
            NULL;
        END;
    END IF;
END $$;

-- Try copy from container seed data if running in Codespaces and dump is empty
\copy master_registration_dump FROM '/workspace/.devcontainer/seed_data/master_registration_dump.csv' DELIMITER ',' CSV HEADER;

-- Reconcile master data anomalies
CREATE TEMP TABLE IF NOT EXISTS true_users AS
SELECT email, 
       MIN(first_name) AS first_name, 
       MIN(last_name) AS last_name, 
       MIN(phone) AS phone, 
       MIN(birthdate) AS birthdate, 
       MIN(parent_email) AS parent_email
FROM master_registration_dump
GROUP BY email;

UPDATE master_registration_dump m
SET first_name   = t.first_name,
    last_name    = t.last_name,
    phone        = t.phone,
    birthdate    = t.birthdate,
    parent_email = t.parent_email
FROM true_users t
WHERE m.email = t.email;

DROP TABLE IF EXISTS true_users;

-- Ensure users table exists
CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR UNIQUE,
    first_name VARCHAR,
    last_name VARCHAR,
    phone VARCHAR,
    birthdate DATE,
    parent_email VARCHAR
);

INSERT INTO users (email, first_name, last_name, phone, birthdate, parent_email)
SELECT DISTINCT email, first_name, last_name, phone, birthdate, parent_email
FROM master_registration_dump
ON CONFLICT (email) DO NOTHING;

-- Ensure teams table exists
CREATE TABLE IF NOT EXISTS teams (
    team_name VARCHAR PRIMARY KEY,
    age_group VARCHAR
);

INSERT INTO teams (team_name, age_group)
SELECT DISTINCT team_name, age_group
FROM master_registration_dump
ON CONFLICT (team_name) DO NOTHING;

-- Ensure registrations table exists
CREATE TABLE IF NOT EXISTS registrations (
    registration_id SERIAL PRIMARY KEY,
    user_id INT,
    team_name VARCHAR,
    assigned_role VARCHAR,
    fee_amount NUMERIC
);

INSERT INTO registrations (user_id, team_name, assigned_role, fee_amount)
SELECT DISTINCT u.user_id, m.team_name, m.assigned_role, m.fee_amount
FROM master_registration_dump m
JOIN users u ON m.email = u.email
ON CONFLICT DO NOTHING;

-- Ensure gear_orders table exists and is populated
CREATE TABLE IF NOT EXISTS gear_orders (
    order_id SERIAL PRIMARY KEY,
    registration_id INT,
    gear_item VARCHAR,
    gear_size VARCHAR,
    gear_quantity INT
);

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM gear_orders) = 0 THEN
        INSERT INTO gear_orders (registration_id, gear_item, gear_size, gear_quantity)
        SELECT r.registration_id, m.gear_item, m.gear_size, m.gear_quantity
        FROM master_registration_dump m
        JOIN users u ON m.email = u.email
        JOIN registrations r ON u.user_id = r.user_id 
                            AND m.team_name = r.team_name 
                            AND m.assigned_role = r.assigned_role
        WHERE m.gear_item IS NOT NULL;

        -- Clean up scholarship zero-fee gear orders
        DELETE FROM gear_orders 
        WHERE registration_id IN (
            SELECT registration_id FROM registrations WHERE fee_amount = 0.00
        );
    END IF;
END $$;

-- ------------------------------------------------------------------------------
-- PHASE 1: Operational Equipment Manifest View (vw_equipment_manifest)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_equipment_manifest AS
SELECT 
    t.age_group,
    g.gear_item,
    g.gear_size,
    SUM(g.gear_quantity) AS total_quantity
FROM 
    teams t
JOIN 
    registrations r ON t.team_name = r.team_name
JOIN 
    gear_orders g ON r.registration_id = g.registration_id
GROUP BY 
    t.age_group, g.gear_item, g.gear_size;

-- ------------------------------------------------------------------------------
-- PHASE 2: Compliance Audit Logs Table
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id SERIAL PRIMARY KEY,
    action VARCHAR(255) NOT NULL,
    user_email VARCHAR(100) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Clear any previous restock or trigger test logs
DELETE FROM audit_logs 
WHERE action LIKE 'RESTOCK:%' OR action LIKE 'STOCK_UPDATE:%';

-- ------------------------------------------------------------------------------
-- PHASE 3: Physical Warehouse Table (equipment_inventory)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS equipment_inventory (
    inventory_id SERIAL PRIMARY KEY,
    gear_item VARCHAR(50) NOT NULL,
    gear_size VARCHAR(10) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 500,
    reorder_threshold INT NOT NULL DEFAULT 750,
    last_restocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_gear_item_size UNIQUE (gear_item, gear_size),
    CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0)
);

-- Explicitly seed all 28 gear item & size combinations (Guarantees exactly 28 rows)
INSERT INTO equipment_inventory (gear_item, gear_size, stock_quantity, reorder_threshold)
VALUES
    ('Cleats', 'L', 500, 750),
    ('Cleats', 'M', 500, 750),
    ('Cleats', 'S', 500, 750),
    ('Cleats', 'XL', 500, 750),
    ('Cleats', 'YL', 500, 750),
    ('Cleats', 'YM', 500, 750),
    ('Cleats', 'YS', 500, 750),
    ('Jersey', 'L', 500, 750),
    ('Jersey', 'M', 500, 750),
    ('Jersey', 'S', 500, 750),
    ('Jersey', 'XL', 500, 750),
    ('Jersey', 'YL', 500, 750),
    ('Jersey', 'YM', 500, 750),
    ('Jersey', 'YS', 500, 750),
    ('Shorts', 'L', 500, 750),
    ('Shorts', 'M', 500, 750),
    ('Shorts', 'S', 500, 750),
    ('Shorts', 'XL', 500, 750),
    ('Shorts', 'YL', 500, 750),
    ('Shorts', 'YM', 500, 750),
    ('Shorts', 'YS', 500, 750),
    ('Socks', 'L', 500, 750),
    ('Socks', 'M', 500, 750),
    ('Socks', 'S', 500, 750),
    ('Socks', 'XL', 500, 750),
    ('Socks', 'YL', 500, 750),
    ('Socks', 'YM', 500, 750),
    ('Socks', 'YS', 500, 750)
ON CONFLICT (gear_item, gear_size) DO UPDATE
SET stock_quantity = 500,
    reorder_threshold = 750,
    last_restocked_at = CURRENT_TIMESTAMP;

-- Clean Baseline Reset: Enforce 500 units on all items
UPDATE equipment_inventory 
SET stock_quantity = 500, 
    last_restocked_at = CURRENT_TIMESTAMP;

-- ------------------------------------------------------------------------------
-- PHASE 4: Operational View: Inventory Balance & Deficit Tracking
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_inventory_status AS
SELECT 
    i.gear_item,
    i.gear_size,
    i.stock_quantity,
    COALESCE(SUM(g.gear_quantity), 0) AS total_ordered,
    i.stock_quantity - COALESCE(SUM(g.gear_quantity), 0) AS inventory_balance,
    CASE 
        WHEN i.stock_quantity - COALESCE(SUM(g.gear_quantity), 0) < 0 THEN 'DEFICIT'
        ELSE 'SURPLUS'
    END AS stock_status,
    i.last_restocked_at
FROM equipment_inventory i
LEFT JOIN gear_orders g ON i.gear_item = g.gear_item AND i.gear_size = g.gear_size
GROUP BY i.gear_item, i.gear_size, i.stock_quantity, i.last_restocked_at;

-- ------------------------------------------------------------------------------
-- PHASE 5: Clean Slate for Lab & Homework Stored Routines
-- ------------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_restock_gear_inventory(VARCHAR, VARCHAR, INT);
DROP PROCEDURE IF EXISTS sp_replenish_inventory(VARCHAR, VARCHAR, INT, VARCHAR);
DROP TRIGGER IF EXISTS trg_equipment_inventory_audit ON equipment_inventory;
DROP FUNCTION IF EXISTS trg_audit_inventory_change();
