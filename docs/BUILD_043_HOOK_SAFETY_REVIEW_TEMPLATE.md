# BUILD 043 — ARM/Thumb Hook Safety Review Template

**Status:** a 21-site review template and strict validator are added. Every target remains pending exact-ROM evidence and unapproved.

## Review dimensions
- ARM versus Thumb instruction mode;
- instruction boundaries and prologue effects;
- PC-relative loads, literal pools and branch targets;
- branch encoding and reach;
- displaced-instruction relocation;
- register and stack preservation;
- overlay load/unload lifetime;
- verified code-cave location;
- original instruction bytes and exact ROM SHA-256.

## Safety invariant
The current validator accepts only a pending template. It rejects guessed instruction modes, fabricated bytes, claimed code caves, populated analysis fields and any `hook_approved=true` flag.

## CI
The template and validator passed eight tests in GitHub Actions run `48318589408`. No patch instructions or executable hook bytes are included.

## Next
**BUILD 044 — Hook Review Validator CI & Manifest Synchronization.** Verify the 21 review entries exactly match the reference-only manifest and keep every candidate blocked until a checksum-verified local ROM supplies original bytes.