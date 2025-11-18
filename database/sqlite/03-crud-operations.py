# database/sqlite/03-crud-operations.py
import sqlite3
import os

DB_FILE = os.getenv("DB_FILE", "dev.db")

def get_conn():
    return sqlite3.connect(DB_FILE)

def create_product(name, price, description):
    conn = get_conn()
    cur = conn.cursor()
    try:
        cur.execute(
            "INSERT INTO products (name, price, description) VALUES (?, ?, ?);",
            (name, price, description)
        )
        product_id = cur.lastrowid
        conn.commit()
        print(f"Created product with ID: {product_id}")
        return product_id
    except sqlite3.IntegrityError:
        print(f"Error: Product with name '{name}' already exists.")
        return None
    except Exception as e:
        print(f"Error creating product: {e}")
        return None
    finally:
        cur.close()
        conn.close()

def read_products():
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("SELECT id, name, price, description FROM products;")
    products = cur.fetchall()
    cur.close()
    conn.close()
    print("\n--- All Products ---")
    for p in products:
        print(f"ID: {p[0]}, Name: {p[1]}, Price: {p[2]}, Desc: {p[3]}")
    return products

def update_product(product_id, new_price):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        "UPDATE products SET price = ? WHERE id = ?;",
        (new_price, product_id)
    )
    conn.commit()
    cur.close()
    conn.close()
    print(f"\nUpdated product ID {product_id} with new price {new_price}")

def delete_product(product_id):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        "DELETE FROM products WHERE id = ?;",
        (product_id,)
    )
    conn.commit()
    cur.close()
    conn.close()
    print(f"\nDeleted product with ID: {product_id}")

if __name__ == "__main__":
    # Ensure schema is initialized
    print("Ensuring schema is initialized...")
    os.system("python 02-schema-init.py")

    # Create
    p1_id = create_product("Laptop Pro", 1500.00, "High-performance laptop")
    p2_id = create_product("External SSD", 120.50, "Fast external storage")
    create_product("Laptop Pro", 1600.00, "Attempt to create duplicate") # This should fail due to unique name

    # Read
    read_products()

    # Update
    if p1_id:
        update_product(p1_id, 1450.00)
    read_products()

    # Delete
    if p2_id:
        delete_product(p2_id)
    read_products()
