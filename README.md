# ai-work-report

`ai-work-report` 是一个本地化的 MVP 工具，用于汇总 AI 协作过程中的使用记录、Git 变更与日志信息，并生成 Markdown 工作日报。

## 项目结构

- `raw/`：每日原始采集结果，例如 `raw/2026-04-29.md`
- `reports/`：生成后的日报，例如 `reports/2026-04-29.md`
- `prompts/`：后续接入模型时使用的提示词模板
- `scripts/`：采集脚本与报告生成脚本

## 安装说明

当前 MVP 不需要额外编译或安装。

运行环境：

- macOS with `bash` or `zsh`
- `git`
- 如果需要采集 Hermes 数据，`PATH` 中需要可用的 `hermes` CLI

可选操作：

```bash
chmod +x scripts/collect.sh scripts/generate_report.sh
```

## 生成原始日报数据

采集当天数据：

```bash
bash scripts/collect.sh
```

采集指定日期：

```bash
bash scripts/collect.sh 2026-04-29
```

采集指定日期，并只扫描指定工作目录：

```bash
bash scripts/collect.sh 2026-04-29 /path/to/repo-a /path/to/repo-b
```

也可以通过 `HERMES_WORK_DIRS` 配置扫描目录，多个目录用 `:` 分隔：

```bash
export HERMES_WORK_DIRS="/path/to/repo-a:/path/to/repo-b"
bash scripts/collect.sh
```

脚本行为说明：

- 如果没有传入工作目录，默认扫描当前项目根目录
- 命令失败不会中断流程，错误信息会写入原始 Markdown 文件
- 脚本不会修改 Hermes 配置，也不会删除任何日志
- 脚本只会扫描你传入或显式配置的目录
- 当前版本重点支持 Hermes CLI，后续可以扩展到 Codex、Dify 等其他工具

## 生成日报

根据当天的 `raw/<date>.md` 生成日报：

```bash
bash scripts/generate_report.sh
```

生成指定日期的日报：

```bash
bash scripts/generate_report.sh 2026-04-29
```

也可以直接传入 raw 文件路径：

```bash
bash scripts/generate_report.sh raw/2026-04-29.md
```

当前 MVP 的行为：

- 如果暂时没有接入模型，脚本会生成一个带占位内容的 Markdown 模板
- 报告固定包含 5 个章节
- 原始采集内容会附在报告底部，方便人工复盘或后续自动化处理

## 扩展报告模板

你可以修改 `prompts/report_prompt.md` 来调整：

- 报告结构
- 总结规则
- 输出语气和风格

如果后续接入模型，可以扩展 `scripts/generate_report.sh`，把 `raw/<date>.md` 和 `prompts/report_prompt.md` 一起发送给模型，并将返回结果保存到 `reports/<date>.md`。
