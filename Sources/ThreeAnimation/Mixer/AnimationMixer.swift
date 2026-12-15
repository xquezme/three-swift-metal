import CoreGraphics
import ThreeCore
import ThreeMath

@MainActor
final class AnimationActionsForClip {
    var knownActions: [AnimationAction] = []
    var actionByRoot: [String: AnimationAction] = [:]
}

/// A player for animations on objects in a scene.
///
/// ```js
/// const mixer = new THREE.AnimationMixer( mesh );
/// const action = mixer.clipAction( clip );
/// action.play();
/// mixer.update( delta );
/// ```
///
/// ```swift
/// let mixer = AnimationMixer(mesh)
/// let action = mixer.clipAction(clip)
/// action.play()
/// mixer.update(delta)
/// ```
@MainActor
public final class AnimationMixer: EventDispatcher {
    let _root: (any AnimationRoot)?

    /// The global mixer time in seconds.
    public var time: CGFloat = 0

    /// A scaling factor for the global time.
    public var timeScale: CGFloat = 1

    var _accuIndex: Int = 0
    var _actions: [AnimationAction] = []
    var _nActiveActions: Int = 0
    var _actionsByClip: [String: AnimationActionsForClip] = [:]
    var _bindings: [PropertyMixer] = []
    var _nActiveBindings: Int = 0
    var _bindingsByRootAndName: [String: [String: PropertyMixer]] = [:]
    var _controlInterpolants: [ControlInterpolantSlot] = []
    var _nActiveControlInterpolants: Int = 0

    /// Mixer memory statistics.
    public struct Stats: Sendable {
        /// Usage counts.
        public struct Counts: Sendable {
            public let total: Int
            public let inUse: Int
        }

        public let actions: Counts
        public let bindings: Counts
        public let controlInterpolants: Counts
    }

    /// Current mixer statistics.
    public var stats: Stats {
        Stats(
            actions: Stats.Counts(total: _actions.count, inUse: _nActiveActions),
            bindings: Stats.Counts(total: _bindings.count, inUse: _nActiveBindings),
            controlInterpolants: Stats.Counts(
                total: _controlInterpolants.count,
                inUse: _nActiveControlInterpolants,
            ),
        )
    }

    /// Creates a mixer without a root object.
    public override init() {
        _root = nil
        super.init()
    }

    /// Creates a mixer for the given root object or animation group.
    public init(_ root: any AnimationRoot) {
        _root = root
        super.init()
    }

    func _bindAction(_ action: AnimationAction, _ prototypeAction: AnimationAction?) {
        guard let root = action._localRoot ?? _root else { return }
        let tracks = action._clip.tracks
        let rootUuid = root.uuid
        var bindings = action._propertyBindings
        var bindingsByName = _bindingsByRootAndName[rootUuid] ?? [:]

        for index in tracks.indices {
            let track = tracks[index]
            let trackName = track.name

            if let binding = bindingsByName[trackName] {
                binding.referenceCount += 1
                bindings[index] = binding
                continue
            }

            if let existing = bindings[index] {
                if existing._cacheIndex == nil {
                    existing.referenceCount += 1
                    _addInactiveBinding(existing, rootUuid, trackName)
                }
                continue
            }

            let parsedPath = prototypeAction?._propertyBindings[safe: index].flatMap { $0 }?.binding.parsedPath
            let target = PropertyBinding.create(root, trackName, parsedPath)
            let binding = PropertyMixer(target, track.ValueTypeName, track.getValueSize())
            binding.referenceCount += 1
            _addInactiveBinding(binding, rootUuid, trackName)
            bindingsByName[trackName] = binding
            bindings[index] = binding
        }

        _bindingsByRootAndName[rootUuid] = bindingsByName
        action._propertyBindings = bindings
    }

    func _activateAction(_ action: AnimationAction) {
        if !_isActiveAction(action) {
            if action._cacheIndex == nil {
                let rootUuid = (action._localRoot ?? _root)?.uuid ?? ""
                let clipUuid = action._clip.uuid
                let actionsForClip = _actionsByClip[clipUuid]
                _bindAction(action, actionsForClip?.knownActions.first)
                _addInactiveAction(action, clipUuid, rootUuid)
            }

            for binding in action._propertyBindings {
                guard let binding else { continue }
                let wasInactive = binding.useCount == 0
                binding.useCount += 1
                if wasInactive {
                    _lendBinding(binding)
                    binding.saveOriginalState()
                }
            }

            _lendAction(action)
        }
    }

