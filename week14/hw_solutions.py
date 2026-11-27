# ==============================================================================
# COS313: Week 14 Homework - Stored Procedure & Trigger Implementation
# ==============================================================================

import psycopg2
import pandas as pd
import warnings

# Suppress pandas UserWarning when using raw psycopg2 DBAPI connections
warnings.filterwarnings("ignore", message=".*pandas only supports SQLAlchemy connectable.*")


def get_db_connection():
    """
    Establishes and returns a connection to PostgreSQL sports_db.
    """
    return psycopg2.connect(
        host="localhost",
        port=5432,
        dbname="sports_db",
        user="admin",
        password="LeaguePassword2026"
    )


# ------------------------------------------------------------------------------
# Task 1: Multi-Parameter Filtering (Division & Gear Category)
# ------------------------------------------------------------------------------
def filter_manifest_by_item(conn, age_group, gear_item):
    """
    Task 1: Retrieves equipment manifest records filtered by both age_group and gear_item.
    Returns: age_group, gear_item, gear_size, total_quantity
    Ordered by: gear_size ASC
    
    CRITICAL: Use parameterized querying (%s placeholders and params=[...]).
    """
    # TODO: Write SQL query against vw_equipment_manifest filtered by both parameters
    sql_query = """
    
    """
    
    # TODO: Execute query using pd.read_sql with parameters
    # df = pd.read_sql(...)
    # return df
    pass


# ------------------------------------------------------------------------------
# Task 2: Supply Chain Deficit & Risk Assessment
# ------------------------------------------------------------------------------
def compute_inventory_deficits(conn):
    """
    Task 2: Queries vw_inventory_status to isolate all rows where stock_status = 'DEFICIT'.
    Projected Columns:
      gear_item, gear_size, stock_quantity, total_ordered, inventory_balance, stock_status
    Ordered by:
      inventory_balance ASC
    Returns:
      tuple (df_deficits, deficit_count, total_shortfall)
      - df_deficits: DataFrame of deficit items
      - deficit_count: Integer count of distinct items in deficit (e.g., len(df_deficits))
      - total_shortfall: Absolute positive integer sum of deficit units (e.g., int(abs(df["inventory_balance"].sum())))
    """
    # TODO: Query vw_inventory_status for rows where stock_status = 'DEFICIT'
    # ordered by inventory_balance ASC
    sql_query = """
    
    """
    
    # TODO: Read into pandas DataFrame, compute deficit_count and total_shortfall
    # (the absolute positive sum of negative inventory_balance values).
    # return df_deficits, deficit_count, total_shortfall
    pass


# ------------------------------------------------------------------------------
# Task 3 Part C: Stored Procedure Invocation & Trigger Verification
# (NOTE: Make sure you compiled week14/hw_solutions.sql into PostgreSQL first!)
# ------------------------------------------------------------------------------
def execute_restock_and_audit(conn, gear_item, gear_size, quantity, authorized_by="operations@bethelyouthsports.org"):
    """
    Task 3 Part C: Executes sp_replenish_inventory and verifies audit log entry from trigger.
    
    Step 1: Test defensive validation by attempting to call your compiled procedure
            sp_replenish_inventory with an illegal negative quantity (-50).
            Catch the psycopg2.Error exception and rollback the aborted transaction via conn.rollback().
    Step 2: Execute the valid replenishment with (gear_item, gear_size, quantity, authorized_by)
            and commit the transaction.
    Step 3: Query updated stock from equipment_inventory for (gear_item, gear_size).
    Step 4: Query matching audit log entry from audit_logs generated automatically by your trigger
            (action begins with 'STOCK_UPDATE: Jersey (M)').
    Returns:
      - (new_stock, df_audit): Tuple of integer stock_quantity and single-row audit DataFrame
    """
    # TODO: Step 1 - Adversarial probe: Wrap invalid CALL (-50 quantity) in try/except psycopg2.Error block
    #       Be sure to call conn.rollback() on exception so subsequent queries do not abort!

    # TODO: Step 2 - Execute valid procedure call to sp_replenish_inventory with parameters and commit

    # TODO: Step 3 - Query updated stock_quantity from equipment_inventory for (gear_item, gear_size)

    # TODO: Step 4 - Query matching audit log entry from audit_logs (most recent record for this restock)

    # TODO: Return tuple (new_stock, df_audit)
    pass


