# backend/python/01-basic-server/main.py
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
async def read_root():
    return {"message": "Hello from Python Basic Server!"}

# To run: uvicorn 01-basic-server.main:app --reload --port 3003
