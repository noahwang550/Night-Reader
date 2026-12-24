from __future__ import annotations

import json
from pathlib import Path

from app.ai import build_ai_inputs, classify_with_ai
from app.config import Settings
from app.taxonomy import Taxonomy

REPO_ROOT = Path(__file__).resolve().parents[2]
TAXONOMY_PATH = REPO_ROOT / "shared" / "taxonomy" / "book_taxonomy.json"


def _taxonomy() -> Taxonomy:
    return Taxonomy.load(TAXONOMY_PATH)


def test_canonical_taxonomy_file_is_valid_and_detailed():
    data = json.loads(TAXONOMY_PATH.read_text(encoding="utf-8"))
    assert data["version"] >= 1
    assert isinstance(data["categories"], list) and data["categories"]
    assert isinstance(data["tags"], list) and len(data["tags"]) >= 20
    required_tops = {
        "玄幻", "仙侠", "都市", "历史", "科幻", "悬疑", "言情",
        "游戏", "体育", "军事", "诸天无限", "轻小说",
    }
    tops = {c["name"] for c in data["categories"]}
    assert required_tops <= tops
    # Every top-level category has at least two child categories, and some have a third level.
    assert all(len(c.get("children", [])) >= 2 for c in data["categories"])
    assert any(len(grand.get("children", [])) > 0 for c in data["categories"] for grand in c.get("children", []))

    tax = _taxonomy()
    assert tax.validate() == []
    assert len(tax.valid_paths) > 80
    assert all(len(node.path.split("/")) >= 2 for node in tax.nodes) is False
    assert "玄幻/东方玄幻" in tax.valid_paths
    assert tax.resolve_category("东方玄幻") == "玄幻/东方玄幻"
    assert tax.resolve_category("玄幻") == "玄幻"
    assert tax.resolve_category("不存在的分类") is None


def test_category_and_rule_ids_are_unique():
    data = json.loads(TAXONOMY_PATH.read_text(encoding="utf-8"))
    ids: list[str] = []
    named: dict[str, str] = {}

    def walk(nodes: list[dict]) -> None:
        for node in nodes:
            ids.append(node["id"])
            named[node["name"]] = node["id"]
            walk(node.get("children", []))

    walk(data["categories"])
    assert len(ids) == len(set(ids)), "duplicate category id in canonical taxonomy"
    assert named["日轻"] == "qingxiaoshuo-riqing"
    assert named["校园日常"] == "qingxiaoshuo-xiaoyuan"
    rule_ids = [rule["id"] for rule in data["rules"]]
    assert len(rule_ids) == len(set(rule_ids)), "duplicate rule id in canonical taxonomy"
    tax = _taxonomy()
    assert tax.validate() == []


def test_keyword_classification_and_tags():
    tax = _taxonomy()
    result = tax.classify("斗破苍穹", "天蚕土豆", "少年萧炎一路升级", [], [])
    assert result.category == "玄幻/东方玄幻"
    assert result.category_source == "rules"
    assert "升级流" in result.tags

    result = tax.classify("我在末世囤货", "", "丧尸末日", [], [])
    assert result.category == "科幻/科幻末世"
    assert {"末世", "囤货"} <= set(result.tags)

    result = tax.classify("全职高手", "", "职业选手电竞夺冠", [], [])
    assert result.category == "游戏/电子竞技"

    result = tax.classify("完全无关的标题XYZ", "", "没有关键词", [], [])
    assert result.category == "未分类"
    assert result.category_source == "default"


def test_metadata_subjects_influence_category():
    tax = _taxonomy()
    result = tax.classify("无名之书", "", "", ["东方玄幻"], [])
    assert result.category == "玄幻/东方玄幻"
    result = tax.classify("无名之书", "", "", ["悬疑推理"], [])
    assert result.category == "悬疑/悬疑推理"
    assert "悬疑推理" in result.tags


def test_status_detection_handles_negation():
    tax = _taxonomy()
    assert tax.detect_book_status(["未完结"]) == "serializing"
    assert tax.detect_book_status(["连载中"]) == "serializing"
    assert tax.detect_book_status(["已完结"]) == "completed"
    assert tax.detect_book_status(["完本"]) == "completed"
    assert tax.detect_book_status(["随便的名字"]) == "unknown"
    # Earlier (more authoritative) hint wins.
    assert tax.detect_book_status(["completed", "连载中"]) == "completed"


def test_ai_disabled_by_default_makes_no_request():
    tax = _taxonomy()
    settings = Settings(data_dir=Path("."), ai_enabled=False, ai_base_url="http://ai.local/v1", ai_api_key="k", ai_model="m")
    calls = []

    def transport(*args, **kwargs):
        calls.append((args, kwargs))
        raise AssertionError("must not be called")

    assert classify_with_ai("书名", "作者", "简介", {}, tax, settings, transport=transport) is None
    assert calls == []

    # Enabled but incomplete configuration -> still disabled.
    settings2 = Settings(data_dir=Path("."), ai_enabled=True, ai_base_url="", ai_api_key="", ai_model="")
    assert classify_with_ai("书名", "作者", "简介", {}, tax, settings2, transport=transport) is None
    assert calls == []


def test_ai_payload_contains_only_metadata_not_full_text():
    tax = _taxonomy()
    settings = Settings(
        data_dir=Path("."),
        ai_enabled=True,
        ai_base_url="http://ai.local/v1",
        ai_api_key="secret-key",
        ai_model="test-model",
        ai_send_intro=True,
        ai_send_metadata=True,
    )
    full_text = "这是一整本小说的正文内容，绝对不应该被发送出去。" * 100
    metadata = {
        "subjects": ["玄幻"],
        "tags": ["系统"],
        "series": "系列",
        "status_hints": ["连载中"],
        "full_text": full_text,
        "body": full_text,
    }
    inputs = build_ai_inputs("测试书名", "测试作者", "一段简介", metadata, settings)
    serialized = json.dumps(inputs, ensure_ascii=False)
    assert "测试书名" in serialized and "测试作者" in serialized and "一段简介" in serialized
    assert full_text not in serialized
    assert "full_text" not in inputs and "body" not in inputs
    assert set(inputs) <= {"title", "author", "intro", "metadata"}
    assert "书库文件路径" not in serialized

    captured = {}

    def transport(url, headers, payload, timeout):
        captured["url"] = url
        captured["headers"] = headers
        captured["payload"] = payload
        content = json.dumps({"category": "玄幻/东方玄幻", "tags": ["AI标签"], "status": "serializing"}, ensure_ascii=False)
        return {"choices": [{"message": {"content": "```json\n" + content + "\n```"}}]}

    result = classify_with_ai("测试书名", "测试作者", "一段简介", metadata, tax, settings, transport=transport)
    assert result == {"category": "玄幻/东方玄幻", "tags": ["AI标签"], "status": "serializing"}
    assert captured["url"] == "http://ai.local/v1/chat/completions"
    assert captured["headers"]["Authorization"] == "Bearer secret-key"
    sent = json.dumps(captured["payload"], ensure_ascii=False)
    assert full_text not in sent
    assert "测试书名" in sent


def test_ai_invalid_category_rejected():
    tax = _taxonomy()
    settings = Settings(
        data_dir=Path("."),
        ai_enabled=True,
        ai_base_url="http://ai.local/v1",
        ai_api_key="k",
        ai_model="m",
    )

    def transport(url, headers, payload, timeout):
        return {"choices": [{"message": {"content": '{"category": "胡说八道", "tags": []}'}}]}

    assert classify_with_ai("书名", "作者", "", {}, tax, settings, transport=transport) is None
