# Lean GAAP · 术语、准则、操作检验与发现实验室

**研究测试版**　[术语词典](https://pzlipzli.github.io/lean-gaap/dictionary.html) · [准则与 Lean](https://pzlipzli.github.io/lean-gaap/rules.html) · [会计操作检验](https://pzlipzli.github.io/lean-gaap/) · [发现实验室](https://pzlipzli.github.io/lean-gaap/lab.html) · [下载完整项目](https://github.com/Pzlipzli/lean-gaap/archive/refs/heads/main.zip) · [试用反馈](https://github.com/Pzlipzli/lean-gaap/issues/new/choose)

Search US GAAP terms, translate short Chinese scenarios into Lean 4, or explore thresholds in thirteen rule models. Research prototype. Use synthetic data only.

[术语与 Lean 版本索引](versions/INDEX.md) · [如何核验版本](versions/README.md) · [AI 转写流程](versions/AI.md) · [可编译示例](versions/examples/ContractLiability.lean)

项目修订号和准则生效期分别记录。先核对适用期和复核状态。可运行 `python3 versions/records.py history 606-10-45-2` 查看合同负债模型及其依赖变化。

## 在线试用

点击下表中的模块或页面顶部导航切换功能。公开站可直接检索、生成案例代码和运行扫描。编译新案例请使用本机版或 Lean 网页编辑器。

| 模块 | 可以试什么 |
|---|---|
| [01 术语词典](https://pzlipzli.github.io/lean-gaap/dictionary.html) | 搜索 `service cost` 查看同名的两种含义。筛选和导出检索结果。 |
| [02 准则与 Lean](https://pzlipzli.github.io/lean-gaap/rules.html#R11) | 查找 `606-10-32-25` 查看段落代码和修订标记，或打开 R11 检查参数和术语。 |
| [03 会计操作检验](https://pzlipzli.github.io/lean-gaap/index.html#scene=classifyRight) | 把“收款权仍附条件”改为“收款权已无条件”，比较两次预览结果与生成的 Lean 代码。 |
| [04 发现实验室](https://pzlipzli.github.io/lean-gaap/lab.html#pairs=R11-R12) | 比较合同资产和应收款项。模拟拆开共享事实，验证错误映射造成的假冲突。 |

词典与规则按项目现有材料核查。[词义判别表](data/decisions.txt)记录条件共享、应区分和待核对的关系。构建时将 446 次历史用法与独立登记的 [版本及页码](data/occurrences.json)逐项比对。历史释义尚未按全部报告期和例外完成复核，不能推断全量覆盖。参考 [FASB 对同名术语和子专题的说明](https://asc.fasb.org/layoutComponents/getPdf?fileName=FASB_Codification_Notice_to_Constituents_V5.10_0.pdf&isSitesBucket=true#page=17)。

本机服务读取 `.local/us-gaap-ref-2026.xml` 作为可选索引，文件来自 [FASB 2026 报表分类标准引用文件](https://xbrl.fasb.org/us-gaap/2026/elts/us-gaap-ref-2026.xml)，仅用于段落定位。© 2010–2026 Financial Accounting Foundation, © 2007–2010 XBRL US, Inc. All rights reserved. [授权说明](https://xbrl.fasb.org/terms/TaxonomiesTermsConditions.html)。文件未写入静态网页。本机启用后，为目录中匹配的段落补充标签和定位链接。公开页面只使用仓库的编号、状态及原创模型。

## [ASC 逐段形式化清单](coverage/README.md)

[✅ 已形式化与 ⬜ 待办](coverage/README.md) · [100 段 Lean 代码及出处](Pilot100/README.md) · [合作者查重与认领](coverage/GUIDE.md) · [给 AI 的说明](AGENTS.md)

研究目录包含 23,898 个不同的 ASC 编号。每个段落只登记一次，已建模段落可直接跳到代码。“准则与 Lean”页可查阅 100 段模型及其测试。13 条交互模型覆盖其中 16 段，支持 6 种交易模板和 6 对跨规则检验。段落模型与交互模型分别计数。

```sh
python3 coverage/progress.py status 606-10-25-9
python3 coverage/progress.py next 606-10-32 --limit 5
```

## 检验一笔会计操作

**如果收到 120 万预付款，能否在本期全部确认为收入？** 试着只改一句话，观察同一笔收款的结论如何改变。

1. 在左侧输入「合同负债」、`deferred revenue` 或 `606-10-45-2`，查看段落出处、适用前提、字段与 Lean 定义。
2. 在右侧载入「合同负债转收入」，或粘贴下面的模拟交易。点 **转写为 Lean**，核对金额、控制权判断和每个字段旁的原文依据。
3. 把「尚未转移」改成「已转移」，再次转写。也可以改成「尚未发货」，看系统会追问哪个条件。

> 客户已全额预付120万元，商品控制权尚未转移。我们计划本期将120万元合同负债全部转为收入。

| 在单项时点履约、全额预收、期初未确认等假设下 | 模型累计收入 | 模型合同负债 | 对全额确认的判断 |
|---|---:|---:|---|
| 控制权尚未转移 | 0 元 | 120 万元 | 冲突 |
| 控制权已转移 | 120 万元 | 0 元 | 一致 |
| 只知道尚未发货 | 未确定 | 未确定 | 证据不足 |

依据可追溯至 FASB 历史更新文件中的 [控制权与履约](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=33)、[合同负债](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48)和[开票后代管](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=72)。实际判断须核对适用报告期的 [FASB ASC](https://asc.fasb.org/)、合同与证据。

![本机运行示例，Lean 验证了全额确认与模型冲突的断言](docs/preview.png)

## 发现临界点与反例

打开[发现实验室](https://pzlipzli.github.io/lean-gaap/lab.html)，点「发现库」里的长期资产减值案例，再点「在实验室复现」。账面金额固定为 30、公允价值固定为 20，未折现现金流由 29 增至 30 时，模型计算的减值损失由 10 降至 0。试着把公允价值也调到 30，看看这个跳变是否仍然存在。

- 13 个交互模型共扫描 40 个输入方向。28 个方向的归纳条件已通过 Lean 一般证明，3 个尚未证明，9 个存在反例。反例针对自动归纳的假设，不能据此认定会计准则矛盾或企业操纵利润。
- 公开网页使用 Lean 预先计算的结果，访客可调整参数、重扫、查看证据、下载证明。「保存发现」仅写入当前浏览器，清除站点数据会丢失笔记。公开网页不会将记录同步到其他设备。
- 本机运行 `python3 run.py --lab` 可重新试证，并把发现保存到本机 SQLite。直接打开 HTML 文件可离线浏览和扫描。详见[方法、边界和复现实验](lab/README.md)。

## 哪一步真的运行了 Lean？

- **网页演示**和直接打开 `index.html` 均在浏览器解析中文，用 JavaScript 预览，页面会显示「尚未编译」。点「在 Lean 网页运行」并确认后，会将含数值和事实的独立代码带到 [Lean 网页编辑器](https://live.lean-lang.org/)。请检查该编辑器的输出。外部服务的版本与可用性可能变化。
- **本地版**点击「运行 Lean」后，Python 只接收规定的结构化字段和预期结果，重建案例并调用本机 Lean。前后端生成的代码也会相互核对。点击「检验并存入项目」才会写入 `Cases/generated/`，该目录默认被 Git 忽略。
- **独立复核**可点「下载独立 .lean」，在下载目录执行 `lean Transaction.lean`。文件已包含所需定义，无需本项目路径。界面上的「复制代码」得到的是引用项目模块的短版。

[第一个案例](Cases/advance.lean)的核心是以下几行。输入金额以整元表示。`some false` 表示明确未转移，`none` 表示尚不清楚。

```lean
import Workbench
open Workbench

def transaction : Report :=
  advance (some 1200000) (some false) (some 1200000)

#eval transaction
example : transaction = ⟨.conflict, some 0⟩ := by decide
```

`#eval` 打印计算结果，`by decide` 验证这组输入是否真的得到「冲突、模型收入为 0」。**编译通过也可以意味着冲突得到了验证。** 把最后一行的 `.conflict` 改成 `.consistent`，Lean 就会拒绝。该负向测试已包含在 `tests/parser.cjs --lean` 中。

## 在本机运行

需要 Python 3.9+ 和 [Lean 4](https://lean-lang.org/install/)。仓库的 `lean-toolchain` 指定 Lean 4.19.0，可用 elan 安装。基础服务只使用 Python 标准库和 Lean 自带库。跨规则在线复算还需要本机 Node.js 18+。

```sh
git clone https://github.com/Pzlipzli/lean-gaap.git
cd lean-gaap
lean --version
python3 run.py --open
```

浏览器会打开终端显示的本机地址。默认使用 `https://pzlipzli.github.io/lean-gaap/`，端口被占用时自动另选。关闭服务用 Ctrl+C。若 Lean 未加入 PATH，可设置环境变量 `LEAN` 为编译器绝对路径。Windows 可以用 `py -3` 代替 `python3`。

## 测试与复现

```sh
python3 run.py --build
python3 run.py --check
node tests/parser.cjs --lean
```

- `--build` 生成 `dictionary.html`、`rules.html`、`index.html` 和 `lab.html`。已有结果表与模型一致时可直接复用，缺失或模型发生变化时需要本机 Lean 重新计算。
- `--check` 编译项目、证明和 `Cases/` 下的案例，含本地保存的案例，同时检查段落清单、段落模型和兼容接口。只在可信代码上运行。
- 最后一条命令需 Node.js 18+。它检查 34 个输入、6 份固定案例、6 个独立文件和一条应失败的断言。
- 可选的 `node tests/browser.cjs` 需要 Node 可加载 Playwright 和 Chromium，并另开终端启动 `python3 run.py --port 8796`。测试会重建预览图并保存一笔虚构案例。若端口不同，设置 `APP_URL` 为终端显示的地址，不带末尾斜杠。

## 范围

| 场景 | 可以改动的关键事实 | 案例 |
|---|---|---|
| 合同负债转收入 | 收款、控制权、拟确认收入 | [advance](Cases/advance.lean) |
| 开票后代管 | 一般控制权条件、实质理由、标识、可交付性、自用与改供权 | [hold](Cases/hold.lean) |
| 机器、备件和保管 | 三项分摊、已履行保管部分、拟确认收入 | [splitSale](Cases/splitSale.lean) |
| 销售佣金 | 增量成本、可收回性、政策、原摊销月数 | [commission](Cases/commission.lean) |
| 合同资产与应收款 | 控制权、已收款、权利条件、列报方案 | [classifyRight](Cases/classifyRight.lean) |
| 长期资产减值 | 账面金额、未折现现金流、公允价值、拟计提额 | [impairment](Cases/impairment.lean) |

- [223 个词条](data/terms.json)含 194 个历史词头和 29 个研究补充概念。28 个词条可通过字段或场景关联至模型。其余提供检索与出处。近义词仅用于召回候选，定义可能随范围、版本改变。
- [13 个局部规则](USGAAP.lean)对应[规则卡片](data/rules.json)和 [40 条字段映射](data/bindings.json)。[6 个场景函数](Workbench.lean)只使用部分规则，另有场景假设和金额计算。参见[研究案例](https://pzlipzli.github.io/lean-gaap/docs/review.html)与[对标说明](docs/COMPARISON.md)。
- [中文解析器](app/logic.js)使用有限句式。建议每句一个事实，使用阿拉伯数字并注明单位。多个交易、币种、时段履约等需要单独分析。部分漏读、否定和复杂条件可能导致误判，请逐项核对，尤其是适用假设。
- `consistent`、`conflict`、`missing`、`outside` 分别表示与模型一致、冲突、证据或方案不足、超出模型范围。只检验给定模型及输入的逻辑后果。未经过独立会计专业复核，不能据此判定财务造假、盈余管理或出具审计意见。

**隐私**　请用虚构数据。原文在浏览器处理，导出文件、外部编辑器链接和本机保存的案例仍可能包含金额和交易特征。不要向公共 Issue、代码仓库或外部编辑器提交机密信息。见[反馈指南](CONTRIBUTING.md)。
