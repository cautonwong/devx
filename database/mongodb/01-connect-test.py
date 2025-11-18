# database/mongodb/01-connect-test.py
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
        authSource=MONGO_DB # Authenticate against the devdb
    )
    # The ismaster command is cheap and does not require auth.
    client.admin.command('ismaster')
    print(f"Successfully connected to MongoDB! Version: {client.server_info()['version']}")
    client.close()
except ConnectionFailure as e:
    print(f"Error connecting to MongoDB: {e}")
except Exception as e:
    print(f"An unexpected error occurred: {e}")
