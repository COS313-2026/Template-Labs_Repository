import psycopg2
import pandas as pd
import warnings

# Suppress pandas UserWarning when using raw psycopg2 DBAPI connections
warnings.filterwarnings("ignore", message=".*pandas only supports SQLAlchemy connectable.*")


# ------------------------------------------------------------------------------
# Ticket 0: Environment Setup & Database Health Check
# ------------------------------------------------------------------------------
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

def test_connection():
    """
    Ticket 0: Verifies database connectivity.
    """
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT current_database(), current_user, version();")
            db, user, ver = cur.fetchone()
            print(f"[SUCCESS] Connected to database: '{db}' as user: '{user}'")
        conn.close()
        return True
    except Exception as e:
        print(f"[ERROR] Database connection failed: {e}")
        return False


# ------------------------------------------------------------------------------
# Ticket 1: The Equipment Logistics Visualizer & SQL Injection Defense
# ------------------------------------------------------------------------------
def load_manifest_data(conn, selected_age_group):
    """
    Ticket 1: Retrieves equipment manifest records for a specific age group.
    
    CRITICAL SECURITY REQUIREMENT:
    You MUST use parameterized querying (%s placeholder and params=[...]).
    Do NOT use string concatenation or f-strings!
    """
    # TODO: Write SQL query against vw_equipment_manifest filtered by age_group
    # and ordered by gear_item ascending, gear_size ascending.
    sql_query = """
    
    """
    
    # TODO: Execute using pd.read_sql with safe parameter binding
    # df = pd.read_sql(...)
    # return df
    pass


# [DIAGNOSTIC REFLECTION 1]
# 1. Observable Behavior & Protocol Separation: What records were displayed on your screen when
#    you submitted the test string "U10' OR '1'='1"? Why did the database engine treat this input
#    as a literal search value rather than evaluating the "OR '1'='1'" boolean logic?
# Answer:
# 

# 2. Code vs. Data: How does the PostgreSQL query engine differentiate between SQL command
#    syntax and literal user data when using parameter placeholders (%s)?
# Answer:
# 


# ------------------------------------------------------------------------------
# Ticket 2: Server-Side Procedure Invocation & Latency Benchmark
# ------------------------------------------------------------------------------
def restock_inventory_batch(conn, gear_item, gear_size, quantity):
    """
    Ticket 2: Invokes the stored procedure sp_restock_gear_inventory.
    """
    with conn.cursor() as cur:
        # TODO: Execute the stored procedure sp_restock_gear_inventory
        # with parameterized arguments (gear_item, gear_size, quantity)
        
        # TODO: Ensure the transaction is committed
        pass

def verify_inventory_stock(conn, gear_item, gear_size):
    """
    Ticket 2 Verification Helper: Pre-provided helper function to inspect stock via Python.
    (NOTE: As instructed in IN_CLASS_LAB.md Step 2, your primary verification should be done
    via an 'old fashioned' query directly against PostgreSQL using your preferred database tool!)
    """
    query = """
    SELECT gear_item, gear_size, stock_quantity, last_restocked_at
    FROM equipment_inventory
    WHERE gear_item = %s AND gear_size = %s;
    """
    return pd.read_sql(query, conn, params=[gear_item, gear_size])


# [DIAGNOSTIC REFLECTION 2]
# 1. The Network Round-Trip Tax: If an analyst had attempted this restock by pulling 250
#    individual records to Python and executing 250 separate update statements over a 10 ms
#    cloud network link, how much total network waiting time would occur? How many network
#    round trips occurred when calling sp_restock_gear_inventory?
# Answer:
# 

# 2. Concurrency & Atomicity: Why is executing restock logic inside a server-side Stored
#    Procedure safer during concurrent ticket purchases than running the math locally in Python?
# Answer:
# 


def deploy_sql_script(conn, sql_filepath="week14/lab_solutions.sql"):
    """
    Codespaces Helper: Automatically reads and compiles week14/lab_solutions.sql
    into your PostgreSQL sports_db database before running tests.
    (You can also compile it directly in your preferred database tool!)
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
                print("  (Make sure your SQL syntax in lab_solutions.sql is valid!)")


# ------------------------------------------------------------------------------
# Standalone Test Execution Block
# ------------------------------------------------------------------------------
if __name__ == "__main__":
    print("=== Testing Week 14 In-Class Lab Functions ===")
    if test_connection():
        conn = get_db_connection()
        
        # 0. Automatically compile student's SQL procedure (Ticket 2 Part A) into PostgreSQL
        deploy_sql_script(conn)
        
        print("\n--- Testing Ticket 1: Safe Manifest Filter ---")
        df_u10 = load_manifest_data(conn, "U10")
        if df_u10 is not None:
            print(f"Loaded {len(df_u10)} rows for division U10.")
            print(df_u10.head(4))
        else:
            print("[INFO] Ticket 1 not yet implemented (load_manifest_data returned None).")
        
        print("\n--- Testing Ticket 1: Adversarial SQLi Probe ---")
        df_probe = load_manifest_data(conn, "U10' OR '1'='1")
        if df_probe is not None:
            print(f"Rows returned by SQLi probe string: {len(df_probe)}")
            
        print("\n--- Testing Ticket 2: Stored Procedure Call ---")
        stock_before = verify_inventory_stock(conn, "Cleats", "XL")
        print("Stock before restock:")
        print(stock_before)
        
        restock_inventory_batch(conn, "Cleats", "XL", 250)
        
        stock_after = verify_inventory_stock(conn, "Cleats", "XL")
        print("Stock after restock:")
        print(stock_after)
        
        if stock_after.iloc[0]["stock_quantity"] > stock_before.iloc[0]["stock_quantity"]:
            print(f"[SUCCESS] Cleats (XL) stock successfully updated from {stock_before.iloc[0]['stock_quantity']} to {stock_after.iloc[0]['stock_quantity']}!")
        else:
            print("[INFO] Ticket 2 not yet implemented or procedure not yet called.")

        
        # Optional: Reset stock back to 500 baseline if you want to re-run your test:
        # with conn.cursor() as cur:
        #     cur.execute("UPDATE equipment_inventory SET stock_quantity = 500 WHERE gear_item = 'Cleats' AND gear_size = 'XL';")
        #     cur.execute("DELETE FROM audit_logs WHERE action LIKE 'RESTOCK: Cleats (XL)%';")
        #     conn.commit()
        
        conn.close()
