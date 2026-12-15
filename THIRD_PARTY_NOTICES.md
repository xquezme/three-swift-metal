# Third-party notices

ThreeSwift is an independent Swift package that migrated the Three.js API. This file records the projects and
licenses that the repository adapts or follows.

## Three.js

- Project: Three.js — https://github.com/mrdoob/three.js
- Revision: 7e89746a687bb88271253698fa108b1dd59825d0
- License: MIT — Copyright © 2010-2026 Three.js authors
- Use: behavioral reference for the implementation, adapted documentation, and test
  fixtures copied with attribution.

### Test fixtures

Binary and text fixtures adapted from Three.js `test/` and `examples/` remain under the
Three.js MIT license. Each fixture directory that contains copied material includes a
`SOURCE.md` file naming the original paths.

## Codec algorithm references

The pure-Swift codecs in `ThreeCodecs` are independent Swift implementations whose
behavior and test vectors follow these projects:

- fflate — MIT — https://github.com/101arrowz/fflate
- KTX-Software / ktx-parse — Apache License 2.0 and MIT
- potpack — ISC — Copyright © 2018 Mapbox — https://github.com/mapbox/potpack
- meshoptimizer — MIT — Copyright © 2016-2026 Arseny Kapoulkine — https://github.com/zeux/meshoptimizer
- pure_zstd — MIT — Copyright © 2026 Tag Spilman — https://github.com/tagadvance/pure-zstd (RFC 8878 decoder reference)
- MikkTSpace — Zlib — Copyright © 2011 Morten S. Mikkelsen — https://github.com/mmikk/MikkTSpace
- MaterialX — Apache-2.0 — Copyright © Lucasfilm Entertainment Company Ltd. — https://github.com/AcademySoftwareFoundation/MaterialX (nodedef interface registry generated from MaterialX 1.39.5)

Codec implementations planned for the remaining parity work will add their own license
references when delivered. Full license texts and attribution for each codec live with
the codec directory under `Sources/ThreeCodecs/` and link from this file.
