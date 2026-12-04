# GitHub Copilot app configuration recipes

Configuration recipes and fixture checks built on GitHub Copilot custom agents. Three repository-scoped profiles describe a hosted coordinator, a bounded local reader, and a bounded local editor. GitHub Copilot supplies the agent runtime. The coordinator profile specifies how to scope work, review the diff, and run executable checks.

**Experimental release candidate. A bounded source-profile repair workflow passed its acceptance suite. This generalized candidate is fixture-tested, with no new native end-to-end model validation. No general speed, savings, or quality advantage is claimed.**

| Agent | Responsibility | Worker tools |
| --- | --- | --- |
| `hybrid-app-coordinator` | Planning, integration, security decisions, review and validation | Parent session tools |
| `hybrid-app-local-reader` | Factual extraction from named inputs; no edits | Read, search, glob |
| `hybrid-app-local-editor` | One approved mechanical change in at most three named files | Read, search, glob, edit |

This is explicit custom-agent delegation. It does not configure or guarantee automatic model routing.

## Relationship to native orchestration

Native multi-model orchestration already exists. The [HydraFusion announcement](https://blog.github.com/ai-and-ml/github-copilot/project-hydrafusion-frontier-quality-via-multi-model-orchestration/) describes Single, Cascade and Critique workflows. The [App documentation](https://docs.github.com/en/copilot/how-tos/github-copilot-app/add-llm-models#using-a-downloaded-local-model) also describes eligible local selection with Fusion Standard and explicit delegation to a local custom agent.

This package makes one supported configuration explicit and inspectable: worker model pins, bounded task contracts, parent-owned checks, and a way to record validation status. It introduces no orchestration engine or new routing algorithm and claims no general advantage over HydraFusion or native Fusion. Performance and repair quality must be measured for the actual task and installation.

## Requirements

Use a GitHub Copilot app version that supports repository custom agents and the profile fields below. Sign in, configure a supported local model, and confirm the model is available to your account and installation. Managed on-device setup is a preview with hardware, memory, storage, runtime and access requirements; consult the current [App model setup documentation](https://docs.github.com/en/copilot/how-tos/github-copilot-app/add-llm-models).

The installer requires PowerShell 7 or later and an existing Git checkout. No model weights, runtime, client binaries, or service access are included.

## Install

From this package, replace `path/to/your/repository` with the target checkout:

```powershell
./Install-Agents.ps1 -Repository 'path/to/your/repository' -DryRun
./Install-Agents.ps1 -Repository 'path/to/your/repository'
```

The installer creates three files under the target’s `.github/agents/`. It refuses existing filenames before writing, supports `-WhatIf`, and does not change app settings or global instructions. No backups are needed because existing profiles are never replaced. An I/O failure can leave partially created new files; review them before retrying.

If execution policy blocks the script, leave that policy in place and copy the profiles manually with a file manager. Inspect all three destination names first; stop if any exists. Copy these files from `agents/` into the target’s `.github/agents/`, preserving their filenames:

- `hybrid-app-coordinator.agent.md`
- `hybrid-app-local-reader.agent.md`
- `hybrid-app-local-editor.agent.md`

Do not replace existing profiles. Manual copying retains the default worker model below; review model availability before use.

The workers default to this exact provider-qualified model ID:

```text
winml-azureml-mai-code-1.1-flash-on-device/MAI-Code-1.1-Flash-On-Device
```

It is a technical identifier, not a guarantee that the model is installed or available. To use another **verified local** model, supply its exact provider-qualified ID:

```powershell
./Install-Agents.ps1 -Repository 'path/to/your/repository' -LocalModel 'LOCAL-PROVIDER/LOCAL-MODEL' -DryRun
```

Remove `-DryRun` only after reviewing the plan. Start a fresh App session in the target repository, select `hybrid-app-coordinator`, and choose the intended hosted model for the parent. If the profiles or required model are unavailable, stop and resolve compatibility instead of treating a different agent as local execution.

Choose a named hosted model when the workflow needs a specific parent. If you use Auto, record the model that actually served the request. The eligible pool depends on the account's plan and policies. [GitHub Copilot Auto model selection](https://docs.github.com/en/copilot/concepts/models/auto-model-selection#policies-and-model-availability).

## What “required” means

On supporting versions, `model-policy: required` makes the configured model mandatory rather than preferred. `strict-tools-list: true` restricts tool groups, and `include-custom-instructions: true` retains repository instructions. The [custom-agent documentation](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-custom-agents-for-cli#delegating-focused-tasks-to-a-specific-model) explains these shared fields; the App documentation links this focused-delegation workflow.

The configured model must actually be local. An agent name or model request alone does not verify execution location. Filename scopes and the 12-tool/500-word budgets are instruction rules, not an operating-system sandbox or a runtime quota. Verify the registration, dispatch and resolved model in your installation. Do not silently substitute a hosted worker when required-local dispatch fails.

Send the worker's registered agent ID and omit the `model` argument, even if it would match the worker profile. Verify the resolved model and the source of model selection separately. Matching local inference can still be the result of an explicit task argument. [Validation checklist](docs/validation.md#before-relying-on-an-installation).

## Use a bounded contract

Give the coordinator a task and require one eligible worker subtask with concrete `GOAL`, `INPUTS`, `OUTPUT`, `EXCLUSIONS`, `ACCEPTANCE`, `BUDGET`, and `RETURN` fields. See [the example](docs/delegation-example.md).

The reader supplies checkable facts. The editor follows an approved pattern. The parent owns architecture, permissions, credentials, authentication policy, final integration and testing. When scope is unclear, a worker should return `UNABLE` rather than expand its assignment.

## Checks and limits

```powershell
./tests/Test-Installer.ps1
```

The checks use temporary fixture checkouts, never a real project. They cover dry-run behavior, collision refusal, model substitution, invalid input, and profile invariants. They do not load the App, invoke a model, or prove routing. Review [source-workflow observations and candidate limits](docs/validation.md), [sanitized evidence](evidence/source-profile-repair.json), and [provenance](PROVENANCE.md).

The hosted parent receives worker results. This workflow is not entirely local or offline. A public client download does not make the client, service, model weights and runtime one open-source stack. Their access conditions and licenses remain separate. There is no universal hardware, availability, security, speed, or cost guarantee.

## License

The original recipes, installer, tests and associated documentation are under the [MIT License](LICENSE), copyright 2026 Kirill Kogan. This covers no third-party client, runtime, model weights or target-project source; none is bundled.
