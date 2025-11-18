# backend/python/03-full-api/main.py
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List, Optional

app = FastAPI()

class Product(BaseModel):
    id: Optional[int] = None
    name: str
    price: float
    description: Optional[str] = None

# In-memory "database"
products_db = [
    {"id": 1, "name": "Laptop", "price": 1200.0, "description": "Powerful laptop"},
    {"id": 2, "name": "Mouse", "price": 25.0, "description": "Wireless mouse"},
    {"id": 3, "name": "Keyboard", "price": 75.0, "description": "Mechanical keyboard"},
]
next_id = 4

@app.get("/")
async def read_root():
    return {"message": "Hello from Python Full API!"}

@app.get("/products", response_model=List[Product])
async def get_products():
    return products_db

@app.get("/products/{product_id}", response_model=Product)
async def get_product(product_id: int):
    for product in products_db:
        if product["id"] == product_id:
            return product
    raise HTTPException(status_code=404, detail="Product not found")

@app.post("/products", response_model=Product, status_code=201)
async def create_product(product: Product):
    global next_id
    new_product = product.dict()
    new_product["id"] = next_id
    products_db.append(new_product)
    next_id += 1
    return new_product

@app.put("/products/{product_id}", response_model=Product)
async def update_product(product_id: int, product: Product):
    for idx, p in enumerate(products_db):
        if p["id"] == product_id:
            updated_product = product.dict(exclude_unset=True)
            products_db[idx] = {**p, **updated_product, "id": product_id}
            return products_db[idx]
    raise HTTPException(status_code=404, detail="Product not found")

@app.delete("/products/{product_id}", status_code=204)
async def delete_product(product_id: int):
    global products_db
    initial_len = len(products_db)
    products_db = [p for p in products_db if p["id"] != product_id]
    if len(products_db) == initial_len:
        raise HTTPException(status_code=404, detail="Product not found")
    return

# To run: uvicorn 03-full-api.main:app --reload --port 3005
