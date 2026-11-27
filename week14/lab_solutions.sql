-- ------------------------------------------------------------------------------
-- Ticket 2 Part A: Author the Inventory Restock Stored Procedure
-- ------------------------------------------------------------------------------
-- Specifications:
-- Procedure Name: sp_restock_gear_inventory
-- Parameters:
--   p_gear_item       VARCHAR
--   p_gear_size       VARCHAR
--   p_batch_quantity  INT
-- Language: plpgsql
--
-- Logic Requirements:
-- 1. Input Validation Guard: If p_batch_quantity <= 0, raise an exception:
--    'Restock batch quantity must be strictly positive. Received: %', p_batch_quantity
-- 2. Physical Stock Mutation: Update equipment_inventory incrementing stock_quantity by p_batch_quantity
--    and setting last_restocked_at to CURRENT_TIMESTAMP where gear_item = p_gear_item
--    and gear_size = p_gear_size.
-- 3. Row Existence Guard: Check rows updated (GET DIAGNOSTICS ... = ROW_COUNT).
--    If 0 rows updated, raise an exception:
--    'Item not found in inventory: % (Size: %)', p_gear_item, p_gear_size
-- 4. Audit Logging: Insert a record into audit_logs (provided below).

CREATE OR REPLACE PROCEDURE sp_restock_gear_inventory(
    p_gear_item VARCHAR,
    p_gear_size VARCHAR,
    p_batch_quantity INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_updated INT;
BEGIN
    -- 1. Input Validation Guard
    -- TODO: Check if p_batch_quantity <= 0. If so, raise an exception:
    --       'Restock batch quantity must be strictly positive. Received: %', p_batch_quantity
    

    -- 2. Physical Stock Mutation
    -- TODO: Update equipment_inventory incrementing stock_quantity by p_batch_quantity
    --       and setting last_restocked_at to CURRENT_TIMESTAMP where gear_item = p_gear_item
    --       and gear_size = p_gear_size.


    -- 3. Row Existence Guard (Pre-provided Diagnostics)
    GET DIAGNOSTICS v_rows_updated = ROW_COUNT;

    -- TODO: If v_rows_updated is 0, raise an exception:
    --       'Item not found in inventory: % (Size: %)', p_gear_item, p_gear_size


    -- 4. Audit Trail Recording (Pre-provided Boilerplate)
    INSERT INTO audit_logs (action, user_email, ip_address, log_timestamp)
    VALUES (
        'RESTOCK: ' || p_gear_item || ' (' || p_gear_size || ') +' || p_batch_quantity,
        'operations@bethelyouthsports.org',
        '127.0.0.1',
        CURRENT_TIMESTAMP
    );
END;
$$;
