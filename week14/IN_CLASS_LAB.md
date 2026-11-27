# COS313: Week 14 In-Class Lab
## The Operations Dashboard: Python Integration, Stored Procedures & Interactive Streamlit Analytics

**Deliverables:**
1. `week14/lab_solutions.sql` (Server-Side Stored Procedure Implementation)
2. `week14/lab_solutions.py` (Python Data Pipeline, Parameterized Queries & Procedure Invocation)

---

## Lab Overview & Objectives
Welcome to Week 14! In this lab, you transition from running command-line queries to building an interactive, executive-facing **Operations Dashboard** using **Python, Pandas, and Streamlit**.

You will connect Python directly to the PostgreSQL `sports_db` database, visualize live equipment orders from `vw_equipment_manifest`, defend against report-hijacking attacks using safe parameterized queries, and author + invoke a server-side Stored Procedure (`sp_restock_gear_inventory`) to experience how compiled database logic eliminates network latency and race conditions.

> *(Reminder: Stick EXACTLY to the requested column names, parameters, and function calls. Adding unrequested columns or syntax deviations will result in point deductions!)*

---


## 🛠️ GitHub Codespaces Python Quick-Start Guide

If you haven't written Python in a while, or haven't worked with Python in our cloud Codespaces environment, review these operational mechanics before starting:

### 1. Opening the Integrated Terminal
* Press `Ctrl + ~` (Windows/Linux) or `Cmd + ~` (macOS) to toggle the Codespaces terminal.
* Confirm your terminal prompt is located in the project root directory.

### 2. Verifying Required Libraries
Your Codespaces environment should already have the required data engineering libraries installed. Verify them by running:
```bash
pip install streamlit psycopg2-binary pandas
```

### 3. Testing Your Python Lab Code (Standalone Mode)
You do **not** need to run the web dashboard to test your database functions! We have provided an automated test runner at the bottom of `week14/lab_solutions.py`. To run your tests at any time:
```bash
python week14/lab_solutions.py
```
*(If your terminal is already inside the `week14` directory, simply run `python lab_solutions.py`)*

### 4. Running the Interactive Streamlit Web Dashboard
Once your functions in `lab_solutions.py` are working, launch the full interactive browser interface:
```bash
streamlit run week14/app.py
```
* **Viewing the App:** Codespaces will detect port `8501` and display a small popup in the bottom right corner stating *"Your application running on port 8501 is available."* Click **"Open in Browser"** (or open the **Ports** tab and click the globe icon next to `8501`).
* **Stopping the App:** To return to the shell terminal, click into the terminal window running Streamlit and press `Ctrl + C`.

### 5. Common Pitfalls & Error Recovery
* **`InFailedSqlTransaction: current transaction is aborted`**: Occurs if a previous query failed within a transaction block. In Python, call `conn.rollback()` before issuing any subsequent queries.
* **`UndefinedFunction`**: Ensure you compiled the required stored procedure in PostgreSQL or spelled the procedure name exactly as specified.
* **`ModuleNotFoundError`**: Verify you ran `pip install` in the active terminal environment.

---

## Ticket 0: Environment Setup & Database Health Check

Before building data visualization logic, verify your Python database driver and confirm that your connection to `sports_db` is active.

### Instructions:
1. Open `week14/lab_solutions.py`.
2. Inspect the pre-provided database connection helper `get_db_connection()`:
   * Target Host: `localhost`
   * Port: `5432`
   * Database Name: `sports_db`
   * User: `admin`
   * Password: `LeaguePassword2026`
3. Inspect `test_connection()`, which queries `current_database()`, `current_user`, and `version()`.
4. Run the pre-flight connection check from your terminal:
   ```bash
   python week14/lab_solutions.py
   ```
5. **Confirm Observable Result:** Verify that your terminal prints:
   ```text
   [SUCCESS] Connected to database: 'sports_db' as user: 'admin'
   ```

