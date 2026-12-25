# 给人和 AI 的转写流程 · v1

入口为 [AGENTS.md](../AGENTS.md)。按 [policy.json](policy.json) 读取命名、字段、变更类别和命令。`records.py show / history / impact / draft` 输出 JSON，可供任何代理读取。使用项目根目录、Python 3.9+ 和 [lean-toolchain](../lean-toolchain) 指定的 Lean。只在可信检出上运行代码。

## 1　先定位已有工作

同步最新 main，保留未提交工作。先读[清单规则](../coverage/GUIDE.md)，查 PR、Issue 和认领记录。下面以合同负债为例，该段已建模，请勿再次新增。

```sh
python3 coverage/progress.py verify
python3 coverage/progress.py status 606-10-45-2
python3 versions/records.py show G023
python3 versions/records.py history 606-10-45-2
python3 versions/records.py impact G023
```

- 已登记段落直接修改或复用原定义。已认领的先协调。新条款查明版本、编号、父段落和子项后按指南认领。`pending=1` 要核对修订，`pending=0` 也不能代替适用期判断。
- 查 [词典](../data/terms.json)、[词义判别](../data/decisions.txt)、[参数绑定](../data/bindings.json) 和使用场景。比较中英文、同义词、专题、主体、时点、计量单位、例外与否定形式。语义相同沿用稳定 ID。仅相似的词可以做检索提示，无法确定时保留歧义，记录缺少的证据。不要把相同名称直接合并成一个 Bool。
- `impact` 只覆盖登记过的依赖。继续按中英文、ASC 编号、Lean 名称和相关交叉引用搜全文。对未自动发现但需要重审的条目用 `draft --also ID ...`。

## 2　先写依据与变化，再写代码