    func _deactivateAction(_ action: AnimationAction) {
        if _isActiveAction(action) {
            for binding in action._propertyBindings {
                guard let binding else { continue }
                binding.useCount -= 1
                if binding.useCount == 0 {
                    binding.restoreOriginalState()
                    _takeBackBinding(binding)
                }
            }

            _takeBackAction(action)
        }
    }

    func _isActiveAction(_ action: AnimationAction) -> Bool {
        guard let index = action._cacheIndex else { return false }
        return index < _nActiveActions
    }

    func _addInactiveAction(_ action: AnimationAction, _ clipUuid: String, _ rootUuid: String) {
        let actionsForClip: AnimationActionsForClip
        if let existing = _actionsByClip[clipUuid] {
            actionsForClip = existing
            action._byClipCacheIndex = actionsForClip.knownActions.count
            actionsForClip.knownActions.append(action)
        } else {
            actionsForClip = AnimationActionsForClip()
            action._byClipCacheIndex = 0
            actionsForClip.knownActions = [action]
            _actionsByClip[clipUuid] = actionsForClip
        }

        action._cacheIndex = _actions.count
        _actions.append(action)
        actionsForClip.actionByRoot[rootUuid] = action
    }

    func _removeInactiveAction(_ action: AnimationAction) {
        guard let cacheIndex = action._cacheIndex, cacheIndex < _actions.count else { return }

        let lastInactiveAction = _actions[_actions.count - 1]
        lastInactiveAction._cacheIndex = cacheIndex
        _actions[cacheIndex] = lastInactiveAction
        _actions.removeLast()
        action._cacheIndex = nil

        let clipUuid = action._clip.uuid
        if let actionsForClip = _actionsByClip[clipUuid] {
            var knownActions = actionsForClip.knownActions
            if let byClipCacheIndex = action._byClipCacheIndex, byClipCacheIndex < knownActions.count {
                let lastKnownAction = knownActions[knownActions.count - 1]
                lastKnownAction._byClipCacheIndex = byClipCacheIndex
                knownActions[byClipCacheIndex] = lastKnownAction
                knownActions.removeLast()
            }
            actionsForClip.knownActions = knownActions
            action._byClipCacheIndex = nil

            let rootUuid = (action._localRoot ?? _root)?.uuid ?? ""
            actionsForClip.actionByRoot.removeValue(forKey: rootUuid)
            if knownActions.isEmpty {
                _actionsByClip.removeValue(forKey: clipUuid)
            }
        }

        _removeInactiveBindingsForAction(action)
    }

    func _removeInactiveBindingsForAction(_ action: AnimationAction) {
        for binding in action._propertyBindings {
            guard let binding else { continue }
            binding.referenceCount -= 1
            if binding.referenceCount == 0 {
                _removeInactiveBinding(binding)
            }
        }
    }

    func _lendAction(_ action: AnimationAction) {
        guard let prevIndex = action._cacheIndex, _nActiveActions < _actions.count else { return }
        let lastActiveIndex = _nActiveActions
        _nActiveActions += 1
        let firstInactiveAction = _actions[lastActiveIndex]

        action._cacheIndex = lastActiveIndex
        _actions[lastActiveIndex] = action

        firstInactiveAction._cacheIndex = prevIndex
        _actions[prevIndex] = firstInactiveAction
    }

    func _takeBackAction(_ action: AnimationAction) {
        guard let prevIndex = action._cacheIndex, _nActiveActions > 0 else { return }
        let firstInactiveIndex = _nActiveActions - 1
        _nActiveActions = firstInactiveIndex
        let lastActiveAction = _actions[firstInactiveIndex]

        action._cacheIndex = firstInactiveIndex
        _actions[firstInactiveIndex] = action

        lastActiveAction._cacheIndex = prevIndex
        _actions[prevIndex] = lastActiveAction
    }

    func _addInactiveBinding(_ binding: PropertyMixer, _ rootUuid: String, _ trackName: String) {
        var bindingByName = _bindingsByRootAndName[rootUuid] ?? [:]
        bindingByName[trackName] = binding
        _bindingsByRootAndName[rootUuid] = bindingByName

        binding._cacheIndex = _bindings.count
        _bindings.append(binding)
    }

