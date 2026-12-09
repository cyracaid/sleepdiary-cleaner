# Articles

### English

Choose your language: English articles are listed here, in the order you
need them; [中文版请看下面 / Chinese articles below ↓](#chinese).

- [Getting
  started](https://cyracaid.github.io/sleepdiary-cleaner/articles/getting-started.md):

  Install sleepcleanr, run it once on a copy of your data, and know what
  to look for.

- [Input Data and
  Configuration](https://cyracaid.github.io/sleepdiary-cleaner/articles/column-mapping.md):

  How to adapt sleepcleanr to your own dataset: YAML column mapping,
  threshold configuration, timestamp format, input data structure, and
  manual correction CSV templates.

- [Data-first entry:
  clean_sleep_diary()](https://cyracaid.github.io/sleepdiary-cleaner/articles/data-first.md):

  Run the pipeline without a config file: column names are inferred,
  every inference decision is recorded, and a provenance manifest is
  written next to the cleaned output.

- [A complete workflow on the bundled synthetic
  data](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow.md):

  Run every stage of sleepcleanr on the synthetic diary that ships with
  the package, with the code evaluated.

- [Reading the Output and the Review
  Loop](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output.md):

  How to read correction_status_final.csv, the step flag ledger, the
  manual review loop, regression checks and the quick reference card —
  what each output means and what to check for.

- [Figure Reference
  (F01-F37)](https://cyracaid.github.io/sleepdiary-cleaner/articles/figure-reference.md):

  Every figure the pipeline draws: what each part means, the rules it is
  built from, what healthy data look like, what anomalies mean, and a
  paper-ready caption — plus the figure index and advice on which
  figures to publish.

- [Flags, Terminology and the Review
  Workflow](https://cyracaid.github.io/sleepdiary-cleaner/articles/review-flags.md):

  The flag columns and their lifecycle, the terms used in the validation
  tables, and sync_human_review_status().

- [Output
  files](https://cyracaid.github.io/sleepdiary-cleaner/articles/output-files.md):

  Every file a run writes: where it goes, which step writes it, and what
  it is.

- [Troubleshooting](https://cyracaid.github.io/sleepdiary-cleaner/articles/troubleshooting.md):

  Symptom, cause and fix for the problems seen most often.

- [Pipeline
  Architecture](https://cyracaid.github.io/sleepdiary-cleaner/articles/pipeline-architecture.md):

  The 10-step cleaning pipeline, the 8 detection rule families, the
  decision tri-state, and the classification systems — how sleepcleanr
  is structured.

- [Validation
  Methodology](https://cyracaid.github.io/sleepdiary-cleaner/articles/validation-methodology.md):

  How the sleepcleanr cleaning pipeline is validated: the 9-step chain
  from clean-input specificity through injected-error benchmarks,
  Bland-Altman measurement characterization, real-data audit, and
  multiverse robustness.

- [Error
  Catalog](https://cyracaid.github.io/sleepdiary-cleaner/articles/error-catalog.md):

  Every kind of entry error the sleepcleanr validation considers,
  grouped by where it comes from (this project’s data, published
  sleep-diary studies, or ordinary use of a diary form) and by what the
  pipeline does with it.

- [Testing
  Coverage](https://cyracaid.github.io/sleepdiary-cleaner/articles/testing-coverage.md):

  The 334 testthat tests across 56 test files: what the tests verify,
  how to run them, and how snapshot verification works.

### Chinese (中文)

中文文章，顺序与英文相同。[Back to English ↑](#english)

- [快速开始（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/getting-started-zh.md):

  安装 sleepcleanr，在数据副本上跑第一次，并知道该看什么。

- [输入数据与配置（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/column-mapping-zh.md):

  如何把 sleepcleanr 适配到自己的数据集：YAML
  列映射、阈值配置、时间戳格式、输入数据结构与人工修正 CSV 模板。

- [数据优先入口：clean_sleep_diary()（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/data-first-zh.md):

  无需配置文件即可运行管线：列名自动推断、每个推断决策都被记录、清洗结果旁边会写出一份来源清单（provenance
  manifest）。

- [完整工作流：用自带的合成数据（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/workflow-zh.md):

  在包自带的合成日记上跑完 sleepcleanr 的每一个阶段，代码都会被执行。

- [读懂输出与审核循环（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/interpreting-output-zh.md):

  怎么读 correction_status_final.csv、step flag
  ledger、人工审查循环、回归检查与快速检查卡——每个输出的含义与检查要点。

- [逐图参考（F01-F37）（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/figure-reference-zh.md):

  管线画的每一张图：每个部分什么意思、依据的规则、健康数据长什么样、异常意味着什么，以及一段可直接用的论文图注。另含图索引与选图建议。

- [Flag、术语与审核流程](https://cyracaid.github.io/sleepdiary-cleaner/articles/review-flags-zh.md):

  flag 各列及其生命周期、验证表里用到的术语，以及
  sync_human_review_status()。

- [输出文件一览（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/output-files-zh.md):

  一次运行写出的每个文件：放在哪里、哪一步写出、是什么。

- [排错（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/troubleshooting-zh.md):

  最常见问题的现象、原因和处理办法。

- [管线架构（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/pipeline-architecture-zh.md):

  sleepcleanr 清洗管线的 10 步结构、8 个检测规则族、决策三态与分类体系。

- [验证方法学](https://cyracaid.github.io/sleepdiary-cleaner/articles/validation-methodology-zh.md):

  sleepcleanr
  清洗管线的验证方法：从干净输入特异度、注入错误基准、Bland-Altman
  测量特性描述、真实数据审计到 multiverse 鲁棒性分析的九步验证链。

- [错误类型清单](https://cyracaid.github.io/sleepdiary-cleaner/articles/error-catalog-zh.md):

  sleepcleanr
  验证所考虑的全部录入错误，按来源（本项目数据、已发表的睡眠日记研究、
  日常填表行为）和管线的处理方式分组。

- [测试覆盖率（中文）](https://cyracaid.github.io/sleepdiary-cleaner/articles/testing-coverage-zh.md):

  56 个测试文件、334 个 testthat 测试：测试验证什么、怎么运行、snapshot
  验证如何工作。
