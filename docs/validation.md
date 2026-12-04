# Source observations and candidate validation

The authored source profiles were used in one native App workflow on the public [Himmelblau project](https://github.com/himmelblau-idm/himmelblau). Its repair phase passed a bounded acceptance suite. This public candidate generalizes those profiles; it has fixture/static checks, not a new end-to-end native model run. Neither the source package nor installed profiles are changed by preparing this candidate.

## Observed source-profile repair

| Observation | Result |
| --- | --- |
| Bounded functional acceptance | Passed: 88 Rust tests, 33 installer fixture cases, 2 Nix modes, 7 CLI cases |
| Active root workflow time | 20m 38.390s |
| Resolved hosted inference | 82 GPT-6 Luna calls |
| Resolved local inference | 26 local-reader calls |
| Unresolved actual model | 1 compaction call |
| Editor use during repair | None |

The validation categories are separate; they are not added into one test count. Active root time is specific to this repair phase and excludes independent review usage and operator gaps. These observations establish no general quality, speed, savings or hardware claim. See the [sanitized aggregate evidence](../evidence/source-profile-repair.json).

The earlier generation phase did use a local editor: 24 resolved editor calls and 1 unresolved failed editor call, alongside 41 resolved local-reader calls. Those role counts are context, not a complete generation total, and are excluded from the repair counters above. Do not describe the whole experiment as reader-only or treat an unresolved failed call as verified local inference.

## Limits that did and did not hold

The repair's reader used **25 tool calls against a 12-call instruction budget** stated in both its profile and dispatch contract. Only `grep` and `view` tools were observed. Its final visible answer was 217 words against a 500-word budget. Local routing was verified, and the bounded functional checks passed, but the tool budget was not obeyed. Model pinning did not enforce a call quota. These are independent outcomes; do not claim that every constraint worked or that this recipe provides hard runtime bounds.

There were **4 tool errors and 0 inference errors**: a reader `grep` error, a reader `view` error, and two parent `apply_patch` errors. Zero inference errors does not mean an error-free repair. The unresolved compaction model remains unresolved.

Configuration-recipe checks are not a comparison against native HydraFusion. Any eventual evaluation must name the actual native features and settings used, count every attempt, and report the resulting patch and validation evidence without implying general superiority.

HydraFusion's documented runtime-bounded execution is a different mechanism from a budget written in an agent prompt. The latter needs observation and external enforcement if a hard cap is required.

## Automated checks

`tests/Test-Installer.ps1` checks the installer against disposable fixtures. It verifies that:

- dry-run and `-WhatIf` create no target files;
- an install creates exactly the three expected profiles;
- existing target names are refused without replacing content;
- a selected model changes only the two worker model fields;
- malformed model input and missing checkout markers are rejected;
- workers retain required-model, strict-tool and repository-instruction settings.

No App or model is started by the candidate checks. Passing them does not verify client support for a frontmatter field or runtime routing. This generalized candidate has not received a new native end-to-end model validation; the source-profile acceptance does not establish its conformance.

## Later source-profile observations

Two native-app runs of the Himmelblau task resolved deliberately delegated inference to on-device workers. The local MAI reader used 19 tools. The local Flint reader used 32 tools, and the Flint editor used 73. Each worker had a requested budget of 12. The Flint editor's configuration edits survived in the frozen patch. The resulting hybrid patches both failed their locked Ubuntu build, so successful routing and editing established only those particular steps.

The parent sent the same explicit model ID as the registered profile in all three dispatches. The revised recipe requests that the parent omit this argument. That change is covered by the static package checks. Verify the actual selection source on your client with a short task before depending on the profile pin.

## Before relying on an installation

Confirm that all three agents load in a fresh GitHub Copilot app session. Delegate one small, checkable reader task by registered agent ID with `model` omitted. Inspect the resolved worker model and the source of its selection through dispatch or usage information. When the client exposes a task-argument override, record it as such even if the resolved model matches the registered profile. If the client exposes only the resolved model, report the selection source as unknown. Test one approved mechanical edit in a disposable checkout, then review the diff and run its deterministic checks in the parent.

If required-local selection is rejected, report it and stop that worker. If actual routing is unresolved, leave it unresolved. Tool and file permissions remain subject to the client and repository configuration; a prompt whitelist is not a sandbox.

These profiles do not install a local model, bypass access requirements, configure automatic routing, or guarantee that a future client version behaves identically. Avoid simultaneous model instances unless their resource use is understood, as described in the [App model setup documentation](https://docs.github.com/en/copilot/how-tos/github-copilot-app/add-llm-models).
