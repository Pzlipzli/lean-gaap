# Lean GAAP · 100 段转写实验

[查看全部段落的形式化进度](../coverage/README.md) · [查重与协作](../coverage/GUIDE.md)

**100 个不同的 ASC 段落编号 · 100 个可执行函数 · 261 个逐段测试 · 6 个组合与衔接定理**

从下方索引点击段落编号，直接查看对应的中文假设、Lean 定义与测试。点击最右侧的页码可核对来源。也可以先看 [四个组合场景](Examples.lean) 或 [全部规则](Rules.lean)。

网页已接入段落检索。查阅[版本凭证](../versions/README.md)和[转写流程](../versions/AI.md)。原 [10 个公开模型](../USGAAP.lean) 引用了 13 个不同段落，本次保留这些编号并新增 87 个。样本含 86 段收入准则、13 段合同成本及 1 段长期资产减值，适合研究合同负债、收入时点和估计变动。它集中于相近主题，用量和难度不能直接外推至全部美国准则。

## 先看一个可以改输入的实验

已预收 1,200,000，限单一时点履约商品。代管理由充分、实物已单独识别且可交付，卖方不能自行使用，无独立保管义务。假定其他控制权证据均已满足，改变卖方改交他人的能力。

| 调用 | 能否改交他人 | 累计可确认收入 | 仍列合同负债 |
|---|---|---:|---|
| `heldAdvance 1200000 true false` | 否 | 1,200,000 | 否 |
| `heldAdvance 1200000 true true` | 是 | 0 | 是 |

