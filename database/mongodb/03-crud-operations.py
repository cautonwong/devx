# database/mongodb/03-crud-operations.py
from pymongo import MongoClient
from pymongo.errors import ConnectionFailure, DuplicateKeyError
import os

MONGO_HOST = os.getenv("MONGO_HOST", "mongodb")
MONGO_PORT = int(os.getenv("MONGO_PORT", "27017"))
MONGO_USER = os.getenv("MONGO_USER", "devuser")
MONGO_PASSWORD = os.getenv("MONGO_PASSWORD", "devpassword")
MONGO_DB = os.getenv("MONGO_DB", "devdb")

def get_db_collection():
    client = MongoClient(
        host=MONGO_HOST,
        port=MONGO_PORT,
        username=MONGO_USER,
        password=MONGO_PASSWORD,
        authSource=MONGO_DB
    )
    db = client[MONGO_DB]
    return db.products, client

def create_product(name, price, description):
    products_collection, client = get_db_collection()
    try:
        product = {"name": name, "price": price, "description": description}
        result = products_collection.insert_one(product)
        print(f"Created product with ID: {result.inserted_id}")
        return result.inserted_id
    except DuplicateKeyError:
        print(f"Error: Product with name '{name}' already exists.")
        return None
    except Exception as e:
        print(f"Error creating product: {e}")
        return None
    finally:
        client.close()

def read_products():
    products_collection, client = get_db_collection()
    print("\n--- All Products ---")
    for product in products_collection.find():
        print(f"ID: {product.get('_id')}, Name: {product.get('name')}, Price: {product.get('price')}, Desc: {product.get('description')}")
    client.close()

def update_product(name, new_price):
    products_collection, client = get_db_collection()
    try:
        result = products_collection.update_one(
            {"name": name},
            {"$set": {"price": new_price}}
        )
        if result.matched_count > 0:
            print(f"\nUpdated product '{name}' with new price {new_price}. Matched: {result.matched_count}, Modified: {result.modified_count}")
        else:
            print(f"\nProduct '{name}' not found for update.")
    except Exception as e:
        print(f"Error updating product: {e}")
    finally:
        client.close()

def delete_product(name):
    products_collection, client = get_db_collection()
    try:
        result = products_collection.delete_one({"name": name})
        if result.deleted_count > 0:
            print(f"\nDeleted product '{name}'. Deleted: {result.deleted_count}")
        else:
            print(f"\nProduct '{name}' not found for deletion.")
    except Exception as e:
        print(f"Error deleting product: {e}")
    finally:
        client.close()

if __name__ == "__main__":
    # Ensure collection is initialized
    print("Ensuring collection is initialized...")
    os.system("python 02-collection-init.py")

    # Create
    create_product("Laptop Pro", 1500.00, "High-performance laptop")
    create_product("External SSD", 120.50, "Fast external storage")
    create_product("Laptop Pro", 1600.00, "Attempt to create duplicate") # This should fail due to unique index

    # Read
    read_products()

    # Update
    update_product("Laptop Pro", 1450.00)
    read_products()

    # Delete
    delete_product("External SSD")
    read_products()