---

## Ticket 1: The Equipment Logistics Visualizer & SQL Injection Defense

The youth sports league equipment director needs an interactive tool to view total gear ordered across competitive divisions without typing raw SQL.

### Step 1: Implement Dynamic Filter Query
In `week14/lab_solutions.py`, complete the function `load_manifest_data(conn, selected_age_group)`:
* **Target View:** Query `vw_equipment_manifest`.
* **Columns to Select:** `age_group`, `gear_item`, `gear_size`, `total_quantity`.
* **Filtering:** Filter where `age_group` matches `selected_age_group`.
* **Sorting:** Order results by `gear_item ASC`, then `gear_size ASC`.
* **CRITICAL SECURITY REQUIREMENT:** You must implement protocol-level parameter separation using a `%s` placeholder and pass `selected_age_group` via `params=[selected_age_group]`. **Never use Python string concatenation or f-strings!**

**Verification Benchmark:**  
When testing with `selected_age_group = 'U10'`, your function should return exactly **28 rows** representing all 7 sizes across 4 equipment items (Cleats, Jersey, Shorts, Socks).

### Step 2: The Adversarial Probe (Testing SQL Injection Defense)
To prove that your parameterized query cannot be hijacked:
1. In `week14/lab_solutions.py`, run the standalone test block or pass the following adversarial string into `load_manifest_data`:
   ```text
   U10' OR '1'='1
   ```
2. Observe the resulting data table displayed in your terminal or Streamlit interface.
3. Record your findings in **Diagnostic Reflection 1**.

```
-- [DIAGNOSTIC REFLECTION 1]
-- 1. What records were displayed on your screen when
--    you submitted the test string "'U10' OR '1'='1'"? Why did the database engine treat this input
--    as a literal search value rather than evaluating the "OR '1'='1'" boolean logic?
-- 2. How does the PostgreSQL query engine differentiate between SQL command
--    syntax and literal user data when using parameter placeholders (%s)?
-- Answer:
-- 
```

---

## Ticket 2: Server-Side Stored Procedure Authoring & Invocation

The league warehouse has received an emergency shipment of **250 units of Cleats (Size: XL)**. The equipment director wants to click a single button on their dashboard to restock inventory, update warehouse stock, and log the transaction in the league audit trail.

Rather than relying on client-side calculation loops, you will implement this operational pipeline end-to-end:
1. You will author a compiled server-side **Stored Procedure** (`sp_restock_gear_inventory`) in `week14/lab_solutions.sql`.
2. You will write the **Python Driver** in `week14/lab_solutions.py` to invoke the procedure under transactional commit.
3. You will verify physical database state on disk using your preferred database tool and watch it power the live Streamlit dashboard!

---

### Part A: Author the Stored Procedure (`week14/lab_solutions.sql`)

In `week14/lab_solutions.sql`, author a PL/pgSQL stored procedure named **`sp_restock_gear_inventory`**:
* **Parameters:** It must accept three parameters: `p_gear_item VARCHAR`, `p_gear_size VARCHAR`, and `p_batch_quantity INT`.
* **Language:** `plpgsql`.
* **Input Validation Guard:** Check that the incoming batch quantity is strictly positive. If `p_batch_quantity <= 0`, immediately raise an exception stating:  
  `'Restock batch quantity must be strictly positive. Received: %', p_batch_quantity`
* **Physical Stock Mutation:** Update `equipment_inventory` by incrementing `stock_quantity` by `p_batch_quantity` and setting `last_restocked_at` to `CURRENT_TIMESTAMP` for the specified `p_gear_item` and `p_gear_size`.
* **Row Existence Guard:** Check the number of rows modified by the update (`GET DIAGNOSTICS ... = ROW_COUNT`). If zero rows were modified, raise an exception stating:  
  `'Item not found in inventory: % (Size: %)', p_gear_item, p_gear_size`
