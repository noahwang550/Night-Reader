# 夜读共享书籍分类体系

`book_taxonomy.json` 是夜读 App 与 PC 本地书库服务共用的唯一分类来源，路径固定为
`shared/taxonomy/book_taxonomy.json`。修改时两边一起生效。

## 结构

```json
{
  "version": 1,
  "name": "夜读共享分类体系",
  "categories": [
    {
      "id": "xuanhuan",
      "name": "玄幻",
      "children": [
        {"id": "xuanhuan-dongfang", "name": "东方玄幻", "children": []}
      ]
    }
  ],
  "tags": ["系统", "穿越"],
  "rules": [
    {
      "id": "xuanhuan-dongfang",
      "category": "玄幻/东方玄幻",
      "keywords": ["斗破", "斗气"],
      "tags": ["升级流"]
    }
  ],
  "status_keywords": {
    "completed": ["完结", "全本", "completed"],
    "serializing": ["连载", "未完结", "ongoing"]
  }
}
```

- **分类路径**：用 `/` 连接各级 `name`，例如 `玄幻/东方玄幻`、`玄幻/西方奇幻/剑与魔法`。
  分类存储与筛选都使用完整路径；取一级分类为路径第一段。当前 15 个一级大类、126 个节点（最深三级）。
- **标签**：扁平字符串数组，供规则、元数据与手动编辑使用。
- **规则**：`category` 必须是已存在的分类路径（校验见 `Taxonomy.validate()`）；
  `keywords` 按子串匹配书名/主题/标签/简介；`tags` 在命中时附加。
- **状态关键词**：`completed` / `serializing` 两组；检测时先查 `serializing`
  （避免「未完结」被「完结」误命中），再查 `completed`，都没有则为 `unknown`。
- **id**：稳定英文 slug，便于 App 端做图标或 i18n 映射；分类展示以 `name` 为准。
- **变更**：新增分类或规则后，PC 服务重启/重扫（或新建扫描）生效；App 端直接读取本文件。
