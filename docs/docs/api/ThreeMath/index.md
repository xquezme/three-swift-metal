---
title: "ThreeMath"
sidebar_label: "ThreeMath"
description: "Public API reference for the ThreeMath module."
---

Public API reference for `ThreeMath`. Vectors, matrices, colors, and geometry math following the Three.js API.

## Types

- [`ArrayCameraSource`](ArrayCameraSource.md) — A multi-camera source that supplies its sub-cameras to FrustumArray.
- [`Box2`](Box2.md) — An axis-aligned bounding box in 2D space.
- [`Box3`](Box3.md) — An axis-aligned bounding box in 3D space.
- [`BufferAttributeReadable`](BufferAttributeReadable.md) — A source of vector components for fromBufferAttribute(_:_:) methods.
- [`CameraMatrixSource`](CameraMatrixSource.md) — The camera matrices needed by Vector3.project(_:) and Vector3.unproject(_:).
- [`Capsule`](Capsule.md) — A capsule defined by a line segment and a radius.
- [`Color`](Color.md) — A Color instance is represented by RGB components in the linear working color space, which defaults to LinearSRGBColorSpace.
- [`ColorConverter`](ColorConverter.md) — Utility helpers for converting colors between HSV and linear working color space.
- [`ColorManagement`](ColorManagement.md) — Color-space configuration and conversion helpers.
- [`ColorMapKeywords`](ColorMapKeywords.md) — Built-in color maps used by Lut.
- [`ColorMapStop`](ColorMapStop.md) — One stop of a color map: a normalized position and an sRGB hex color.
- [`ColorSpace`](ColorSpace.md) — A color space identifier.
- [`ColorSpaceDefinition`](ColorSpaceDefinition.md) — The description of a registered color space.
- [`ColorTransfer`](ColorTransfer.md) — A transfer function identifier.
- [`ColorUtils`](ColorUtils.md) — Color utilities for physically based lighting color temperatures.
- [`CoordinateSystem`](CoordinateSystem.md) — The coordinate system used by projection matrix builders.
- [`CubicInterpolant`](CubicInterpolant.md) — A cubic spline interpolant with linear-slope Hermite tangents.
- [`Cylindrical`](Cylindrical.md) — A point in 3D space represented with cylindrical coordinates.
- [`DataUtils`](DataUtils.md) — Utility functions for half-precision floating point data.
- [`DiscreteInterpolant`](DiscreteInterpolant.md) — An interpolant that evaluates to the sample value preceding the parameter.
- [`Euler`](Euler.md) — A class representing Euler angles.
- [`EulerOrder`](EulerOrder.md) — The axis order used by Euler angles.
- [`Frustum`](Frustum.md) — A frustum used to test what is inside a camera's field of view.
- [`FrustumArray`](FrustumArray.md) — A pool of frustums used to test visibility across an array camera's sub-cameras.
- [`ImprovedNoise`](ImprovedNoise.md) — Perlin improved noise generator matching the Three.js ImprovedNoise addon.
- [`Interpolant`](Interpolant.md) — An interpolant over parametric samples.
- [`InterpolantEnding`](InterpolantEnding.md) — The boundary behavior for cubic interpolation.
- [`InterpolantSettings`](InterpolantSettings.md) — The boundary settings used by an interpolant.
- [`Line3`](Line3.md) — A line segment in 3D space represented by a start and an end point.
- [`LinearInterpolant`](LinearInterpolant.md) — A basic linear interpolant.
- [`Lut`](Lut.md) — A color lookup table converting scalar values to interpolated colors.
- [`MathUtils`](MathUtils.md) — A collection of math utility functions.
- [`Matrix2`](Matrix2.md) — A 2x2 matrix.
- [`Matrix3`](Matrix3.md) — A 3x3 matrix.
- [`Matrix4`](Matrix4.md) — A 4x4 matrix.
- [`OBB`](OBB.md) — An oriented bounding box in 3D space.
- [`Object3DBoundsSource`](Object3DBoundsSource.md) — A scene-graph object that supplies bounds and geometry data to Box3 and Frustum.
- [`Plane`](Plane.md) — A two-dimensional surface in 3D space represented by a unit normal and a constant.
- [`Quaternion`](Quaternion.md) — A quaternion. Quaternions represent rotations.
- [`QuaternionLinearInterpolant`](QuaternionLinearInterpolant.md) — A spherical linear quaternion interpolant.
- [`Ray`](Ray.md) — A ray that emits from an origin in a direction.
- [`SimplexNoise`](SimplexNoise.md) — A simplex noise generator based on Stefan Gustavson's algorithm.
- [`Sphere`](Sphere.md) — An analytical 3D sphere defined by a center and radius.
- [`Spherical`](Spherical.md) — A point in 3D space represented with spherical coordinates.
- [`SphericalHarmonics3`](SphericalHarmonics3.md) — A third-order spherical harmonics expansion used for light probes.
- [`SpriteFrustumSource`](SpriteFrustumSource.md) — A sprite-like object that supplies its center and world matrix to Frustum.
- [`Triangle`](Triangle.md) — A geometric triangle defined by three corner vertices.
- [`Vector2`](Vector2.md) — Class representing a 2D vector.
- [`Vector3`](Vector3.md) — Class representing a 3D vector.
- [`Vector4`](Vector4.md) — Class representing a 4D vector.

## Top-level Declarations

- `DisplayP3ColorSpace` (let) — The Display P3 color space.
- `DisplayP3ColorSpaceImpl` (let) — The Display P3 color-space definition.
- `ExtendedSRGBColorSpace` (let) — The extended sRGB color space.
- `ExtendedSRGBColorSpaceImpl` (let) — The extended sRGB color-space definition.
- `LinearDisplayP3ColorSpace` (let) — The linear Display P3 color space.
- `LinearDisplayP3ColorSpaceImpl` (let) — The linear Display P3 color-space definition.
- `LinearRec2020ColorSpace` (let) — The linear Rec. 2020 color space.
- `LinearRec2020ColorSpaceImpl` (let) — The linear Rec. 2020 color-space definition.
- `LinearSRGBColorSpace` (let) — The linear sRGB working color space.
- `LinearToSRGB` (func) — Converts a linear sRGB channel value to sRGB.
- `LinearTransfer` (let) — The linear transfer function.
- `NoColorSpace` (let) — No color space.
- `SRGBColorSpace` (let) — The sRGB color space.
- `SRGBToLinear` (func) — Converts an sRGB channel value to linear sRGB.
- `SRGBTransfer` (let) — The sRGB transfer function.
- `WebGLCoordinateSystem` (let) — The WebGL/OpenGL clip-space coordinate system.
- `WebGPUCoordinateSystem` (let) — The WebGPU/Metal clip-space coordinate system.
- `WrapAroundEnding` (let) — The wrap-around ending constant.
- `ZeroCurvatureEnding` (let) — The zero-curvature ending constant.
- `ZeroSlopeEnding` (let) — The zero-slope ending constant.