* **Audit Trail Recording:** Insert an audit record into `audit_logs` capturing:
  * `action`: `'RESTOCK: ' || p_gear_item || ' (' || p_gear_size || ') +' || p_batch_quantity`
  * `user_email`: `'operations@bethelyouthsports.org'`
  * `ip_address`: `'127.0.0.1'`
  * `log_timestamp`: `CURRENT_TIMESTAMP`

*(Tip: Review Section 2.B of `week14/CHEAT_SHEET.md` for the standard PL/pgSQL stored procedure blueprint).*

---

### Part B: Invoke the Procedure from Python (`week14/lab_solutions.py`)

In `week14/lab_solutions.py`, complete the function `restock_inventory_batch(conn, gear_item, gear_size, quantity)`:
* Open a cursor and execute a database procedure call: `CALL sp_restock_gear_inventory(%s, %s, %s);`.
* Pass the arguments `(gear_item, gear_size, quantity)` using parameter binding.
* Ensure the database transaction is committed (`conn.commit()`) so the updated stock is permanently written to disk.

---

### Part C: Direct Database Verification & Visual Dashboard

#### Step 1: Direct Database Verification Query
> **CRITICAL INSTRUCTION: Do NOT write this verification query inside Python!**  
> Run an "old fashioned" SQL query directly against PostgreSQL using your preferred database tool, SQL scratchpad, or query editor in Codespaces. This proves that your Python procedure call actually committed changes to physical disk on the database server, completely outside of Python runtime memory:

1. Run an SQL query directly against `equipment_inventory`:
   ```sql
   SELECT gear_item, gear_size, stock_quantity, last_restocked_at
   FROM equipment_inventory
   WHERE gear_item = 'Cleats' AND gear_size = 'XL';
   ```
2. **Confirm Observable Result:** Verify that `stock_quantity` on physical disk has increased by exactly 250 units (from `500` to `750`).
3. Run a second query directly against `audit_logs` to confirm that the server-side procedure recorded an audit trail:
   ```sql
   SELECT log_id, action, user_email, log_timestamp
   FROM audit_logs
   WHERE action LIKE 'RESTOCK: Cleats (XL)%'
   ORDER BY log_id DESC
   LIMIT 1;
   ```

#### Step 2: Visual Dashboard Verification (Optional Interactive Demo)
Now experience how executive web applications consume your compiled stored procedure:
1. In your terminal, run:
   ```bash
   streamlit run week14/app.py
   ```
2. Click **"Open in Browser"** (port `8501`).
3. Select `U10` in the division filter to view the equipment manifest allocation.
4. In the Restock panel, select `Cleats`, `XL`, enter `250`, and click **"🚀 Execute Restock Procedure (CALL)"**.
5. Observe the instant success banner and see the updated warehouse stock appear in the live dashboard!
6. Press `Ctrl + C` in the terminal when you are ready to shut down the Streamlit server.

---

### Diagnostic Reflection 2

In `week14/lab_solutions.py`, complete the written reflection prompts:

```
-- [DIAGNOSTIC REFLECTION 2]
-- 1. If an analyst had attempted this restock by pulling 250
--    individual records to Python and executing 250 separate update statements over a 10 ms
--    cloud network link, how much total network waiting time would occur? How many network
--    round trips occurred when calling sp_restock_gear_inventory?
-- 2. Why is executing restock logic inside a server-side Stored
--    Procedure safer during concurrent ticket purchases than running the math locally in Python?
-- Answer:
-- 
```

---

---

## 📋 Lab Submission Checklist
1. Completed stored procedure in `week14/lab_solutions.sql`.
2. Completed Python functions in `week14/lab_solutions.py`.
3. Completed written answers for Diagnostic Reflections 1 and 2 in the designated comment blocks of `week14/lab_solutions.py`.
4. Clean terminal run verifying that `python week14/lab_solutions.py` passes connection, filter, and procedure execution checks with zero errors.
