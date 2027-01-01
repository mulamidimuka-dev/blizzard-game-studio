# BGS Operations Hub

A lightweight, free-by-default control point for preparing work and reviewing deliveries.

## Start a project
1. Copy [BGS Project Brief](templates/BGS_PROJECT_BRIEF.md).
2. Fill in the vision, platform, scope, assets, constraints, and acceptance criteria.
3. Mark decisions DRAFT until explicitly approved. Use APPROUVÉ / LOCKED only for confirmed decisions.
4. Keep project source code and assets in their proper project repositories.

## Submit an implementation task
1. Open the repository's **Issues** tab.
2. Choose **BGS implementation task**.
3. Fill in the objective, acceptance criteria, current state, assets, target platform, verification, and exclusions.
4. Keep credentials and private tokens out of the issue.
5. Assign the task to an authorized contributor or implementation agent.

Note: this intake form is intentionally not wired to the Claude workflow. The Claude workflow still requires a valid Anthropic/Claude authentication configuration. Creating an issue from this form alone does not start Claude.

## Review a proposed change
Use the repository [pull request template](../.github/PULL_REQUEST_TEMPLATE.md). Review the actual diff and evidence, not just the author's summary.

## Record a delivery
Copy [BGS Delivery Report](templates/BGS_DELIVERY_REPORT.md). Record exact commands, environments, results, artifact locations, file sizes, and hashes only when actually available.

## Status rules
- **APPROUVÉ / LOCKED**: decision or specification approved.
- **IMPLEMENTED**: the change exists.
- **TESTED**: a named check was actually run and its result recorded.
- **VALIDATED**: acceptance criteria were checked against evidence.
- **DELIVERED**: the requested artifact is accessible and its identity is verified.

These statuses are separate gates. Approval is not implementation; implementation is not testing; testing is not validation.

## Free-by-default tools
- GitHub Issues and pull request templates: task intake and review.
- GitHub repository history: traceable changes.
- GitHub Actions: automated checks within the repository's available usage limits.
- Markdown templates: specifications and delivery records without extra services.

## Current limitations
- This hub does not install third-party GitHub Apps or create external credentials.
- The Claude workflow is not operational until its required authentication is configured.
- GitHub Actions does not automatically wake ChatGPT after another agent finishes.
- No build, APK, or test is implied by the existence of these templates.


## Reference-driven game production
For games based on image boards or visual references, follow:
- [Reference-to-Game Production System](REFERENCE_TO_GAME_PRODUCTION_SYSTEM.md)
- [Reference Manifest](reference/REFERENCE_MANIFEST.md)
- [Asset Production Pipeline](BGS_ASSET_PRODUCTION_PIPELINE.md)
- [BGS Game Foundation Catalogue](BGS_GAME_FOUNDATION_CATALOGUE.md)

Every reference must be classified, mapped to requirements, and made accessible to the implementation agent. Original/cleared references can be followed closely; third-party commercial references are inspiration for original expression, not cloning targets.
