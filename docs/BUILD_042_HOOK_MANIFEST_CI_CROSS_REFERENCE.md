# BUILD 042 — Hook Manifest Cross-Reference & CI Verification

**Status:** the 21-entry hook investigation manifest is now cross-checked against the inspector's pinned symbol constants. CI passes.

## Cross-reference rules
- Every manifest name must exist in the pinned inspector symbol tables.
- Every address must match the exact reference symbol address.
- Every expected region and overlay ID must match.
- No pinned symbol may be missing and no extra symbol may be added.
- Original bytes and verified ROM hashes remain null.
- Every `hook_approved` flag remains false.

## CI
GitHub Actions run `48318175506` passed:
- 18 NDS inspector tests;
- 9 hook-manifest validator tests;
- all C++ prototype suites;
- 7 build-preflight tests.

Total: **284 assertions passed, 0 failed**.
Workspace run `48318175367` also passed.

## Gate status
The manifest is a list of investigation targets, not a patch list. No original instruction bytes, branch targets, register preservation rules, or safe overwrite lengths have been established.

## Next
**BUILD 043 — ARM/Thumb Instruction Window and Hook Safety Checklist.** Define the manual review fields needed to assess prologues, instruction alignment, PC-relative loads, literal pools, branch reach, register/stack preservation and displaced-instruction relocation. Keep all candidates unapproved until the exact ROM bytes are locally verified.