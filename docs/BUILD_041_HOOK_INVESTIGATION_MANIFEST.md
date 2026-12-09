# BUILD 041 — Hook Investigation Target Manifest

**Status:** reference-only manifest and validator added. No hook site is approved and no original instruction bytes are recorded.

## Added files
- `data/arm9-hook-investigation-targets.json`
- `scripts/validate-hook-manifest.py`
- `tests/test-hook-manifest.py`

## Manifest content
- 21 investigation symbols from the pinned `symbols9.c`.
- Expected region for main ARM9, overlay 0 and overlay 10.
- Reference address and role.
- A 16-byte inspection window request, not a patch length.
- Instruction mode remains unknown.
- Original bytes and verified ROM hash remain null.
- `hook_approved` remains false for every entry.

## Safety invariant
The validator rejects populated original bytes, a claimed verified ROM hash, unknown reference commits, region/overlay mismatches, any hook marked approved, and any address/name that diverges from the pinned inspector symbol table. The manifest and validator passed nine tests in GitHub Actions run `48318175506`. The complete manifest/review workflow remains green in run `48318589408`. A reference symbol address is not a safe patch site.

## Next
**BUILD 042 — Hook Manifest CI and Cross-Reference.** Run the manifest validator in GitHub Actions and cross-check every manifest symbol against the NDS inspector's main/overlay region validator.