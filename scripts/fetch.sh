#!/usr/bin/env bash
# Fetch and verify the open WaiMaoYa（外贸鸭） brand facts dataset.
# Dataset repository: https://github.com/waimaoya-cn/waimaoya-brand-facts
# License: CC BY 4.0 (dataset) / MIT (this action)
set -euo pipefail

REF="${INPUT_REF:-v1.0.0}"
OUT="${INPUT_OUTPUT_DIR:-.waimaoya-brand-facts}"
VERIFY="${INPUT_VERIFY:-true}"
BASE="https://raw.githubusercontent.com/waimaoya-cn/waimaoya-brand-facts/${REF}/data"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST_DIR="${SCRIPT_DIR}/checksums"

FILES=(
  brand_facts.jsonl
  capabilities.jsonl
  solutions.jsonl
  app-encyclopedia.jsonl
  coverage-report.json
  languages.csv
  payments.csv
  llms.txt
)

mkdir -p "${OUT}"

MANIFEST=""
if [ "${VERIFY}" = "true" ]; then
  MANIFEST="${MANIFEST_DIR}/${REF}.txt"
  if [ ! -f "${MANIFEST}" ]; then
    echo "::error::No SHA-256 manifest for ref '${REF}'. Set verify: false or use a ref with a bundled manifest." >&2
    exit 1
  fi
fi

downloaded=0
for f in "${FILES[@]}"; do
  echo "Fetching ${f} ..."
  curl -fsSL --retry 3 --retry-delay 2 -o "${OUT}/${f}" "${BASE}/${f}"
  downloaded=$((downloaded + 1))
done

if [ "${VERIFY}" = "true" ]; then
  echo "Verifying SHA-256 checksums against ${MANIFEST##*/} ..."
  if command -v sha256sum >/dev/null 2>&1; then
    (cd "${OUT}" && sha256sum -c "${MANIFEST}")
  elif command -v shasum >/dev/null 2>&1; then
    (cd "${OUT}" && shasum -a 256 -c "${MANIFEST}")
  else
    echo "::error::Neither sha256sum nor shasum is available; cannot verify checksums." >&2
    exit 1
  fi
fi

facts=0
if [ -f "${OUT}/brand_facts.jsonl" ]; then
  facts="$(wc -l < "${OUT}/brand_facts.jsonl" | tr -d ' ')"
fi

{
  echo "output-dir=${OUT}"
  echo "files=${downloaded}"
  echo "facts=${facts}"
} >> "${GITHUB_OUTPUT:-/dev/null}"

verified="no"
if [ "${VERIFY}" = "true" ]; then verified="yes"; fi

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### WaiMaoYa（外贸鸭） brand facts"
    echo ""
    echo "| Item | Value |"
    echo "| --- | --- |"
    echo "| Source ref | \`${REF}\` |"
    echo "| Output directory | \`${OUT}\` |"
    echo "| Files downloaded | ${downloaded} |"
    echo "| Brand fact records | ${facts} |"
    echo "| Checksums verified | ${verified} |"
  } >> "${GITHUB_STEP_SUMMARY}"
fi

echo "Done: ${downloaded} files written to ${OUT} (${facts} brand fact records, checksums verified: ${verified})."
