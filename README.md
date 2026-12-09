# Blizzard Game Studio

## New Super Mario Bros. DS Co-op Workspace

This repository is the Blizzard Game Studio workspace for preparing a local-co-op build workflow for New Super Mario Bros. DS.

### Current status
- Workspace documentation initialized.
- Upstream source integration: not yet performed.
- Build environment: not configured.
- ROM compilation: not performed.
- Tested output: none.

### Legal and security requirements
The build requires a legally obtained clean copy of the user's own game ROM and the required development dependencies. Never commit ROM images, copyrighted game assets, private SDK headers, credentials, or restricted materials to this public repository.

The upstream co-op project is distributed under GPL-3.0. Review and preserve its license and notices before integrating source.

### Planned structure
- `docs/`: reproducible setup and build notes.
- `.github/workflows/`: automated checks/build workflow after secure dependencies are configured.
- `tools/`: workspace helper scripts.

No playable ROM or patch is included at this stage.
