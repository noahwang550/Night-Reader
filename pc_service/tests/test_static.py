from __future__ import annotations

from fastapi.testclient import TestClient


def test_static_ui_served_offline(app_client: TestClient):
    root = app_client.get("/")
    assert root.status_code == 200
    assert "夜读" in root.text
    assert "core.js" in root.text
    # No external script/style/CDN dependencies: the UI must run offline on a LAN PC.
    import re
    assert re.search(r'(?:src|href)=["\']https?://', root.text) is None
    assert "cdn." not in root.text.lower()
    for path in ("/static/core.js", "/static/detail.js", "/static/views.js", "/static/init.js", "/static/styles.css"):
        resp = app_client.get(path)
        assert resp.status_code == 200, path
        assert len(resp.content) > 200, path
    assert app_client.get("/favicon.ico").status_code in (200, 204)
    health = app_client.get("/api/health")
    assert health.status_code == 200
    assert health.json()["status"] == "ok"
