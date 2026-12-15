---
title: "ThreeObjects"
sidebar_label: "ThreeObjects"
description: "Public API reference for the ThreeObjects module."
---

Public API reference for `ThreeObjects`. Scene graph objects, cameras, lights, instancing, and batching following the Three.js API.

## Types

- [`AmbientLight`](AmbientLight.md) — A light that illuminates all objects in the scene equally.
- [`ArrayCamera`](ArrayCamera.md) — A camera that renders a scene with a predefined array of sub-cameras.
- [`BatchedMesh`](BatchedMesh.md) — A special version of a mesh with multi draw batch rendering support.
- [`BatchedMeshError`](BatchedMeshError.md) — Errors thrown by BatchedMesh capacity and identifier validation.
- [`BindMode`](BindMode.md) — How a skinned mesh binds to its skeleton.
- [`Bone`](Bone.md) — A bone which is part of a Skeleton.
- [`Camera`](Camera.md) — Abstract base class for cameras.
- [`CameraUtils`](CameraUtils.md) — Perspective camera framing helpers.
- [`CameraView`](CameraView.md) — A frustum window specification for a camera view offset.
- [`ClippingGroup`](ClippingGroup.md) — A group that applies clipping planes to its descendants.
- [`ColorEnvironment`](ColorEnvironment.md) — A scene with a uniform color for PMREM environment generation.
- [`CubeCamera`](CubeCamera.md) — A camera that captures its surroundings into a cube render target.
- [`DirectionalLight`](DirectionalLight.md) — A light emitted in a specific direction, pointing from its position to its target.
- [`DirectionalLightShadow`](DirectionalLightShadow.md) — The shadow configuration of directional lights.
- [`Fog`](Fog.md) — A linear fog that grows linearly denser with distance.
- [`FogExp2`](FogExp2.md) — An exponential squared fog.
- [`GaussianSplat`](GaussianSplat.md) — A mesh that stores 3D Gaussian splat geometry.
- [`Group`](Group.md) — A group of objects.
- [`HemisphereLight`](HemisphereLight.md) — A light positioned above the scene with color fading from sky to ground.
- [`InstancedMesh`](InstancedMesh.md) — A mesh that renders many instances of the same geometry and material.
- [`LOD`](LOD.md) — A component that switches between levels of detail based on distance.
- [`Light`](Light.md) — Abstract base class for lights.
- [`LightProbe`](LightProbe.md) — A light probe that stores lighting information using spherical harmonics.
- [`LightShadow`](LightShadow.md) — Abstract base class for light shadow configuration.
- [`Line`](Line.md) — A continuous line connecting consecutive vertices.
- [`LineLoop`](LineLoop.md) — A continuous line that connects the last vertex back to the first.
- [`LineSegments`](LineSegments.md) — A series of lines drawn between pairs of vertices.
- [`Mesh`](Mesh.md) — A triangular polygon mesh based object.
- [`MeshSurfaceSampler`](MeshSurfaceSampler.md) — A surface sampler that picks weighted random points on a mesh.
- [`OrthographicCamera`](OrthographicCamera.md) — A camera that uses orthographic projection.
- [`PerspectiveCamera`](PerspectiveCamera.md) — A camera that uses perspective projection.
- [`PointLight`](PointLight.md) — A light emitted from a single point in all directions.
- [`PointLightShadow`](PointLightShadow.md) — The shadow configuration of point lights.
- [`Points`](Points.md) — A point cloud.
- [`RectAreaLight`](RectAreaLight.md) — A light emitted uniformly across a rectangular plane.
- [`Scene`](Scene.md) — A scene that defines what is rendered and where.
- [`SceneBackground`](SceneBackground.md) — A value type that can be assigned as a scene background.
- [`SceneFog`](SceneFog.md) — A fog implementation that can be assigned to a scene.
- [`ShadowMesh`](ShadowMesh.md) — A mesh that projects a planar shadow from a reference shadow-casting mesh.
- [`Skeleton`](Skeleton.md) — A hierarchy of bones used to animate a SkinnedMesh.
- [`SkinnedMesh`](SkinnedMesh.md) — A mesh deformed by a Skeleton.
- [`Sky`](Sky.md) — A Preetham sky dome for scene backgrounds.
- [`SkyMesh`](SkyMesh.md) — A node-style sky dome backed by the Sky shader and cloud uniforms.
- [`SpotLight`](SpotLight.md) — A light emitted from a single point in one direction along a cone.
- [`SpotLightShadow`](SpotLightShadow.md) — The shadow configuration of spot lights.
- [`Sprite`](Sprite.md) — A plane that always faces the camera, usually with a partially transparent texture.
- [`StereoCamera`](StereoCamera.md) — A camera that renders with two perspective cameras for stereoscopic output.
- [`SunLight`](SunLight.md) — Sun-like parallel light with a cascaded shadow configuration.
- [`SunLightShadow`](SunLightShadow.md) — Two-cascade shadow configuration with an atlas layout for SunLight.
- [`Water2Mesh`](Water2Mesh.md) — A node-style dual-flow water mesh with two animated normal maps.
- [`WaterMesh`](WaterMesh.md) — A node-style reflective water mesh with flowing normals and Fresnel scattering.
- [`WebXRController`](WebXRController.md) — A controller with target-ray, grip, and hand coordinate spaces.
- [`WebXRControllerSpace`](WebXRControllerSpace.md) — A group representing one coordinate space of an XR controller.
- [`WebXRInputSource`](WebXRInputSource.md) — A typed XR input source consumed by WebXRController.
- [`WebXRInputState`](WebXRInputState.md) — Input state attached to a hand controller space.
- [`WebXRPose`](WebXRPose.md) — A pose for an XR controller space or hand joint.

## Top-level Declarations

- `AttachedBindMode` (let) — Attached bind mode compatibility constant.
- `DetachedBindMode` (let) — Detached bind mode compatibility constant.
