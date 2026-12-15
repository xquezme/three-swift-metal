import CoreGraphics
import ThreeCore
import ThreeMath

@MainActor
final class ControlInterpolantSlot {
    var interpolant: LinearInterpolant
    var cacheIndex: Int

    init(interpolant: LinearInterpolant, cacheIndex: Int) {
        self.interpolant = interpolant
        self.cacheIndex = cacheIndex
    }
}

/// Schedules playback of an animation clip through an `AnimationMixer`.
///
/// ```js
/// const action = mixer.clipAction( clip );
/// action.setLoop( THREE.LoopRepeat, 3 );
/// action.play();
/// ```
///
/// ```swift
/// let action = mixer.clipAction(clip)
/// action.setLoop(LoopRepeat, 3)
/// action.play()
/// ```
@MainActor
public final class AnimationAction {
    /// How this animation blends with other active actions.
    public var blendMode: AnimationBlendMode

    /// The loop mode, set through `setLoop`.
    public var loop: LoopMode = LoopRepeat

    /// The local time of this action in seconds.
    public var time: CGFloat = 0

    /// Scaling factor for `time`.
    public var timeScale: CGFloat = 1

    /// The influence of this action, between `0` and `1`.
    public var weight: CGFloat = 1

    /// The number of repetitions of the clip.
    public var repetitions: CGFloat = .infinity

    /// Whether playback is paused.
    public var paused: Bool = false

    /// Whether the action has an effect.
    public var enabled: Bool = true

    /// Whether the action pauses on its last frame when finished.
    public var clampWhenFinished: Bool = false

    /// Whether the interpolation ends with zero slope at the start.
    public var zeroSlopeAtStart: Bool = true

    /// Whether the interpolation ends with zero slope at the end.
    public var zeroSlopeAtEnd: Bool = true

    let _mixer: AnimationMixer
    let _clip: AnimationClip
    let _localRoot: Object3D?

    var _interpolantSettings: InterpolantSettings
    var _interpolants: [any Interpolant]
    var _propertyBindings: [PropertyMixer?]
    var _cacheIndex: Int?
    var _byClipCacheIndex: Int?
    var _timeScaleInterpolant: ControlInterpolantSlot?
    var _restoreTimeScale: CGFloat?
    var _weightInterpolant: ControlInterpolantSlot?
    var _loopCount: Int = -1
    var _startTime: CGFloat?
    var _effectiveTimeScale: CGFloat = 1
    var _effectiveWeight: CGFloat = 1

    /// Creates a new animation action.
    public init(
        _ mixer: AnimationMixer,
        _ clip: AnimationClip,
        _ localRoot: Object3D? = nil,
        _ blendMode: AnimationBlendMode? = nil,
    ) {
        self._mixer = mixer
        self._clip = clip
        self._localRoot = localRoot
        self.blendMode = blendMode ?? clip.blendMode

        let settings = InterpolantSettings(endingStart: .zeroCurvature, endingEnd: .zeroCurvature)
        self._interpolantSettings = settings

        var interpolants: [any Interpolant] = []
        interpolants.reserveCapacity(clip.tracks.count)
        for track in clip.tracks {
            var interpolant = track.createInterpolant(nil)
            interpolant.settings = settings
            interpolants.append(interpolant)
        }
        self._interpolants = interpolants
        self._propertyBindings = [PropertyMixer?](repeating: nil, count: clip.tracks.count)
    }

    /// Starts playback of the animation.
    @discardableResult
    public func play() -> Self {
        _mixer._activateAction(self)
        return self
    }

    /// Stops playback of the animation.
    @discardableResult
    public func stop() -> Self {
        _mixer._deactivateAction(self)
        return reset()
    }

    /// Resets playback state.
    @discardableResult
    public func reset() -> Self {
        paused = false
        enabled = true
        time = 0
        _loopCount = -1
        _startTime = nil
        return stopFading().stopWarping()
    }

    /// Returns `true` if the animation is running.
    public func isRunning() -> Bool {
        enabled && !paused && timeScale != 0 && _startTime == nil && _mixer._isActiveAction(self)
    }

