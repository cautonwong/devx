# database/sqlite/01-connect-test.py
import sqlite3
import os

DB_FILE = os.getenv("DB_FILE", "dev.db")

try:
    conn = sqlite3.connect(DB_FILE)
    cur = conn.cursor()
    cur.execute("SELECT sqlite_version();")
    db_version = cur.fetchone()
    print(f"Successfully connected to SQLite database '{DB_FILE}'! Version: {db_version[0]}")
    cur.close()
    conn.close()
except Exception as e:
    print(f"Error connecting to SQLite: {e}")
