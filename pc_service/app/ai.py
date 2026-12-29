from __future__ import annotations

import json
import re
import urllib.error
import urllib.request

from .config import Settings
from .content_origin import VALID_CONTENT_ORIGINS
from .taxonomy import VALID_STATUSES, Taxonomy

AI_INTRO_MAX_CHARS = 1500
AI_METADATA_KEYS = (
    "subjects",
    "filename_tags",
    "series",
    "publisher",
    "language",
    "date",
    "page_count",
    "original_extension",
)


def _post_json(url: str, headers: dict[str, str], payload: dict, timeout: float) -> dict:
    data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method="POST")
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        body = resp.read()
    return json.loads(body.decode("utf-8"))


def build_ai_inputs(title: str, author: str, intro: str, metadata: dict | None, settings: Settings) -> dict:
    """Build the minimal book payload for optional AI classification.

    Never includes file paths, cover bytes, or full book text.
    """
    metadata = metadata or {}
    inputs: dict = {"title": title or "", "author": author or ""}
    if settings.ai_send_intro:
        trimmed = (intro or "").strip()
        if len(trimmed) > AI_INTRO_MAX_CHARS:
            trimmed = trimmed[:AI_INTRO_MAX_CHARS]
        inputs["intro"] = trimmed
    if settings.ai_send_metadata:
        meta_subset = {key: metadata[key] for key in AI_METADATA_KEYS if key in metadata and metadata[key] not in (None, "", [], {})}
        inputs["metadata"] = meta_subset
    return inputs


def classify_with_ai(
    title: str,
    author: str,
    intro: str,
    metadata: dict | None,
    taxonomy: Taxonomy,
    settings: Settings,
    transport=None,
) -> dict | None:
    """Optional OpenAI-compatible AI classifier. Returns None when disabled/failed."""
    if not settings.ai_configured():
        return None
    transport = transport or _post_json
    inputs = build_ai_inputs(title, author, intro, metadata, settings)
    category_paths = [node.path for node in taxonomy.nodes]
    system_prompt = (
        "你是中文图书分类助手。只能从给定分类路径中选一个最合适的分类，无法判断则选「未分类」。"
        "只输出 JSON 对象，格式为 "
        '{"category": "分类路径", "tags": ["标签"], "status": "unknown|serializing|completed"}。'
        "不要输出解释。"
    )
    user_prompt = json.dumps(
        {
            "taxonomy_categories": category_paths,
            "taxonomy_tags": taxonomy.tags,
            "book": inputs,
        },
        ensure_ascii=False,
    )
    payload = {
        "model": settings.ai_model,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
        "temperature": 0,
        "stream": False,
    }
    url = settings.ai_base_url.rstrip("/") + "/chat/completions"
    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {settings.ai_api_key}",
    }
    try:
        response = transport(url, headers, payload, settings.ai_timeout_seconds)
    except Exception:
        return None
    try:
        content = response["choices"][0]["message"]["content"]
    except (KeyError, IndexError, TypeError):
        return None
    if isinstance(content, list):
        # Some providers return structured content blocks.
        content = "".join(str(part.get("text", "")) for part in content if isinstance(part, dict))
    if not isinstance(content, str):
        return None
    text = content.strip()
    text = re.sub(r"^```(?:json)?\s*", "", text, flags=re.I)
    text = re.sub(r"\s*```$", "", text)
    m = re.search(r"\{.*\}", text, flags=re.S)
    if not m:
        return None
    try:
        parsed = json.loads(m.group(0))
    except json.JSONDecodeError:
        return None
    category = taxonomy.resolve_category(parsed.get("category"))
    if not category:
        return None
    tags_raw = parsed.get("tags", [])
    tags: list[str] = []
    if isinstance(tags_raw, list):
        for tag in tags_raw[:12]:
            if isinstance(tag, str):
                cleaned = tag.strip()
                if cleaned and len(cleaned) <= 24:
                    tags.append(cleaned)
    status = parsed.get("status")
    if status not in VALID_STATUSES:
        status = None
    return {"category": category, "tags": tags, "status": status}


