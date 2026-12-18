<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-contract-testing-api-mocks.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-contract-testing-api-mocks'
)

$ErrorActionPreference = 'Stop'
$SkillId = '105'
$SkillSlug = 'tst-contract-testing-api-mocks'
$RepoUrl = 'https://github.com/vbc-official/tst-contract-testing-api-mocks.git'

$RequiredInputs = @(
    @{ Field = 'API Contract'; Detail = 'OpenAPI 3.x spec, GraphQL schema, or Pact contract file.' },
    @{ Field = 'Consumer Expectations'; Detail = 'Endpoints, headers, request bodies, status codes, and response fields used by the consumer.' },
    @{ Field = 'Mocking Tool'; Detail = 'MSW (Node/Browser), WireMock, Nock, `responses`, or `respx`.' },
    @{ Field = 'Error Scenarios'; Detail = 'Rate limits, auth failures, partial payloads, and network timeouts to simulate.' }
)
$Checklist = @(
    'Network-boundary mock setup configured to fail on unhandled requests.',
    'Contract or schema validation linking consumer mocks to provider definitions.',
    'Test coverage for 4xx, 5xx, timeout, and malformed payload scenarios.',
    'Clean per-test handler reset verified across the suite.'
)

$WorkflowSteps = @(
    @{ Step = 'Define or Import the Machine-Readable Contract'; Actions = @('Locate the provider''s OpenAPI/JSON Schema or generate a consumer Pact contract.', 'Identify required vs optional fields, enum values, and pagination/error envelope formats.') },
    @{ Step = 'Configure Strict Boundary Mocking'; Actions = @('Set up MSW (`onUnhandledRequest: ''error''`) or equivalent interceptor so any unmocked external call fails the test.', 'Register default happy-path handlers and allow per-test overrides with `server.use(...)` and `server.resetHandlers()`.') },
    @{ Step = 'Validate Mocks Against the Provider Contract'; Actions = @('Run schema validation (e.g., `openapi-typescript`, `ajv`, `schemathesis`, or Pact verifier) against mock responses.', 'Ensure provider tests verify every consumer expectation against the real handler or controller.') },
    @{ Step = 'Cover Resilience and Negative Cases'; Actions = @('Add tests for HTTP 400/401/403/404/429/500 responses, empty arrays, and network timeouts.', 'Verify retry/backoff logic and user-facing error handling behave cleanly.') },
    @{ Step = 'Wire Contract Verification into CI'; Actions = @('Publish or check contracts in CI so provider PRs fail before merging if they break a consumer.', 'Document how to regenerate mock types when the API contract evolves.') }
)
$Rules = @(
    'Fail-Closed Network Rule: Configure test runners to error on any unhandled external HTTP request.',
    'Contract-Backed Mock Rule: Every mock fixture must validate against the current API schema.',
    'Reset-Per-Test Rule: Reset per-test mock overrides in `afterEach` to prevent cross-test leakage.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Consumer-Driven Contract Testing and Deterministic API Mocking'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