对照适用报告期的 [FASB ASC](https://asc.fasb.org/) 和相关更新文件，分别记录段落、子项、版次、公开定位、核对日、适用主体、期间基准、提前采用与过渡办法。历史 ASU 或二手资料只能按实际来源标注。查不到有效文本时注明资料局限，保持 `unreviewed`。不编造日期、网址、签名、同行复核或结论。不上传受限制原文、客户资料或密钥。

用自己的话为每个条件列一行。建议保存在 Scope、Mapping 和提交说明中。

| 准则要素 | 变量或输出 | 类型与单位 | 证据和边界测试 |
|---|---|---|---|
| 已完成转移 | `transferred` | Bool，报告日 | 其他输入不变，切换转移状态 |
| 已付款 | `paid` | Bool，全额 | 保持未转移，比较已付与未付 |
| 对价权与到期日 | `unconditional`、`due` | 两个独立 Bool | 未付款时分别去掉每个条件 |
| 列报结论 | `advanceLiability` | Bool | 仅在单一全额样本范围内解释 |

这是[已登记样本](../Pilot100/Rules.lean#L542)的简化映射。先区分必须、允许、禁止、例外、前提和外部判断。没有得到支持的结论要写清缺失条件。修订时逐项说明新增、删除、改阈值或措辞澄清，保留一个能区分新旧结果的用例。预期结果相同时记录原因。

## 3　统一实现

[可编译参考](examples/ContractLiability.lean)随项目检查一起编译，位于正式登记目录外。新段落放入 `Formalization/Rules/Name.lean`，单文件单命名空间 `Formalization.Name`。例子已存在，禁止整份复制到正式目录。首批 100 段在 `Pilot100/Rules.lean` 原处维护，历史来源保留在 [Pilot100 索引](../Pilot100/README.md)。变动行数时同步行锚点和测试数。

- 文件、命名空间使用 UpperCamelCase。函数和形参使用英文 lowerCamelCase，同义沿用现有名。每段仅一个 `-- ASC 编号 · 标题` 和一个顶格 `def`。新段落在定义前依次写 `-- Source:` 公开网址、`-- Scope:` 版本范围和例外、`-- Terms:` 逗号分隔的 ID、`-- Mapping:` 条件与变量的关系。暂时没有可绑定条目时写 `-- Terms: none (具体原因)`。修改首批样本的段落代码时，必须在定义前补齐 Scope、Terms、Mapping，来源仍在 Pilot100 索引中维护。
- 签名一行，末尾 `:=`。下一行两个空格缩进。明确返回类型。优先调用现有函数，避免复制业务逻辑。组合定理放到独立文件。禁用 `sorry`、`admit`、`axiom`、`unsafe` 和绕过校验的写法。
- 已知事实用 Bool，未知留在输入校验或用 `Option`。未知不能默认填 false。区分“不适用”“待取证”“不满足”。金额和期限明确币种、单位与精度。可为负用 Int，非负用 Nat 并处理减法截断和零分母。比例优先精确分数或交叉相乘。说明舍入顺序。禁止自设概率或重要性阈值替代专业判断。
- 每段至少两组不同输入，顶格单行 `example : 函数 参数 = 预期 := by decide`。覆盖正反例、适用范围、例外。存在阈值时加下方、正好、上方三组。额外测试缺失事实和一个改错就会失败的条件。跨版本和跨规则要测试调用者。
- 新词更新 `data/terms.json`。历史定位、词义区分、检索关系、参数绑定变更时同步相应数据文件，禁止为了通过测试而删除旧语义。改交互模型时同步 `USGAAP.lean`、相关参数绑定、`data/rules.json` 和受影响的操作案例。

## 4　生成和填写凭证

先在工作区完成修改，检查差异，去掉已完成的认领。确认当前草稿没有未保存的填写内容，再生成。

```sh
mkdir -p .build
python3 versions/records.py draft > .build/revision.json
```

单独补适用期、复核证据、废止或重新审阅时，可将上行改为 `python3 versions/records.py draft --also G023 > .build/revision.json`。依赖变动也会生成待填写项。没有变动时不用登记。

| 在草稿中填写 | 要求 |
|---|---|
| `actor`、`summary` | 填 `ai`、`human` 或 `mixed`，概括本批影响。共用文件单独修改时也须解释原因 |
| `changes.<ID>.kind`、`reason` | 核实预填类别。首次用 `new`，另有 `amendment`、`interpretation`、`translation`、`correction`、`dependency`、`review`、`retirement`。解释旧版与新版有哪些差异及原因 |
| `edition`、`citation`、`checkedOn` | 具体来源版次和段落或页码、公开 HTTPS 定位、实际核对日 YYYY-MM-DD |
| `authority`、`effect` | 准则修订或废止需手动增加这两个字段，给出依据编号及本条影响 |
| `windows` | 每类主体和过渡安排一项。未核实为 `[]`，在 reason 中解释待查项。示例结构见下 |
| `review` | 默认 `unreviewed`。仅有真实人工复核和适用期证据时才填 `reviewed`，并填公开署名 `reviewer`、复核链接 `reviewEvidence`。AI 不得自行签核 |

下面仅示范字段格式，日期与主体均为虚构。`from` 含当天，`until` 不含当天。已确认无固定终点时可用 null。`basis` 指出按年度开始、期末或其他日期判断。多项不同时分开写。

```json
{
  "entity": "示例主体 A",
  "basis": "财年开始日",
  "from": "2030-01-01",
  "until": "2032-01-01",
  "earlyAdoption": "示例不允许提前采用",
  "transition": "示例仅未来适用"
}
```

保留程序生成的 `parent`、`inputs`、`changedFiles`、`also` 和完整的 ID 集合。若草稿生成后源文件或上游版本已变，重新生成并逐项对照。多人合并同一批号时保留 main 的已发布记录，在其上重做本分支未发布的凭证。历史出错用下一版更正。

## 5　验证、提交、交接

```sh
python3 versions/records.py record .build/revision.json
python3 versions/records.py check --base origin/main
python3 versions/test_records.py
python3 coverage/progress.py build
python3 coverage/progress.py check
python3 coverage/test_progress.py
python3 tests/catalog_checks.py
python3 run.py --build
python3 run.py --check
node tests/parser.cjs --lean
git diff --check
```

`record` 只追加本地批次并生成索引。没有 Git 远端时省略 `--base origin/main` 并披露限制。检查失败应修复原因，不能移除历史记录或简化断言。编译和复核是两项独立结果。检查重建后的页面和清单是否有预期外变化。只提交相关源文件、测试、`versions/ledger` 新批次、`versions/INDEX.md` 和受影响的生成物。不要提交草稿、缓存或未授权材料。遵守仓库所有者的发布指示。

交接时列出 ID 与新旧版本、来源及适用期、排除条件、改动影响、通过和未运行的测试、待复核项、批次文件和提交链接。提供一条可复现命令。
