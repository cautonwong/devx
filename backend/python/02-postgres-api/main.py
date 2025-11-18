# backend/python/02-postgres-api/main.py
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import psycopg2
import os

app = FastAPI()

# Database connection details
DB_HOST = os.getenv("DB_HOST", "postgresql")
DB_NAME = os.getenv("DB_NAME", "devdb")
DB_USER = os.getenv("DB_USER", "devuser")
DB_PASSWORD = os.getenv("DB_PASSWORD", "devpassword")
DB_PORT = os.getenv("DB_PORT", "5432")

# Pydantic models for request/response
class UserCreate(BaseModel):
    name: str
    email: str

class User(BaseModel):
    id: int
    name: str
    email: str

def get_db_connection():
    conn = psycopg2.connect(
        host=DB_HOST,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD,
        port=DB_PORT
    )
    return conn



@app.get("/")
async def read_root():
    return {"message": "Hello from Python PostgreSQL API!"}

@app.get("/users", response_model=list[User])
async def get_users():
    conn = None
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("SELECT id, name, email FROM users")
        users = cur.fetchall()
        return [{"id": u[0], "name": u[1], "email": u[2]} for u in users]
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching users: {e}")
    finally:
        if conn:
            conn.close()

@app.post("/users", response_model=User)
async def create_user(user: UserCreate):
    conn = None
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO users (name, email) VALUES (%s, %s) RETURNING id, name, email",
            (user.name, user.email)
        )
        new_user = cur.fetchone()
        conn.commit()
        return {"id": new_user[0], "name": new_user[1], "email": new_user[2]}
    except psycopg2.errors.UniqueViolation:
        raise HTTPException(status_code=400, detail="User with this email already exists")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error creating user: {e}")
    finally:
        if conn:
            conn.close()

# To run: uvicorn 02-postgres-api.main:app --reload --port 3004
