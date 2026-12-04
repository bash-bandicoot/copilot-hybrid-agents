# Provenance

This candidate contains independently authored custom-agent instructions, a small PowerShell installer, fixture checks, and original explanatory prose. It adapts earlier authored App profiles by generalizing project-specific guardrails and adding dry-run and installation checks. No client/runtime source, model files, third-party implementation code, or project patches are bundled.

Public primary references reviewed on 2026-12-03:

- [App model setup and focused local-agent delegation](https://docs.github.com/en/copilot/how-tos/github-copilot-app/add-llm-models)
- [Custom-agent fields and focused delegation](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-custom-agents-for-cli)
- [Programmatic reference for related configuration semantics](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-programmatic-reference)
- [HydraFusion announcement and native orchestration context](https://blog.github.com/ai-and-ml/github-copilot/project-hydrafusion-frontier-quality-via-multi-model-orchestration/)

The App-focused package contains no CLI launcher or SDK wrapper. References to shared configuration semantics do not assert identical support across every client version.

These are configuration recipes for supported native features. Their purpose is to make selected pins, task contracts and checks reproducible, with evidence about the resulting workflow. They are not an independent coordinator implementation or a claim of novel orchestration.

`CHECKS.json` records fixture and static checks performed on this candidate. [Sanitized source-workflow evidence](evidence/source-profile-repair.json) records a bounded repair acceptance and its instruction-budget failure. The generalized candidate has not received a new native end-to-end model run; the source observation does not establish its runtime conformance or a general performance advantage.

The owner selected the MIT License for these original recipes, scripts, tests and associated documentation. See [LICENSE](LICENSE). No third-party implementation, client binaries, runtime packages, target-project source or model weights are included or relicensed.
