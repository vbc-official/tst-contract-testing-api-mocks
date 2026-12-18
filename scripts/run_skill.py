#!/usr/bin/env python3
"""Python runner and input validator for tst-contract-testing-api-mocks."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "105",
  "slug": "tst-contract-testing-api-mocks",
  "title": "Consumer-Driven Contract Testing and Deterministic API Mocking",
  "description": "Prevents integration drift between services using consumer-driven contract tests (Pact/OpenAPI schema validation) and deterministic HTTP mocking (MSW, WireMock, or responses).",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "API Contract",
      "detail": "OpenAPI 3.x spec, GraphQL schema, or Pact contract file."
    },
    {
      "field": "Consumer Expectations",
      "detail": "Endpoints, headers, request bodies, status codes, and response fields used by the consumer."
    },
    {
      "field": "Mocking Tool",
      "detail": "MSW (Node/Browser), WireMock, Nock, `responses`, or `respx`."
    },
    {
      "field": "Error Scenarios",
      "detail": "Rate limits, auth failures, partial payloads, and network timeouts to simulate."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Define or Import the Machine-Readable Contract",
      "actions": [
        "Locate the provider's OpenAPI/JSON Schema or generate a consumer Pact contract.",
        "Identify required vs optional fields, enum values, and pagination/error envelope formats."
      ]
    },
    {
      "stepTitle": "Configure Strict Boundary Mocking",
      "actions": [
        "Set up MSW (`onUnhandledRequest: 'error'`) or equivalent interceptor so any unmocked external call fails the test.",
        "Register default happy-path handlers and allow per-test overrides with `server.use(...)` and `server.resetHandlers()`."
      ]
    },
    {
      "stepTitle": "Validate Mocks Against the Provider Contract",
      "actions": [
        "Run schema validation (e.g., `openapi-typescript`, `ajv`, `schemathesis`, or Pact verifier) against mock responses.",
        "Ensure provider tests verify every consumer expectation against the real handler or controller."
      ]
    },
    {
      "stepTitle": "Cover Resilience and Negative Cases",
      "actions": [
        "Add tests for HTTP 400/401/403/404/429/500 responses, empty arrays, and network timeouts.",
        "Verify retry/backoff logic and user-facing error handling behave cleanly."
      ]
    },
    {
      "stepTitle": "Wire Contract Verification into CI",
      "actions": [
        "Publish or check contracts in CI so provider PRs fail before merging if they break a consumer.",
        "Document how to regenerate mock types when the API contract evolves."
      ]
    }
  ],
  "rules": [
    "Fail-Closed Network Rule: Configure test runners to error on any unhandled external HTTP request.",
    "Contract-Backed Mock Rule: Every mock fixture must validate against the current API schema.",
    "Reset-Per-Test Rule: Reset per-test mock overrides in `afterEach` to prevent cross-test leakage."
  ],
  "pitfalls": [
    "Writing hand-crafted mock JSON that returns fields the real API renamed or removed months ago.",
    "Mocking `axios` or `fetch` globally with brittle call-order assertions instead of URL/method/body matching.",
    "Testing only 200 OK responses and never verifying how the client handles 429, 502, or malformed JSON."
  ],
  "checklist": [
    "Network-boundary mock setup configured to fail on unhandled requests.",
    "Contract or schema validation linking consumer mocks to provider definitions.",
    "Test coverage for 4xx, 5xx, timeout, and malformed payload scenarios.",
    "Clean per-test handler reset verified across the suite."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
