# 异常搜索的共享清单

**[查看下一条与协作现场](PROGRESS.md)** · [按准则看起点](paragraphs.csv) · [全部变量路径](paths.csv) · [条款对](pairs.csv) · [旧实验](history.csv) · [事件原件](events.jsonl)

这里登记的是每一项**需要回答的问题**。一条路径可以产生零个、一个或多个发现。已有充分否定证据的路径同样跳过。历史上运行过但缺少可核查结果的路径保持未决。

统一使用 Pzlipzli/lean-gaap 的 `research/systematic-discovery-v1` 分支。四份 CSV 固定在本批次起点。实时状态以这个分支的追加日志和 PROGRESS 为准。不要在个人分支、旧副本或离线网页里认领。课程示范和手动浏览记录未自动上传到这里。

## 一条可直接交给 AI 的指令

> 从原仓库 research/systematic-discovery-v1 分支阅读 research/discovery/tracker/README.md。先查本人 mine --live，有在做的就从最后检查点继续。没有在做的才查看 next --live。已获发布授权和写权限时通过 claim 认领，拿到 confirmed 与 ticket 后再开始。只处理该路径，先复用 prior 和 evidence，不要重新运行整套扫描。保存检查点。提交时附上完整输入域、排除条件、证据链接、复现命令、残余范围和是否发现异常。不得以搜索不到、超时或少量样本为由填 clear。不确定就 block。完成后请其他合作者复核。

## 1. 如何排出全部路径