[组合代码](Examples.lean#L6-L25) 串联 606-10-55-83、25-30、25-23、45-2。定理 `redirectKeepsLiability` 对任意自然数金额和任意一般控制判断成立。变更输入须有事实依据，模型的跳变本身无法证明实际存在盈余操纵。

另外三组示例分别检查佣金简化的 12/13 月边界、附退货权销售的收入和退款负债，以及账面额为 1,000 时预计现金流从 999 变为 1,000 的损失变化。

## 如何验证

在该分支仓库根目录，使用 Python 3.9+ 和仓库指定的 Lean 4.19.0，无需 Mathlib。运行下列命令。

```sh
python3 Pilot100/check.py
```

脚本核对编号和链接位置，在临时目录中编译 USGAAP、Workbench、段落模型、组合示例和兼容接口，打印案例和定理依赖，结束后清理编译产物。若 lean 不在 PATH 中，可用环境变量 `LEAN` 指定可执行文件绝对路径。修改 [Examples.lean](Examples.lean) 中的 `#eval` 后重跑，就能观察输出。

## 计数与适用范围

- 一段对应一个有明确输入、输出的局部模型。部分函数只覆盖某个分项、排除条件、必要条件或复核信号。段落计数不表示完整语义覆盖。每段至少两个由 Lean `decide` 核验的例子。六个组合与衔接定理单独统计。
- R01、R02、R03、R05、R06、R08、R09、R10 复用已有定义。R04 分成 25-23、24、30，R07 分成 340-40-25-1、2 并测试等价性。主项目的规则表和网页保持原样。
- 布尔值表示已经核实的事实，证据不足时请暂停，不能按 false 录入。true 的含义取决于函数，有时代表发现遗漏。none 的含义见逐段注释，可表示超出适用域、输入无效或须交给其他规则。
- 同一测试中的金额使用同一单位。Nat 为非负整数，Int 可带符号。比例用分子、分母保留精度。按整月测试的边界不可直接套用于零散天数。
- 来源以 FASB 发布的 ASU 2014-09 Section A 和 2016 年修订为主，360-10-35-17 参照 Grant Thornton 转载的段落。页码按 PDF 文件起算。使用修订文本时应区分新增和删除的内容。请在 [FASB Codification](https://asc.fasb.org/) 核对适用报告期、最新修订、范围及例外。
- 编译与测试验证代码内部行为。样本尚未经过独立会计专家逐段校准，不能据此作出审计结论。这里仅提供原创模型、示例和出处链接。

## 逐段索引

### 606-10-25　收入确认与履约义务（41 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [606-10-25-1](Rules.lean#L6-L12) | 合同成立的五项条件 | `contractGate` | 3 | [2016-12 p.15](https://storage.fasb.org/ASU%202016-12.pdf#page=15) |
| [606-10-25-2](Rules.lean#L14-L20) | 协议的可执行性 | `enforceableAgreement` | 3 | [2016-12 p.16](https://storage.fasb.org/ASU%202016-12.pdf#page=16) |
| [606-10-25-3](Rules.lean#L22-L27) | 合同期间 | `inContractPeriod` | 2 | [2016-12 p.16](https://storage.fasb.org/ASU%202016-12.pdf#page=16) |
| [606-10-25-4](Rules.lean#L29-L35) | 双方可无偿终止 | `excludedUnperformed` | 3 | [2016-12 p.16](https://storage.fasb.org/ASU%202016-12.pdf#page=16) |
| [606-10-25-5](Rules.lean#L37-L42) | 已合格合同的重评限制 | `noReassessment` | 2 | [2016-12 p.17](https://storage.fasb.org/ASU%202016-12.pdf#page=17) |
| [606-10-25-6](Rules.lean#L44-L49) | 未合格合同的持续评估 | `keepAssessing` | 2 | [2016-12 p.17](https://storage.fasb.org/ASU%202016-12.pdf#page=17) |
| [606-10-25-7](Rules.lean#L51-L59) | 未合格合同的收款转收入 | `failedContractRevenue` | 5 | [2016-12 p.17](https://storage.fasb.org/ASU%202016-12.pdf#page=17) |
| [606-10-25-8](Rules.lean#L61-L67) | 未合格时收到的对价 | `pendingLiability` | 3 | [2016-12 p.17](https://storage.fasb.org/ASU%202016-12.pdf#page=17) |
| [606-10-25-9](Rules.lean#L69-L74) | 合同合并 | `combineContracts` | 2 | [2014-09 A p.29](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=29) |
| [606-10-25-10](Rules.lean#L76-L82) | 合同变更成立 | `modification` | 3 | [2014-09 A p.29](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=29) |
| [606-10-25-11](Rules.lean#L84-L89) | 变更价格待定 | `estimateChange` | 2 | [2014-09 A p.29](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=29) |
| [606-10-25-12](Rules.lean#L91-L97) | 变更单独成约 | `separateChange` | 3 | [2014-09 A p.29](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=29) |
| [606-10-25-13](Rules.lean#L99-L105) | 变更后剩余对价 | `prospectivePool` | 3 | [2014-09 A p.30](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=30) |
| [606-10-25-14](Rules.lean#L107-L113) | 识别履约义务 | `obligationUnit` | 3 | [2016-10 p.13](https://storage.fasb.org/ASU%202016-10.pdf#page=13) |
| [606-10-25-15](Rules.lean#L115-L120) | 系列转移模式 | `seriesPattern` | 2 | [2016-10 p.13](https://storage.fasb.org/ASU%202016-10.pdf#page=13) |
| [606-10-25-16](Rules.lean#L122-L128) | 明示和默示承诺 | `promised` | 3 | [2016-10 p.14](https://storage.fasb.org/ASU%202016-10.pdf#page=14) |
| [606-10-25-16A](Rules.lean#L130-L135) | 不重大项目的成本 | `minorAccrual` | 2 | [2016-10 p.14](https://storage.fasb.org/ASU%202016-10.pdf#page=14) |
| [606-10-25-16B](Rules.lean#L137-L142) | 重大权利例外 | `blockedRelief` | 2 | [2016-10 p.14](https://storage.fasb.org/ASU%202016-10.pdf#page=14) |
| [606-10-25-17](Rules.lean#L144-L149) | 履约准备活动 | `excludeSetup` | 2 | [2016-10 p.14](https://storage.fasb.org/ASU%202016-10.pdf#page=14) |
| [606-10-25-18](Rules.lean#L151-L157) | 承诺类型举例 | `listedPromise` | 3 | [2016-10 p.14](https://storage.fasb.org/ASU%202016-10.pdf#page=14) |
| [606-10-25-18A](Rules.lean#L159-L164) | 控制转移前运输 | `preControlFulfillment` | 2 | [2016-10 p.15](https://storage.fasb.org/ASU%202016-10.pdf#page=15) |
| [606-10-25-18B](Rules.lean#L166-L172) | 控制转移后运输 | `shippingAccrual` | 3 | [2016-10 p.15](https://storage.fasb.org/ASU%202016-10.pdf#page=15) |
| [606-10-25-19](Rules.lean#L174-L179) | 可区分的商品或服务 | `distinctItem` | 2 | [2016-10 p.15](https://storage.fasb.org/ASU%202016-10.pdf#page=15) |
| [606-10-25-20](Rules.lean#L181-L186) | 可随时取得的资源 | `availableResource` | 2 | [2016-10 p.16](https://storage.fasb.org/ASU%202016-10.pdf#page=16) |
| [606-10-25-21](Rules.lean#L188-L193) | 不可单独识别的迹象 | `integrationSignal` | 2 | [2016-10 p.16](https://storage.fasb.org/ASU%202016-10.pdf#page=16) |
| [606-10-25-22](Rules.lean#L195-L201) | 组合至可区分 | `firstDistinctBundle` | 3 | [2016-10 p.17](https://storage.fasb.org/ASU%202016-10.pdf#page=17) |
| [606-10-25-23](Rules.lean#L203-L208) | 控制权转移与确认 | `transferredRevenue` | 2 | [2014-09 A p.33](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=33) |
| [606-10-25-24](Rules.lean#L210-L216) | 履约时间分类 | `pointBasis` | 3 | [2014-09 A p.33](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=33) |
| [606-10-25-25](Rules.lean#L218-L223) | 控制的两项能力 | `controlAbilities` | 2 | [2014-09 A p.34](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=34) |
| [606-10-25-26](Rules.lean#L225-L230) | 回购安排复核 | `missingBuybackReview` | 2 | [2014-09 A p.34](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=34) |
| [606-10-25-27](Rules.lean#L232-L238) | 时段法三条路径 | `overTimeGate` | 3 | [2014-09 A p.34](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=34) |
| [606-10-25-28](Rules.lean#L240-L245) | 无替代用途 | `noAlternativeUse` | 2 | [2014-09 A p.34](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=34) |
| [606-10-25-29](Rules.lean#L247-L252) | 迄今履约收款权 | `paymentRight` | 2 | [2014-09 A p.35](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=35) |
| [606-10-25-30](Rules.lean#L254-L260) | 时点确认门槛 | `pointTransfer` | 3 | [2014-09 A p.35](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=35) |
| [606-10-25-31](Rules.lean#L262-L268) | 时段法累计收入 | `progressRevenue` | 3 | [2014-09 A p.36](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=36) |
| [606-10-25-32](Rules.lean#L270-L276) | 进度方法的一致性 | `progressPolicy` | 3 | [2014-09 A p.36](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=36) |
| [606-10-25-33](Rules.lean#L278-L283) | 进度方法评估 | `methodReviewGap` | 2 | [2014-09 A p.36](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=36) |
| [606-10-25-34](Rules.lean#L285-L290) | 排除未转移项目 | `controlledUnits` | 2 | [2014-09 A p.37](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=37) |
| [606-10-25-35](Rules.lean#L292-L298) | 履约进度估计变更 | `estimateGap` | 3 | [2014-09 A p.37](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=37) |
| [606-10-25-36](Rules.lean#L300-L306) | 进度信息可靠性 | `blockProgressMethod` | 3 | [2014-09 A p.37](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=37) |
| [606-10-25-37](Rules.lean#L308-L314) | 按可收回成本确认 | `costBasisRevenue` | 3 | [2014-09 A p.37](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=37) |

### 606-10-32　交易价格与分配（29 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [606-10-32-1](Rules.lean#L316-L322) | 履约时确认的金额 | `allocatedRevenue` | 3 | [2014-09 A p.37](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=37) |
| [606-10-32-2](Rules.lean#L324-L329) | 剔除代收款 | `netPrice` | 2 | [2014-09 A p.38](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=38) |
| [606-10-32-2A](Rules.lean#L331-L337) | 交易税政策选择 | `taxElection` | 3 | [2016-12 p.24](https://storage.fasb.org/ASU%202016-12.pdf#page=24) |
| [606-10-32-4](Rules.lean#L339-L344) | 交易价格的合同假设 | `pricePremise` | 2 | [2014-09 A p.38](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=38) |
| [606-10-32-7](Rules.lean#L346-L352) | 隐含价格让步 | `variableSignal` | 3 | [2014-09 A p.39](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=39) |
| [606-10-32-8](Rules.lean#L354-L360) | 期望值法 | `expectedHundredths` | 3 | [2014-09 A p.39](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=39) |
| [606-10-32-10](Rules.lean#L362-L368) | 退款负债 | `refundDue` | 3 | [2014-09 A p.39](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=39) |
| [606-10-32-11](Rules.lean#L370-L375) | 限制可变对价 | `constrainedAmount` | 2 | [2014-09 A p.40](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=40) |
| [606-10-32-14](Rules.lean#L377-L383) | 期末交易价格重估 | `priceUpdateGap` | 3 | [2014-09 A p.40](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=40) |
| [606-10-32-17](Rules.lean#L385-L392) | 重大融资成分排除 | `financingExcluded` | 4 | [2014-09 A p.41](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=41) |
| [606-10-32-18](Rules.lean#L394-L400) | 一年内融资简化 | `skipFinancing` | 3 | [2014-09 A p.42](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=42) |
| [606-10-32-19](Rules.lean#L402-L407) | 折现率锁定 | `rateDrift` | 2 | [2014-09 A p.42](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=42) |
| [606-10-32-20](Rules.lean#L409-L415) | 融资影响的列报 | `interestGap` | 3 | [2014-09 A p.42](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=42) |
| [606-10-32-21](Rules.lean#L417-L422) | 非现金对价计量日 | `noncashDateOK` | 2 | [2016-12 p.25](https://storage.fasb.org/ASU%202016-12.pdf#page=25) |
| [606-10-32-22](Rules.lean#L424-L430) | 无法估计非现金公允价值 | `noncashBasis` | 3 | [2016-12 p.25](https://storage.fasb.org/ASU%202016-12.pdf#page=25) |
| [606-10-32-23](Rules.lean#L432-L437) | 非现金对价变动 | `nonformChange` | 2 | [2016-12 p.25](https://storage.fasb.org/ASU%202016-12.pdf#page=25) |
| [606-10-32-24](Rules.lean#L439-L444) | 客户提供的投入 | `contributedInput` | 2 | [2016-12 p.25](https://storage.fasb.org/ASU%202016-12.pdf#page=25) |
| [606-10-32-25](Rules.lean#L446-L451) | 应付客户的对价 | `customerReduction` | 2 | [2014-09 A p.43](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=43) |
| [606-10-32-26](Rules.lean#L453-L459) | 超过取得标的公允价值 | `excessPaid` | 3 | [2014-09 A p.43](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=43) |
| [606-10-32-27](Rules.lean#L461-L466) | 冲减收入的时点 | `reductionDate` | 2 | [2014-09 A p.43](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=43) |
| [606-10-32-30](Rules.lean#L468-L474) | 单项系列的例外 | `seriesReview` | 3 | [2014-09 A p.44](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=44) |
| [606-10-32-31](Rules.lean#L476-L481) | 相对单独售价分摊 | `relativeShare` | 2 | [2014-09 A p.44](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=44) |
| [606-10-32-33](Rules.lean#L483-L488) | 估计单独售价的复核 | `sspGap` | 2 | [2014-09 A p.44](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=44) |
| [606-10-32-34](Rules.lean#L490-L496) | 余值法资格 | `residualEligible` | 3 | [2014-09 A p.45](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=45) |
| [606-10-32-36](Rules.lean#L498-L503) | 合同折扣 | `bundleDiscount` | 2 | [2014-09 A p.45](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=45) |
| [606-10-32-37](Rules.lean#L505-L510) | 折扣定向分配 | `targetDiscount` | 2 | [2014-09 A p.46](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=46) |
| [606-10-32-40](Rules.lean#L512-L517) | 可变对价定向分配 | `targetVariable` | 2 | [2014-09 A p.46](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=46) |
| [606-10-32-43](Rules.lean#L519-L525) | 交易价格变动的当期影响 | `satisfiedDelta` | 3 | [2014-09 A p.47](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=47) |
| [606-10-32-44](Rules.lean#L527-L533) | 价格变化定向分配的限制 | `targetingViolation` | 3 | [2014-09 A p.47](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=47) |

### 606-10-45　资产负债表列报（5 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [606-10-45-1](Rules.lean#L535-L540) | 无条件收款权单列 | `presentationGap` | 2 | [2014-09 A p.48](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48) |
| [606-10-45-2](Rules.lean#L542-L549) | 合同负债 | `advanceLiability` | 4 | [2014-09 A p.48](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48) |
| [606-10-45-3](Rules.lean#L551-L557) | 合同资产 | `conditionalAsset` | 3 | [2014-09 A p.48](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48) |
| [606-10-45-4](Rules.lean#L559-L565) | 应收款 | `receivableRight` | 3 | [2014-09 A p.48](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48) |
| [606-10-45-5](Rules.lean#L567-L572) | 合同资产使用其他名称 | `labelGap` | 2 | [2014-09 A p.49](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=49) |

### 606-10-55　应用指引（11 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [606-10-55-18](Rules.lean#L574-L580) | 按有权开票金额确认 | `invoiceRevenue` | 3 | [2014-09 A p.59](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=59) |
| [606-10-55-23](Rules.lean#L582-L587) | 附退货权销售 | `returnSale` | 2 | [2014-09 A p.60](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=60) |
| [606-10-55-26](Rules.lean#L589-L595) | 期末退款估计调整 | `refundRevenueChange` | 3 | [2014-09 A p.61](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=61) |
| [606-10-55-27](Rules.lean#L597-L602) | 收回商品权资产 | `recoveryAsset` | 2 | [2014-09 A p.61](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=61) |
| [606-10-55-28](Rules.lean#L604-L609) | 等同商品交换 | `exchangeExclusion` | 2 | [2014-09 A p.61](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=61) |
| [606-10-55-31](Rules.lean#L611-L616) | 单独购买的保修 | `separateWarranty` | 2 | [2014-09 A p.62](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=62) |
| [606-10-55-79](Rules.lean#L618-L623) | 寄售交货 | `consignmentBlock` | 2 | [2014-09 A p.71](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=71) |
| [606-10-55-83](Rules.lean#L625-L631) | 售后代管附加门槛 | `holdGate` | 3 | [2014-09 A p.72](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=72) |
| [606-10-55-84](Rules.lean#L633-L639) | 代管服务的剩余义务 | `custodyGap` | 3 | [2014-09 A p.73](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=73) |
| [606-10-55-87](Rules.lean#L641-L647) | 无法客观核实验收条件 | `acceptanceBlock` | 3 | [2014-09 A p.73](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=73) |
| [606-10-55-88](Rules.lean#L649-L655) | 试用期控制转移 | `trialBlock` | 3 | [2014-09 A p.73](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=73) |

### 340-40-25　取得与履约成本（8 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [340-40-25-1](Rules.lean#L657-L663) | 取得成本资本化 | `costAsset` | 3 | [2014-09 A p.150](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=150) |
| [340-40-25-2](Rules.lean#L665-L671) | 增量取得成本 | `incrementalCost` | 3 | [2014-09 A p.150](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=150) |
| [340-40-25-3](Rules.lean#L673-L679) | 取得合同与否均发生的成本 | `unavoidableExpense` | 3 | [2014-09 A p.150](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=150) |
| [340-40-25-4](Rules.lean#L681-L688) | 取得成本的一年简化 | `expenseElection` | 4 | [2014-09 A p.150](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=150) |
| [340-40-25-5](Rules.lean#L690-L695) | 履约成本资本化门槛 | `fulfillGate` | 2 | [2014-09 A p.151](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=151) |
| [340-40-25-6](Rules.lean#L697-L703) | 其他专题优先 | `routeElsewhere` | 3 | [2014-09 A p.151](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=151) |
| [340-40-25-7](Rules.lean#L705-L710) | 直接相关成本类型 | `directCost` | 2 | [2014-09 A p.151](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=151) |
| [340-40-25-8](Rules.lean#L712-L718) | 应立即费用化的履约成本 | `fulfillExpense` | 3 | [2014-09 A p.151](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=151) |

### 340-40-35　合同成本后续计量（5 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [340-40-35-1](Rules.lean#L720-L726) | 合同成本摊销 | `linearCost` | 3 | [2014-09 A p.152](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=152) |
| [340-40-35-2](Rules.lean#L728-L734) | 摊销估计变更 | `amortizationGap` | 3 | [2014-09 A p.152](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=152) |
| [340-40-35-3](Rules.lean#L736-L742) | 合同成本减值 | `contractLoss` | 3 | [2016-20 p.17](https://storage.fasb.org/ASU%202016-20.pdf#page=17) |
| [340-40-35-5](Rules.lean#L744-L750) | 减值测试顺序 | `testingOrder` | 3 | [2016-20 p.18](https://storage.fasb.org/ASU%202016-20.pdf#page=18) |
| [340-40-35-6](Rules.lean#L752-L757) | 已确认减值不得转回 | `reversalViolation` | 2 | [2014-09 A p.153](https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=153) |

### 360-10-35　长期资产减值（1 段）

| ASC 段落 → 代码 | 规则 | Lean 函数 | 测试 | 来源与 PDF 起始页 |
|---|---|---|---:|---|
| [360-10-35-17](Rules.lean#L759-L765) | 长期资产可收回性 | `longLivedLoss` | 3 | [Grant Thornton p.12](https://www.grantthornton.com/content/dam/grantthornton/website/assets/content-page-files/audit/pdfs/viewpoint-2020/applying-ASC-360-right-use-assets/applying-asc-360-right-use-assets.pdf#page=12) |