    /// Returns `true` when `play()` has been called.
    public func isScheduled() -> Bool {
        _mixer._isActiveAction(self)
    }

    /// Defines the global mixer time at which the action starts.
    @discardableResult
    public func startAt(_ time: CGFloat) -> Self {
        _startTime = time
        return self
    }

    /// Configures the loop mode and repetition count.
    @discardableResult
    public func setLoop(_ mode: LoopMode, _ repetitions: CGFloat = .infinity) -> Self {
        loop = mode
        self.repetitions = repetitions
        return self
    }

    /// Sets the effective weight of this action.
    @discardableResult
    public func setEffectiveWeight(_ weight: CGFloat) -> Self {
        self.weight = weight
        _effectiveWeight = enabled ? weight : 0
        return stopFading()
    }

    /// Returns the effective weight of this action.
    public func getEffectiveWeight() -> CGFloat {
        _effectiveWeight
    }

    /// Fades the animation in from weight `0` to `1`.
    @discardableResult
    public func fadeIn(_ duration: CGFloat) -> Self {
        _scheduleFading(duration, 0, 1)
    }

    /// Fades the animation out from weight `1` to `0`.
    @discardableResult
    public func fadeOut(_ duration: CGFloat) -> Self {
        _scheduleFading(duration, 1, 0)
    }

    /// Fades this action in while fading the given action out.
    @discardableResult
    public func crossFadeFrom(
        _ fadeOutAction: AnimationAction,
        _ duration: CGFloat,
        _ warp: Bool = false,
    ) -> Self {
        fadeOutAction.fadeOut(duration)
        fadeIn(duration)

        if warp {
            let fadeInDuration = _clip.duration
            let fadeOutDuration = fadeOutAction._clip.duration
            let startEndRatio = fadeOutDuration / fadeInDuration
            let endStartRatio = fadeInDuration / fadeOutDuration

            fadeOutAction._restoreTimeScale = fadeOutAction.timeScale
            _restoreTimeScale = timeScale

            fadeOutAction.warp(1.0, startEndRatio, duration)
            self.warp(endStartRatio, 1.0, duration)
        }

        return self
    }

    /// Fades this action out while fading the given action in.
    @discardableResult
    public func crossFadeTo(
        _ fadeInAction: AnimationAction,
        _ duration: CGFloat,
        _ warp: Bool = false,
    ) -> AnimationAction {
        fadeInAction.crossFadeFrom(self, duration, warp)
    }

    /// Stops any fading applied to this action.
    @discardableResult
    public func stopFading() -> Self {
        if let interpolant = _weightInterpolant {
            _weightInterpolant = nil
            _mixer._takeBackControlInterpolant(interpolant)
        }
        return self
    }

    /// Sets the effective time scale of this action.
    @discardableResult
    public func setEffectiveTimeScale(_ timeScale: CGFloat) -> Self {
        self.timeScale = timeScale
        _effectiveTimeScale = paused ? 0 : timeScale
        return stopWarping()
    }

    /// Returns the effective time scale of this action.
    public func getEffectiveTimeScale() -> CGFloat {
        _effectiveTimeScale
    }

    /// Sets the duration of one loop of this action.
    @discardableResult
    public func setDuration(_ duration: CGFloat) -> Self {
        timeScale = _clip.duration / duration
        return stopWarping()
    }

    /// Synchronizes this action's time and time scale with another action.
    @discardableResult
    public func syncWith(_ action: AnimationAction) -> Self {
        time = action.time
        timeScale = action.timeScale
        return stopWarping()
    }

    /// Decelerates this action to a stop over the given duration.
    @discardableResult
    public func halt(_ duration: CGFloat) -> Self {
        warp(_effectiveTimeScale, 0, duration)
    }