本批次冻结在 [7c78185](https://github.com/Pzlipzli/lean-gaap/tree/7c78185d27d33e07b9360f0196157bbcd948c9e7/research/discovery) 的 100 个 ASC 段落，沿用原范围、版本与复核限制。路径有可读 ID 和依据版本生成的 key。序号只用于排序，不能代替 ID。方法更新、换人和扩大候选搜索范围都属于同一问题的不同尝试。

|阶段|生成及去重|本轮起点|
|---|---|---|
|A 单变量|ASC 按数字和字母后缀自然排序，再按函数参数声明顺序。每个参数一条，正反方向合并|300 条，215 条已有证据|
|B 联合变量|相同段落顺序，先二元、再三元直到全部参数，按声明位置组合。不排列同一组变量|774 条，656 条已有证据|
|C 条款关系审查|所有不同段落的无序对按自然顺序排列，每对只审查一次。明确关联或举证为何独立|4,950 对。只做语义筛查，不要求逐对运行 Lean|
|D 关联组审计|所有 C 对复核完毕后，以确认有关联的边建立图。每个含至少两段的连通分量只生成一项联合任务|依赖未齐时显示待生成，不报零冲突|

n 个参数的所有非空子集恰有 2ⁿ−1 个。A+B 实测 1,074 条，检查路径 ID 和版本 key 的唯一性。C 恰有 100×99/2 项。D 的工作量必须等图确定后再算。A、B、C 先后派发，已认领、待审与阻塞的项暂时跳过，退回的路径按原序号重新进入队列。所有阶段没有待做、占用、待审和阻塞，并且分组完成后，才显示当前批次闭合。

**覆盖口径**

- A 与 B 的端点均须在声明输入域内。布尔值取两态。整数和自然数按一个已声明单位相邻。Option Bool 的三种状态两两比较。Option Nat 还包括缺值和给定值之间的切换。列表按单次插入、删除或元素内部一个基本值的一步变化计算。不能明确单位、有效事实域、未知语义或等价关系时阻塞。缺值不能默认为零或假。
- A 记录输出改变的全部条件。金额型同时给出差分、方向和量纲，区分未定义或不适用。遇到分数须按金额比较，不能把不同分母的同一金额当作跳变。临界点与跳变量是同一路径的属性。
- B 改动集合恰为该组变量，其他输入固定。检验每个方向和全部真子集，找包含极小的翻转。若中间组合在现实中不可能，需要标明模型与现实范围。模型真值表的正确性不能替代经济可行性复核。
- C 核对主体、期间、例外、口径、共享事实、同类输出、交叉引用和共同约束。存在跨三条及以上的约束时，将共同参与者连通。没有同名变量或没有旧记录不能单独支持 independent。两条之间存在调用、同一计量对象或联合约束时优先保留链接。不确定的关系暂存或阻塞。D 需要把关联映射和跨组独立假设一起复核，只有依赖图完整时才可按分量拆开。
- D 在同一适用域下复用旧的已证结果，按组枚举必要与允许的处理、约束、例外、多重解释、全部极小冲突和需要穷尽决策的空白。仅在新增限制、不同口径或更大组合时补算。组内子问题较多时把已查集合与剩余范围写入检查点。当前最小派工单位为一整个组。跨期、任意新交易结构、未建模条款和所有可能的异常种类均未宣称覆盖。

## 2. 复用旧资料

先导入 [snapshot.json](../snapshot.json)、[Certificates.lean](../Certificates.lean) 和[旧网站记录](../../../lab/catalog.json)，不调用 Lean。815 条直接沿用原有分析结果。另有 56 条通过已证明的数值分段表推导得到。对单数值模型，合并各布尔切片的分界。若数值也要加一，同时纳入分界减一的位置。相邻分界之间没有输出变化，因此每个区间取一个代表即可精确比较各方向和全部真子集。这部分推导由 Python 执行，未新增 Lean 证明。

`lean-axis` 和 `lean-difference` 指向 Lean 定理。`finite-minimal` 指向布尔联合变化的两种穷举核对。`interval` 指向数值分段等式。`interval-derived` 是上述二次推导。`three-states` 单独保留未知。命中数按该行口径计数，不能相加解释为会计问题数。148 条零命中路径也已纳入覆盖。

旧的 40 条交互轴记录、78 个交互模型对的筛选结论和 88 个联合输出要求分开登记。R 编号和完整 ASC 的口径可能不同。旧实验的 6 组登记关系会在对应 C 任务中提示复用，先确认范围，再判定是否可用。先前会话中未留痕的实验无法从仓库恢复。

本轮起点第 26 条 `A/340-40-35-1/cost`。旧 R09_c 比较了 62,400 组，未得到其全域证明。此任务要求固定摊销月份、已过月份，分析成本增加一个单位的全部影响。先读已有定义和结果，检查月份为零、已过月份为零、未期满与期满封顶。不要照搬旧网格。后面依次处理 months 和 elapsed。

## 3. 查看和接力

在仓库根目录使用 Python 3.9+。以下示例的 alice 和 bob 替换为各自的公开 GitHub 登录名。省略 `--live` 时读取本地检出，不保证最新。实时读写要求 Git 能访问上面的共享分支。若原仓库叫 upstream，用 `--remote upstream`。在个人 fork 写入不会占用正式路径。

```sh
Q=research/discovery/tracker/work.py
python3 "$Q" verify --live
python3 "$Q" mine --actor alice --live
python3 "$Q" next --limit 3 --live
python3 "$Q" show 340-40-35-1 --live
python3 "$Q" show A/340-40-35-1/cost --live
python3 "$Q" export 606-10-45-2 --live
```

`show 段落号` 返回 A、B 路径。`export 段落号` 还包括相关条款对。`prior` 查看旧交互实验的原件与证据，`history 路径` 读取交接记录。按需生成可检索的离线快照。

```sh
python3 research/discovery/tracker/render.py --live --html .build/paths.html
```

**以下是写入命令。** 仅在获准向公开研究分支提交时执行。只读用户由有权限的维护者代登记。检查本地 Git 的公开提交署名和邮箱设置。不得上传客户数据、准则受限原文、未授权材料或令牌。

```sh
python3 "$Q" claim --actor alice --publish
```

请求自动挑选顺序最靠前的可领项。返回 `confirmed` 提交号和 `task.ticket` 后才可开工。按实际输出填写路径和票号。

```sh
P='A/340-40-35-1/cost'
T='替换为本次认领号'
python3 "$Q" save "$P" --actor alice --ticket "$T" --note '已查范围、证据位置、下一处断点' --publish
mkdir -p .build
python3 "$Q" template "$P" --live > .build/result.json
```

填写 JSON。保留 path 和 key。scope 写完整范围、假设和例外，method 写证明或算法，observed 写结论及反例，reproduce 给出复现步骤，references 提供固定公开证据定位，remaining 只在没有残余范围时填 none。程序校验字段、版本和状态，结论需要独立检查。提交只会写入 JSON 和事件记录，引用的代码或证明应先在授权位置保存。

```sh
python3 "$Q" submit "$P" --actor alice --ticket "$T" --result clear --artifact .build/result.json --note '提交复核的摘要' --publish
python3 "$Q" show "$P" --live
python3 "$Q" accept "$P" --actor bob --ticket "$T" --note '独立复核依据' --publish
```

|动作|状态变化|
|---|---|
|claim / save|每人同时最多一个在做任务。save 只保存断点，不释放|
|release / block|当前认领人附交接说明。前者回到原序，后者等待解决障碍|
|resume / recover|解除阻塞或由维护者确认原执行人已经停工后收回失联认领。请写明协商记录。票号不会自动过期抢占|
|submit|进入待复核。A、B、D 用 clear 或 finding，C 用 linked 或 independent|
|accept / return|其他复核者通过或附理由退回。只有通过才算新增完成|
|reopen|重新打开已复核路径。D 已生成后的上游分组变更要另立新版批次|

除 claim 外，动作均需传路径、actor、ticket、note 和 --publish。所有事件留痕。共享分支以 Git 写权限为准，actor 是公开协作标识，票号用于拒绝旧请求。它们不验证自然人身份。其他用户不得冒用署名或跳过协作约定。

## 4. 并发、修订与验收

写入先读共享分支头，在临时 Git 索引中只更新 `events.jsonl` 和 `PROGRESS.md`，用普通快进推送提交。并发写入只有一个可以基于旧分支头成功，失败者先查 `mine --live` 再重试。不得强推。发布不会移动本地工作分支。本地清单可能落后，实时查询应带 `--live`。拒绝写入、网络结果不明或没有确认回执时不得据本地状态开工。

计划绑定原始输入、模型凭证和证明摘要。版本不匹配即停止派工。准则或方法修订时保留原批次，另行生成新批次并比较 ID、依赖、口径与证据。只在复核确认可复用时继承。当前工具尚未自动跨版本迁移，也不能阻止绕过队列私下重复计算。

```sh
python3 research/discovery/tracker/test_work.py
python3 research/discovery/tracker/render.py
python3 research/discovery/tracker/work.py verify
```

测试在临时 Git 仓库里模拟两个执行者竞争同一任务，并核对交接、票号、证据、变更链、分组与区间推导。示例和测试不会认领正式工作。
