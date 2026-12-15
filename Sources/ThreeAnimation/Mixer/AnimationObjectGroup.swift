import ThreeCore
import ThreeMacros
import ThreeMath

/// A group of objects that receives a shared animation state.
///
/// ```js
/// const group = new THREE.AnimationObjectGroup( meshA, meshB );
/// const mixer = new THREE.AnimationMixer( group );
/// ```
///
/// ```swift
/// let group = AnimationObjectGroup(meshA, meshB)
/// let mixer = AnimationMixer(group)
/// ```
@MainActor
@ThreeFlag("isAnimationObjectGroup")
public final class AnimationObjectGroup: AnimationRoot {
    /// The UUID of the group.
    public let uuid: String

    /// The number of cached objects at the start of the object list.
    public var nCachedObjects_: Int = 0

    var _objects: [Object3D]
    var _indicesByUUID: [String: Int] = [:]
    var _paths: [String] = []
    var _parsedPaths: [PropertyBinding.ParsedPath] = []
    var _bindings: [PropertyBindingList] = []
    var _bindingsIndicesByPath: [String: Int] = [:]

    /// Statistics for the objects and property bindings in the group.
    public struct Stats: Sendable {
        /// Object slot counts.
        public struct ObjectCounts: Sendable {
            public let total: Int
            public let inUse: Int
        }

        public let objects: ObjectCounts
        public let bindingsPerObject: Int
    }

    /// Creates a new animation group.
    public init(_ objects: Object3D...) {
        self.uuid = MathUtils.generateUUID()
        self._objects = objects
        for (index, object) in objects.enumerated() {
            _indicesByUUID[object.uuid] = index
        }
    }

    /// Current group statistics.
    public var stats: Stats {
        Stats(
            objects: Stats.ObjectCounts(
                total: _objects.count,
                inUse: _objects.count - nCachedObjects_,
            ),
            bindingsPerObject: _bindings.count,
        )
    }

    /// Adds objects to the group.
    public func add(_ objects: Object3D...) {
        var nObjects = _objects.count
        var nCachedObjects = nCachedObjects_
        let bindings = _bindings

        for object in objects {
            let uuid = object.uuid
            guard let index = _indicesByUUID[uuid] else {
                let newIndex = nObjects
                nObjects += 1
                _indicesByUUID[uuid] = newIndex
                _objects.append(object)
                for bindingIndex in bindings.indices {
                    bindings[bindingIndex].items.append(
                        PropertyBinding(object, _paths[bindingIndex], _parsedPaths[bindingIndex])
                    )
                }
                continue
            }

            if index < nCachedObjects {
                let firstActiveIndex = nCachedObjects - 1
                nCachedObjects = firstActiveIndex
                let lastCachedObject = _objects[firstActiveIndex]
                _indicesByUUID[lastCachedObject.uuid] = index
                _objects[index] = lastCachedObject
                _indicesByUUID[uuid] = firstActiveIndex
                _objects[firstActiveIndex] = object

                for bindingIndex in bindings.indices {
                    var items = bindings[bindingIndex].items
                    let lastCached = items[firstActiveIndex]
                    var binding = items[index]
                    items[index] = lastCached
                    if binding == nil {
                        binding = PropertyBinding(object, _paths[bindingIndex], _parsedPaths[bindingIndex])
                    }
                    items[firstActiveIndex] = binding
                    bindings[bindingIndex].items = items
                }
            }
        }

        nCachedObjects_ = nCachedObjects
    }

    /// Removes objects from the group.
    public func remove(_ objects: Object3D...) {
        var nCachedObjects = nCachedObjects_
        let bindings = _bindings

        for object in objects {
            let uuid = object.uuid
            guard let index = _indicesByUUID[uuid], index >= nCachedObjects else { continue }

            let lastCachedIndex = nCachedObjects
            nCachedObjects += 1
            let firstActiveObject = _objects[lastCachedIndex]
            _indicesByUUID[firstActiveObject.uuid] = index
            _objects[index] = firstActiveObject
            _indicesByUUID[uuid] = lastCachedIndex
            _objects[lastCachedIndex] = object

            for bindingIndex in bindings.indices {
                var items = bindings[bindingIndex].items
                if index != lastCachedIndex {
                    items.swapAt(index, lastCachedIndex)
                }
                bindings[bindingIndex].items = items
            }
        }

        nCachedObjects_ = nCachedObjects
    }

