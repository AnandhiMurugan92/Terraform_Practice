from app import app


def test_home_endpoint():
    client = app.test_client()

    response = client.get("/")

    assert response.status_code == 200
    assert b"Python Application Deployment Successful" in response.data


def test_health_endpoint():
    client = app.test_client()

    response = client.get("/health")
    response_data = response.get_json()

    assert response.status_code == 200
    assert response_data["status"] == "UP"