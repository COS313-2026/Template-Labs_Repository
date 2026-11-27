-- ==============================================================================
-- COS313: Week 14 Database Transition Script
-- Domain: Youth Sports Equipment Operations & Inventory Governance
-- Engine: PostgreSQL 18 (sports_db)
-- ==============================================================================

-- 1. Ensure audit_logs table exists
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id SERIAL PRIMARY KEY,
    action VARCHAR(255) NOT NULL,
    user_email VARCHAR(100) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Create equipment_inventory table to track physical warehouse stock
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

-- 3. Populate initial inventory for all 28 gear combinations if empty
INSERT INTO equipment_inventory (gear_item, gear_size, stock_quantity, reorder_threshold)
SELECT DISTINCT 
    gear_item, 
    gear_size, 
    500 AS stock_quantity,
    750 AS reorder_threshold
FROM gear_orders
ON CONFLICT (gear_item, gear_size) DO NOTHING;

-- 4. Clean Baseline Reset: Enforce 500 units on all items and clear test audit logs
UPDATE equipment_inventory 
SET stock_quantity = 500, 
    last_restocked_at = CURRENT_TIMESTAMP;

DELETE FROM audit_logs 
WHERE action LIKE 'RESTOCK:%';

-- 5. Create Operational View: Inventory Balance & Deficit Tracking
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

-- 6. Clean Slate for Lab & Homework Stored Routines (Ensures fresh student compile)
DROP PROCEDURE IF EXISTS sp_restock_gear_inventory(VARCHAR, VARCHAR, INT);
DROP PROCEDURE IF EXISTS sp_replenish_inventory(VARCHAR, VARCHAR, INT, VARCHAR);
DROP TRIGGER IF EXISTS trg_equipment_inventory_audit ON equipment_inventory;
DROP FUNCTION IF EXISTS trg_audit_inventory_change();