# ------------------------------------------------------------------------------
# Task 4: Architectural Reflection (Where Should Logic Live?)
# ------------------------------------------------------------------------------
# [DIAGNOSTIC REFLECTION 4]
# 1. Where Should Calculations Run? (Database vs. Python):
#    In real-world software and data engineering, you have to decide whether calculations
#    should run directly inside the database (using SQL or Stored Procedures) or outside
#    in your application code (using Python).
#    A. When does it make more sense to run calculations directly inside the database?
#       (Think about large amounts of data, network speed, and updating multiple tables at once).
#    B. When does it make more sense to pull data out and run calculations in Python?
#       (Think about external Python libraries like numpy or pandas, machine learning,
#       creating charts, or connecting to outside web services).
# Answer:
# 

# 2. Enforcing Rules: Database Triggers vs. Application Code:
#    In Task 3, you created an automated database Trigger that records an audit log
#    whenever inventory stock changes.
#    A. Why is using an automated database Trigger safer and more reliable than simply
#       having your Python script insert the audit log after making an update?
#    B. What could go wrong if an organization relies only on application code (like a Python
#       script or website form) to enforce important business rules and audit trails?
#       (Think about what happens if another developer, a mobile app, or an administrator
#       modifies the table directly).
# Answer:
# 


def deploy_sql_script(conn, sql_filepath="week14/hw_solutions.sql"):
    """
    Codespaces Helper: Automatically reads and compiles week14/hw_solutions.sql
    into your PostgreSQL sports_db database before running tests.
    """
    import os
    candidates = [
        sql_filepath,
        os.path.basename(sql_filepath),
        os.path.join("week14", os.path.basename(sql_filepath)),
        os.path.join("Week 14", os.path.basename(sql_filepath))
    ]
    target_path = next((p for p in candidates if os.path.exists(p)), None)
    if target_path:
        with open(target_path, "r", encoding="utf-8") as f:
            sql_content = f.read().strip()
        if sql_content:
            try:
                with conn.cursor() as cur:
                    cur.execute(sql_content)
                    conn.commit()
                print(f"[AUTO-DEPLOY] Successfully compiled '{target_path}' into PostgreSQL sports_db.")
            except Exception as e:
                conn.rollback()
                print(f"[SQL COMPILE WARNING] Could not compile '{target_path}': {e}")
                print("  (Make sure your SQL syntax in hw_solutions.sql is valid!)")


# ------------------------------------------------------------------------------
# Standalone Test Execution Block
# ------------------------------------------------------------------------------
if __name__ == "__main__":
    print("=== Testing Week 14 Homework Solutions ===")
    conn = get_db_connection()
    
    # 0. Automatically compile student's SQL definitions (Task 3A & 3B) into PostgreSQL
    deploy_sql_script(conn)
    
    print("\n--- Testing Task 1: Multi-Parameter Filtering ---")
    df_task1 = filter_manifest_by_item(conn, "U12", "Jersey")
    if df_task1 is not None:
        print(f"Loaded {len(df_task1)} rows for U12 Jersey:")
        print(df_task1)
        
    print("\n--- Testing Task 2: Deficit Analysis ---")
    res_task2 = compute_inventory_deficits(conn)
    if res_task2 is not None:
        df_deficits, count, shortfall = res_task2
        print(f"Deficit Items Count: {count}")
        print(f"Total Cumulative Shortfall Units: {shortfall:,}")
        print(df_deficits.head(5))
        
    print("\n--- Testing Task 3: Restock Jersey (M) +300 Units via Stored Procedure & Trigger ---")
    res_task3 = execute_restock_and_audit(conn, "Jersey", "M", 300, "operations@bethelyouthsports.org")
    if res_task3 is not None:
        stock, df_audit = res_task3
        print(f"Updated Stock for Jersey (M): {stock}")
        print("Audit Log Entry (Generated by Trigger):")
        print(df_audit)
        
    # Reset test changes so DB stays in pristine baseline
    with conn.cursor() as cur:
        cur.execute("UPDATE equipment_inventory SET stock_quantity = 500 WHERE gear_item = 'Jersey' AND gear_size = 'M';")
        cur.execute("DELETE FROM audit_logs WHERE action LIKE 'STOCK_UPDATE: Jersey (M)%';")
        conn.commit()
    print("\n[CLEANUP] Reverted Jersey (M) stock back to 500-unit baseline.")
    conn.close()