    /// Removes objects from the group and discards their cached bindings.
    public func uncache(_ objects: Object3D...) {
        var nCachedObjects = nCachedObjects_
        var nObjects = _objects.count
        let bindings = _bindings

        for object in objects {
            let uuid = object.uuid
            guard let index = _indicesByUUID[uuid] else { continue }
            _indicesByUUID.removeValue(forKey: uuid)

            if index < nCachedObjects {
                let firstActiveIndex = nCachedObjects - 1
                nCachedObjects = firstActiveIndex
                let lastCachedObject = _objects[firstActiveIndex]
                let lastIndex = nObjects - 1
                nObjects = lastIndex
                let lastObject = _objects[lastIndex]

                if index != firstActiveIndex {
                    _indicesByUUID[lastCachedObject.uuid] = index
                }
                _objects[index] = lastCachedObject
                if firstActiveIndex != lastIndex {
                    _indicesByUUID[lastObject.uuid] = firstActiveIndex
                }
                _objects[firstActiveIndex] = lastObject
                _objects.removeLast()

                for bindingIndex in bindings.indices {
                    var items = bindings[bindingIndex].items
                    let lastCached = items[firstActiveIndex]
                    let last = items[lastIndex]
                    items[index] = lastCached
                    items[firstActiveIndex] = last
                    items.removeLast()
                    bindings[bindingIndex].items = items
                }
            } else {
                let lastIndex = nObjects - 1
                nObjects = lastIndex
                let lastObject = _objects[lastIndex]
                if index != lastIndex {
                    _indicesByUUID[lastObject.uuid] = index
                }
                _objects[index] = lastObject
                _objects.removeLast()

                for bindingIndex in bindings.indices {
                    var items = bindings[bindingIndex].items
                    items[index] = items[lastIndex]
                    items.removeLast()
                    bindings[bindingIndex].items = items
                }
            }
        }

        nCachedObjects_ = nCachedObjects
    }

    /// Subscribes a path and returns the live binding list for the group.
    public func subscribe_(
        _ path: String,
        _ parsedPath: PropertyBinding.ParsedPath? = nil,
    ) -> PropertyBindingList {
        if let index = _bindingsIndicesByPath[path] {
            return _bindings[index]
        }

        let parsed: PropertyBinding.ParsedPath
        if let parsedPath {
            parsed = parsedPath
        } else {
            parsed =
                (try? PropertyBinding.parseTrackName(path))
                ?? PropertyBinding.ParsedPath(propertyName: path)
        }

        let index = _bindings.count
        _bindingsIndicesByPath[path] = index
        _paths.append(path)
        _parsedPaths.append(parsed)

        var items = [PropertyBinding?](repeating: nil, count: _objects.count)
        if nCachedObjects_ < _objects.count {
            for objectIndex in nCachedObjects_..<_objects.count {
                items[objectIndex] = PropertyBinding(_objects[objectIndex], path, parsed)
            }
        }
        let list = PropertyBindingList(items: items)
        _bindings.append(list)
        return list
    }

    /// Unsubscribes a path from the group.
    public func unsubscribe_(_ path: String) {
        guard let index = _bindingsIndicesByPath[path] else { return }

        let lastIndex = _bindings.count - 1
        if index != lastIndex {
            let lastBindings = _bindings[lastIndex]
            let lastPath = _paths[lastIndex]
            _bindings[index] = lastBindings
            _bindingsIndicesByPath[lastPath] = index
            _parsedPaths[index] = _parsedPaths[lastIndex]
            _paths[index] = lastPath
        }
        _bindings.removeLast()
        _parsedPaths.removeLast()
        _paths.removeLast()
        _bindingsIndicesByPath.removeValue(forKey: path)
    }
}
