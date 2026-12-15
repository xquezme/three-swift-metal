---
title: "ThreeAudio"
sidebar_label: "ThreeAudio"
description: "Public API reference for the ThreeAudio module."
---

Public API reference for `ThreeAudio`. AVFoundation-backed audio following the Three.js audio classes.

## Types

- [`AnalyserNode`](AnalyserNode.md) — An analysis node that provides FFT frequency and time-domain data for PCM audio.
- [`Audio`](Audio.md) — A non-positional audio object.
- [`AudioAnalyser`](AudioAnalyser.md) — Analyses the output of an Audio source.
- [`AudioContext`](AudioContext.md) — Manages the shared AVFoundation audio context used by the audio classes.
- [`AudioContextError`](AudioContextError.md) — Errors thrown when the AVFoundation audio context cannot be created, started, or rendered.
- [`AudioDistanceModel`](AudioDistanceModel.md) — The distance attenuation model used by positional audio.
- [`AudioListener`](AudioListener.md) — A virtual listener for positional and non-positional audio in the scene.
- [`AudioSourceType`](AudioSourceType.md) — The audio source types tracked by Audio.sourceType.
- [`PositionalAudio`](PositionalAudio.md) — A positional audio object that is spatialized with an AVAudioEnvironmentNode.
