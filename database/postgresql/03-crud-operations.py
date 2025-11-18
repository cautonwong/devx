# database/postgresql/03-crud-operations.py
import psycopg2
import os

DB_HOST = os.getenv("DB_HOST", "postgresql")
DB_NAME = os.getenv("DB_NAME", "devdb")
DB_USER = os.getenv("DB_USER", "devuser")
DB_PASSWORD = os.getenv("DB_PASSWORD", "devpassword")
DB_PORT = os.getenv("DB_PORT", "5432")

def get_conn():
    return psycopg2.connect(
        host=DB_HOST,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD,
        port=DB_PORT
    )

def create_product(name, price, description):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        "INSERT INTO products (name, price, description) VALUES (%s, %s, %s) RETURNING id;",
        (name, price, description)
    )
    product_id = cur.fetchone()[0]
    conn.commit()
    cur.close()
    conn.close()
    print(f"Created product with ID: {product_id}")
    return product_id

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
        "UPDATE products SET price = %s WHERE id = %s;",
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
        "DELETE FROM products WHERE id = %s;",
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

    # Read
    read_products()

    # Update
    update_product(p1_id, 1450.00)
    read_products()

    # Delete
    delete_product(p2_id)
    read_products()
