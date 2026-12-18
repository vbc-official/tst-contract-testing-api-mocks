# Consumer-Driven Contract Testing and Deterministic API Mocking (Kiểm thử hợp đồng API và giả lập HTTP ổn định)

> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-contract-testing-api-mocks` | **License:** MIT

- **EN:** Prevents integration drift between services using consumer-driven contract tests (Pact/OpenAPI schema validation) and deterministic HTTP mocking (MSW, WireMock, or responses).
- **VI:** **Kiểm thử hợp đồng API và giả lập HTTP ổn định** - Ngăn ngừa sai lệch tích hợp giữa các service bằng consumer-driven contract test (Pact/OpenAPI) và HTTP mock nhất quán với MSW, WireMock hoặc responses.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Consumer-Driven Contract Testing and Deterministic API Mocking** (**Kiểm thử hợp đồng API và giả lập HTTP ổn định**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Frontend or downstream services depend on backend APIs developed by separate teams or repositories.
- Testing error responses (429, 500, 503, timeouts, malformed JSON) from third-party APIs safely.
- Replacing ad-hoc manual mocks that silently diverge from the real API schema.

**Sample Prompts (EN / VI):**
- *"Use `tst-contract-testing-api-mocks` to execute Consumer-Driven Contract Testing and Deterministic API Mocking for my current project."*
- *"Áp dụng skill `tst-contract-testing-api-mocks` (Kiểm thử hợp đồng API và giả lập HTTP ổn định) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Consumer-Driven Contract Testing and Deterministic API Mocking."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Mocks must be validated against a shared contract (OpenAPI spec, JSON Schema, or Pact file) so they cannot drift from reality.
- Consumers define only the fields and behaviors they actually depend on (Postel's Law / tolerant reader).
- Mock at the network boundary (MSW, WireMock, HTTP interceptor) rather than stubbing internal HTTP client wrappers.
- Always fail on unexpected or unmocked outbound network requests during test runs.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **API Contract** | OpenAPI 3.x spec, GraphQL schema, or Pact contract file. |
| **Consumer Expectations** | Endpoints, headers, request bodies, status codes, and response fields used by the consumer. |
| **Mocking Tool** | MSW (Node/Browser), WireMock, Nock, `responses`, or `respx`. |
| **Error Scenarios** | Rate limits, auth failures, partial payloads, and network timeouts to simulate. |

**Sample JSON Payload (`input.json`):**
```json
{
  "API Contract": "<OpenAPI 3.x spec, GraphQL schema, or Pact contra>",
  "Consumer Expectations": "<Endpoints, headers, request bodies, status codes>",
  "Mocking Tool": "<MSW (Node/Browser), WireMock, Nock, `responses`,>",
  "Error Scenarios": "<Rate limits, auth failures, partial payloads, an>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Define or Import the Machine-Readable Contract
  - Locate the provider's OpenAPI/JSON Schema or generate a consumer Pact contract.
  - Identify required vs optional fields, enum values, and pagination/error envelope formats.

### Step 2: Configure Strict Boundary Mocking
  - Set up MSW (`onUnhandledRequest: 'error'`) or equivalent interceptor so any unmocked external call fails the test.
  - Register default happy-path handlers and allow per-test overrides with `server.use(...)` and `server.resetHandlers()`.

### Step 3: Validate Mocks Against the Provider Contract
  - Run schema validation (e.g., `openapi-typescript`, `ajv`, `schemathesis`, or Pact verifier) against mock responses.
  - Ensure provider tests verify every consumer expectation against the real handler or controller.

### Step 4: Cover Resilience and Negative Cases
  - Add tests for HTTP 400/401/403/404/429/500 responses, empty arrays, and network timeouts.
  - Verify retry/backoff logic and user-facing error handling behave cleanly.

### Step 5: Wire Contract Verification into CI
  - Publish or check contracts in CI so provider PRs fail before merging if they break a consumer.
  - Document how to regenerate mock types when the API contract evolves.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Fail-Closed Network Rule: Configure test runners to error on any unhandled external HTTP request.
- Contract-Backed Mock Rule: Every mock fixture must validate against the current API schema.
- Reset-Per-Test Rule: Reset per-test mock overrides in `afterEach` to prevent cross-test leakage.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Writing hand-crafted mock JSON that returns fields the real API renamed or removed months ago.
- [!] Mocking `axios` or `fetch` globally with brittle call-order assertions instead of URL/method/body matching.
- [!] Testing only 200 OK responses and never verifying how the client handles 429, 502, or malformed JSON.

### Verification Checklist
- [ ] Network-boundary mock setup configured to fail on unhandled requests.
- [ ] Contract or schema validation linking consumer mocks to provider definitions.
- [ ] Test coverage for 4xx, 5xx, timeout, and malformed payload scenarios.
- [ ] Clean per-test handler reset verified across the suite.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/tst-contract-testing-api-mocks.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\tst-contract-testing-api-mocks` (Windows) or `~/.gemini/config/plugins/tst-contract-testing-api-mocks` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/tst-contract-testing-api-mocks/` into `.agents/skills/tst-contract-testing-api-mocks` or `.claude/skills/tst-contract-testing-api-mocks`.

### Repository Layout / Cấu trúc tệp
```text
tst-contract-testing-api-mocks/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/tst-contract-testing-api-mocks/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
