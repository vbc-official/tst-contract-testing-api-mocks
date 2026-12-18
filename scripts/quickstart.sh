#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="105"
SKILL_SLUG="tst-contract-testing-api-mocks"
REPO_URL="https://github.com/vbc-official/tst-contract-testing-api-mocks.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "API Contract" "OpenAPI 3.x spec, GraphQL schema, or Pact contract file."
  printf '  - %s: %s\n' "Consumer Expectations" "Endpoints, headers, request bodies, status codes, and response fields used by the consumer."
  printf '  - %s: %s\n' "Mocking Tool" "MSW (Node/Browser), WireMock, Nock, `responses`, or `respx`."
  printf '  - %s: %s\n' "Error Scenarios" "Rate limits, auth failures, partial payloads, and network timeouts to simulate."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Network-boundary mock setup configured to fail on unhandled requests."
  printf '%s\n' "2. [ ] Contract or schema validation linking consumer mocks to provider definitions."
  printf '%s\n' "3. [ ] Test coverage for 4xx, 5xx, timeout, and malformed payload scenarios."
  printf '%s\n' "4. [ ] Clean per-test handler reset verified across the suite."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
