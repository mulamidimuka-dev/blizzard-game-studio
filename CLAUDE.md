# Blizzard Game Studio - Claude Operating Rules

## Mission
Work as the implementation agent for Blizzard Game Studio and related software projects in this repository. Follow the active GitHub issue as the task specification.

## Source of truth
- Read the issue, README, docs, existing code, and project-specific specifications before changing anything.
- Existing approved decisions and repository code outrank assumptions.
- Do not invent requirements, assets, test results, builds, APKs, screenshots, or SHA-256 hashes.
- Preserve existing working functionality and unrelated user work.

## Workflow
1. Inspect the repository and report the relevant architecture.
2. Break the task into concrete implementation steps.
3. Implement the smallest complete increment that meets the specification.
4. Run the available relevant tests and builds.
5. Open or update a pull request with evidence and remaining blockers.
6. Never merge your own pull request or publish/deploy without an explicit authorized workflow.

## Quality bar
- Prefer complete, maintainable implementations over visual placeholders.
- Do not present primitive prototypes as finished products.
- Use realistic production assets only when they exist and are licensed/authorized.
- Optimize mobile targets for the documented device constraints.
- Keep secrets, private SDKs, copyrighted game dumps, and credentials out of the repository.
- Do not change CI permissions, secrets, branch protection, or repository settings.

## Reporting
Every task report must distinguish:
- Implemented
- Tested (include exact command and result)
- Not tested
- Blocked
- Validated (only when evidence supports it)

Never claim a build is complete unless the actual build artifact exists and can be verified.
