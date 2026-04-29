# ai-work-report

`ai-work-report` is a local MVP tool for collecting AI tool activity and generating a Markdown work report for a given day.

## Directory layout

- `raw/`: collected daily snapshots such as `raw/2026-04-29.md`
- `reports/`: generated daily reports such as `reports/2026-04-29.md`
- `prompts/`: prompt templates for future model-based report generation
- `scripts/`: collection and report generation scripts

## Installation

No build step is required for the MVP.

Prerequisites:

- macOS with `bash` or `zsh`
- `git`
- `hermes` CLI available in `PATH` if Hermes data should be collected

Optional:

```bash
chmod +x scripts/collect.sh scripts/generate_report.sh
```

## Generate the raw daily record

Collect today's data:

```bash
bash scripts/collect.sh
```

Collect a specific date:

```bash
bash scripts/collect.sh 2026-04-29
```

Collect a specific date and scan only selected work directories:

```bash
bash scripts/collect.sh 2026-04-29 /path/to/repo-a /path/to/repo-b
```

You can also configure scan roots with `HERMES_WORK_DIRS` using `:` as the separator:

```bash
export HERMES_WORK_DIRS="/path/to/repo-a:/path/to/repo-b"
bash scripts/collect.sh
```

Behavior notes:

- The script defaults to the current project root when no work directory is provided.
- Failed commands do not stop the workflow; errors are written into the raw Markdown file.
- The script does not modify Hermes configuration and does not delete any logs.
- The script only scans the directories you pass in or configure.
- The current collector focuses on Hermes CLI, and can be extended later for Codex, Dify, or other tools.

## Generate the daily report

Generate today's report from `raw/<date>.md`:

```bash
bash scripts/generate_report.sh
```

Generate a report for a specific date:

```bash
bash scripts/generate_report.sh 2026-04-29
```

Or pass a raw file path directly:

```bash
bash scripts/generate_report.sh raw/2026-04-29.md
```

Current MVP behavior:

- If no model integration is available, the script generates a Markdown template with placeholders.
- The report keeps five fixed sections.
- The full raw content is appended at the bottom for manual review or future automation.

## Extend the report template

Edit `prompts/report_prompt.md` to adjust:

- report structure
- summarization rules
- tone and output style

If you later connect a model, `scripts/generate_report.sh` can be extended to send `raw/<date>.md` together with `prompts/report_prompt.md` and save the returned Markdown into `reports/<date>.md`.
