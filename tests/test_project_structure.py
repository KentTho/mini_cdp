from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health_check():
    """
    Test the health check endpoint to verify project structure.
    """
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {
        "project": "mini-cdp-retail-fnb",
        "status": "structure_initialized",
        "version": "0.1.0"
    }

def test_project_folders_exist():
    """
    Placeholder for structural verification.
    """
    import os
    folders = [
        "app", "docs", "sql", "tests", "alembic", "postman"
    ]
    for folder in folders:
        assert os.path.exists(os.path.join(os.getcwd(), "mini-cdp-retail-fnb", folder))
