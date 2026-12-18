import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