    /// Changes the playback speed from a start to an end time scale.
    @discardableResult
    public func warp(_ startTimeScale: CGFloat, _ endTimeScale: CGFloat, _ duration: CGFloat) -> Self {
        let mixer = _mixer
        let now = mixer.time
        let timeScale = self.timeScale

        let slot: ControlInterpolantSlot
        if let existing = _timeScaleInterpolant {
            slot = existing
        } else {
            slot = mixer._lendControlInterpolant()
            _timeScaleInterpolant = slot
        }

        var interpolant = slot.interpolant
        interpolant.parameterPositions[0] = now
        interpolant.parameterPositions[1] = now + duration
        interpolant.sampleValues[0] = startTimeScale / timeScale
        interpolant.sampleValues[1] = endTimeScale / timeScale
        slot.interpolant = interpolant

        return self
    }

    /// Stops any scheduled warping.
    @discardableResult
    public func stopWarping() -> Self {
        if let interpolant = _timeScaleInterpolant {
            _timeScaleInterpolant = nil
            _mixer._takeBackControlInterpolant(interpolant)
        }
        _restoreTimeScale = nil
        return self
    }

    /// Returns the mixer controlling this action.
    public func getMixer() -> AnimationMixer {
        _mixer
    }

    /// Returns the clip played by this action.
    public func getClip() -> AnimationClip {
        _clip
    }

    /// Returns the root object of this action.
    public func getRoot() -> (any AnimationRoot)? {
        _localRoot ?? _mixer._root
    }

    func _update(_ time: CGFloat, _ deltaTime: CGFloat, _ timeDirection: CGFloat, _ accuIndex: Int) {
        if !enabled {
            _ = _updateWeight(time)
            return
        }

        var deltaTime = deltaTime
        if let startTime = _startTime {
            let timeRunning = (time - startTime) * timeDirection
            if timeRunning < 0 || timeDirection == 0 {
                deltaTime = 0
            } else {
                _startTime = nil
                deltaTime = timeDirection * timeRunning
            }
        }

        deltaTime *= _updateTimeScale(time)
        let clipTime = _updateTime(deltaTime)
        let weight = _updateWeight(time)

        if weight > 0 {
            switch blendMode {
            case .additive:
                for index in _interpolants.indices {
                    var interpolant = _interpolants[index]
                    interpolant.settings = _interpolantSettings
                    let result = interpolant.evaluate(clipTime)
                    _interpolants[index] = interpolant
                    guard let propertyMixer = _propertyBindings[index] else { continue }
                    propertyMixer.setIncoming(result)
                    propertyMixer.accumulateAdditive(weight)
                }
            case .normal:
                for index in _interpolants.indices {
                    var interpolant = _interpolants[index]
                    interpolant.settings = _interpolantSettings
                    let result = interpolant.evaluate(clipTime)
                    _interpolants[index] = interpolant
                    guard let propertyMixer = _propertyBindings[index] else { continue }
                    propertyMixer.setIncoming(result)
                    propertyMixer.accumulate(accuIndex, weight)
                }
            }
        }
    }

    func _updateWeight(_ time: CGFloat) -> CGFloat {
        var weight: CGFloat = 0

        if enabled {
            weight = self.weight
            if let slot = _weightInterpolant {
                var interpolant = slot.interpolant
                let interpolantValue = interpolant.evaluate(time)[0]
                slot.interpolant = interpolant
                weight *= interpolantValue

                if time > interpolant.parameterPositions[1] {
                    stopFading()
                    if interpolantValue == 0 {
                        enabled = false
                    }
                }
            }
        }

        _effectiveWeight = weight
        return weight
    }

    func _updateTimeScale(_ time: CGFloat) -> CGFloat {
        var timeScale: CGFloat = 0

        if !paused {
            timeScale = self.timeScale
            if let slot = _timeScaleInterpolant {
                var interpolant = slot.interpolant
                let interpolantValue = interpolant.evaluate(time)[0]
                slot.interpolant = interpolant
                timeScale *= interpolantValue

                if time > interpolant.parameterPositions[1] {
                    if timeScale == 0 {
                        paused = true
                    } else {
                        if let restoreTimeScale = _restoreTimeScale {
                            timeScale = restoreTimeScale
                        }
                        self.timeScale = timeScale
                    }
                    stopWarping()
                }
            }
        }

        _effectiveTimeScale = timeScale
        return timeScale
    }

