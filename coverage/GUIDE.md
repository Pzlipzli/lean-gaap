# 给合作者与 AI 的操作指南

[打开清单](README.md) · [已有模型及出处](../Pilot100/README.md) · [仓库协作约定](../AGENTS.md)

## 1. 查重

使用 GitHub 最新的 `main`。在仓库根目录用 Python 3.9 或以上版本运行。查看清单无需安装 Lean。

```sh
python3 coverage/progress.py verify
python3 coverage/progress.py status 606-10-25-9 606-10-32-3
python3 coverage/progress.py next 606-10-32 --limit 5
```

| 状态 | 含义 | 下一步 |
|---|---|---|
| ✅ `done` | 已有局部形式化 | 用 `lean` 列打开原函数，若有遗漏就在原处补充 |
| 🟡 `claimed` | 合作者已认领 | 查看 `owner`，跳过或协商分工 |
| ⬜ `todo` | 尚未登记模型或认领 | 先确认段落适合形式化，再认领 |
| 查无编号 | 该快照未包含或编号格式不对 | 检查适用版本和分段，禁止当成待办直接写入 |

`status` 输出 JSON，`next` 只返回指定专题、子专题或小节下的待办。想用 Excel 查看全部行，可运行 `python3 coverage/progress.py export > asc-progress.csv`。临时导出文件无需提交。直接在 GitHub 查看时，点[分组 CSV](README.md)即可搜索完整编号。

## 2. 多人同时做时先认领

在最新 main 上建立自己的分支。以下示例中的 `alice` 请替换为公开 GitHub 用户名，示例编号也要先查状态。检查[进行中的 PR](https://github.com/Pzlipzli/lean-gaap/pulls) 和 [Issues](https://github.com/Pzlipzli/lean-gaap/issues) 是否已有人选取同一批段落。

```sh
python3 coverage/progress.py claim alice 606-10-32-3 606-10-32-5
python3 coverage/progress.py verify
```

将 `claims.tsv`、进度页与受影响的 CSV 一起提交认领 PR，合入 main 后全员可查。**本地命令不会自动上传，也没有跨分支锁**。若两人同时认领，先合入的记录优先，后提交者同步 main 后重新选择。合作者各自确认授权与发布方式。撤销或完成时删除自己对应的认领行，再运行 build。

## 3. 转写并交付

新文件使用 `Formalization/Rules/Name.lean`，文件名以大写英文字母开头，使用 UpperCamelCase，只用字母和数字。可导入 Std、USGAAP 或 Pilot100.Rules。每段用以下结构，替换所有占位符。适用期间、子项及例外写进 Scope。已有段落在原位置扩充，其他场景通过调用和定理复用。若改变首批样本的行数，同时更新 [Pilot100 索引](../Pilot100/README.md) 的代码锚点。

```lean
import Pilot100.Rules
namespace Formalization.Name

-- ASC <段落编号> · <简短名称>
-- Source: https://<公开来源及页码>
-- Scope: <适用版本、事实前提、忽略的条件与判断边界>
-- Terms: <逗号分隔的术语 ID 或 none (原因)>
-- Mapping: <条件与变量对应关系>
def <函数名> <形参> : <类型> :=
  <可执行规则>
example : <函数名> <输入一> = <预期一> := by decide
example : <函数名> <输入二> = <预期二> := by decide

end Formalization.Name
```

定义、测试和标记均顶格书写。测试按一行一条写。不要在规则文件里给辅助函数增加段落计数。用其他模块保存组合试验。不要提交非公开准则全文、客户数据或本机数据库。

按[AI 转写流程](../versions/AI.md)先核对[版本索引](../versions/INDEX.md)，修改后在 build 之前完成 draft 和 record。参考[可编译样本](../versions/examples/ContractLiability.lean)。核对每个受影响的依赖，提交新增凭证和更新的索引。

用仓库指定的 Lean 4.19.0 编译。仅在可信代码上运行。

```sh
python3 coverage/progress.py build
python3 coverage/progress.py check
python3 coverage/test_progress.py
```

build 根据 Lean 源码与认领记录重算状态，检查编号、测试、来源格式并编译后生成清单。check 复核清单和编译。verify 检查登记完整性、转写格式、版本凭证和生成文件，适合没有 Lean 的环境。查重按规范段落号进行，同一段的不同语言、不同子项不另计。语义相似但编号不同的规则仍需人工判断。验证通过后提交模型、来源、测试及变化的清单。合入前重新对照最新 main 并重跑检查。

<a id="snapshot"></a>
## 4. 快照与范围

编号来自 [ASC Reader](https://asc.understandingaccounting.org/) 的[公开研究目录](https://asc.understandingaccounting.org/agents/)版本 2。以 2026-09-09 至 10 日 UTC 采集的同一个快照为准，标识为 `sha256:15aea8165dff9f5ae47d9484f8470588b13b307f56e1d50801bf4d85ec190e3f`。这是第三方研究快照。请向 [FASB](https://asc.fasb.org/) 核对最新适用文本和生效日。

- [inventory.txt](inventory.txt) 按小节列示实际出现的段落尾号，保留字母后缀和编号缺口。星号表示来源的 pending 标记，感叹号表示来源的小节具有 SEC 标记。CSV 对应 `pending`、`sec` 两列，1 表示有标记。待修订标记与本项目完成状态独立。
- 97 个专题、540 个子专题、3,762 个小节、23,898 个唯一段落编号。含示例、过渡、历史内容及 SEC 段落。未形式化总数不能视为仍需编写同等数量的有效独立规则。
- 项目只保留编号和两种标记。上游各专题 JSON 中按 subtopics → sections → groups → paragraphs 读取 citation 与 pending，并记录小节的 is_sec。更换快照应逐条核对新增、删除、重编号与已有模型，再更新脚本中的快照校验值、计数及测试。不要覆盖历史模型。
- [兼容接口](../Formalization/Adapters.lean) 保留本机试验的 R11–R13 和分类案例。三个接口复用 606-10-45-3、606-10-45-4 和 340-40-25-3，各自只计一次。
