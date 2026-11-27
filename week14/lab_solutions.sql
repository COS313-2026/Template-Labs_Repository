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
-- 2. Data Mutation: Update equipment_inventory incrementing stock_quantity by p_batch_quantity
--    and setting last_restocked_at to CURRENT_TIMESTAMP where gear_item = p_gear_item
--    and gear_size = p_gear_size.
-- 3. Row Existence Guard: Check rows updated (GET DIAGNOSTICS ... = ROW_COUNT).
--    If 0 rows updated, raise an exception:
--    'Item not found in inventory: % (Size: %)', p_gear_item, p_gear_size
-- 4. Audit Logging: Insert a record into audit_logs:
--    - action: 'RESTOCK: ' || p_gear_item || ' (' || p_gear_size || ') +' || p_batch_quantity
--    - user_email: 'operations@bethelyouthsports.org'
--    - ip_address: '127.0.0.1'
--    - log_timestamp: CURRENT_TIMESTAMP

-- TODO: Write CREATE OR REPLACE PROCEDURE sp_restock_gear_inventory below:




