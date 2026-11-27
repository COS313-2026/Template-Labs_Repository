# ==============================================================================
# COS313: Week 14 Streamlit Operations Dashboard
# Run command: streamlit run app.py
# ==============================================================================

import sys
import os
import streamlit as st
import pandas as pd
import warnings
warnings.filterwarnings("ignore", message=".*pandas only supports SQLAlchemy connectable.*")


# Ensure week14 directory is on sys.path regardless of execution CWD
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from lab_solutions import (
    get_db_connection,
    load_manifest_data,
    restock_inventory_batch,
    verify_inventory_stock
)

st.set_page_config(
    page_title="League Operations Dashboard",
    page_icon="⚽",
    layout="wide"
)

# Header
st.title("⚽ Youth Sports Equipment Operations Dashboard")
st.markdown("Real-time equipment allocation, deficit tracking, and server-side inventory replenishment.")

# Establish DB connection
try:
    conn = get_db_connection()
except Exception as e:
    st.error(f"Failed to connect to database: {e}")
    st.stop()

# Layout: Two columns for filters and controls
col1, col2 = st.columns([1, 2])

with col1:
    st.subheader("📋 Division Filter")
    selected_age = st.selectbox(
        "Select Age Group Division:",
        options=["U10", "U12", "U14", "U10' OR '1'='1"],
        help="Select a division to filter the manifest, or select the SQLi probe string to test parameterization."
    )

with col2:
    st.subheader("📦 Server-Side Restock Action")
    restock_col1, restock_col2, restock_col3 = st.columns(3)
    with restock_col1:
        restock_item = st.selectbox("Gear Item:", ["Cleats", "Jersey", "Shorts", "Socks"])
    with restock_col2:
        restock_size = st.selectbox("Size:", ["XL", "L", "M", "S", "YL", "YM", "YS"])
    with restock_col3:
        restock_qty = st.number_input("Batch Quantity:", min_value=50, max_value=1000, value=250, step=50)

    if st.button("🚀 Execute Restock Procedure (CALL)", use_container_width=True):
        try:
            restock_inventory_batch(conn, restock_item, restock_size, int(restock_qty))
            st.success(f"Successfully restocked {restock_qty} units of {restock_item} ({restock_size}) via Stored Procedure!")
            st.rerun()
        except Exception as e:
            st.error(f"Procedure execution failed: {e}")

st.divider()

# Load manifest data via student's function
df_manifest = load_manifest_data(conn, selected_age)

# Top Metrics Row
metric_col1, metric_col2, metric_col3 = st.columns(3)

if df_manifest is not None and not df_manifest.empty:
    total_units = df_manifest["total_quantity"].sum()
    unique_items = df_manifest["gear_item"].nunique()
    metric_col1.metric("Selected Division", selected_age)
    metric_col2.metric("Total Units Ordered", f"{total_units:,}")
    metric_col3.metric("Distinct Gear Categories", unique_items)
else:
    metric_col1.metric("Selected Division", selected_age)
    metric_col2.metric("Total Units Ordered", "0")
    metric_col3.metric("Result Status", "0 Rows Returned")

# Display Main Tables
st.subheader(f"📊 Equipment Manifest Allocation: {selected_age}")
if df_manifest is not None and not df_manifest.empty:
    st.dataframe(df_manifest, use_container_width=True)
else:
    st.info("No matching records found for the selected division filter.")

st.divider()

# Inventory Status Section
st.subheader("🏢 Current Physical Warehouse Stock (`vw_inventory_status`)")
try:
    df_inventory = pd.read_sql("SELECT gear_item, gear_size, stock_quantity, total_ordered, inventory_balance, stock_status, last_restocked_at FROM vw_inventory_status ORDER BY gear_item, gear_size;", conn)
    st.dataframe(df_inventory, use_container_width=True)
except Exception as e:
    st.warning(f"Could not load warehouse stock view: {e}")
