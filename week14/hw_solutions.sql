-- ==============================================================================
-- COS313: Week 14 Homework - Stored Procedure & Trigger Implementation
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- Task 3 Part A: Author a Stored Procedure (sp_replenish_inventory)
-- ------------------------------------------------------------------------------
-- Specifications:
-- Procedure Name: sp_replenish_inventory
-- Parameters:
--   p_gear_item     VARCHAR
--   p_gear_size     VARCHAR
--   p_quantity      INT
--   p_authorized_by VARCHAR
-- Language: plpgsql
--
-- Logic Requirements:
-- 1. Input Validation Guard: If p_quantity <= 0, raise an exception:
--    'Restock batch quantity must be strictly positive. Received: %', p_quantity
-- 2. Physical Stock Mutation: Update equipment_inventory incrementing stock_quantity by p_quantity
--    and setting last_restocked_at to CURRENT_TIMESTAMP where gear_item = p_gear_item
--    and gear_size = p_gear_size.
-- 3. Row Existence Guard: Check rows updated (GET DIAGNOSTICS ... = ROW_COUNT).
--    If 0 rows updated, raise an exception:
--    'Inventory item not found: % (Size: %)', p_gear_item, p_gear_size

CREATE OR REPLACE PROCEDURE sp_replenish_inventory(
    p_gear_item VARCHAR,
    p_gear_size VARCHAR,
    p_quantity INT,
    p_authorized_by VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN
    -- 1. Input Validation Guard
    -- TODO: Check if p_quantity <= 0. If so, raise an exception:
    --       'Restock batch quantity must be strictly positive. Received: %', p_quantity
    

    -- 2. Physical Stock Mutation
    -- TODO: Update equipment_inventory incrementing stock_quantity by p_quantity
    --       and setting last_restocked_at to CURRENT_TIMESTAMP where gear_item = p_gear_item
    --       and gear_size = p_gear_size.


    -- 3. Row Existence Guard (Diagnostics)
    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    -- TODO: If v_rows_affected is 0, raise an exception:
    --       'Inventory item not found: % (Size: %)', p_gear_item, p_gear_size


    RAISE NOTICE 'Successfully replenished % units of % (%) authorized by %',
                 p_quantity, p_gear_item, p_gear_size, p_authorized_by;
END;
$$;


-- ------------------------------------------------------------------------------
-- Task 3 Part B: Author an Audit Trigger (trg_equipment_inventory_audit)
-- ------------------------------------------------------------------------------
-- Specifications:
-- Trigger Function Name: trg_audit_inventory_change
-- Returns: TRIGGER
-- Language: plpgsql
--
-- Logic Requirements:
-- 1. Safely check if OLD.stock_quantity IS DISTINCT FROM NEW.stock_quantity.
-- 2. If true, insert an audit record into audit_logs:
--    - action: 'STOCK_UPDATE: ' || NEW.gear_item || ' (' || NEW.gear_size || ') ' || OLD.stock_quantity || ' -> ' || NEW.stock_quantity
--    - user_email: 'trigger_service@bethelyouthsports.org'
--    - ip_address: '127.0.0.1'
--    - log_timestamp: CURRENT_TIMESTAMP
-- 3. Return NEW to allow the update to proceed.

CREATE OR REPLACE FUNCTION trg_audit_inventory_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- 1. Check if stock_quantity actually changed
    -- TODO: Check if OLD.stock_quantity IS DISTINCT FROM NEW.stock_quantity
    --       If true, insert an audit record into audit_logs:
    --       action: 'STOCK_UPDATE: ' || NEW.gear_item || ' (' || NEW.gear_size || ') ' || OLD.stock_quantity || ' -> ' || NEW.stock_quantity
    --       user_email: 'trigger_service@bethelyouthsports.org'
    --       ip_address: '127.0.0.1'
    --       log_timestamp: CURRENT_TIMESTAMP


    -- 2. Return NEW to allow the row update to proceed
    RETURN NEW;
END;
$$;

-- Trigger Binding: Fires automatically AFTER any update on equipment_inventory
DROP TRIGGER IF EXISTS trg_equipment_inventory_audit ON equipment_inventory;

CREATE TRIGGER trg_equipment_inventory_audit
AFTER UPDATE ON equipment_inventory
FOR EACH ROW
EXECUTE FUNCTION trg_audit_inventory_change();
