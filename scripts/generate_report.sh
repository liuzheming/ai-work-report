#!/usr/bin/env bash

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
RAW_DIR="${ROOT_DIR}/raw"
REPORTS_DIR="${ROOT_DIR}/reports"
PROMPT_FILE="${ROOT_DIR}/prompts/report_prompt.md"

TARGET_INPUT="${1:-$(date '+%Y-%m-%d')}"

case "${TARGET_INPUT}" in
  *.md)
    RAW_FILE="${TARGET_INPUT}"
    TARGET_DATE="$(basename "${TARGET_INPUT}" .md)"
    ;;
  *)
    TARGET_DATE="${TARGET_INPUT}"
    RAW_FILE="${RAW_DIR}/${TARGET_DATE}.md"
    ;;
esac

OUTPUT_FILE="${REPORTS_DIR}/${TARGET_DATE}.md"

mkdir -p "${REPORTS_DIR}"

if [ ! -f "${RAW_FILE}" ]; then
  echo "Raw input not found: ${RAW_FILE}" >&2
  exit 1
fi

PROMPT_NOTE="Prompt file not found."
if [ -f "${PROMPT_FILE}" ]; then
  PROMPT_NOTE="Prompt reference: ${PROMPT_FILE}"
fi

{
  echo "# Hermes Work Report - ${TARGET_DATE}"
  echo
  echo "> MVP template output. Replace placeholder text with model-generated summary when integration is available."
  echo
  echo "- Source raw file: ${RAW_FILE}"
  echo "- ${PROMPT_NOTE}"
  echo
  echo "## 1. 今日使用概览"
  echo
  echo "- 待补充：总结今天 Hermes CLI 的使用时段、会话数量、主要任务方向。"
  echo
  echo "## 2. 今日有效产出"
  echo
  echo "- 待补充：整理代码提交、文档产出、问题解决结果。"
  echo
  echo "## 3. 今日问题与卡点"
  echo
  echo "- 待补充：记录失败命令、阻塞点、反复操作。"
  echo
  echo "## 4. 使用方式改进建议"
  echo
  echo "- 待补充：基于今天的使用情况，提出可执行的优化建议。"
  echo
  echo "## 5. 明日建议"
  echo
  echo "- 待补充：给明天的工作安排和 Hermes 使用方式一个简短建议。"
  echo
  echo "## Raw Content"
  echo
  cat "${RAW_FILE}"
} > "${OUTPUT_FILE}"

printf 'Generated report: %s\n' "${OUTPUT_FILE}"
