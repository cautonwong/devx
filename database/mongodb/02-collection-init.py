# database/mongodb/02-collection-init.py
from pymongo import MongoClient
from pymongo.errors import ConnectionFailure
import os

MONGO_HOST = os.getenv("MONGO_HOST", "mongodb")
MONGO_PORT = int(os.getenv("MONGO_PORT", "27017"))
MONGO_USER = os.getenv("MONGO_USER", "devuser")
MONGO_PASSWORD = os.getenv("MONGO_PASSWORD", "devpassword")
MONGO_DB = os.getenv("MONGO_DB", "devdb")

try:
    client = MongoClient(
        host=MONGO_HOST,
        port=MONGO_PORT,
        username=MONGO_USER,
        password=MONGO_PASSWORD,
        authSource=MONGO_DB
    )
    db = client[MONGO_DB]

    # Drop the collection if it exists to ensure a clean state for examples
    if "products" in db.list_collection_names():
        db.products.drop()
        print("Dropped existing 'products' collection.")

    # Create a unique index on product name (optional, but good practice)
    db.products.create_index("name", unique=True)
    print("Collection 'products' initialized with unique index on 'name'.")

    client.close()
except ConnectionFailure as e:
    print(f"Error connecting to MongoDB: {e}")
except Exception as e:
    print(f"An unexpected error occurred: {e}")
