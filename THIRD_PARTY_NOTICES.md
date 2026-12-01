# Asset attribution — VELOCE

## Ferrari 458 Italia 3D model

**Ferrari 458 Italia** by **vicent091036** is used under **Creative Commons Attribution 4.0 International (CC BY 4.0)**.

- Original model: https://sketchfab.com/models/57bf6cc56931426e87494f554df1dab6
- License: https://creativecommons.org/licenses/by/4.0/
- Official distribution and creator credit: https://threejs.org/examples/webgl_materials_car.html
- Distributor license inventory: https://github.com/mrdoob/three.js/issues/23089
- Pinned source revision: `6eec560494b0492cb72b6120ea2405bf4e4fe9c7`
- Source model: https://raw.githubusercontent.com/mrdoob/three.js/6eec560494b0492cb72b6120ea2405bf4e4fe9c7/examples/models/gltf/ferrari.glb

The original Sketchfab page was unavailable when checked; creator and license evidence are retained from the official distributor. Exact source hashes and sizes are recorded in `docs/ASSET_SOURCES.json`.

### Changes made for VELOCE

The Draco geometry was decompressed without mesh simplification. Paint, glass, tire, wheel, brake, interior and trim materials were adjusted for the studio scene. Lighting, camera and rendered viewpoints were created for this application. Four paint variants (red, amber, blue and green) and 24 views per variant were generated from the same base vehicle. The bundled GLBs retain the source geometry with modified material settings and attribution metadata.

All four entries use this same base mesh. The VELOCE catalog names, brands, categories, prices and specifications are fictional data for demonstrating Flutter search/filter/favorite functionality; they are not factual production specifications of the source car. In particular, the dummy Electric category does not claim that the source car is an electric vehicle.

Keep the model credit, license URL, original-model link and modification notice with redistributed source models and renders. The author and vehicle manufacturer do not endorse this student project.

## Application and rendering code

Flutter application code, scene setup, presentation layout and render integration were prepared for this student project. The original version of the project used a different procedural car generator; those old models and render frames have been replaced in this version.
