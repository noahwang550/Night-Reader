from __future__ import annotations

import html

from .transfer import build_deep_link, _tags_list


def _human_size(size: int) -> str:
    value = float(max(0, int(size or 0)))
    for unit in ("B", "KB", "MB", "GB"):
        if value < 1024 or unit == "GB":
            if unit == "B":
                return f"{int(value)} B"
            return f"{value:.1f} {unit}"
        value /= 1024
    return f"{int(size)} B"


def _format_words(count: int) -> str:
    count = int(count or 0)
    if count <= 0:
        return "未知"
    if count >= 10000:
        return f"{count / 10000:.1f} 万字"
    return f"{count} 字"


_STATUS_LABELS = {
    "completed": "已完结",
    "serializing": "连载中",
    "unknown": "状态未知",
}


def render_transfer_page(
    book: dict,
    token_row: dict,
    token: str,
    upload: dict,
    *,
    now: float | None = None,
) -> str:
    base_url = str(token_row.get("base_url") or "").rstrip("/")
    deep_link = build_deep_link(
        base_url, token, book, upload["size"], upload["sha256"], upload["filename"]
    )
    download_url = f"{base_url}/api/transfer/{token}"
    title = html.escape(str(book.get("title") or "未命名"))
    author = html.escape(str(book.get("author") or "未知作者"))
    intro = html.escape(str(book.get("intro") or "暂无简介"))
    category = html.escape(str(book.get("category") or "未分类"))
    status = html.escape(_STATUS_LABELS.get(str(book.get("status") or "unknown"), str(book.get("status") or "未知")))
    filename = html.escape(upload["filename"])
    tags = _tags_list(book.get("tags"))
    tags_html = "".join(f'<span class="tag">{html.escape(tag)}</span>' for tag in tags) or '<span class="tag muted">无标签</span>'
    expires_at = float(token_row.get("expires_at") or 0)
    words = html.escape(_format_words(int(book.get("word_count") or 0)))
    size = html.escape(_human_size(upload["size"]))
    deep_link_attr = html.escape(deep_link, quote=True)
    download_attr = html.escape(download_url, quote=True)
    return f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · 发送到夜读</title>
<style>
  :root {{ color-scheme: light; --bg:#f6f2e8; --card:#fffdf7; --ink:#25231e; --muted:#7a7466; --accent:#2f5d50; --line:#ded6c4; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; background:var(--bg); color:var(--ink); padding:20px; }}
  main {{ max-width:560px; margin:0 auto; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:18px; padding:24px; box-shadow:0 10px 30px rgba(60,50,30,.08); }}
  .eyebrow {{ color:var(--accent); font-weight:700; letter-spacing:.08em; font-size:13px; margin-bottom:10px; }}
  h1 {{ font-size:26px; margin:0 0 6px; line-height:1.25; }}
  .author {{ color:var(--muted); margin:0 0 18px; }}
  .meta {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(120px,1fr)); gap:10px; margin:16px 0; }}
  .meta div {{ background:#f4efe2; border-radius:10px; padding:10px 12px; }}
  .meta span {{ display:block; font-size:12px; color:var(--muted); margin-bottom:3px; }}
  .meta b {{ font-size:14px; font-weight:650; }}
  .intro {{ line-height:1.7; color:#4a463d; white-space:pre-wrap; max-height:220px; overflow:auto; background:#faf7ef; border-radius:10px; padding:12px; border:1px solid #eee6d5; }}
  .tags {{ display:flex; flex-wrap:wrap; gap:6px; margin-top:12px; }}
  .tag {{ font-size:12px; background:#e8f0ec; color:#2f5d50; border-radius:999px; padding:3px 9px; }}
  .tag.muted {{ background:#eeeae0; color:var(--muted); }}
  .buttons {{ display:flex; flex-direction:column; gap:10px; margin-top:22px; }}
  a.btn {{ display:block; text-align:center; text-decoration:none; padding:14px 18px; border-radius:12px; font-weight:700; font-size:16px; }}
  a.primary {{ background:var(--accent); color:#fff; }}
  a.secondary {{ background:#fff; color:var(--accent); border:1px solid var(--accent); }}
  .note {{ font-size:12px; color:var(--muted); line-height:1.6; margin-top:14px; }}
  .countdown {{ font-variant-numeric:tabular-nums; font-weight:700; }}
  .file {{ margin-top:14px; font-size:13px; color:var(--muted); word-break:break-all; }}
</style>
</head>
<body>
<main>
  <div class="card">
    <div class="eyebrow">夜读 · 发送到手机</div>
    <h1>{title}</h1>
    <p class="author">{author}</p>
    <div class="meta">
      <div><span>分类</span><b>{category}</b></div>
      <div><span>状态</span><b>{status}</b></div>
      <div><span>字数</span><b>{words}</b></div>
      <div><span>文件大小</span><b>{size}</b></div>
    </div>
    <div class="tags">{tags_html}</div>
    <h3 style="margin:18px 0 8px;font-size:15px;">简介</h3>
    <div class="intro">{intro}</div>
    <div class="file">文件：{filename}</div>
    <div class="buttons">
      <a class="btn primary" href="{deep_link_attr}">用夜读打开</a>
      <a class="btn secondary" href="{download_attr}">直接下载文件（一次性）</a>
    </div>
    <p class="note">此链接仅对本书有效、只能下载一次，<span class="countdown" id="countdown">5:00</span> 后失效。点击「用夜读打开」会调用夜读 App 的接收流程；请保持手机与电脑在同一局域网。</p>
  </div>
</main>
<script>
(function () {{
  var expiresAt = {expires_at:.3f};
  var el = document.getElementById('countdown');
  function tick() {{
    var left = Math.max(0, Math.floor(expiresAt - Date.now() / 1000));
    var m = Math.floor(left / 60), s = left % 60;
    el.textContent = m + ':' + String(s).padStart(2, '0');
    if (left <= 0) {{ el.textContent = '已过期'; return; }}
    setTimeout(tick, 1000);
  }}
  tick();
}})();
</script>
</body>
</html>"""


def render_transfer_error(title: str, message: str) -> str:
    title_e = html.escape(title)
    message_e = html.escape(message)
    return f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title_e} · 夜读</title>
<style>
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; background:#f6f2e8; color:#25231e; padding:28px; }}
  .card {{ max-width:480px; margin:40px auto; background:#fffdf7; border:1px solid #ded6c4; border-radius:16px; padding:24px; }}
  h1 {{ font-size:22px; margin:0 0 10px; }}
  p {{ color:#6e675a; line-height:1.7; }}
</style>
</head>
<body>
<div class="card">
  <h1>{title_e}</h1>
  <p>{message_e}</p>
</div>
</body>
</html>"""
