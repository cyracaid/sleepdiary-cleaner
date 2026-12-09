# 数据优先入口：clean_sleep_diary()（中文）

## 数据优先入口：`clean_sleep_diary()`

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/data-first.md)

管线可以完全从数据文件或 data.frame
跑起来——**不需要配置文件**。列名会自动推断，每一个推断决策都会被记录下来，清洗结果旁边还会写出一份来源清单（provenance
manifest）。

``` r
library(sleepcleanr)

# 传入文件（CSV、RDS 或 XLSX）……
res <- clean_sleep_diary("my_diary.csv")

# ……或直接传入内存里的 data.frame
res <- clean_sleep_diary(df)

# 只预览推断出的列映射，不真正运行：
clean_sleep_diary("my_diary.csv", dry_run = TRUE)
```

### 返回值（6 字段契约）

| 字段 | 内容 |
|----|----|
| `cleaned` | 清洗后的 Dataset A（data.frame）；dry-run 时为 `NULL` |
| `config` | 本次实际生效的完整配置（默认值 + 覆盖项） |
| `guesses` | 逐列的映射决策（有记录，绝不静默） |
| `ledger` | 逐步账本，读自 `output/step_flag_ledger.csv`：`step_id`、`label`、`n_total`、`standard`、`category`、`count`、`n_corrected`、`n_suppressed`（每行是 步骤 × 标准 × 类别；dry-run 时为空） |
| `outputs` | 具名输出路径（`cleaned_csv`、`ledger_csv`、`manifest_json`）；dry-run 时只有 `dry_run_manifest_json` |
| `manifest` | 来源清单（同时写到 `outputs$manifest_json`） |

### 列名自动推断

[`guess_column_mapping()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/guess_column_mapping.md)
把原始列名与已知别名做匹配：

- 别名精确匹配（例如 `bedtime` -\> `time_bed_hhmm`，置信度 1.0）
- 语义子串匹配（置信度 0.6）
- 有歧义的并列匹配**绝不静默选择**——会连同候选集合一起记录，并保持未映射
- 找不到匹配列的必填字段会被标为 `absent`，随后
  [`validate_schema()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/validate_schema.md)
  带着缺失清单**显式报错**

每个决策行都携带：`user_col, internal_col, match_rule, confidence, status, candidate_set`。包不会静默推断
schema——它记录每一个 schema 推断决策。

### 来源清单（provenance manifest）

每次完整运行都会写出 `run_manifest_<timestamp>.json`：

- 输入身份：**md5 哈希**（哈希是身份，路径只是辅助）、大小、文件名
- `commit`（不在 git 仓库时为 `null`——“不可用”是一个独立状态）
- `timestamp_utc`（仅 UTC）
- 环境：R 版本、平台、各包版本
- 实际生效的完整 `config`
- `steps`：逐步账本，与上面的 `ledger` 是同一张表
- 输出文件路径

### dry-run

`dry_run = TRUE` 在“输入哈希 + schema 检测 + 列映射 +
配置解析”之后停下。它会打印映射预览、写出
`output/dry_run_manifest.json`（在 `project_dir`
下），并且**绝不写出清洗后的数据集**。这时返回的 `outputs` 只有
`dry_run_manifest_json`。任何模式下原始输入都不会被修改。

### 数据标签

没有配置文件时，运行使用包自带的默认配置，其中 `data.tag`
为空。标签决定图写到哪里（真实数据在 `output/`
下，合成数据在它之外），所以要出图的运行需要它。在交互会话里运行会询问（r
= 真实，s = 合成，n =
停止）；在脚本里运行会带着提示停下。不想被询问，就传
`skip_visualization = TRUE`（它会传给
[`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md)），或者给一个设好
`data.tag` 的配置。带有自己 `column_mapping`
的配置会被原样使用，不再推断列名。

``` r
res <- clean_sleep_diary("my_diary.csv", skip_visualization = TRUE)
```

### 原始输入永不被修改

适配后的输入会写到项目目录里的一个内部副本；用户原始的文件或 data.frame
保持不变（有测试验证）。
