# Week 14: Pulling the Lab Template & Environment Setup

Welcome to Week 14! This week we transition from command-line queries to building an interactive executive **Operations Dashboard** using **Python, Pandas, and Streamlit**, authoring compiled server-side **Stored Procedures** in PL/pgSQL, defending against SQL injection attacks, and observing physical database state changes on disk.

Before beginning today's lab, pull the latest files from the class template repository, run the Week 14 transition script to initialize your warehouse inventory tables, and verify your Python environment.

---

## Step 1: Open Your Codespace
1. Navigate to your personal private repository on GitHub (e.g., `github.com/your-username/COS313_labs`).
2. Click the green **"<> Code"** button, select the **Codespaces** tab, and open your existing Codespace. Wait for it to boot up.
3. Open the Terminal window at the bottom of VS Code (`Ctrl + \`` or `Ctrl + ~` / **Terminal -> New Terminal**).

---

## Step 2: Fetch the Week 14 Files
Pull the newly published Week 14 lab files down into your workspace. Run this command:
```bash
git pull template main --no-rebase --allow-unrelated-histories --no-edit
```
> **What this does:** This safely merges the instructor's template updates into your personal workspace without overwriting your prior work. You should now see a brand new `week14/` folder containing:
> - `lab_solutions.sql`: Server-side Stored Procedure starter file (`sp_restock_gear_inventory`).
> - `lab_solutions.py`: Python data pipeline, parameterized queries, and procedure driver.
> - `app.py`: Interactive Streamlit web dashboard application.
> - `week14_transition.sql`: Database transition script initializing warehouse inventory tables and views.
> - `CHEAT_SHEET.md`: Official reference guide (Data Dictionary, PL/pgSQL syntax, Python/Pandas, Streamlit, CLI matrix).
> *(Note: Detailed lab/homework instructions and rubrics are posted on Moodle; homework starter files will be released separately after lab completion).*

---

## Step 3: Run the Database Transition Script
> 🚨 **CRITICAL STEP:**  
> Running this script ensures your `audit_logs` table exists, creates the physical warehouse shelf table `equipment_inventory` (seeded with 500 baseline units per item), establishes the operational deficit view `vw_inventory_status`, and clears any test logs.

Run this command in your terminal to initialize your database:
```bash
psql -U admin -d sports_db -f week14/week14_transition.sql
```

### Verify it worked!
Run this quick check in your terminal:
```bash
psql -U admin -d sports_db -c "SELECT COUNT(*) AS total_items FROM equipment_inventory;"
```
*(If you see `28` print out on the screen, your database is 100% initialized for Week 14!)*

---

## Step 4: Verify or Install Python Environment
If you are working in an existing Codespace that was created before Python was added to the base image, run our automated setup script to provision Python, pip, and all required libraries:
```bash
bash .devcontainer/setup_db.sh
```
*(If your container was freshly rebuilt or already has Python installed, simply verify your libraries with `pip install streamlit psycopg2-binary pandas`)*.

### Verify Python is ready:
Run this quick check in your terminal:
```bash
python -c "import psycopg2, pandas, streamlit; print('Python data stack ready')"
```


---

## Step 5: Ready for the Lab!
You are now ready to begin:
1. **Lab Guide:** Follow the tickets and diagnostic prompts in your assignment handout on Moodle.
2. **SQL Authoring:** Author your stored procedure in `week14/lab_solutions.sql`.
3. **Python Development:** Implement your data functions and reflection answers in `week14/lab_solutions.py`.
4. **Standalone Testing:** Test your code at any time without running the web server:
   ```bash
   python week14/lab_solutions.py
   ```
5. **Interactive Web Dashboard:** Launch the live browser dashboard:
   ```bash
   streamlit run week14/app.py
   ```
   *(Codespaces will display a popup on port `8501`; click **"Open in Browser"**).*
6. **Syntax Reference:** Keep `week14/CHEAT_SHEET.md` open alongside your code for data schemas and PL/pgSQL syntax blueprints.

---

## Step 6: Generating Output for Submission

When you have completed your tickets and reflection answers, generate your final submission output log from your terminal:

```bash
python week14/lab_solutions.py > week14/lab_output.txt
```

Verify the contents with `cat week14/lab_output.txt` to confirm that all checks passed with zero errors.

Submit the following files to Moodle:
- `week14/lab_solutions.sql`
- `week14/lab_solutions.py`
- `week14/lab_output.txt`

