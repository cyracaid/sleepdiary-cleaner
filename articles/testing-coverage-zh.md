# 测试覆盖率（中文）

[English
→](https://cyracaid.github.io/sleepdiary-cleaner/articles/testing-coverage.md)

本包有 56 个测试文件、334 个 testthat 测试（`test_that()` 块，约 790
条断言； 2026-12-04 统计），全部检验软件正确性——代码是否
按设计跑——区别于方法学效度（后者见验证方法学 vignette）。

``` r
library(sleepcleanr)
```

## 术语

下面覆盖率表里引用的睡眠日记指标缩写：**SOL**（入睡潜伏期）、**SE**（睡眠效率）、**TST**（总睡眠时间）、**TIB**（卧床时间，Time
in Bed）。下文的 **CI** 指持续集成（每次提交都自动跑测试）。

## 测试文件与覆盖

下面是部分测试文件（不是全部 56
个）。第一组覆盖核心清洗逻辑；第二组覆盖用户直接 使用的函数和文件。

| 测试文件 | 覆盖 |
|----|----|
| `test-normalize.R` | AM/PM 校正、轻微顺序错误、跨午夜、边界情况 |
| `test-interval.R` | 时长解析中的冒号格式边界情况 |
| `test-pipeline.R` | 合成数据端到端运行、配置加载、列适配 |
| `test-sleep-diary.R` | S3 构造、校验、强制转换、泛型、步骤契约断言、溯源 |
| `test-flag-standards.R` | field misentry / data category / duration extreme / flag severity / checkforerrors 评估器；step-ledger 记录 |
| `test-correction-engine.R` | 全部分类结果（顺序 / bed-sleep / awake-getup / 24h 错误、等时、异常、跳过 NA、多重错误、可疑潜伏期 flag） |
| `test-classification-thresholds.R` | 每个分类阈值的边界行为（7h 错误、3h/15h 异常、可疑潜伏期） |
| `test-auto-detection-thresholds.R` | Step 8 自动检测 flag 的 SOL/SE/TST-TIB 边界行为 |
| `test-finalize-columns.R` | 字典 ↔︎ 交付列一致性、A/B 连接键唯一性、单位转换、保留列透传、导出门、缺失/可选列处理 |
| `test-nonfinite-guards.R` | 时长与 flag-severity 评估器中的 NA/Inf 处理（两个真实 bug 的回归测试） |
| `test-config-data.R` | 配置加载（RDS/CSV、旧键、列映射、友好报错） |
| `test-script-copies-in-sync.R` | `inst/scripts/` 带有清洗脚本、根目录不再出现它们的副本（根目录副本已于 2026-08-17 删除）、睡眠效率分母保护仍在 |
| `test-generated-docs-in-sync.R` | `SKILL.md`（facts）和 `README.md`（架构表）里的 AUTO 区域与 `tools/render_docs.R` 推导结果一致；`inst/steps.yaml` 的步骤 id 与 [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md) 的步骤标记一致 |
| `test-global-leakage.R` | 管线内部变量永不泄漏到全局环境（步骤脚本交接的回归护栏） |
| `test-internalised-in-sync.R` | `R/` 包封装与 `inst/scripts/` 步骤脚本保持同步（双维护回归门） |
| `test-smoke-legacy-entry.R` | 旧版 `00_MAIN_entry.R` 自动运行路径（与 [`run_pipeline()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/run_pipeline.md) 不同的代码路径）在沙箱子进程内端到端执行 |

较新的、针对用户直接使用的函数和文件的测试：

| 测试文件 | 覆盖 |
|----|----|
| `test-clean-sleep-diary.R` | 数据优先 API [`clean_sleep_diary()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/clean_sleep_diary.md)；列名自动猜测，每个决定都有记录 |
| `test-validate-schema.R` | 输入 schema 检查：缺必需列时明确报错、接受配置映射的列名、类型检查 |
| `test-golden-pipeline.R` | 在沙箱里跑自带的合成数据；交付表与 `tests/testthat/golden/` 逐格比对 |
| `test-smoke-public-api.R` | 每个导出的辅助函数在最小输入上能跑通并返回文档所述结构 |
| `test-duration-clock-rule.R` | Step 6.5 对解析器重新解读过的 SOL/WASO 文本的时钟时间规则 |
| `test-manual-read.R` | 人工 CSV 在任何 locale 下读法一致（去掉 UTF-8 BOM），且不会被悄悄截短 |
| `test-manual-instructions.R` | 引擎读不懂的人工文件指令会被报告（控制台和 `review_status.csv`），不会被跳过 |
| `test-review-progress.R` | 审阅工作表标注与审阅状态计数 |
| `test-review-status-table.R` | `review_status.csv`：每行都有一个明确状态，不丢行 |
| `test-sync-human-review-status.R` | 在合成 CSV 上跑 [`sync_human_review_status()`](https://cyracaid.github.io/sleepdiary-cleaner/reference/sync_human_review_status.md)；解决规则 |
| `test-human-review.R` | 人工审阅结果（如 `reasonable_unusual`）进入交付数据 |
| `test-effective-rules.R` | 每次运行开始时打印（并写入 `output/effective_rules.csv`）的规则清单：每条规则的值、默认值和来源 |
| `test-cleaning-report.R` | 生成的描述只写结果里实际有的计数；没有结果时明确报错 |

## 如何运行测试

``` r
# 已安装包模式（快，测的是构建好的包）：
testthat::test_package("sleepcleanr")

# 源码开发模式（测工作区当前代码；编辑代码时用这个——
# 单独跑 test_dir() 不会加载被测包，必须先加载）：
pkgload::load_all(".")
testthat::test_dir("tests/testthat")

# 首选开发工作流（一次调用完成加载源码 + 跑测试，需要装 devtools）：
devtools::test()
```

完整包检查（文档、示例、上面的测试，包括各同步测试）：

``` r
devtools::check()   # 需要 devtools；等价于：R CMD check sleepcleanr_*.tar.gz
```

`devtools` 是纯开发工具——刻意**不是**包的依赖（不在 `DESCRIPTION` 里），
安装或运行 sleepcleanr 本身从不需要它。

`devtools::check()` / `R CMD check` 只跑 `tests/testthat/`，不跑独立的
`verify_*.R` 脚本。CI
在单独一步里跑它们（`.github/workflows/R-CMD-check.yaml` 的 “Structural
verification”）：

``` sh
Rscript verify_finalize_columns.R
Rscript verify_reference_fidelity.R --strict
Rscript verify_delivery_wiring.R --dir output
```

`verify_v1_3_snapshot.R` 不在 CI 里，因为它需要配置好的真实输入数据。

## Snapshot 验证

Snapshot 验证（`inst/verification/`、`verify_v1_3_snapshot.R`）确认当前
S3 管线链在真实数据上产生与旧管线路径字节一致（byte-identical）的输出。
`verify_reference_fidelity.R` 单独把 8 个核心指标公式钉在文档化基线上
（`--strict` 模式已接入 CI）。
