# database/sqlite/02-schema-init.py
import sqlite3
import os

DB_FILE = os.getenv("DB_FILE", "dev.db")

try:
    conn = sqlite3.connect(DB_FILE)
    cur = conn.cursor()

    cur.execute("""
        CREATE TABLE IF NOT EXISTS products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            price REAL NOT NULL,
            description TEXT
        );
    """)
    conn.commit()
    print(f"Table 'products' created or already exists in '{DB_FILE}'.")

    cur.close()
    conn.close()
except Exception as e:
    print(f"Error initializing schema: {e}")
