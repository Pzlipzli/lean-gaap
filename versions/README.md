# 术语和 Lean 转写的版本凭证

[按编号查看历次版本](INDEX.md) · [AI 转写流程](AI.md) · [机器可读规范](policy.json) · [首批来源](../Pilot100/README.md) · [段落清单](../coverage/README.md)

**先分清三个时间。** `recordedAt` 是项目登记时间。`snapshot` 和 `decision` 记录采用的资料、版本和核对日期。`windows` 专门记录准则适用期间，按主体和过渡安排分行。空数组表示未核实。Git 提交时间、ASU 编号、项目 v2 都不能单独用来判断某一年的适用准则。

## 用合同负债读一次历史

1. [G023 v1](ledger/000001.json#L1176) 保存了合同负债的中英文名、中文解释、检索提示、适用范围和来源定位。
2. [R06 v1](ledger/000001.json#L9447) 到 [R06 v2](ledger/000005.json#L703) 更新了网页说明和参数关联，增加了 S27 无条件对价权。Lean 函数体相同。
3. [606-10-45-2 v1](ledger/000003.json#L1988) 到 [v2](ledger/000005.json#L194) 的 `requires` 从 R06 v1 改成 R06 v2。它调用的实现有了新版本记录，段落代码本身保持一致。这次变化来自项目维护，未据此认定 FASB 发布了修订。

在仓库根目录运行，查询命令返回 JSON。`show` 默认返回最近登记的版本，`impact` 使用已登记的依赖关系。

```sh
python3 versions/records.py show G023
python3 versions/records.py history R06
python3 versions/records.py show 606-10-45-2 --rev 1
python3 versions/records.py impact G023
python3 versions/records.py check
```

`history` 把改动列在 `changed` 中。`term` 对应词典条目，`code` 包括注释、定义和段落测试，`bindings` 表示参数绑定，`requires` 表示依赖版本，`evidence` 表示仅补依据。判断逻辑是否改变要比较两版代码和用例。

## 记录涵盖什么

- 每个 G/S 术语、R 交互模型和 ASC 段落有独立序号。首次回填覆盖 223 个术语、13 个交互模型和 100 个段落，共 336 个 ID、355 条版本记录。交互模型与段落有重叠。旧版一律标记为 `unreviewed`，未知适用期保留为空。
- 术语快照保留原有各项引用和别名。R 模型保存 Lean 定义、范围说明和参数绑定。ASC 快照保存解释、代码、测试及出处。一个编号的旧内容可以离线查看。其他共用代码、测试、语义数据及工具链在 `files` 保存原始文件的 SHA-256。还原整个项目需检出当时的 Git 提交。
- 修改词典项或其证据会沿 `data/bindings.json`、`-- Terms:` 和显式 `USGAAP.函数名` 关联传播，要求下游条目一起登记复核意见。旧样本尚未逐段补全术语映射。空依赖只表示未登记。别名、间接调用、交叉引用和未登记语义仍需人工搜索。
- 已登记 ID 不可静默消失。废止时保留历史模型，追加 `retirement` 说明和适用截止信息。当前网页没有按报告期自动切换模型的功能。研究时应先核对主体、日期、过渡安排和复核证据。
- 版本工具不会自动抓取 FASB 更新。遇到新版、勘误或会计师复核时，按 [转写流程](AI.md) 记录新的判断。历史内容不得直接覆盖。

## 如何核验

[ledger](ledger) 下每个编号文件是一批记录。前五批从已有 Git 历史回放。批次 2 和 4 仅涉及共用代码，因此只有文件清单变化。`sourceCommit` 和 `committedAt` 指向旧提交。新批次随修改同次提交，避免让文件引用包含它自身的提交号。用 Git 查询加入某批次的提交。

```sh
git log --diff-filter=A --format='%H %cI' -- versions/ledger/000005.json
python3 versions/records.py check --origins
python3 versions/records.py check --base origin/main
python3 versions/test_records.py
```

`--origins` 需要含原始提交的完整 Git 历史。`--base` 将基线中已有批次与工作区逐字节核对，提交前请先刷新远端。ZIP 可运行不带这两个参数的检查。`coverage/progress.py verify`、`build`、`check` 和 `run.py --check` 都会执行版本检查。单独验证凭证不需要 Lean。

每条记录的 `previous` 指向上一条完整记录的摘要，`parent` 指向上一批。计算方式为 UTF-8 JSON，按键排序、无多余空格、保留 Unicode。批次计算时排除自己的 `sha256`。第五批摘要固定在校验程序中。登记时只创建新文件。校验可以发现意外修改和缺失。摘要不提供独立签名、来源网页存档或专业背书。需要可信的 Git 基线来识别有人同时重写历史和校验代码的情况。

`INDEX.md` 是可重建的导航。必要时运行 `python3 versions/records.py index`。请勿手工改编号文件或将内部审核材料上传到公开仓库。
