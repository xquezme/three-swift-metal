---
title: "ThreeAnimation"
sidebar_label: "ThreeAnimation"
description: "Public API reference for the ThreeAnimation module."
---

Public API reference for `ThreeAnimation`. Keyframe animation, mixers, and property binding following the Three.js API.

## Types

- [`AnimationAction`](AnimationAction.md) — Schedules playback of an animation clip through an AnimationMixer.
- [`AnimationBlendMode`](AnimationBlendMode.md) — How an animation is blended with other active actions.
- [`AnimationClip`](AnimationClip.md) — A reusable set of keyframe tracks that represents an animation.
- [`AnimationClipCreator`](AnimationClipCreator.md) — Factory methods for common procedural animation clips.
- [`AnimationError`](AnimationError.md) — An error raised by the animation module.
- [`AnimationMixer`](AnimationMixer.md) — A player for animations on objects in a scene.
- [`AnimationObjectGroup`](AnimationObjectGroup.md) — A group of objects that receives a shared animation state.
- [`AnimationRoot`](AnimationRoot.md) — A root object whose animations can be played by an AnimationMixer.
- [`AnimationUtils`](AnimationUtils.md) — Utility helpers for animation clips and keyframe tracks.
- [`BezierInterpolant`](BezierInterpolant.md) — A cubic Bezier interpolant driven by explicit in/out tangent control points.
- [`BooleanKeyframeTrack`](BooleanKeyframeTrack.md) — A track for boolean keyframe values.
- [`CCDIKHelper`](CCDIKHelper.md) — Helper for visualizing IK bones.
- [`CCDIKSolver`](CCDIKSolver.md) — Solves inverse kinematics with the cyclic coordinate descent algorithm.
- [`ColorKeyframeTrack`](ColorKeyframeTrack.md) — A track for color keyframe values.
- [`InterpolationMode`](InterpolationMode.md) — The interpolation mode used by a keyframe track.
- [`KeyframeTrack`](KeyframeTrack.md) — A timed sequence of keyframes that animates a property of an object.
- [`KeyframeTrackSettings`](KeyframeTrackSettings.md) — Tangent settings for Bezier keyframe tracks.
- [`LoopMode`](LoopMode.md) — The loop mode of an animation action.
- [`MorphAnimMesh`](MorphAnimMesh.md) — A mesh with a simple animation playback interface for morph animations.
- [`NumberKeyframeTrack`](NumberKeyframeTrack.md) — A track for numeric keyframe values.
- [`PropertyBinding`](PropertyBinding.md) — Holds a reference to a real property in the scene graph, used internally by
- [`PropertyBindingList`](PropertyBindingList.md) — A reference list of property bindings owned by an AnimationObjectGroup.
- [`PropertyBindingTarget`](PropertyBindingTarget.md) — A target that can read and write animated values for a property path.
- [`PropertyMixer`](PropertyMixer.md) — A buffered scene graph property that supports weighted accumulation.
- [`QuaternionKeyframeTrack`](QuaternionKeyframeTrack.md) — A track for quaternion keyframe values.
- [`StringKeyframeTrack`](StringKeyframeTrack.md) — A track for string keyframe values.
- [`VectorKeyframeTrack`](VectorKeyframeTrack.md) — A track for vector keyframe values.

## Top-level Declarations

- `AdditiveAnimationBlendMode` (let) — Adds deltas to the bound properties.
- `InterpolateBezier` (let) — Interpolates keyframe values with cubic Bezier curves and tangent data.
- `InterpolateDiscrete` (let) — Holds the value of the preceding keyframe.
- `InterpolateLinear` (let) — Linearly blends neighboring keyframe values.
- `InterpolateSmooth` (let) — Smoothly interpolates keyframe values with a cubic spline.
- `LoopOnce` (let) — Plays the animation once.
- `LoopPingPong` (let) — Alternates between playing forward and backward.
- `LoopRepeat` (let) — Replays the animation from the start after reaching its end.
- `NormalAnimationBlendMode` (let) — Blends animation values normally.
