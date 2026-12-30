# RobotExpressive asset provenance

Requested first playable character: Three.js RobotExpressive.

- Official upstream directory: https://github.com/mrdoob/three.js/tree/dev/examples/models/gltf/RobotExpressive
- Model: RobotExpressive.glb
- Model creator: Tomás Laulhé
- Three.js example modifications: Don McCurdy (facial expression morph targets and GLTF conversion/optimization)
- Upstream README license: CC0 1.0 Universal.

The model is an asset candidate, not yet imported into this game branch. Before marking it IMPLEMENTED, pin an upstream commit, download the exact GLB, record SHA-256, verify the animation clip names and skeleton, bundle the GLB under public/assets/characters, and add a GLTFLoader-based player controller with a fallback for load failure. The Dropbox bake3d-robot-animated.glb is a separate 14,777,204-byte candidate and must not be mislabeled as RobotExpressive.
