from fastapi.testclient import TestClient
from backend.python.01-basic-server.main import app

client = TestClient(app)

def test_read_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "Hello from Python!"}