    func _removeInactiveBinding(_ binding: PropertyMixer) {
        guard let cacheIndex = binding._cacheIndex, cacheIndex < _bindings.count else { return }
        let propBinding = binding.binding
        let rootUuid = propBinding.rootNode.uuid
        let trackName = propBinding.path

        let lastInactiveBinding = _bindings[_bindings.count - 1]
        lastInactiveBinding._cacheIndex = cacheIndex
        _bindings[cacheIndex] = lastInactiveBinding
        _bindings.removeLast()

        if var bindingByName = _bindingsByRootAndName[rootUuid] {
            bindingByName.removeValue(forKey: trackName)
            if bindingByName.isEmpty {
                _bindingsByRootAndName.removeValue(forKey: rootUuid)
            } else {
                _bindingsByRootAndName[rootUuid] = bindingByName
            }
        }
    }

    func _lendBinding(_ binding: PropertyMixer) {
        guard let prevIndex = binding._cacheIndex, _nActiveBindings < _bindings.count else { return }
        let lastActiveIndex = _nActiveBindings
        _nActiveBindings += 1
        let firstInactiveBinding = _bindings[lastActiveIndex]

        binding._cacheIndex = lastActiveIndex
        _bindings[lastActiveIndex] = binding

        firstInactiveBinding._cacheIndex = prevIndex
        _bindings[prevIndex] = firstInactiveBinding
    }

    func _takeBackBinding(_ binding: PropertyMixer) {
        guard let prevIndex = binding._cacheIndex, _nActiveBindings > 0 else { return }
        let firstInactiveIndex = _nActiveBindings - 1
        _nActiveBindings = firstInactiveIndex
        let lastActiveBinding = _bindings[firstInactiveIndex]

        binding._cacheIndex = firstInactiveIndex
        _bindings[firstInactiveIndex] = binding

        lastActiveBinding._cacheIndex = prevIndex
        _bindings[prevIndex] = lastActiveBinding
    }

    func _lendControlInterpolant() -> ControlInterpolantSlot {
        let lastActiveIndex = _nActiveControlInterpolants
        _nActiveControlInterpolants += 1

        if lastActiveIndex == _controlInterpolants.count {
            let slot = ControlInterpolantSlot(
                interpolant: LinearInterpolant([0, 0], [0, 0], 1),
                cacheIndex: lastActiveIndex,
            )
            _controlInterpolants.append(slot)
            return slot
        }

        return _controlInterpolants[lastActiveIndex]
    }

    func _takeBackControlInterpolant(_ slot: ControlInterpolantSlot) {
        let prevIndex = slot.cacheIndex
        guard _nActiveControlInterpolants > 0 else { return }
        let firstInactiveIndex = _nActiveControlInterpolants - 1
        _nActiveControlInterpolants = firstInactiveIndex
        let lastActiveInterpolant = _controlInterpolants[firstInactiveIndex]

        slot.cacheIndex = firstInactiveIndex
        _controlInterpolants[firstInactiveIndex] = slot

        lastActiveInterpolant.cacheIndex = prevIndex
        _controlInterpolants[prevIndex] = lastActiveInterpolant
    }

    /// Returns the action for the given clip, creating it on demand.
    public func clipAction(
        _ clip: AnimationClip,
        _ optionalRoot: (any AnimationRoot)? = nil,
        _ blendMode: AnimationBlendMode? = nil,
    ) -> AnimationAction {
        let root = optionalRoot ?? _root
        let rootUuid = root?.uuid ?? ""
        let clipUuid = clip.uuid
        let actionsForClip = _actionsByClip[clipUuid]
        let resolvedBlendMode = blendMode ?? clip.blendMode

        if let actionsForClip,
            let existingAction = actionsForClip.actionByRoot[rootUuid],
            existingAction.blendMode == resolvedBlendMode
        {
            return existingAction
        }

        let prototypeAction = actionsForClip?.knownActions.first
        let newAction = AnimationAction(
            self,
            clip,
            optionalRoot as? Object3D,
            resolvedBlendMode,
        )
        _bindAction(newAction, prototypeAction)
        _addInactiveAction(newAction, clipUuid, rootUuid)
        return newAction
    }

    /// Returns the action for the named clip on the root, creating it on demand.
    public func clipAction(
        _ clipName: String,
        _ optionalRoot: (any AnimationRoot)? = nil,
        _ blendMode: AnimationBlendMode? = nil,
    ) -> AnimationAction? {
        let root = optionalRoot ?? _root
        guard let rootObject = root as? Object3D,
            let clip = AnimationClip.findByName(rootObject, clipName)
        else { return nil }
        return clipAction(clip, optionalRoot, blendMode)
    }

