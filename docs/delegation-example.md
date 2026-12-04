# A bounded reader task

Use a disposable public example repository with a small parser and its tests. Replace these generic paths with real, reviewed files. This example does not assert that the named files exist in this package.

```text
Use hybrid-app-local-reader for this subtask.

GOAL: Identify the parser's documented and tested behavior for empty input.
INPUTS: src/parser.ts and tests/parser.test.ts only.
OUTPUT: Reply only, with concise findings and path:line evidence.
EXCLUSIONS: No edits, commands, external resources, design decisions or secrets.
ACCEPTANCE: Distinguish documented behavior from tested behavior; state gaps.
BUDGET: At most 8 tool calls and 300 words. Stop if the relevant input is absent.
RETURN: DONE / UNABLE / BLOCKED, evidence, changed files, checks, uncertainties.
```

The coordinator should inspect the cited ranges itself. If a mechanical test addition is appropriate, the parent first defines the exact expected result and named editable file, then gives that smaller task to `hybrid-app-local-editor`. The parent runs the test and reviews the diff.

Do not delegate an ambiguous requirement just to produce local activity. A missing required model is a blocker to that worker, not permission to change the requested route. A worker's `DONE` means its bounded result is ready for review; it is not final acceptance of the feature.