    func _updateTime(_ deltaTime: CGFloat) -> CGFloat {
        let duration = _clip.duration
        guard duration.isFinite, duration > 0 else {
            self.time = 0
            return 0
        }
        let loop = self.loop

        var time = self.time + deltaTime
        var loopCount = _loopCount

        let pingPong = loop == .pingPong

        if deltaTime == 0 {
            if loopCount == -1 { return time }
            return (pingPong && (loopCount & 1) == 1) ? duration - time : time
        }

        if loop == .once {
            if loopCount == -1 {
                _loopCount = 0
                _setEndings(true, true, false)
            }

            var shouldStop = false
            if time >= duration {
                time = duration
                shouldStop = true
            } else if time < 0 {
                time = 0
                shouldStop = true
            } else {
                self.time = time
            }

            if shouldStop {
                if clampWhenFinished {
                    paused = true
                } else {
                    enabled = false
                }
                self.time = time
                _mixer.dispatchEvent(
                    "finished",
                    [
                        "action": self,
                        "direction": deltaTime < 0 ? -1 : 1,
                    ],
                )
            }
        } else {
            if loopCount == -1 {
                if deltaTime >= 0 {
                    loopCount = 0
                    _setEndings(true, repetitions == 0, pingPong)
                } else {
                    _setEndings(repetitions == 0, true, pingPong)
                }
            }

            if time >= duration || time < 0 {
                let loopDelta = (time / duration).rounded(.down)
                time -= duration * loopDelta
                loopCount += Int(abs(loopDelta))

                let pending = repetitions - CGFloat(loopCount)
                if pending <= 0 {
                    if clampWhenFinished {
                        paused = true
                    } else {
                        enabled = false
                    }
                    time = deltaTime > 0 ? duration : 0
                    self.time = time
                    _mixer.dispatchEvent(
                        "finished",
                        [
                            "action": self,
                            "direction": deltaTime > 0 ? 1 : -1,
                        ],
                    )
                } else {
                    if pending == 1 {
                        let atStart = deltaTime < 0
                        _setEndings(atStart, !atStart, pingPong)
                    } else {
                        _setEndings(false, false, pingPong)
                    }
                    _loopCount = loopCount
                    self.time = time
                    _mixer.dispatchEvent(
                        "loop",
                        [
                            "action": self,
                            "loopDelta": Int(loopDelta),
                        ],
                    )
                }
            } else {
                _loopCount = loopCount
                self.time = time
            }

            if pingPong && (loopCount & 1) == 1 {
                return duration - time
            }
        }

        return time
    }

    func _setEndings(_ atStart: Bool, _ atEnd: Bool, _ pingPong: Bool) {
        if pingPong {
            _interpolantSettings.endingStart = .zeroSlope
            _interpolantSettings.endingEnd = .zeroSlope
        } else {
            if atStart {
                _interpolantSettings.endingStart = zeroSlopeAtStart ? .zeroSlope : .zeroCurvature
            } else {
                _interpolantSettings.endingStart = .wrapAround
            }
            if atEnd {
                _interpolantSettings.endingEnd = zeroSlopeAtEnd ? .zeroSlope : .zeroCurvature
            } else {
                _interpolantSettings.endingEnd = .wrapAround
            }
        }
    }

    @discardableResult
    func _scheduleFading(_ duration: CGFloat, _ weightNow: CGFloat, _ weightThen: CGFloat) -> Self {
        let mixer = _mixer
        let now = mixer.time

        let slot: ControlInterpolantSlot
        if let existing = _weightInterpolant {
            slot = existing
        } else {
            slot = mixer._lendControlInterpolant()
            _weightInterpolant = slot
        }

        var interpolant = slot.interpolant
        interpolant.parameterPositions[0] = now
        interpolant.sampleValues[0] = weightNow
        interpolant.parameterPositions[1] = now + duration
        interpolant.sampleValues[1] = weightThen
        slot.interpolant = interpolant

        return self
    }
}
