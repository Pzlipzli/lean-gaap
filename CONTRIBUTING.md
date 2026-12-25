# 参与试用

欢迎在 [Issues](https://github.com/Pzlipzli/lean-gaap/issues/new/choose) 留下可复现的例子。请用虚构数据。公开反馈请勿包含客户名称、真实合同、机密数字、联系方式或受限制的准则全文。

- 会计复核请给出适用期间、主体、ASC 段落、需要补充的事实、判断理由及公开出处。指出哪些是准则要求，哪些依赖案例假设。
- 中文解析问题请提供最小输入、预期字段、实际字段。若两种说法可能含义不同，请说明使用场景。
- Lean 复现请附最小模拟代码、Lean 版本与输出。指出错误发生在术语、事实、适用范围、模型或证明中的哪一环。
- 改动页面源文件后运行 `python3 run.py --build` 并一起提交重建的 `index.html`。运行 `python3 run.py --check` 与 `node tests/parser.cjs --lean`。请勿提交 `Cases/generated/` 或本机缓存。

单条反馈会先作为待复核问题。编译成功只能验证模型内的结论。

## 修改术语或 Lean 模型

先查[历史版本](versions/INDEX.md)，再按[转写与凭证流程](versions/AI.md)完成核对、建模、填写草稿和验证。请将新批次、索引、源文件与测试一起提交。补充准则修订或会计复核依据也可以单独登记。请勿改写已发布的凭证。

## 参与 Lean 形式化

请先读[按段落查重和认领](coverage/GUIDE.md)及 [AGENTS.md](AGENTS.md)。先查最新 main 和未合并的认领，再按 ASC 编号选题。提交新模型时提供出处、适用期、适用范围、例外和可复现的正反例。局部模型也算已登记，扩展现有条款请直接改原模型。只修改段落模型时可独立运行 `python3 coverage/progress.py check` 验证。
