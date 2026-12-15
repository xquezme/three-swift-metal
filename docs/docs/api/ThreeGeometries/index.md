---
title: "ThreeGeometries"
sidebar_label: "ThreeGeometries"
description: "Public API reference for the ThreeGeometries module."
---

Public API reference for `ThreeGeometries`. Buffer geometry and built-in geometry primitives following the Three.js API.

## Types

- [`BoxGeometry`](BoxGeometry.md) — A geometry for a rectangular cuboid with a given width, height, and depth.
- [`BoxLineGeometry`](BoxLineGeometry.md) — A geometry made of the wireframe edges of a box, useful with line materials.
- [`BufferGeometry`](BufferGeometry.md) — A representation of mesh, line, or point geometry.
- [`CapsuleGeometry`](CapsuleGeometry.md) — A geometry for a capsule.
- [`CircleGeometry`](CircleGeometry.md) — A circle geometry built from triangular segments around a central point.
- [`ConeGeometry`](ConeGeometry.md) — A geometry for a cone.
- [`CylinderGeometry`](CylinderGeometry.md) — A geometry for a cylinder.
- [`DodecahedronGeometry`](DodecahedronGeometry.md) — A geometry for a dodecahedron.
- [`DrawRange`](DrawRange.md) — The active range of a geometry to render.
- [`Earcut`](Earcut.md) — An implementation of the earcut polygon triangulation algorithm.
- [`EdgesGeometry`](EdgesGeometry.md) — A helper geometry that contains the edges of a source geometry.
- [`ExtrudeGeometry`](ExtrudeGeometry.md) — Creates extruded geometry from a path shape.
- [`GeometryAttribute`](GeometryAttribute.md) — A buffer attribute stored in a geometry attribute dictionary.
- [`GeometryGroup`](GeometryGroup.md) — A contiguous range of vertices or indices assigned to one material.
- [`GeometryUtils`](GeometryUtils.md) — Procedural space-filling curve helpers.
- [`IcosahedronGeometry`](IcosahedronGeometry.md) — A geometry for an icosahedron.
- [`InstancedBufferGeometry`](InstancedBufferGeometry.md) — An instanced version of a geometry.
- [`LatheGeometry`](LatheGeometry.md) — Creates meshes with axial symmetry like vases. The lathe rotates around the Y axis.
- [`LoftGeometry`](LoftGeometry.md) — A geometry created by lofting a surface through cross sections.
- [`OctahedronGeometry`](OctahedronGeometry.md) — A geometry for an octahedron.
- [`ParametricFunctions`](ParametricFunctions.md) — Parametric surface functions for ParametricGeometry.
- [`ParametricGeometry`](ParametricGeometry.md) — A geometry generated from a parametric surface function.
- [`PlaneGeometry`](PlaneGeometry.md) — A geometry for a plane.
- [`PolyhedronGeometry`](PolyhedronGeometry.md) — A polyhedron geometry built from a flat vertex array and index array,
- [`RingGeometry`](RingGeometry.md) — A geometry for a two-dimensional ring.
- [`RoundedBoxGeometry`](RoundedBoxGeometry.md) — A box geometry with rounded corners and edges.
- [`ShapeGeometry`](ShapeGeometry.md) — Creates a one-sided polygonal geometry from one or more path shapes.
- [`ShapeUtils`](ShapeUtils.md) — Utility functions for 2D shapes and contours.
- [`SphereGeometry`](SphereGeometry.md) — A geometry for a sphere.
- [`TeapotGeometry`](TeapotGeometry.md) — Tessellates the Utah teapot Bezier patches into an indexed triangle mesh.
- [`TetrahedronGeometry`](TetrahedronGeometry.md) — A geometry for a tetrahedron.
- [`TorusGeometry`](TorusGeometry.md) — A geometry for a torus.
- [`TorusKnotGeometry`](TorusKnotGeometry.md) — A torus knot whose shape is defined by the coprime integers p and q.
- [`TubeGeometry`](TubeGeometry.md) — Creates a tube that extrudes along a 3D curve.
- [`WireframeGeometry`](WireframeGeometry.md) — A helper geometry that visualizes a source geometry as a wireframe.
- [`WorldUVGenerator`](WorldUVGenerator.md) — The default UV generator for ExtrudeGeometry.

## Top-level Declarations

- `TriangleFanDrawMode` (let) — The draw mode for a triangle fan.
- `TriangleStripDrawMode` (let) — The draw mode for a triangle strip.
- `TrianglesDrawMode` (let) — The draw mode for triangles.
