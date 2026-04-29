#!/usr/bin/env bash

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
RAW_DIR="${ROOT_DIR}/raw"

TARGET_DATE="${1:-$(date '+%Y-%m-%d')}"
DAY_START="${TARGET_DATE} 00:00:00"
OUTPUT_FILE="${RAW_DIR}/${TARGET_DATE}.md"

mkdir -p "${RAW_DIR}"

if [ "$#" -gt 1 ]; then
  shift
  WORK_DIRS=("$@")
elif [ -n "${HERMES_WORK_DIRS:-}" ]; then
  IFS=':' read -r -a WORK_DIRS <<< "${HERMES_WORK_DIRS}"
else
  WORK_DIRS=("${ROOT_DIR}")
fi

timestamp() {
  date '+%Y-%m-%d %H:%M:%S'
}

write_section() {
  printf '\n## %s\n\n' "$1" >> "${OUTPUT_FILE}"
}

write_block() {
  printf '```text\n' >> "${OUTPUT_FILE}"
  cat >> "${OUTPUT_FILE}"
  printf '\n```\n' >> "${OUTPUT_FILE}"
}

run_and_capture() {
  local title="$1"
  shift

  printf '### %s\n\n' "${title}" >> "${OUTPUT_FILE}"
  printf '`$ %s`\n\n' "$*" >> "${OUTPUT_FILE}"

  if command -v "$1" >/dev/null 2>&1; then
    local output
    if output="$("$@" 2>&1)"; then
      printf '%s\n' "${output}" | write_block
    else
      printf 'Command failed with exit code %s.\n\n' "$?" >> "${OUTPUT_FILE}"
      printf '%s\n' "${output}" | write_block
    fi
  else
    printf 'Command not found: `%s`\n\n' "$1" >> "${OUTPUT_FILE}"
  fi
}

append_git_repo() {
  local repo_dir="$1"

  printf '### Repository: `%s`\n\n' "${repo_dir}" >> "${OUTPUT_FILE}"

  printf '`$ git -C %s status --short --branch`\n\n' "${repo_dir}" >> "${OUTPUT_FILE}"
  local status_output
  if status_output="$(git -C "${repo_dir}" status --short --branch 2>&1)"; then
    printf '%s\n' "${status_output}" | write_block
  else
    printf 'git status failed with exit code %s.\n\n' "$?" >> "${OUTPUT_FILE}"
    printf '%s\n' "${status_output}" | write_block
  fi

  printf '`$ git -C %s log --since=%s --date=iso --pretty=format:%%h %%ad %%an %%s`\n\n' "${repo_dir}" "${DAY_START}" >> "${OUTPUT_FILE}"
  local log_output
  if log_output="$(git -C "${repo_dir}" log --since="${DAY_START}" --date=iso --pretty=format:'%h %ad %an %s' 2>&1)"; then
    if [ -n "${log_output}" ]; then
      printf '%s\n' "${log_output}" | write_block
    else
      printf '_No commits since %s._\n\n' "${DAY_START}" >> "${OUTPUT_FILE}"
    fi
  else
    printf 'git log failed with exit code %s.\n\n' "$?" >> "${OUTPUT_FILE}"
    printf '%s\n' "${log_output}" | write_block
  fi
}

find_git_repos() {
  local base_dir="$1"

  if [ ! -d "${base_dir}" ]; then
    printf 'Skipping missing directory: `%s`\n\n' "${base_dir}" >> "${OUTPUT_FILE}"
    return
  fi

  local repos=()
  if [ -d "${base_dir}/.git" ]; then
    repos+=("${base_dir}")
  fi

  while IFS= read -r repo; do
    repos+=("${repo}")
  done < <(find "${base_dir}" -mindepth 2 -maxdepth 4 -type d -name .git -prune 2>/dev/null | sed 's#/\.git$##' | sort)

  if [ "${#repos[@]}" -eq 0 ]; then
    printf 'No Git repositories found under `%s`.\n\n' "${base_dir}" >> "${OUTPUT_FILE}"
    return
  fi

  local seen=""
  local repo_dir
  for repo_dir in "${repos[@]}"; do
    case " ${seen} " in
      *" ${repo_dir} "*) ;;
      *)
        seen="${seen} ${repo_dir}"
        append_git_repo "${repo_dir}"
        ;;
    esac
  done
}

cat > "${OUTPUT_FILE}" <<EOF
# Hermes Work Report Raw - ${TARGET_DATE}

- Generated at: $(timestamp)
- Date: ${TARGET_DATE}
- Root directory: ${ROOT_DIR}

EOF

write_section "Hermes CLI"
run_and_capture "hermes status" hermes status
run_and_capture "hermes sessions" hermes sessions
run_and_capture "hermes logs" hermes logs

write_section "Workspace Scan"
printf 'Configured work directories:\n\n' >> "${OUTPUT_FILE}"
printf '%s\n' "${WORK_DIRS[@]}" | write_block

local_dir=""
for local_dir in "${WORK_DIRS[@]}"; do
  printf '### Scan root: `%s`\n\n' "${local_dir}" >> "${OUTPUT_FILE}"
  find_git_repos "${local_dir}"
done

printf '\n## Notes\n\n' >> "${OUTPUT_FILE}"
printf '%s\n' '- This raw report is a direct collection snapshot.' >> "${OUTPUT_FILE}"
printf '%s\n' '- Failed commands are preserved above and do not stop the workflow.' >> "${OUTPUT_FILE}"

printf 'Generated raw report: %s\n' "${OUTPUT_FILE}"