    /// Returns an existing action for the given clip, if any.
    public func existingAction(
        _ clip: AnimationClip,
        _ optionalRoot: (any AnimationRoot)? = nil,
    ) -> AnimationAction? {
        let root = optionalRoot ?? _root
        let rootUuid = root?.uuid ?? ""
        let actionsForClip = _actionsByClip[clip.uuid]
        return actionsForClip?.actionByRoot[rootUuid]
    }

    /// Returns an existing action for the named clip, if any.
    public func existingAction(
        _ clipName: String,
        _ optionalRoot: (any AnimationRoot)? = nil,
    ) -> AnimationAction? {
        let root = optionalRoot ?? _root
        guard let rootObject = root as? Object3D,
            let clip = AnimationClip.findByName(rootObject, clipName)
        else { return nil }
        return existingAction(clip, optionalRoot)
    }

    /// Deactivates all active actions on this mixer.
    @discardableResult
    public func stopAllAction() -> Self {
        let nActions = _nActiveActions
        var index = nActions - 1
        while index >= 0 {
            _actions[index].stop()
            index -= 1
        }
        return self
    }

    /// Advances the global mixer time and updates all active actions.
    @discardableResult
    public func update(_ deltaTime: CGFloat) -> Self {
        let scaledDelta = deltaTime * timeScale

        let actions = _actions
        let nActions = _nActiveActions
        let time = self.time + scaledDelta
        self.time = time
        let timeDirection = animationSign(scaledDelta)
        _accuIndex ^= 1
        let accuIndex = _accuIndex

        for index in 0..<nActions {
            actions[index]._update(time, scaledDelta, timeDirection, accuIndex)
        }

        let bindings = _bindings
        let nBindings = _nActiveBindings
        for index in 0..<nBindings {
            bindings[index].apply(accuIndex)
        }

        return self
    }

    /// Sets the global mixer time and updates the animation accordingly.
    @discardableResult
    public func setTime(_ time: CGFloat) -> Self {
        self.time = 0
        for action in _actions {
            action.time = 0
        }
        return update(time)
    }

    /// Returns this mixer's root object.
    public func getRoot() -> (any AnimationRoot)? {
        _root
    }

    /// Deallocates cached resources for a clip.
    public func uncacheClip(_ clip: AnimationClip) {
        let clipUuid = clip.uuid
        guard let actionsForClip = _actionsByClip[clipUuid] else { return }

        let actionsToRemove = actionsForClip.knownActions
        for action in actionsToRemove {
            _deactivateAction(action)

            if let cacheIndex = action._cacheIndex, cacheIndex < _actions.count {
                let lastInactiveAction = _actions[_actions.count - 1]
                action._cacheIndex = nil
                action._byClipCacheIndex = nil
                lastInactiveAction._cacheIndex = cacheIndex
                _actions[cacheIndex] = lastInactiveAction
                _actions.removeLast()
            }

            _removeInactiveBindingsForAction(action)
        }

        _actionsByClip.removeValue(forKey: clipUuid)
    }

    /// Deallocates cached resources for a root object.
    public func uncacheRoot(_ root: any AnimationRoot) {
        let rootUuid = root.uuid

        for clipUuid in Array(_actionsByClip.keys) {
            guard let actionsForClip = _actionsByClip[clipUuid],
                let action = actionsForClip.actionByRoot[rootUuid]
            else { continue }
            _deactivateAction(action)
            _removeInactiveAction(action)
        }

        if let bindingByName = _bindingsByRootAndName[rootUuid] {
            for trackName in Array(bindingByName.keys) {
                guard let binding = _bindingsByRootAndName[rootUuid]?[trackName] else { continue }
                binding.restoreOriginalState()
                _removeInactiveBinding(binding)
            }
        }
    }

    /// Deallocates cached resources for an action.
    public func uncacheAction(
        _ clip: AnimationClip,
        _ optionalRoot: (any AnimationRoot)? = nil,
    ) {
        if let action = existingAction(clip, optionalRoot) {
            _deactivateAction(action)
            _removeInactiveAction(action)
        }
    }

    /// Deallocates cached resources for an action identified by clip name.
    public func uncacheAction(
        _ clipName: String,
        _ optionalRoot: (any AnimationRoot)? = nil,
    ) {
        if let action = existingAction(clipName, optionalRoot) {
            _deactivateAction(action)
            _removeInactiveAction(action)
        }
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? {
        index >= 0 && index < count ? self[index] : nil
    }
}
