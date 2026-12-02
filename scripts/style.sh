#!/usr/bin/env bash

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ $# -gt 1 || (${1:-} != "" && ${1:-} != --fix) ]]
then
  echo "Usage: $0 [--fix]" >&2
  exit 2
fi

file_list="$(mktemp)"
trap 'rm --preserve-root=all --one-file-system -- "${file_list}"' EXIT
git ls-files -z --cached --others --exclude-standard -- '*.sh' >"${file_list}"
shell_files=()
while IFS= read -r -d '' file
do
  [[ -f "${file}" ]] && shell_files+=("${file}")
done <"${file_list}"

# Give Homebrew only the files for its Ruby and GitHub Actions checks.
brew style "$@" Casks/*.rb Formula/*.rb .github/workflows/*.yml

if ! command -v shellcheck >/dev/null
then
  brew install shellcheck
fi
shellcheck_args=(--shell=bash --enable=all --external-sources "--source-path=$(brew --repository)/Library")
shfmt_mode=--diff
if [[ ${1:-} == --fix ]]
then
  # ShellCheck exits 1 for findings, including the ones it can fix.
  fixes="$(shellcheck "${shellcheck_args[@]}" --format=diff -- "${shell_files[@]}" || [[ $? == 1 ]])"
  if [[ -n ${fixes} ]]
  then
    printf '%s\n' "${fixes}" | git apply -
  fi
  shfmt_mode=--write
fi

go run mvdan.cc/sh/v3/cmd/shfmt@v3.15.0 "${shfmt_mode}" -- "${shell_files[@]}"
shellcheck "${shellcheck_args[@]}" -- "${shell_files[@]}"
