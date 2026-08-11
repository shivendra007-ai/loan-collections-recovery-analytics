import mysql.connector
import pandas as pd
import os

# -----------------------------
# MySQL connection
# -----------------------------
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="YOUR_MYSQL_PASSWORD",
    database="loan_collections"
)

cursor = conn.cursor()

# Location of CSV files
DATA_DIR = "data"


def import_csv(filename, table, columns):
    path = os.path.join(DATA_DIR, filename)

    print(f"\nImporting {filename}...")

    df = pd.read_csv(path)

    print(f"Rows found: {len(df)}")

    placeholders = ", ".join(["%s"] * len(columns))
    column_names = ", ".join(columns)

    query = f"""
        INSERT INTO {table} ({column_names})
        VALUES ({placeholders})
    """

    data = []

    for _, row in df.iterrows():
        values = []

        for col in columns:
            value = row[col]

            if pd.isna(value):
                value = None

            values.append(value)

        data.append(tuple(values))

    cursor.executemany(query, data)
    conn.commit()

    print(f"Imported {len(data)} rows into {table}")


# ---------------------------------
# IMPORTANT: import in this order
# because of foreign keys
# ---------------------------------

import_csv(
    "customers.csv",
    "customers",
    [
        "customer_id",
        "age",
        "city",
        "region",
        "monthly_income",
        "risk_category"
    ]
)

import_csv(
    "agents.csv",
    "agents",
    [
        "agent_id",
        "agent_name",
        "region",
        "experience_level"
    ]
)

import_csv(
    "loans.csv",
    "loans",
    [
        "loan_id",
        "customer_id",
        "loan_date",
        "loan_amount",
        "interest_rate",
        "tenure_months",
        "risk_category"
    ]
)

import_csv(
    "emi_schedule.csv",
    "emi_schedule",
    [
        "emi_id",
        "loan_id",
        "due_date",
        "emi_amount"
    ]
)

import_csv(
    "payments.csv",
    "payments",
    [
        "payment_id",
        "emi_id",
        "loan_id",
        "payment_date",
        "amount_paid",
        "payment_method"
    ]
)

import_csv(
    "collection_attempts.csv",
    "collection_attempts",
    [
        "attempt_id",
        "loan_id",
        "emi_id",
        "agent_id",
        "attempt_date",
        "outcome"
    ]
)

cursor.close()
conn.close()

print("\n==============================")
print("ALL DATA IMPORTED SUCCESSFULLY")
print("==============================")