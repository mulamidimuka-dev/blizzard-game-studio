# BLIZZARD AI DEVELOPMENT PIPELINE

Status: **REFERENCE-AWARE SCAFFOLD COMMITTED - AUTHENTICATION STILL REQUIRED**

## Goal
- Submit structured game, app, website and software tasks through GitHub Issues.
- Supply image boards, documents, models and other reference packs.
- Have Claude inspect accessible sources, classify rights, build a requirement map and production plan, then implement bounded milestones.
- Have ChatGPT review diffs, tests, builds, visual comparisons and blockers when invoked.
- Keep every decision and change auditable in GitHub.

## Current implementation
- `.github/workflows/claude.yml`: starts only for explicitly marked BGS issues; checks whether an API key or OAuth token exists before invoking Claude; otherwise writes a clear skipped-run summary without attempting a model call.
- `CLAUDE.md`: operating rules, reference analysis and production quality requirements.
- `docs/REFERENCE_TO_GAME_PRODUCTION_SYSTEM.md`: complete reference-to-game workflow.
- `docs/reference/REFERENCE_MANIFEST.md`: source and rights inventory template.
- `docs/BGS_ASSET_PRODUCTION_PIPELINE.md`: asset lifecycle and quality checks.
- `docs/BGS_GAME_FOUNDATION_CATALOGUE.md`: curated game-design study catalogue.
- `.github/ISSUE_TEMPLATE/bgs-ai-task.yml`: structured task form with reference-pack fields and the `ai-task` trigger label.
- `docs/BGS_OPERATIONS_HUB.md`: entry point for the studio workflow.

## How reference packs are handled
1. Attach images to the GitHub issue or put them in an accessible repository path such as `docs/reference/<project>/`.
2. Give each source a stable ID and classify it as USER_ORIGINAL, USER_OWNED_ASSET, LICENSED_ASSET, PUBLIC_DOMAIN_OR_CC, THIRD_PARTY_REFERENCE, or UNKNOWN_RIGHTS.
3. For image boards, inventory every relevant panel separately.
4. Map important visual/gameplay features to requirements and acceptance checks.
5. Preserve user-original or rights-cleared designs closely, recording any approved improvements.
6. For third-party commercial works, use high-level design lessons only and create original characters, maps, UI artwork, logos, story, music and distinctive expression.
7. If the worker cannot actually access an attachment, it must report the missing source instead of pretending it inspected it.

## Production gates
G0 INTAKE -> G1 SPEC -> G2 APPROVED -> G3 VERTICAL_SLICE -> G4 CONTENT_COMPLETE -> G5 TESTED -> G6 VALIDATED -> G7 DELIVERED.

A vertical slice must prove the core loop with representative quality. It is not a primitive placeholder. Refinement iterations must be named, bounded and tied to acceptance checks. No endless self-modification or unbounded spend.

## Authentication and cost
The workflow can install and run Claude Code on a GitHub-hosted runner, but the model still needs an authorized authentication route:
- `ANTHROPIC_API_KEY`: API usage is billed according to the Anthropic account and model.
- `CLAUDE_CODE_OAUTH_TOKEN`: Claude Code OAuth token supported by eligible Claude Pro/Max subscriptions; it is not a universal free token.
- The official Claude GitHub App must be installed and authorized on the repository for its GitHub-side identity. The workflow grants `id-token: write` for the action's GitHub App OIDC authentication.

Store credentials only in GitHub Settings -> Secrets and variables -> Actions. Never paste them into ChatGPT, issues, commits, or logs. The workflow now detects missing model credentials and skips Claude rather than making a failing model call. That does not make Claude usage free.

## Collaboration limits
- A GitHub issue triggers the worker only after the required authentication and app permissions are configured.
- Claude opens or updates a pull request; it does not merge, release, or deploy.
- GitHub Actions does not automatically wake ChatGPT when Claude finishes. ChatGPT can review the PR when the user invokes it; fully unattended bidirectional coordination needs a separate authorized orchestrator.
- GitHub-hosted runner usage and model usage remain subject to service quotas and billing.

## Safety and quality
- No automatic merge, release, deployment, destructive action, or secret modification.
- No fabricated tests, assets, screenshots, builds, APKs, sizes or hashes.
- No copying protected commercial game expression.
- Preserve project source repositories and existing user work.