ORIGIN_AI_INTRO_MAX_CHARS = 300


def build_origin_ai_inputs(
    title: str,
    author: str,
    intro: str,
    metadata: dict | None,
    settings: Settings,
    *,
    fmt: str = "",
    word_count: int = 0,
    category: str = "",
    filename_tags: list[str] | None = None,
) -> dict:
    """Build the compact metadata-only payload for content-origin classification."""
    metadata = metadata or {}
    inputs: dict = {"title": title or "", "author": author or ""}
    if settings.ai_send_intro:
        trimmed = (intro or "").strip()
        if len(trimmed) > ORIGIN_AI_INTRO_MAX_CHARS:
            trimmed = trimmed[:ORIGIN_AI_INTRO_MAX_CHARS]
        if trimmed:
            inputs["intro"] = trimmed
    if settings.ai_send_metadata:
        meta_subset = {
            key: metadata[key]
            for key in AI_METADATA_KEYS
            if key in metadata and metadata[key] not in (None, "", [], {})
        }
        if meta_subset:
            inputs["metadata"] = meta_subset
        if fmt:
            inputs["format"] = str(fmt).lower()
        if int(word_count or 0) > 0:
            inputs["word_count"] = int(word_count)
        if category:
            inputs["category"] = category
        if filename_tags:
            inputs["filename_tags"] = list(filename_tags)[:12]
    return inputs


def classify_origin_with_ai(
    title: str,
    author: str,
    intro: str,
    metadata: dict | None,
    settings: Settings,
    *,
    fmt: str = "",
    word_count: int = 0,
    category: str = "",
    filename_tags: list[str] | None = None,
    transport=None,
    inputs: dict | None = None,
) -> str | None:
    """Optional OpenAI-compatible origin classifier. Never sends full text or paths."""
    if not settings.ai_configured():
        return None
    transport = transport or _post_json
    if inputs is None:
        inputs = build_origin_ai_inputs(
            title,
            author,
            intro,
            metadata,
            settings,
            fmt=fmt,
            word_count=word_count,
            category=category,
            filename_tags=filename_tags,
        )
    system_prompt = (
        "你是中文书库分类助手。根据书目元数据判断作品是网络小说（web_novel）还是非网络小说"
        "（non_web_novel，例如出版书、经典名著、翻译作品、非虚构读物），无法判断则选 unknown。"
        '只输出严格 JSON：{"content_origin": "web_novel|non_web_novel|unknown"}，不要输出其他文字。'
    )
    payload = {
        "model": settings.ai_model,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": json.dumps({"book": inputs}, ensure_ascii=False)},
        ],
        "temperature": 0,
        "stream": False,
    }
    url = settings.ai_base_url.rstrip("/") + "/chat/completions"
    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {settings.ai_api_key}",
    }
    try:
        response = transport(url, headers, payload, settings.ai_timeout_seconds)
    except Exception:
        return None
    try:
        content = response["choices"][0]["message"]["content"]
    except (KeyError, IndexError, TypeError):
        return None
    if isinstance(content, list):
        content = "".join(str(part.get("text", "")) for part in content if isinstance(part, dict))
    if not isinstance(content, str):
        return None
    text = content.strip()
    text = re.sub(r"^```(?:json)?\s*", "", text, flags=re.I)
    text = re.sub(r"\s*```$", "", text)
    m = re.search(r"\{.*\}", text, flags=re.S)
    if not m:
        return None
    try:
        parsed = json.loads(m.group(0))
    except json.JSONDecodeError:
        return None
    if not isinstance(parsed, dict):
        return None
    origin = parsed.get("content_origin")
    if origin not in VALID_CONTENT_ORIGINS:
        return None
    return str(origin)
