import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

// MARK: - Shared native view model

/// A list of CSS class names for an inspector element.
@MainActor
public final class InspectorClassList {
    private var names: [String] = []

    /// The class names joined by spaces.
    public var value: String {
        names.joined(separator: " ")
    }

    /// Creates an empty class list.
    public init() {}

    /// Creates a class list from a space-separated string.
    public init(_ className: String) {
        set(className)
    }

    /// Replaces all class names from a space-separated string.
    public func set(_ className: String) {
        names = className.split(whereSeparator: { $0.isWhitespace }).map(String.init)
    }

    /// Adds class names.
    public func add(_ classNames: String...) {
        for name in classNames where !names.contains(name) {
            names.append(name)
        }
    }

    /// Removes class names.
    public func remove(_ classNames: String...) {
        for name in classNames {
            names.removeAll { $0 == name }
        }
    }

    /// Returns true when the class name is present.
    public func contains(_ name: String) -> Bool {
        names.contains(name)
    }

    /// Toggles a class name and returns its new state.
    @discardableResult
    public func toggle(_ name: String, _ force: Bool? = nil) -> Bool {
        let shouldAdd = force ?? !contains(name)
        if shouldAdd {
            add(name)
        } else {
            remove(name)
        }
        return shouldAdd
    }

    /// Returns all class names in order.
    public func all() -> [String] {
        names
    }
}

/// Inline style properties for an inspector element.
@MainActor
public final class InspectorStyleDeclaration {
    /// The stored CSS properties.
    public var properties: [String: String] = [:]

    /// Creates an empty style declaration.
    public init() {}

    /// Gets or sets a CSS property. An empty value removes the property.
    public subscript(name: String) -> String {
        get { properties[name] ?? "" }
        set {
            if newValue.isEmpty {
                properties.removeValue(forKey: name)
            } else {
                properties[name] = newValue
            }
        }
    }

    /// Sets a CSS property.
    public func setProperty(_ name: String, _ value: String) {
        self[name] = value
    }

    /// Returns a CSS property value.
    public func getPropertyValue(_ name: String) -> String {
        properties[name] ?? ""
    }

    /// Removes a CSS property.
    public func removeProperty(_ name: String) {
        properties.removeValue(forKey: name)
    }

    public var display: String {
        get { self["display"] }
        set { self["display"] = newValue }
    }
    public var width: String {
        get { self["width"] }
        set { self["width"] = newValue }
    }
    public var height: String {
        get { self["height"] }
        set { self["height"] = newValue }
    }
    public var minWidth: String {
        get { self["min-width"] }
        set { self["min-width"] = newValue }
    }
    public var minHeight: String {
        get { self["min-height"] }
        set { self["min-height"] = newValue }
    }
    public var maxWidth: String {
        get { self["max-width"] }
        set { self["max-width"] = newValue }
    }
    public var maxHeight: String {
        get { self["max-height"] }
        set { self["max-height"] = newValue }
    }
    public var left: String {
        get { self["left"] }
        set { self["left"] = newValue }
    }
    public var top: String {
        get { self["top"] }
        set { self["top"] = newValue }
    }
    public var right: String {
        get { self["right"] }
        set { self["right"] = newValue }
    }
    public var bottom: String {
        get { self["bottom"] }
        set { self["bottom"] = newValue }
    }
    public var padding: String {
        get { self["padding"] }
        set { self["padding"] = newValue }
    }
    public var cursor: String {
        get { self["cursor"] }
        set { self["cursor"] = newValue }
    }
    public var opacity: String {
        get { self["opacity"] }
        set { self["opacity"] = newValue }
    }
    public var transform: String {
        get { self["transform"] }
        set { self["transform"] = newValue }
    }
    public var transition: String {
        get { self["transition"] }
        set { self["transition"] = newValue }
    }
    public var outline: String {
        get { self["outline"] }
        set { self["outline"] = newValue }
    }
    public var pointerEvents: String {
        get { self["pointer-events"] }
        set { self["pointer-events"] = newValue }
    }
    public var backgroundColor: String {
        get { self["background-color"] }
        set { self["background-color"] = newValue }
    }
    public var flexBasis: String {
        get { self["flex-basis"] }
        set { self["flex-basis"] = newValue }
    }
    public var flexShrink: String {
        get { self["flex-shrink"] }
        set { self["flex-shrink"] = newValue }
    }
    public var gridColumn: String {
        get { self["grid-column"] }
        set { self["grid-column"] = newValue }
    }
    public var zIndex: String {
        get { self["z-index"] }
        set { self["z-index"] = newValue }
    }
}

/// An event delivered to an inspector element.
@MainActor
public final class InspectorEvent {
    /// The event type.
    public let type: String
    /// An optional event value.
    public var value: Any?
    /// The element that dispatched the event.
    public weak var target: InspectorElement?
    /// The element whose listener runs now.
    public weak var currentTarget: InspectorElement?
    /// The pointer horizontal position.
    public var clientX: Double = 0
    /// The pointer vertical position.
    public var clientY: Double = 0
    /// The pointer identifier.
    public var pointerId: Int = 0
    /// The wheel vertical delta.
    public var deltaY: Double = 0
    /// The pointer type.
    public var pointerType: String = "mouse"
    /// Whether the event bubbles to parent elements.
    public var bubbles: Bool = true
    /// Whether propagation stopped.
    public var isStopped: Bool = false
    /// Whether the default action was prevented.
    public var defaultPrevented: Bool = false

    /// Creates an event.
    public init(type: String, value: Any? = nil) {
        self.type = type
        self.value = value
    }

    /// Stops event propagation.
    public func stopPropagation() {
        isStopped = true
    }

    /// Marks the default action as prevented.
    public func preventDefault() {
        defaultPrevented = true
    }
}

/// A native view node for the inspector interface.
@MainActor
public class InspectorElement {
    /// The element tag name.
    public let tagName: String
    /// The optional element identifier.
    public var id: String?
    /// The CSS class list.
    public let classList: InspectorClassList
    /// The inline styles.
    public let style: InspectorStyleDeclaration
    /// The data attributes.
    public var dataset: [String: String] = [:]
    /// The general attributes.
    public var attributes: [String: String] = [:]
    /// The text content.
    public var textContent: String?
    /// Raw markup stored for icon content.
    public var innerHTML: String?
    /// The form control value.
    public var value: String = ""
    /// The checkbox state.
    public var isChecked: Bool = false
    /// The title attribute.
    public var title: String?
    /// The child elements.
    public private(set) var children: [InspectorElement] = []
    /// The parent element.
    public weak var parent: InspectorElement?
    private var listeners: [String: [(UUID, (InspectorEvent) -> Void)]] = [:]

    /// The CSS class name string.
    public var className: String {
        get { classList.value }
        set { classList.set(newValue) }
    }

    /// The first child element.
    public var firstChild: InspectorElement? {
        children.first
    }

    /// The child elements.
    public var childNodes: [InspectorElement] {
        children
    }

    /// Whether the element is hidden.
    public var isHidden: Bool {
        get { style.display == "none" }
        set { style.display = newValue ? "none" : "" }
    }

    /// The element width in pixels from the inline style.
    public var offsetWidth: Double {
        parsePixelValue(style.width) ?? 0
    }

    /// The element height in pixels from the inline style.
    public var offsetHeight: Double {
        parsePixelValue(style.height) ?? 0
    }

    /// Creates an element.
    public init(tag: String = "div", className: String = "") {
        self.tagName = tag
        self.classList = InspectorClassList(className)
        self.style = InspectorStyleDeclaration()
    }

    /// Appends a child element.
    public func appendChild(_ child: InspectorElement) {
        if let oldParent = child.parent {
            oldParent.removeChild(child)
        }
        child.parent = self
        children.append(child)
    }

    /// Inserts a child element before a reference child.
    public func insertBefore(_ child: InspectorElement, _ reference: InspectorElement?) {
        if let oldParent = child.parent {
            oldParent.removeChild(child)
        }
        child.parent = self
        if let reference, let index = children.firstIndex(where: { $0 === reference }) {
            children.insert(child, at: index)
        } else {
            children.append(child)
        }
    }

    /// Prepends a child element.
    public func prepend(_ child: InspectorElement) {
        insertBefore(child, children.first)
    }

    /// Removes a child element.
    public func removeChild(_ child: InspectorElement) {
        guard let index = children.firstIndex(where: { $0 === child }) else { return }
        children.remove(at: index)
        child.parent = nil
    }

    /// Removes this element from its parent.
    public func remove() {
        parent?.removeChild(self)
    }

    /// Sets an attribute value.
    public func setAttribute(_ name: String, _ value: String) {
        attributes[name] = value
    }

    /// Returns an attribute value.
    public func getAttribute(_ name: String) -> String? {
        attributes[name]
    }

    /// Returns the first descendant that matches a class or tag selector.
    public func querySelector(_ selector: String) -> InspectorElement? {
        for child in children {
            if matches(selector: selector, element: child) {
                return child
            }
            if let match = child.querySelector(selector) {
                return match
            }
        }
        return nil
    }

    /// Returns all descendants that match a class or tag selector.
    public func querySelectorAll(_ selector: String) -> [InspectorElement] {
        var result: [InspectorElement] = []
        for child in children {
            if matches(selector: selector, element: child) {
                result.append(child)
            }
            result.append(contentsOf: child.querySelectorAll(selector))
        }
        return result
    }

    private func matches(selector: String, element: InspectorElement) -> Bool {
        if selector.hasPrefix(".") {
            return element.classList.contains(String(selector.dropFirst()))
        }
        return element.tagName == selector
    }

    /// Adds an event listener and returns its token.
    @discardableResult
    public func addEventListener(_ type: String, _ handler: @escaping (InspectorEvent) -> Void) -> UUID {
        let token = UUID()
        listeners[type, default: []].append((token, handler))
        return token
    }

    /// Removes an event listener by token.
    public func removeEventListener(_ type: String, _ token: UUID) {
        listeners[type]?.removeAll { $0.0 == token }
    }

    /// Dispatches an event to this element and its ancestors.
    public func dispatchEvent(_ event: InspectorEvent) {
        if event.target == nil {
            event.target = self
        }
        var current: InspectorElement? = self
        while let element = current, !event.isStopped {
            event.currentTarget = element
            let handlers = element.listeners[event.type]?.map(\.1) ?? []
            for handler in handlers where !event.isStopped {
                handler(event)
            }
            current = event.bubbles ? element.parent : nil
        }
    }

    /// Dispatches a click event.
    public func click() {
        dispatchEvent(InspectorEvent(type: "click"))
    }
}

// MARK: - Style

/// The style tokens and stylesheet for the inspector interface.
///
/// ```js
/// Style.init( container, nonce );
/// ```
///
/// ```swift
/// Style.initialize(container: container, nonce: nonce)
/// ```
@MainActor
public enum Style {
    /// The inspector storage and style revision.
    public static let revision = "187"
    /// The profiler background color.
    public static let profilerBackground = "#1e1e24f5"
    /// The profiler header background color.
    public static let profilerHeaderBackground = "#2a2a33aa"
    /// The profiler header color.
    public static let profilerHeader = "#2a2a33"
    /// The profiler border color.
    public static let profilerBorder = "#4a4a5a"
    /// The primary text color.
    public static let textPrimary = "#e0e0e0"
    /// The secondary text color.
    public static let textSecondary = "#9a9aab"
    /// The accent color.
    public static let colorAccent = "#00aaff"
    /// The green status color.
    public static let colorGreen = "#4caf50"
    /// The yellow status color.
    public static let colorYellow = "#ffc107"
    /// The red status color.
    public static let colorRed = "#f44336"
    /// The FPS graph color.
    public static let colorFPS = "rgb(63, 81, 181)"
    /// The call count graph color.
    public static let colorCall = "rgba(255, 185, 34, 1)"
    /// The UI font family.
    public static let fontFamily = "'Segoe UI', Tahoma, Geneva, Verdana, sans-serif"
    /// The monospace font family.
    public static let fontMono = "'Courier New', Courier, monospace"

    /// The CSS custom property values.
    public static let cssVariables: [String: String] = [
        "--profiler-background": profilerBackground,
        "--profiler-header-background": profilerHeaderBackground,
        "--profiler-header": profilerHeader,
        "--profiler-border": profilerBorder,
        "--text-primary": textPrimary,
        "--text-secondary": textSecondary,
        "--color-accent": colorAccent,
        "--color-green": colorGreen,
        "--color-yellow": colorYellow,
        "--color-red": colorRed,
        "--color-fps": colorFPS,
        "--color-call": colorCall,
        "--font-family": fontFamily,
        "--font-mono": fontMono,
    ]

    /// Whether the style was initialized.
    public private(set) static var isInitialized = false
    /// The content security policy nonce passed at initialization.
    public private(set) static var nonce: String?

    /// Initializes the style and returns the stylesheet text.
    @discardableResult
    public static func initialize(container: AnyObject? = nil, nonce: String? = nil) -> String {
        _ = container
        isInitialized = true
        if let nonce {
            self.nonce = nonce
        }
        return cssText
    }

    /// Returns the stylesheet text.
    public static var cssText: String {
        let tokens =
            cssVariables
            .sorted { $0.key < $1.key }
            .map { "    \($0.key): \($0.value);" }
            .joined(separator: "\n")
        return """
            @scope (.three-inspector) {
                :scope {
            \(tokens)
                    position: absolute;
                    top: 0;
                    left: 0;
                    width: 100%;
                    height: 100%;
                    pointer-events: none;
                    z-index: 1000;
                    overflow: hidden;
                    color-scheme: dark;
                    font-family: var(--font-family);
                }

                .profiler-panel {
                    position: absolute;
                    z-index: 1001;
                    bottom: 0;
                    left: 0;
                    right: 0;
                    height: 350px;
                    background-color: var(--profiler-background);
                    border-top: 2px solid var(--profiler-border);
                    color: var(--text-primary);
                    display: flex;
                    flex-direction: column;
                    font-family: var(--font-mono);
                }

                .profiler-toggle {
                    position: absolute;
                    top: 15px;
                    right: 15px;
                    z-index: 1002;
                    background-color: rgba(30, 30, 36, 0.85);
                    border: 1px solid #4a4a5a54;
                    border-radius: 12px 6px 6px 12px;
                    color: var(--text-primary);
                    cursor: pointer;
                }

                .profiler-mini-panel {
                    position: absolute;
                    top: 60px;
                    right: 15px;
                    z-index: 9999;
                    width: 350px;
                    color: var(--text-primary);
                    font-family: var(--font-family);
                    font-size: 11px;
                    display: none;
                }

                .profiler-mini-panel.visible { display: block; }

                .list-item-row {
                    display: grid;
                    grid-template-columns: var(--list-grid-template, none);
                    align-items: center;
                    padding: 4px 8px;
                    gap: 10px;
                }

                .list-item-row.collapsible { cursor: pointer; }
                .list-children-container.closed { display: none; }
                .param-control { display: flex; align-items: center; justify-content: flex-end; gap: 10px; width: 100%; }
                .detached-tab-panel { position: absolute; width: 500px; height: 400px; z-index: 1002; display: flex; flex-direction: column; }
            }
            """
    }
}

// MARK: - Graph

/// A native model for the inspector line graph.
///
/// ```js
/// const graph = new Graph( 512 );
/// graph.addLine( 'fps', 'var( --color-fps )' );
/// graph.addPoint( 'fps', 60 );
/// graph.update();
/// ```
///
/// ```swift
/// let graph = Graph()
/// graph.addLine("fps", "var( --color-fps )")
/// graph.addPoint("fps", 60)
/// graph.update()
/// ```
@MainActor
public final class Graph {
    /// A resolved graph color and its transparent gradient end.
    @ThreeMemberwiseInit
    public struct ResolvedColor: Sendable, Equatable {
        /// The stroke color.
        @ThreeInit(default: "#ffffff")
        public var color: String
        /// The transparent color.
        @ThreeInit(default: "rgba(0,0,0,0)")
        public var transparent: String
    }

    /// A graph data line.
    @ThreeMemberwiseInit
    public struct Line: Sendable {
        /// The color string or CSS variable expression.
        public var color: String
        /// The resolved color, or nil.
        @ThreeInit(default: nil)
        public var resolved: ResolvedColor?
        /// The stored values.
        @ThreeInit(default: [])
        public var points: [Double]
    }

    /// The maximum number of points for each line.
    public var maxPoints: Int
    /// The graph lines keyed by identifier.
    public var lines: [String: Line] = [:]
    /// The current vertical scale limit.
    public var limit: Double = 0
    /// The frame count since the limit changed.
    public var limitIndex: Int = 0
    /// The canvas element model.
    public let domElement: InspectorElement
    /// The graph width in points.
    public var width: Double = 0
    /// The graph height in points.
    public var height: Double = 0
    /// The display scale factor.
    public var devicePixelRatio: Double
    /// The sampled points from the last draw call.
    public private(set) var renderedLines: [String: [CGPoint]] = [:]
    /// The number of completed draw calls.
    public private(set) var drawCount: Int = 0

    /// Creates a graph.
    public init(maxPoints: Int = 512) {
        self.maxPoints = maxPoints
        self.domElement = InspectorElement(tag: "canvas", className: "graph-canvas")
        self.devicePixelRatio = defaultDevicePixelRatio()
    }

    /// Resizes the graph and redraws it.
    public func resize(width: Double, height: Double) {
        self.width = width
        self.height = height
        self.devicePixelRatio = defaultDevicePixelRatio()
        self.domElement.setAttribute("width", formatNumber(width * devicePixelRatio))
        self.domElement.setAttribute("height", formatNumber(height * devicePixelRatio))
        draw()
    }

    /// Adds or replaces a line.
    public func addLine(id: String, color: String) {
        lines[id] = Line(color: color)
    }

    /// Adds a value to a line and trims old points.
    public func addPoint(lineId: String, value: Double) {
        guard lines[lineId] != nil else { return }
        lines[lineId]?.points.append(value)
        if let count = lines[lineId]?.points.count, count > maxPoints {
            lines[lineId]?.points.removeFirst()
        }
        if value > limit {
            limit = value
            limitIndex = 0
        }
    }

    /// Resets the vertical scale limit.
    public func resetLimit() {
        limit = 0
        limitIndex = 0
    }

    /// Updates the graph size and draws one frame.
    public func update() {
        if width == 0 || height == 0 { return }
        draw()
        let previous = limitIndex
        limitIndex += 1
        if previous > maxPoints {
            resetLimit()
        }
    }

    /// Draws all lines into sampled canvas points.
    public func draw() {
        drawCount += 1
        renderedLines = [:]
        if width == 0 || height == 0 { return }
        let pointStep = maxPoints > 1 ? width / Double(maxPoints - 1) : 0
        for (id, var line) in lines where !line.points.isEmpty {
            if line.resolved == nil {
                line.resolved = resolveColor(line.color)
                lines[id] = line
            }
            var points: [CGPoint] = []
            let offset = width - Double(line.points.count - 1) * pointStep
            for (index, value) in line.points.enumerated() {
                let x = offset + Double(index) * pointStep
                let y = limit == 0 ? height : height - (value / limit) * height
                points.append(CGPoint(x: x, y: y))
            }
            renderedLines[id] = points
        }
    }

    /// Resolves a color string or CSS variable expression.
    public func resolveColor(_ color: String) -> ResolvedColor? {
        var resolved = color
        if color.hasPrefix("var(") {
            let inner = String(color.dropFirst(4).dropLast())
            let varName = inner.trimmingCharacters(in: .whitespacesAndNewlines)
            resolved = (Style.cssVariables[varName] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if resolved.isEmpty {
                return nil
            }
        }
        var transparent = "rgba(0,0,0,0)"
        if resolved.hasPrefix("#") {
            let hex = String(resolved.prefix(7))
            transparent = hex + "00"
        } else if resolved.hasPrefix("rgb") {
            let numbers = extractNumbers(resolved)
            if numbers.count >= 3 {
                transparent = "rgba(\(numbers[0]), \(numbers[1]), \(numbers[2]), 0)"
            }
        }
        return ResolvedColor(color: resolved, transparent: transparent)
    }

    /// Releases graph resources.
    public func dispose() {
        lines.removeAll()
        renderedLines.removeAll()
    }
}

// MARK: - Item

/// A hierarchical inspector list item.
///
/// ```js
/// const item = new Item( 'Geometry', 'Mesh' );
/// item.add( new Item( 'Triangles', '12' ) );
/// ```
///
/// ```swift
/// let item = Item("Geometry", "Mesh")
/// item.add(Item("Triangles", "12"))
/// ```
@MainActor
public final class Item {
    /// The child items.
    public var children: [Item] = []
    /// Whether child items are shown.
    public var isOpen: Bool = true
    /// Whether the item shows a toggler without children.
    public var isCollapsible: Bool = false
    /// The child container element.
    public private(set) var childrenContainer: InspectorElement?
    /// The parent item or list.
    public weak var parent: AnyObject?
    /// The item wrapper element.
    public let domElement: InspectorElement
    /// The item row element.
    public let itemRow: InspectorElement
    /// Arbitrary user data.
    public var userData: [String: Any] = [:]
    /// The cell values.
    public var data: [Any?] = []
    private var clickToken: UUID?

    /// Whether the item row is hidden.
    public var isHidden: Bool {
        get { domElement.isHidden }
        set { domElement.isHidden = newValue }
    }

    /// Creates an item with cell values.
    public init(_ data: Any?...) {
        self.domElement = InspectorElement(tag: "div", className: "list-item-wrapper")
        self.itemRow = InspectorElement(tag: "div", className: "list-item-row")
        self.domElement.appendChild(itemRow)
        for (index, cellData) in data.enumerated() {
            let cell = InspectorElement(tag: "div", className: "list-item-cell")
            itemRow.appendChild(cell)
            setValue(index, cellData)
        }
    }

    /// Handles a click on the item row.
    public func onItemClick(_ event: InspectorEvent? = nil) {
        if let event {
            if isControlTarget(event.target) { return }
        }
        toggle()
    }

    private func isControlTarget(_ target: InspectorElement?) -> Bool {
        var current = target
        while let element = current, element !== itemRow {
            if ["button", "a", "input", "label"].contains(element.tagName) {
                return true
            }
            current = element.parent
        }
        return false
    }

    /// Adds a child item at an index.
    @discardableResult
    public func add(_ item: Item, at index: Int? = nil) -> Self {
        detachItemFromParent(item)
        item.parent = self
        let insertIndex = min(max(index ?? children.count, 0), children.count)
        children.insert(item, at: insertIndex)
        itemRow.classList.add("collapsible")
        if childrenContainer == nil {
            let container = InspectorElement(tag: "div", className: "list-children-container")
            container.classList.toggle("closed", !isOpen)
            domElement.appendChild(container)
            childrenContainer = container
            clickToken = itemRow.addEventListener("click") { [weak self] event in
                self?.onItemClick(event)
            }
        }
        if let container = childrenContainer {
            let reference = insertIndex < container.children.count ? container.children[insertIndex] : nil
            container.insertBefore(item.domElement, reference)
        }
        updateToggler()
        return self
    }

    /// Removes a child item.
    @discardableResult
    public func remove(_ item: Item) -> Self {
        guard let index = children.firstIndex(where: { $0 === item }) else { return self }
        children.remove(at: index)
        childrenContainer?.removeChild(item.domElement)
        item.parent = nil
        if children.isEmpty {
            itemRow.classList.remove("collapsible")
            if let token = clickToken {
                itemRow.removeEventListener("click", token)
                clickToken = nil
            }
            childrenContainer?.remove()
            childrenContainer = nil
        }
        updateToggler()
        return self
    }

    /// Updates the toggler and open state.
    public func updateToggler() {
        guard let firstCell = itemRow.children.first else { return }
        var toggler = itemRow.querySelector(".item-toggler")
        if !children.isEmpty || isCollapsible {
            if toggler == nil {
                toggler = InspectorElement(tag: "span", className: "item-toggler")
                firstCell.prepend(toggler!)
            }
            if isOpen {
                itemRow.classList.add("open")
            }
        } else if let toggler {
            toggler.remove()
        }
    }

    /// Sets whether the item is collapsible.
    @discardableResult
    public func setCollapsible(_ collapsible: Bool) -> Self {
        isCollapsible = collapsible
        if collapsible {
            itemRow.classList.add("collapsible")
            if childrenContainer == nil {
                let container = InspectorElement(tag: "div", className: "list-children-container")
                container.classList.toggle("closed", !isOpen)
                domElement.appendChild(container)
                childrenContainer = container
                clickToken = itemRow.addEventListener("click") { [weak self] event in
                    self?.onItemClick(event)
                }
            }
        } else {
            itemRow.classList.remove("collapsible")
        }
        updateToggler()
        return self
    }

    /// Toggles the open state.
    @discardableResult
    public func toggle() -> Self {
        isOpen.toggle()
        itemRow.classList.toggle("open", isOpen)
        childrenContainer?.classList.toggle("closed", !isOpen)
        return self
    }

    /// Closes the item.
    @discardableResult
    public func close() -> Self {
        if isOpen {
            _ = toggle()
        }
        return self
    }

    /// Shows the item.
    @discardableResult
    public func show() -> Self {
        domElement.isHidden = false
        return self
    }

    /// Hides the item.
    @discardableResult
    public func hide() -> Self {
        domElement.isHidden = true
        return self
    }

    /// Sets a cell value.
    @discardableResult
    public func setValue(_ index: Int, _ value: Any?) -> Self {
        if index >= data.count {
            data.append(contentsOf: Array(repeating: nil, count: index - data.count))
            data.append(value)
        } else {
            data[index] = value
        }
        if index < itemRow.children.count {
            let cell = itemRow.children[index]
            let toggler = cell.querySelector(".item-toggler")
            for child in cell.children where child !== toggler {
                cell.removeChild(child)
            }
            cell.textContent = nil
            if let element = value as? InspectorElement {
                cell.appendChild(element)
            } else if let span = value as? InspectorValueSpan {
                cell.textContent = getText(span) ?? ""
            } else if let value {
                cell.textContent = String(describing: value)
            } else {
                cell.textContent = "null"
            }
        }
        return self
    }

    /// Returns a cell value.
    public func getValue(_ index: Int) -> Any? {
        guard index >= 0, index < data.count else { return nil }
        return data[index]
    }
}

@MainActor
private func detachItemFromParent(_ item: Item) {
    if let parentItem = item.parent as? Item {
        _ = parentItem.remove(item)
    } else if let parentList = item.parent as? List {
        _ = parentList.remove(item)
    }
}

// MARK: - List

/// A table-like inspector list.
///
/// ```js
/// const list = new List( 'Name', 'Count', 'Size' );
/// list.add( new Item( 'Textures', '4', '2 MB' ) );
/// ```
///
/// ```swift
/// let list = List("Name", "Count", "Size")
/// list.add(Item("Textures", "4", "2 MB"))
/// ```
@MainActor
public final class List {
    /// The column headers.
    public let headers: [String]
    /// The list items.
    public var children: [Item] = []
    /// The list container element.
    public let domElement: InspectorElement
    /// The list identifier.
    public let id: String
    /// The list header row element.
    public let headerRow: InspectorElement
    /// The grid template string.
    public private(set) var gridTemplate: String?
    /// The current view mode.
    public private(set) var viewMode: String = "list"

    /// Creates a list with headers.
    public init(_ headers: String...) {
        self.headers = headers
        self.id = "list-" + randomBase36String(length: 9)
        self.domElement = InspectorElement(tag: "div", className: "list-container")
        self.headerRow = InspectorElement(tag: "div", className: "list-header")
        domElement.style.padding = "5px 10px 10px 10px"
        domElement.dataset["listId"] = id
        for header in headers {
            let cell = InspectorElement(tag: "div", className: "list-header-cell")
            cell.textContent = header
            headerRow.appendChild(cell)
        }
        domElement.appendChild(headerRow)
    }

    /// Sets the grid template for rows and headers.
    public func setGridStyle(_ gridTemplate: String) {
        self.gridTemplate = gridTemplate
        domElement.style.setProperty("--list-grid-template", gridTemplate)
    }

    /// Sets the view mode. The `grid` mode enables grid layout.
    public func setViewMode(_ mode: String) {
        viewMode = mode
        if mode == "grid" {
            domElement.classList.add("grid-mode")
        } else {
            domElement.classList.remove("grid-mode")
        }
    }

    /// Adds an item.
    @discardableResult
    public func add(_ item: Item) -> Self {
        detachItemFromParent(item)
        item.domElement.classList.add("header-wrapper", "section-start")
        item.parent = self
        children.append(item)
        domElement.appendChild(item.domElement)
        return self
    }

    /// Removes an item.
    @discardableResult
    public func remove(_ item: Item) -> Self {
        guard let index = children.firstIndex(where: { $0 === item }) else { return self }
        children.remove(at: index)
        domElement.removeChild(item.domElement)
        item.parent = nil
        return self
    }
}

// MARK: - Tab options

/// A graph point.
public typealias GraphPoint = CGPoint

/// Options for an inspector tab.
@ThreeMemberwiseInit
public struct TabOptions: Sendable, Equatable {
    /// Whether the tab can detach into a separate window.
    @ThreeInit(default: true)
    public var allowDetach: Bool
    /// Whether the tab appears in the profiler toggle button.
    @ThreeInit(default: false)
    public var builtin: Bool
    /// The SVG icon markup for the builtin button.
    @ThreeInit(default: nil)
    public var icon: String?
}

/// A tab in the profiler panel.
///
/// ```js
/// const tab = new Tab( 'My Tab', { allowDetach: true } );
/// ```
///
/// ```swift
/// let tab = Tab("My Tab", options: TabOptions(allowDetach: true))
/// ```
@MainActor
public final class Tab {
    /// The tab title.
    public let title: String
    /// The tab identifier.
    public let id: String
    /// The tab button element.
    public let button: InspectorElement
    /// The tab content element.
    public let content: InspectorElement
    private var activeState: Bool = false
    /// Whether the tab is visible.
    public var isVisible: Bool = true
    /// Whether the tab is detached.
    public var isDetached: Bool = false
    /// The detached window when the tab is detached.
    public var detachedWindow: Profiler.DetachedWindow?
    /// Whether the tab can detach.
    public var allowDetach: Bool
    /// Whether the tab is a builtin tab.
    public var builtin: Bool
    /// The builtin icon markup.
    public var icon: String?
    /// The builtin button element.
    public var builtinButton: InspectorElement?
    /// The mini panel content element.
    public var miniContent: InspectorElement?
    /// The owning profiler.
    public weak var profiler: Profiler?
    /// The visibility change callback.
    public var onVisibilityChange: (() -> Void)?
    /// The original tab order index.
    public var originalIndex: Int?
    /// The owner of the profiler.
    public var inspector: AnyObject? {
        profiler?.inspector
    }

    /// Whether the tab is active.
    public var isActive: Bool {
        get {
            if isDetached && isVisible { return true }
            let isProfilerVisible = profiler?.panel.classList.contains("visible") ?? false
            if !isProfilerVisible { return false }
            return activeState
        }
        set {
            activeState = newValue
        }
    }

    /// Creates a tab.
    public init(_ title: String, options: TabOptions = TabOptions()) {
        self.title = title
        self.id = title.lowercased().replacingOccurrences(of: "\\s+", with: "-", options: .regularExpression)
        self.button = InspectorElement(tag: "button", className: "tab-btn")
        self.content = InspectorElement(tag: "div", className: "profiler-content")
        self.button.textContent = title
        self.content.classList.add("\(id)-content")
        self.allowDetach = options.allowDetach
        self.builtin = options.builtin
        self.icon = options.icon
    }

    /// Creates a tab with explicit option values.
    public convenience init(_ title: String, allowDetach: Bool, builtin: Bool = false, icon: String? = nil) {
        self.init(title, options: TabOptions(allowDetach: allowDetach, builtin: builtin, icon: icon))
    }

    /// Initializes the tab for an inspector.
    public func initialize() {
        setActive(false)
        update()
    }

    /// Syncs the tab elements with the tab state.
    public func update() {
        button.isHidden = !isVisible
        content.isHidden = !isVisible
        if isDetached, let detachedWindow {
            detachedWindow.panel.isHidden = !isVisible
        }
    }

    /// Sets the active state.
    public func setActive(_ isActive: Bool) {
        button.classList.toggle("active", isActive)
        content.classList.toggle("active", isActive)
        self.isActive = isActive
    }

    /// Shows the tab.
    public func show() {
        content.isHidden = false
        button.isHidden = false
        isVisible = true
        if isDetached, let detachedWindow {
            detachedWindow.panel.isHidden = false
        }
        onVisibilityChange?()
        showBuiltin()
    }

    /// Hides the tab.
    public func hide() {
        content.isHidden = true
        button.isHidden = true
        isVisible = false
        if isDetached, let detachedWindow {
            detachedWindow.panel.isHidden = true
        }
        onVisibilityChange?()
        hideBuiltin()
    }

    /// Shows the builtin button and mini panel content.
    public func showBuiltin() {
        guard builtin else { return }
        profiler?.builtinTabsContainer.isHidden = false
        builtinButton?.isHidden = false
        guard let miniContent, let profiler else { return }
        for child in profiler.miniPanel.children {
            child.isHidden = true
        }
        for button in profiler.builtinTabsContainer.children {
            button.classList.remove("active")
        }
        builtinButton?.classList.add("active")
        if miniContent.firstChild == nil {
            while let first = content.firstChild {
                content.removeChild(first)
                miniContent.appendChild(first)
            }
        }
        miniContent.isHidden = false
        profiler.miniPanel.classList.add("visible")
    }

    /// Hides the builtin button and mini panel content.
    public func hideBuiltin() {
        guard builtin else { return }
        builtinButton?.isHidden = true
        if let miniContent {
            miniContent.isHidden = true
            if self.profiler != nil {
                while let first = miniContent.firstChild {
                    miniContent.removeChild(first)
                    content.appendChild(first)
                }
            }
        }
        builtinButton?.classList.remove("active")
        if let profiler {
            let hasVisibleContent = profiler.miniPanel.children.contains { child in
                child.classList.contains("mini-panel-content") && !child.isHidden
            }
            if !hasVisibleContent {
                profiler.miniPanel.classList.remove("visible")
            }
            let hasVisibleBuiltinButtons = profiler.builtinTabsContainer.children.contains { child in
                child.classList.contains("builtin-tab-btn") && !child.isHidden
            }
            if !hasVisibleBuiltinButtons {
                profiler.builtinTabsContainer.isHidden = true
            }
        }
    }

    /// Releases tab resources.
    public func dispose() {
        content.remove()
        button.remove()
        miniContent?.remove()
        builtinButton?.remove()
        profiler = nil
        onVisibilityChange = nil
        detachedWindow = nil
    }
}

// MARK: - Value controls

/// The base class for inspector value controls.
///
/// ```js
/// const control = new ValueString( { value: 'name' } );
/// control.addEventListener( 'change', ( { value } ) => console.log( value ) );
/// ```
///
/// ```swift
/// let control = ValueString(options: ValueStringOptions(value: "name"))
/// control.addEventListener("change") { value in print(value as Any) }
/// ```
@MainActor
open class Value {
    /// The control root element.
    public let domElement: InspectorElement
    private var onChangeFunction: ((Any?) -> Void)?
    private var changeTask: Task<Void, Never>?
    private var debounceMilliseconds: Double = 0
    private var listeners: [String: [(UUID, (Any?) -> Void)]] = [:]
    /// Whether the control is visible.
    public var isVisible: Bool = true

    /// Creates a value control.
    public init() {
        self.domElement = InspectorElement(tag: "div", className: "param-control")
    }

    /// Sets the value and dispatches a change event.
    @discardableResult
    open func setValue(_ val: Any?) -> Self {
        dispatchChange()
        return self
    }

    /// Returns the current value.
    open func getValue() -> Any? {
        nil
    }

    /// Dispatches a change event with the current value.
    public func dispatchChange() {
        let value = getValue()
        for (_, handler) in listeners["change"] ?? [] {
            handler(value)
        }
        if debounceMilliseconds <= 0 {
            onChangeFunction?(value)
        } else {
            scheduleOnChange(value)
        }
    }

    private func scheduleOnChange(_ value: Any?) {
        changeTask?.cancel()
        let delay = debounceMilliseconds / 1000
        changeTask = Task { @MainActor [weak self] in
            if delay > 0 {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
            guard !Task.isCancelled else { return }
            self?.onChangeFunction?(value)
        }
    }

    /// Registers the debounced change callback.
    @discardableResult
    public func onChange(_ callback: @escaping (Any?) -> Void) -> Self {
        onChangeFunction = callback
        return self
    }

    /// Sets the change debounce time in milliseconds.
    @discardableResult
    public func debounce(_ time: Double) -> Self {
        debounceMilliseconds = max(0, time)
        return self
    }

    /// Adds an event listener and returns its token.
    @discardableResult
    public func addEventListener(_ type: String, _ listener: @escaping (Any?) -> Void) -> UUID {
        let token = UUID()
        listeners[type, default: []].append((token, listener))
        return token
    }

    /// Removes an event listener by token.
    public func removeEventListener(_ type: String, _ token: UUID) {
        listeners[type]?.removeAll { $0.0 == token }
    }

    /// Shows the control.
    @discardableResult
    public func show() -> Self {
        isVisible = true
        domElement.isHidden = false
        for (_, handler) in listeners["show"] ?? [] {
            handler(nil)
        }
        return self
    }

    /// Hides the control.
    @discardableResult
    public func hide() -> Self {
        isVisible = false
        domElement.isHidden = true
        for (_, handler) in listeners["hide"] ?? [] {
            handler(nil)
        }
        return self
    }
}

/// Options for a number value control.
@ThreeMemberwiseInit
public struct ValueNumberOptions: Sendable, Equatable {
    /// The initial value.
    @ThreeInit(default: 0)
    public var value: Double
    /// The step size.
    @ThreeInit(default: 0.1)
    public var step: Double
    /// The minimum value.
    @ThreeInit(default: -Double.infinity)
    public var min: Double
    /// The maximum value.
    @ThreeInit(default: Double.infinity)
    public var max: Double
}

/// A numeric input with clamping and vertical drag support.
///
/// ```js
/// const input = new ValueNumber( { value: 1, step: 0.1, min: 0, max: 10 } );
/// ```
///
/// ```swift
/// let input = ValueNumber(options: ValueNumberOptions(value: 1, step: 0.1, min: 0, max: 10))
/// ```
@MainActor
public final class ValueNumber: Value {
    /// The input element.
    public let input: InspectorElement
    /// The step size.
    public var step: Double
    /// The minimum value.
    public var min: Double
    /// The maximum value.
    public var max: Double
    private let dragState = PointerState()

    /// Creates a number control.
    public init(options: ValueNumberOptions = ValueNumberOptions()) {
        self.input = InspectorElement(tag: "input", className: "")
        self.step = options.step
        self.min = options.min
        self.max = options.max
        super.init()
        input.setAttribute("type", "number")
        input.value = formatNumber(options.value)
        input.setAttribute("step", formatNumber(options.step))
        input.setAttribute("min", formatNumber(options.min))
        input.setAttribute("max", formatNumber(options.max))
        domElement.appendChild(input)
        input.addEventListener("change") { [weak self] _ in
            self?.commitInput()
        }
        addDragHandler()
    }

    /// Creates a number control with explicit values.
    public convenience init(
        value: Double = 0,
        step: Double = 0.1,
        min: Double = -.infinity,
        max: Double = .infinity,
    ) {
        self.init(options: ValueNumberOptions(value: value, step: step, min: min, max: max))
    }

    /// Validates and clamps the input text, then dispatches a change event.
    public func commitInput() {
        let value = Double(input.value) ?? .nan
        if value > max {
            input.value = formatNumber(max)
        } else if value < min {
            input.value = formatNumber(min)
        } else if value.isNaN {
            input.value = formatNumber(min)
        }
        dispatchChange()
    }

    private func addDragHandler() {
        input.addEventListener("pointerdown") { [weak self] event in
            guard let self else { return }
            self.dragState.isPressed = true
            self.dragState.isDragging = false
            self.dragState.startX = event.clientX
            self.dragState.startY = event.clientY
            self.dragState.startValue = Double(self.input.value) ?? .nan
        }
        input.addEventListener("pointermove") { [weak self] event in
            self?.handleDragMove(x: event.clientX, y: event.clientY)
        }
        input.addEventListener("pointerup") { [weak self] _ in
            self?.handleDragEnd()
        }
        input.addEventListener("pointercancel") { [weak self] _ in
            self?.handleDragEnd()
        }
    }

    /// Updates the drag state from pointer coordinates.
    public func handleDragMove(x: Double, y: Double) {
        let threshold = 2.0
        if dragState.isPressed {
            if abs(y - dragState.startY) > threshold {
                dragState.isPressed = false
                dragState.isDragging = true
                dragState.startY = y
                input.style.cursor = "ns-resize"
            } else if abs(x - dragState.startX) > threshold {
                dragState.isPressed = false
            }
        }
        if dragState.isDragging {
            let deltaY = dragState.startY - y
            let step = self.step == 0 ? 1 : self.step
            var stepSize = step
            if !max.isNaN && min.isFinite {
                stepSize = (max - min) / 100
            }
            let change = deltaY * stepSize
            var newValue = dragState.startValue + change
            newValue = Swift.max(min, Swift.min(newValue, max))
            let stepText = formatNumber(step)
            let precision: Int
            if let dot = stepText.firstIndex(of: ".") {
                precision = stepText.distance(from: stepText.index(after: dot), to: stepText.endIndex)
            } else {
                precision = 0
            }
            input.value = formatFixed(newValue, precision: precision)
            input.dispatchEvent(InspectorEvent(type: "input"))
            dispatchChange()
        }
    }

    /// Ends a drag operation.
    public func handleDragEnd() {
        dragState.isPressed = false
        if dragState.isDragging {
            dragState.isDragging = false
            input.style.cursor = "default"
        }
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        if let number = numericValue(val) {
            input.value = formatNumber(number)
        }
        return super.setValue(val)
    }

    /// Sets the numeric value.
    @discardableResult
    public func setValue(_ val: Double) -> Self {
        input.value = formatNumber(val)
        return super.setValue(val)
    }

    public override func getValue() -> Any? {
        let value: Double = getValue()
        return value
    }

    /// Returns the parsed value.
    public func getValue() -> Double {
        Double(input.value) ?? .nan
    }
}

/// Options for a checkbox control.
@ThreeMemberwiseInit
public struct ValueCheckboxOptions: Sendable, Equatable {
    /// The initial checked state.
    @ThreeInit(default: false)
    public var value: Bool
}

/// A checkbox value control.
///
/// ```js
/// const checkbox = new ValueCheckbox( { value: true } );
/// ```
///
/// ```swift
/// let checkbox = ValueCheckbox(options: ValueCheckboxOptions(value: true))
/// ```
@MainActor
public final class ValueCheckbox: Value {
    /// The checkbox input element.
    public let checkbox: InspectorElement
    /// The label element.
    public let label: InspectorElement

    /// Creates a checkbox control.
    public init(options: ValueCheckboxOptions = ValueCheckboxOptions()) {
        self.checkbox = InspectorElement(tag: "input", className: "")
        self.label = InspectorElement(tag: "label", className: "custom-checkbox")
        super.init()
        checkbox.setAttribute("type", "checkbox")
        checkbox.isChecked = options.value
        let checkmark = InspectorElement(tag: "span", className: "checkmark")
        label.appendChild(checkbox)
        label.appendChild(checkmark)
        domElement.appendChild(label)
        checkbox.addEventListener("change") { [weak self] _ in
            self?.dispatchChange()
        }
    }

    /// Creates a checkbox control with an initial value.
    public convenience init(value: Bool) {
        self.init(options: ValueCheckboxOptions(value: value))
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        if let boolValue = val as? Bool {
            checkbox.isChecked = boolValue
        }
        return super.setValue(val)
    }

    /// Sets the checked state.
    @discardableResult
    public func setValue(_ val: Bool) -> Self {
        checkbox.isChecked = val
        return super.setValue(val)
    }

    public override func getValue() -> Any? {
        let value: Bool = getValue()
        return value
    }

    /// Returns the checked state.
    public func getValue() -> Bool {
        checkbox.isChecked
    }
}

/// Options for a slider control.
@ThreeMemberwiseInit
public struct ValueSliderOptions: Sendable, Equatable {
    /// The initial value.
    @ThreeInit(default: 0)
    public var value: Double
    /// The minimum value.
    @ThreeInit(default: 0)
    public var min: Double
    /// The maximum value.
    @ThreeInit(default: 1)
    public var max: Double
    /// The step size.
    @ThreeInit(default: 0.01)
    public var step: Double
}

/// A slider control paired with a numeric input.
///
/// ```js
/// const slider = new ValueSlider( { value: 0.5, min: 0, max: 1, step: 0.01 } );
/// ```
///
/// ```swift
/// let slider = ValueSlider(options: ValueSliderOptions(value: 0.5))
/// ```
@MainActor
public final class ValueSlider: Value {
    /// The range input element.
    public let slider: InspectorElement
    /// The numeric input element.
    public let numberInput: InspectorElement
    private let numberValue: ValueNumber

    /// Creates a slider control.
    public init(options: ValueSliderOptions = ValueSliderOptions()) {
        self.slider = InspectorElement(tag: "input", className: "")
        let number = ValueNumber(
            options: ValueNumberOptions(
                value: options.value,
                step: options.step,
                min: options.min,
                max: options.max,
            )
        )
        self.numberValue = number
        self.numberInput = number.input
        super.init()
        slider.setAttribute("type", "range")
        slider.setAttribute("min", formatNumber(options.min))
        slider.setAttribute("max", formatNumber(options.max))
        slider.setAttribute("step", formatNumber(options.step))
        slider.value = formatNumber(options.value)
        numberInput.style.flexBasis = "80px"
        numberInput.style.flexShrink = "0"
        domElement.appendChild(slider)
        domElement.appendChild(numberInput)
        slider.addEventListener("input") { [weak self] _ in
            guard let self else { return }
            self.numberInput.value = self.slider.value
            self.dispatchChange()
        }
        number.addEventListener("change") { [weak self] _ in
            guard let self else { return }
            let parsed = Double(self.numberInput.value) ?? .nan
            self.slider.value = formatNumber(parsed)
            self.dispatchChange()
        }
    }

    /// Creates a slider control with explicit values.
    public convenience init(value: Double = 0, min: Double = 0, max: Double = 1, step: Double = 0.01) {
        self.init(options: ValueSliderOptions(value: value, min: min, max: max, step: step))
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        if let number = numericValue(val) {
            slider.value = formatNumber(number)
            numberInput.value = formatNumber(number)
        }
        return super.setValue(val)
    }

    /// Sets the slider value.
    @discardableResult
    public func setValue(_ val: Double) -> Self {
        slider.value = formatNumber(val)
        numberInput.value = formatNumber(val)
        return super.setValue(val)
    }

    public override func getValue() -> Any? {
        let value: Double = getValue()
        return value
    }

    /// Returns the parsed slider value.
    public func getValue() -> Double {
        Double(slider.value) ?? .nan
    }

    /// Sets the slider and input step size.
    @discardableResult
    public func step(_ value: Double) -> Self {
        slider.setAttribute("step", formatNumber(value))
        numberInput.setAttribute("step", formatNumber(value))
        numberValue.step = value
        let parsed = Double(numberInput.value) ?? .nan
        slider.value = formatNumber(parsed)
        return self
    }
}

/// Options for select options.
public enum ValueSelectOptions: Equatable, Sendable {
    /// A list of option labels and values.
    case list([String])
    /// A map from option labels to values.
    case map([String: String])
}

/// Options for a select control.
public struct ValueSelectConfiguration: Equatable, Sendable {
    /// The available options.
    public var options: ValueSelectOptions
    /// The initial selected value.
    public var value: String

    /// Creates select configuration.
    public init(options: ValueSelectOptions = .list([]), value: String = "") {
        self.options = options
        self.value = value
    }

    /// Creates select configuration from a list of labels.
    public init(options: [String], value: String = "") {
        self.init(options: .list(options), value: value)
    }

    /// Creates select configuration from a label to value map.
    public init(options: [String: String], value: String = "") {
        self.init(options: .map(options), value: value)
    }
}

/// A select dropdown control.
///
/// ```js
/// const select = new ValueSelect( { options: [ 'A', 'B' ], value: 'A' } );
/// ```
///
/// ```swift
/// let select = ValueSelect(options: ValueSelectConfiguration(options: ["A", "B"], value: "A"))
/// ```
@MainActor
public final class ValueSelect: Value {
    /// The original options.
    public let options: ValueSelectOptions
    /// The select element.
    public let select: InspectorElement

    /// Creates a select control.
    public init(options: ValueSelectConfiguration = ValueSelectConfiguration()) {
        self.options = options.options
        self.select = InspectorElement(tag: "select", className: "")
        super.init()
        switch options.options {
        case .list(let values):
            for value in values {
                let option = InspectorElement(tag: "option", className: "")
                option.value = value
                option.textContent = value
                select.appendChild(option)
                if value == options.value {
                    select.value = value
                }
            }
        case .map(let values):
            for key in values.keys.sorted() {
                let option = InspectorElement(tag: "option", className: "")
                option.value = key
                option.textContent = key
                select.appendChild(option)
                if values[key] == options.value {
                    select.value = key
                }
            }
        }
        domElement.appendChild(select)
        select.addEventListener("change") { [weak self] _ in
            self?.dispatchChange()
        }
    }

    /// Creates a select control with options.
    public convenience init(options: ValueSelectOptions = .list([]), value: String = "") {
        self.init(options: ValueSelectConfiguration(options: options, value: value))
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        if let value = val as? String {
            switch options {
            case .list:
                select.value = value
            case .map(let values):
                if let entry = values.first(where: { $0.value == value }) {
                    select.value = entry.key
                } else {
                    select.value = value
                }
            }
        }
        return super.setValue(val)
    }

    /// Sets the selected value.
    @discardableResult
    public func setValue(_ val: String) -> Self {
        setValue(val as Any?)
    }

    public override func getValue() -> Any? {
        let value: String? = getValue()
        return value
    }

    /// Returns the selected value.
    public func getValue() -> String? {
        switch options {
        case .list(let values):
            let index = select.children.firstIndex { $0.value == select.value } ?? -1
            guard index >= 0, index < values.count else { return nil }
            return values[index]
        case .map(let values):
            return values[select.value]
        }
    }
}

/// A color value representation.
public enum InspectorColorValue: Equatable, Sendable {
    /// A Three.js color value.
    case color(Color)
    /// An integer hex color.
    case hex(Int)
    /// A CSS color string.
    case string(String)

    /// Returns the six-digit CSS hex string.
    public var hexString: String {
        switch self {
        case .color(let color):
            return "#" + String(color.getHex(), radix: 16).leftPadded(to: 6, with: "0")
        case .hex(let value):
            return "#" + String(value, radix: 16).leftPadded(to: 6, with: "0")
        case .string(let value):
            if value.hasPrefix("#") { return value }
            return "#" + value
        }
    }

    /// Returns the integer hex value.
    public var hexInt: Int {
        let hex = hexString
        let trimmed = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        return Int(trimmed.prefix(6), radix: 16) ?? 0
    }
}

/// Options for a color control.
public struct ValueColorOptions: Equatable, Sendable {
    /// The initial color value.
    public var value: InspectorColorValue

    /// Creates color options.
    public init(value: InspectorColorValue = .string("#ffffff")) {
        self.value = value
    }

    /// Creates color options from a Color value.
    public init(value: Color) {
        self.value = .color(value)
    }

    /// Creates color options from an integer hex value.
    public init(value: Int) {
        self.value = .hex(value)
    }

    /// Creates color options from a CSS string.
    public init(value: String) {
        self.value = .string(value)
    }
}

/// A color picker control.
///
/// ```js
/// const color = new ValueColor( { value: '#ff0000' } );
/// ```
///
/// ```swift
/// let color = ValueColor(options: ValueColorOptions(value: "#ff0000"))
/// ```
@MainActor
public final class ValueColor: Value {
    /// The color input element.
    public let colorInput: InspectorElement
    /// The current color representation.
    public var colorValue: InspectorColorValue

    /// Creates a color control.
    public init(options: ValueColorOptions = ValueColorOptions()) {
        self.colorInput = InspectorElement(tag: "input", className: "")
        self.colorValue = options.value
        super.init()
        colorInput.setAttribute("type", "color")
        colorInput.value = options.value.hexString
        colorInput.addEventListener("input") { [weak self] _ in
            guard let self else { return }
            let hex = self.colorHexString(self.colorInput.value)
            let intValue = Int(hex.dropFirst().prefix(6), radix: 16) ?? 0
            if case .color(var color) = self.colorValue {
                _ = color.setHex(intValue)
                self.colorValue = .color(color)
            } else {
                self.colorValue = .string(self.colorInput.value)
            }
            self.dispatchChange()
        }
        domElement.appendChild(colorInput)
    }

    /// Creates a color control with a Color value.
    public convenience init(value: Color) {
        self.init(options: ValueColorOptions(value: value))
    }

    /// Creates a color control with an integer hex value.
    public convenience init(value: Int) {
        self.init(options: ValueColorOptions(value: value))
    }

    /// Creates a color control with a string value.
    public convenience init(value: String) {
        self.init(options: ValueColorOptions(value: value))
    }

    private func colorHexString(_ color: Any?) -> String {
        if let value = color as? InspectorColorValue {
            return value.hexString
        }
        if let value = color as? Color {
            return InspectorColorValue.color(value).hexString
        }
        if let value = color as? Int {
            return InspectorColorValue.hex(value).hexString
        }
        if let value = color as? Double {
            return InspectorColorValue.hex(Int(value)).hexString
        }
        if let value = color as? String {
            return value.hasPrefix("#") ? value : "#" + value
        }
        return "#ffffff"
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        let hex = colorHexString(val)
        colorInput.value = hex
        let intValue = Int(hex.dropFirst().prefix(6), radix: 16) ?? 0
        if case .color(var color) = colorValue {
            _ = color.setHex(intValue)
            colorValue = .color(color)
        } else if let value = val as? InspectorColorValue {
            colorValue = value
        } else if let value = val as? Color {
            colorValue = .color(value)
        } else if let value = val as? Int {
            colorValue = .hex(value)
        } else if let value = val as? Double {
            colorValue = .hex(Int(value))
        } else if let value = val as? String {
            colorValue = .string(value)
        }
        return super.setValue(val)
    }

    /// Sets the color from a Color value.
    @discardableResult
    public func setValue(_ val: Color) -> Self {
        setValue(val as Any?)
    }

    /// Sets the color from an integer hex value.
    @discardableResult
    public func setValue(_ val: Int) -> Self {
        setValue(val as Any?)
    }

    /// Sets the color from a CSS string.
    @discardableResult
    public func setValue(_ val: String) -> Self {
        setValue(val as Any?)
    }

    public override func getValue() -> Any? {
        let value: Int = getValue()
        return value
    }

    /// Returns the integer hex value.
    public func getValue() -> Int {
        colorValue.hexInt
    }

    /// Returns the color as a Three.js color value.
    public func getColor() -> Color {
        switch colorValue {
        case .color(let color):
            return color
        default:
            var color = Color()
            _ = color.setHex(colorValue.hexInt)
            return color
        }
    }
}
@ThreeMemberwiseInit

/// Options for a button control.
@MainActor
public struct ValueButtonOptions {
    /// The button text.
    @ThreeInit(default: "Button")
    public var text: String
    /// The click action.
    @ThreeInit(default: {})
    public var value: () -> Void
}

/// A button control.
///
/// ```js
/// const button = new ValueButton( { text: 'Reset', value: () => reset() } );
/// ```
///
/// ```swift
/// let button = ValueButton(options: ValueButtonOptions(text: "Reset") { reset() })
/// ```
@MainActor
public final class ValueButton: Value {
    /// The button element.
    public let button: InspectorElement
    /// The button action.
    public var action: () -> Void

    /// The button text.
    public var text: String {
        get { button.textContent ?? "" }
        set { button.textContent = newValue }
    }

    /// Creates a button control.
    public init(options: ValueButtonOptions = ValueButtonOptions()) {
        self.button = InspectorElement(tag: "button", className: "")
        self.action = options.value
        super.init()
        button.textContent = options.text
        domElement.appendChild(button)
        button.addEventListener("click") { [weak self] _ in
            self?.click()
        }
    }

    /// Creates a button control with text and an action.
    public convenience init(text: String = "Button", value: @escaping () -> Void = {}) {
        self.init(options: ValueButtonOptions(text: text, value: value))
    }

    /// Runs the button action.
    public func click() {
        action()
    }
}

/// Options for a string control.
@ThreeMemberwiseInit
public struct ValueStringOptions: Sendable, Equatable {
    /// The initial text value.
    @ThreeInit(default: "")
    public var value: String
}

/// A text input control.
///
/// ```js
/// const input = new ValueString( { value: 'name' } );
/// ```
///
/// ```swift
/// let input = ValueString(options: ValueStringOptions(value: "name"))
/// ```
@MainActor
public final class ValueString: Value {
    /// The text input element.
    public let input: InspectorElement

    /// Creates a string control.
    public init(options: ValueStringOptions = ValueStringOptions()) {
        self.input = InspectorElement(tag: "input", className: "")
        super.init()
        input.setAttribute("type", "text")
        input.value = options.value
        input.addEventListener("input") { [weak self] _ in
            self?.dispatchChange()
        }
        domElement.appendChild(input)
    }

    /// Creates a string control with an initial value.
    public convenience init(value: String) {
        self.init(options: ValueStringOptions(value: value))
    }

    @discardableResult
    public override func setValue(_ val: Any?) -> Self {
        if let value = val as? String {
            input.value = value
        }
        return super.setValue(val)
    }

    /// Sets the text value.
    @discardableResult
    public func setValue(_ val: String) -> Self {
        input.value = val
        return super.setValue(val)
    }

    public override func getValue() -> Any? {
        let value: String = getValue()
        return value
    }

    /// Returns the text value.
    public func getValue() -> String {
        input.value
    }
}

// MARK: - Profiler

/// Options for the profiler.
@ThreeMemberwiseInit
public struct ProfilerOptions: Sendable, Equatable {
    /// The content security policy nonce.
    @ThreeInit(default: nil)
    public var nonce: String?
}

/// A host object that provides a script nonce.
@MainActor
public protocol ProfilerInspectorHost: AnyObject {
    /// The content security policy nonce.
    var nonce: String? { get }
}

/// The saved position and size of a detached tab window.
@ThreeMemberwiseInit
public struct DetachedTabLayout: Sendable, Equatable {
    public var tabId: String
    @ThreeInit(default: 0)
    public var originalIndex: Int
    @ThreeInit(default: 0)
    public var left: CGFloat
    @ThreeInit(default: 0)
    public var top: CGFloat
    @ThreeInit(default: 500)
    public var width: CGFloat
    @ThreeInit(default: 400)
    public var height: CGFloat
}

/// An event from the profiler panel.
@ThreeMemberwiseInit
public struct ProfilerEvent: Sendable {
    /// The event type.
    public let type: String
    /// The panel position.
    @ThreeInit(default: nil)
    public let position: String?
    /// Whether the panel is vertical.
    @ThreeInit(default: nil)
    public let isVertical: Bool?
}

/// The profiler panel with tabs, resizing, detachment, and layout storage.
///
/// ```js
/// const profiler = new Profiler( inspector, { nonce } );
/// profiler.addTab( new Tab( 'Parameters' ) );
/// ```
///
/// ```swift
/// let profiler = Profiler(inspector: inspector, options: ProfilerOptions(nonce: nonce))
/// profiler.addTab(Tab("Parameters"))
/// ```
@MainActor
public final class Profiler {
    /// A detached tab window.
    @MainActor
    public final class DetachedWindow {
        /// The detached panel element.
        public let panel: InspectorElement
        /// The detached tab.
        public weak var tab: Tab?

        /// Creates a detached window.
        public init(panel: InspectorElement, tab: Tab?) {
            self.panel = panel
            self.tab = tab
        }
    }

    /// The owner of the profiler.
    public weak var inspector: AnyObject?
    /// The content security policy nonce.
    public let nonce: String?
    /// The registered tabs keyed by identifier.
    public var tabs: [String: Tab] = [:]
    /// The active tab identifier.
    public var activeTabId: String?
    /// Whether the panel is resizing.
    public var isResizing: Bool = false
    /// The saved height for the bottom position.
    public var lastHeightBottom: Double = 350
    /// The saved width for the right position.
    public var lastWidthRight: Double = 450
    /// The panel position: `bottom` or `right`.
    public var position: String = "bottom"
    /// The detached windows.
    public var detachedWindows: [DetachedWindow] = []
    /// The highest detached window z-index.
    public var maxZIndex: Int = 1002
    /// The next permanent tab order index.
    public var nextTabOriginalIndex: Int = 0
    /// The horizontal alignment of the toggle widget.
    public var horizontalAlign: String = "right"
    /// The vertical alignment of the toggle widget.
    public var verticalAlign: String = "top"
    /// The current viewport width.
    public var viewportWidth: Double = 1280
    /// The current viewport height.
    public var viewportHeight: Double = 720
    /// The current panel width.
    public private(set) var panelWidth: Double = 0
    /// The current panel height.
    public private(set) var panelHeight: Double = 350
    /// The pending detached tabs restored from storage.
    public var pendingDetachedTabs: [DetachedTabLayout]?
    /// Whether a saved layout is loading.
    public private(set) var isLoadingLayout: Bool = false
    /// The root element.
    public let domElement: InspectorElement
    /// The profiler toggle button.
    public let toggleButton: InspectorElement
    /// The mini panel element.
    public let miniPanel: InspectorElement
    /// The profiler panel element.
    public let panel: InspectorElement
    /// The profiler header element.
    public let header: InspectorElement
    /// The tab container element.
    public let tabsContainer: InspectorElement
    /// The header controls container.
    public let controls: InspectorElement
    /// The floating position button.
    public let floatingBtn: InspectorElement
    /// The maximize button.
    public let maximizeBtn: InspectorElement
    /// The hide button.
    public let hideBtn: InspectorElement
    /// The content wrapper element.
    public let contentWrapper: InspectorElement
    /// The builtin tab buttons container.
    public let builtinTabsContainer: InspectorElement
    /// The toggle button performance graph.
    public let toggleGraph: Graph
    private var tabOrder: [String] = []
    private var listeners: [String: [(UUID, (ProfilerEvent) -> Void)]] = [:]
    private let panelResizeState = PointerState()

    /// The panel width and height for the current state.
    public var isMaximized: Bool {
        panel.classList.contains("maximized")
    }

    /// Whether the device is a mobile device.
    public var isMobile: Bool {
        detectMobile()
    }

    /// Whether the viewport is small.
    public var isSmallScreen: Bool {
        viewportWidth <= 768
    }

    /// Creates a profiler.
    public init(inspector: AnyObject? = nil, options: ProfilerOptions = ProfilerOptions()) {
        self.inspector = inspector
        self.nonce = options.nonce ?? (inspector as? ProfilerInspectorHost)?.nonce
        self.domElement = InspectorElement(tag: "div", className: "three-inspector")
        self.toggleButton = InspectorElement(tag: "button", className: "profiler-toggle")
        self.miniPanel = InspectorElement(tag: "div", className: "profiler-mini-panel")
        self.panel = InspectorElement(tag: "div", className: "profiler-panel")
        self.header = InspectorElement(tag: "div", className: "profiler-header")
        self.tabsContainer = InspectorElement(tag: "div", className: "profiler-tabs")
        self.controls = InspectorElement(tag: "div", className: "profiler-controls")
        self.floatingBtn = InspectorElement(tag: "button", className: "floating-btn")
        self.maximizeBtn = InspectorElement(tag: "button", className: "maximize-btn")
        self.hideBtn = InspectorElement(tag: "button", className: "hide-panel-btn")
        self.contentWrapper = InspectorElement(tag: "div", className: "profiler-content-wrapper")
        self.builtinTabsContainer = InspectorElement(tag: "span", className: "builtin-tabs-container")
        self.toggleGraph = Graph(maxPoints: 80)
        setupShell()
        setupResizing()
        Style.initialize(container: domElement, nonce: nonce)
        updateWidgetPosition()
        setupWindowResizeListener()
        setupOrientationListener()
        checkHeaderScroll()
    }

    // MARK: Events

    /// Adds a profiler event listener and returns its token.
    @discardableResult
    public func addEventListener(_ type: String, _ handler: @escaping (ProfilerEvent) -> Void) -> UUID {
        let token = UUID()
        listeners[type, default: []].append((token, handler))
        return token
    }

    /// Removes a profiler event listener by token.
    public func removeEventListener(_ type: String, _ token: UUID) {
        listeners[type]?.removeAll { $0.0 == token }
    }

    private func dispatch(_ event: ProfilerEvent) {
        for (_, handler) in listeners[event.type] ?? [] {
            handler(event)
        }
    }

    private func notifyResize() {
        dispatch(ProfilerEvent(type: "resize"))
    }

    // MARK: Layout queries

    /// Returns the visible panel size. The size is zero when the panel is hidden or has no tabs.
    public func getSize() -> CGSize {
        if !panel.classList.contains("visible") || panel.classList.contains("no-tabs") {
            return .zero
        }
        if position == "right" {
            return CGSize(width: panelWidth, height: 0)
        }
        return CGSize(width: 0, height: panelHeight)
    }

    /// Detects a mobile device.
    public func detectMobile() -> Bool {
        #if os(iOS)
            return true
        #else
            return false
        #endif
    }

    /// Applies the current viewport constraints.
    public func updateViewport(width: Double, height: Double) {
        viewportWidth = width
        viewportHeight = height
        handleOrientationChange()
        setupWindowResizeListener()
    }

    /// Handles an orientation change on mobile devices.
    public func handleOrientationChange() {
        guard isMobile else { return }
        let isLandscape = viewportWidth > viewportHeight
        let targetPosition = isLandscape ? "right" : "bottom"
        if position != targetPosition {
            setPosition(targetPosition)
        }
    }

    /// Registers the initial orientation state.
    public func setupOrientationListener() {
        handleOrientationChange()
    }

    /// Applies small-screen and mobile state after a viewport change.
    public func setupWindowResizeListener() {
        if isSmallScreen {
            floatingBtn.isHidden = true
            panel.classList.add("hide-position-toggle")
        } else {
            floatingBtn.isHidden = false
            panel.classList.remove("hide-position-toggle")
        }
        if isMobile {
            panel.classList.add("is-mobile")
        } else {
            panel.classList.remove("is-mobile")
        }
        constrainDetachedWindows()
        constrainMainPanel()
        checkHeaderScroll()
        notifyLayoutChange()
    }

    /// Constrains a detached window panel to the viewport bounds.
    public func constrainWindowToBounds(_ windowPanel: InspectorElement) {
        let windowWidth = viewportWidth
        let windowHeight = viewportHeight
        let width = parsePixelValue(windowPanel.style.width) ?? 500
        let height = parsePixelValue(windowPanel.style.height) ?? 400
        var left = parsePixelValue(windowPanel.style.left) ?? 0
        var top = parsePixelValue(windowPanel.style.top) ?? 0
        let halfWidth = width / 2
        let halfHeight = height / 2
        if left + width > windowWidth + halfWidth {
            left = windowWidth + halfWidth - width
        }
        if left < -halfWidth {
            left = -halfWidth
        }
        if top + height > windowHeight + halfHeight {
            top = windowHeight + halfHeight - height
        }
        if top < -halfHeight {
            top = -halfHeight
        }
        windowPanel.style.left = "\(formatNumber(left))px"
        windowPanel.style.top = "\(formatNumber(top))px"
    }

    private func constrainDetachedWindows() {
        for window in detachedWindows {
            constrainWindowToBounds(window.panel)
        }
    }

    private func constrainMainPanel() {
        if panel.classList.contains("maximized") { return }
        if position == "bottom" {
            let currentHeight = panelHeight
            let maxHeight = viewportHeight - 50
            if currentHeight > maxHeight {
                panel.style.height = "\(formatNumber(maxHeight))px"
                lastHeightBottom = maxHeight
            }
        } else if position == "right" {
            let currentWidth = panelWidth
            let maxWidth = viewportWidth - 50
            if currentWidth > maxWidth {
                panel.style.width = "\(formatNumber(maxWidth))px"
                lastWidthRight = maxWidth
            }
        }
        syncPanelDimensions()
    }

    // MARK: Shell

    /// Creates the panel shell elements.
    public func setupShell() {
        domElement.classList.add("three-inspector")
        toggleButton.classList.add("profiler-toggle")
        let fpsCounter = InspectorElement(tag: "span", className: "fps-counter")
        fpsCounter.textContent = "-"
        let fpsLabel = InspectorElement(tag: "span", className: "fps-label")
        fpsLabel.textContent = "FPS"
        let toggleText = InspectorElement(tag: "span", className: "toggle-text")
        toggleText.appendChild(fpsCounter)
        toggleText.appendChild(fpsLabel)
        let toggleIcon = InspectorElement(tag: "span", className: "toggle-icon")
        toggleButton.appendChild(builtinTabsContainer)
        toggleButton.appendChild(toggleText)
        toggleButton.appendChild(toggleIcon)
        toggleButton.addEventListener("click") { [weak self] _ in
            self?.togglePanel()
        }
        miniPanel.classList.add("profiler-mini-panel")
        panel.classList.add("profiler-panel")
        header.className = "profiler-header"
        tabsContainer.className = "profiler-tabs"
        controls.className = "profiler-controls"
        floatingBtn.classList.add("floating-btn")
        floatingBtn.title = "Switch to Right Side"
        floatingBtn.addEventListener("click") { [weak self] _ in
            self?.togglePosition()
        }
        maximizeBtn.classList.add("maximize-btn")
        maximizeBtn.addEventListener("click") { [weak self] _ in
            self?.toggleMaximize()
        }
        hideBtn.classList.add("hide-panel-btn")
        hideBtn.textContent = "-"
        hideBtn.addEventListener("click") { [weak self] _ in
            self?.togglePanel()
        }
        if isSmallScreen {
            floatingBtn.isHidden = true
            panel.classList.add("hide-position-toggle")
        }
        if isMobile {
            panel.classList.add("is-mobile")
        }
        controls.appendChild(floatingBtn)
        controls.appendChild(maximizeBtn)
        controls.appendChild(hideBtn)
        header.appendChild(tabsContainer)
        header.appendChild(controls)
        let resizer = InspectorElement(tag: "div", className: "panel-resizer")
        panel.appendChild(resizer)
        panel.appendChild(header)
        panel.appendChild(contentWrapper)
        domElement.appendChild(toggleButton)
        domElement.appendChild(miniPanel)
        domElement.appendChild(panel)
        panel.classList.add("position-\(position)")
        if position == "right" {
            toggleButton.classList.add("position-right")
            miniPanel.classList.add("position-right")
        }
        toggleGraph.addLine(id: "fps", color: "#4c4c6bff")
        toggleGraph.domElement.className = "profiler-toggle-graph"
        toggleButton.appendChild(toggleGraph.domElement)
    }

    /// Sets up the panel resize handle.
    public func setupResizing() {
        guard let resizer = panel.querySelector(".panel-resizer") else { return }
        let state = panelResizeState
        resizer.addEventListener("pointerdown") { [weak self, weak resizer] event in
            guard let self, let resizer else { return }
            self.isResizing = true
            self.panel.classList.add("resizing")
            state.startX = event.clientX
            state.startY = event.clientY
            state.startHeight = self.panelHeight
            state.startWidth = self.panelWidth
            state.moveToken = resizer.addEventListener("pointermove") { [weak self] moveEvent in
                self?.movePanelResize(moveEvent)
            }
            state.upToken = resizer.addEventListener("pointerup") { [weak self] _ in
                self?.finishPanelResize(resizer: resizer)
            }
            state.cancelToken = resizer.addEventListener("pointercancel") { [weak self] _ in
                self?.finishPanelResize(resizer: resizer)
            }
        }
    }

    private func movePanelResize(_ event: InspectorEvent) {
        guard isResizing else { return }
        event.preventDefault()
        let state = panelResizeState
        if position == "bottom" {
            let newHeight = state.startHeight - (event.clientY - state.startY)
            if newHeight > 100 && newHeight < viewportHeight - 50 {
                panel.style.height = "\(formatNumber(newHeight))px"
                panelHeight = newHeight
            }
        } else if position == "right" {
            let newWidth = state.startWidth - (event.clientX - state.startX)
            if newWidth > 200 && newWidth < viewportWidth - 50 {
                panel.style.width = "\(formatNumber(newWidth))px"
                lastWidthRight = newWidth
                syncPanelDimensions()
            }
        }
        notifyResize()
        checkHeaderScroll()
    }

    private func finishPanelResize(resizer: InspectorElement) {
        isResizing = false
        panel.classList.remove("resizing")
        if let token = panelResizeState.moveToken {
            resizer.removeEventListener("pointermove", token)
        }
        if let token = panelResizeState.upToken {
            resizer.removeEventListener("pointerup", token)
        }
        if let token = panelResizeState.cancelToken {
            resizer.removeEventListener("pointercancel", token)
        }
        panelResizeState.moveToken = nil
        panelResizeState.upToken = nil
        panelResizeState.cancelToken = nil
        if !isMaximized {
            if position == "bottom" {
                lastHeightBottom = panelHeight
            } else if position == "right" {
                lastWidthRight = panelWidth
            }
            saveLayout()
        }
    }

    // MARK: Panel state

    /// Toggles the maximized panel state.
    public func toggleMaximize() {
        if isMaximized {
            panel.classList.remove("maximized")
            domElement.classList.remove("maximized")
            if position == "bottom" {
                panel.style.height = "\(formatNumber(lastHeightBottom))px"
                panel.style.width = "100%"
            } else if position == "right" {
                panel.style.height = "100%"
                panel.style.width = "\(formatNumber(lastWidthRight))px"
            }
        } else {
            if position == "bottom" {
                lastHeightBottom = panelHeight
            } else if position == "right" {
                lastWidthRight = panelWidth
            }
            panel.classList.add("maximized")
            domElement.classList.add("maximized")
            panel.style.height = "100%"
            panel.style.width = "100%"
        }
        syncPanelDimensions()
        updateWidgetPosition()
        notifyResize()
    }

    /// Hides the mini panel.
    public func hide() {
        miniPanel.classList.remove("visible")
        for content in miniPanel.querySelectorAll(".mini-panel-content") {
            content.isHidden = true
        }
        for button in builtinTabsContainer.querySelectorAll(".builtin-tab-btn") {
            button.classList.remove("active")
        }
    }

    /// Shows a builtin tab in the mini panel.
    public func show(_ tab: Tab) {
        hide()
        tab.builtinButton?.classList.add("active")
        if let miniContent = tab.miniContent {
            if miniContent.firstChild == nil {
                while let first = tab.content.firstChild {
                    tab.content.removeChild(first)
                    miniContent.appendChild(first)
                }
            }
            miniContent.isHidden = false
        }
        miniPanel.classList.add("visible")
    }

    /// Adds a tab to the profiler.
    public func addTab(_ tab: Tab) {
        tabs[tab.id] = tab
        tab.originalIndex = nextTabOriginalIndex
        nextTabOriginalIndex += 1
        if !tab.allowDetach {
            tab.button.classList.add("no-detach")
        }
        tab.onVisibilityChange = { [weak self] in
            self?.updatePanelSize()
        }
        setupTabDragAndDrop(tab)
        if !tab.builtin {
            tabsContainer.appendChild(tab.button)
        }
        contentWrapper.appendChild(tab.content)
        if !tab.isVisible {
            tab.button.isHidden = true
            tab.content.isHidden = true
        }
        if tab.builtin {
            addBuiltinTab(tab)
        }
        tab.profiler = self
        if !tabOrder.contains(tab.id) {
            tabOrder.append(tab.id)
        }
        updatePanelSize()
        if let activeTabId, tab.id == activeTabId {
            setActiveTab(tab.id)
        }
    }

    /// Adds the builtin button and mini content for a builtin tab.
    public func addBuiltinTab(_ tab: Tab) {
        let builtinButton = InspectorElement(tag: "button", className: "builtin-tab-btn")
        if let icon = tab.icon, !icon.isEmpty {
            builtinButton.innerHTML = icon
        } else {
            let first = (tab.button.textContent ?? "").prefix(1).uppercased()
            builtinButton.textContent = first
        }
        builtinButton.title = tab.button.textContent
        let miniContent = InspectorElement(tag: "div", className: "mini-panel-content")
        miniContent.isHidden = true
        tab.builtinButton = builtinButton
        tab.miniContent = miniContent
        miniPanel.appendChild(miniContent)
        builtinButton.addEventListener("click") { [weak self, weak tab] event in
            event.stopPropagation()
            guard let self, let tab else { return }
            let isCurrentlyActive = !miniContent.isHidden && !miniContent.children.isEmpty
            if isCurrentlyActive {
                self.hide()
            } else {
                self.show(tab)
            }
        }
        builtinTabsContainer.appendChild(builtinButton)
        tab.builtinButton = builtinButton
        tab.miniContent = miniContent
        if !tab.isVisible {
            builtinButton.isHidden = true
            miniContent.isHidden = true
            let hasVisibleBuiltinButtons = builtinTabsContainer.children.contains { button in
                button.classList.contains("builtin-tab-btn") && !button.isHidden
            }
            if !hasVisibleBuiltinButtons {
                builtinTabsContainer.isHidden = true
            }
        }
    }

    /// Removes a tab from the profiler.
    public func removeTab(_ tab: Tab?) {
        guard let tab, tabs[tab.id] != nil else { return }
        tabs.removeValue(forKey: tab.id)
        tabOrder.removeAll { $0 == tab.id }
        if tab.isDetached, let detachedWindow = tab.detachedWindow {
            detachedWindow.panel.remove()
            detachedWindows.removeAll { $0 === detachedWindow }
        }
        if !tab.builtin {
            tab.button.remove()
        } else {
            tab.builtinButton?.remove()
            tab.miniContent?.remove()
            let hasVisibleBuiltinButtons = builtinTabsContainer.children.contains { button in
                button.classList.contains("builtin-tab-btn") && !button.isHidden
            }
            if !hasVisibleBuiltinButtons {
                builtinTabsContainer.isHidden = true
            }
        }
        tab.content.remove()
        if activeTabId == tab.id {
            activeTabId = nil
            let remainingTabs = tabOrder.compactMap { tabs[$0] }.filter { !$0.isDetached && $0.isVisible }
            if let first = remainingTabs.first {
                setActiveTab(first.id)
            } else {
                updatePanelSize()
            }
        } else {
            updatePanelSize()
        }
        tab.onVisibilityChange = nil
        tab.profiler = nil
    }

    /// Updates the panel size for the visible tab state.
    public func updatePanelSize() {
        let hasVisibleTabs = tabs.values.contains { !$0.isDetached && $0.isVisible }
        if !hasVisibleTabs {
            panel.classList.add("no-tabs")
            if panel.classList.contains("maximized") {
                panel.classList.remove("maximized")
                domElement.classList.remove("maximized")
            }
            if position == "bottom" {
                panel.style.height = "32px"
            } else if position == "right" {
                panel.style.width = "45px"
            }
        } else {
            panel.classList.remove("no-tabs")
            if !tabs.isEmpty {
                if position == "bottom" {
                    let currentHeight = parsePixelValue(panel.style.height)
                    if currentHeight == 32 || currentHeight == 38 {
                        panel.style.height = "\(formatNumber(lastHeightBottom))px"
                    }
                } else if position == "right" {
                    let currentWidth = parsePixelValue(panel.style.width)
                    if currentWidth == 45 {
                        panel.style.width = "\(formatNumber(lastWidthRight))px"
                    }
                }
            }
        }
        syncPanelDimensions()
        notifyResize()
        checkHeaderScroll()
    }

    private func syncPanelDimensions() {
        let maximized = panel.classList.contains("maximized")
        if maximized {
            panelWidth = viewportWidth
            panelHeight = viewportHeight
        } else if position == "right" {
            panelWidth = lastWidthRight
            panelHeight = viewportHeight
        } else {
            panelWidth = viewportWidth
            panelHeight = lastHeightBottom
        }
        if panel.classList.contains("no-tabs") && !maximized {
            if position == "right" {
                panelWidth = 45
            } else {
                panelHeight = 32
            }
        }
    }

    /// Updates the horizontal header scroll state.
    public func checkHeaderScroll() {
        let availableWidth = max(0, panelWidth - (floatingBtn.isHidden ? 80 : 120))
        let scrollWidth = Double(tabsContainer.children.count) * 120
        let hasScroll = scrollWidth > availableWidth + 1
        panel.classList.toggle("has-horizontal-scroll", hasScroll)
    }

    // MARK: Drag and detach

    /// Sets up tab click and drag behavior.
    public func setupTabDragAndDrop(_ tab: Tab) {
        let state = PointerState()
        tab.button.addEventListener("click") { [weak self, weak tab] _ in
            guard let self, let tab, !state.isDragging else { return }
            self.setActiveTab(tab.id)
        }
        if !tab.allowDetach {
            tab.button.style.cursor = "default"
            return
        }
        let threshold = 10.0
        tab.button.addEventListener("pointerdown") { [weak self] event in
            guard let self else { return }
            if self.isMobile && event.pointerType != "mouse" { return }
            state.startX = event.clientX
            state.startY = event.clientY
            state.isDragging = false
            state.hasMoved = false
        }
        tab.button.addEventListener("pointermove") { [weak self, weak tab] event in
            guard let self, let tab else { return }
            let deltaX = abs(event.clientX - state.startX)
            let deltaY = abs(event.clientY - state.startY)
            if !state.isDragging && (deltaX > threshold || deltaY > threshold) {
                state.isDragging = true
                tab.button.style.cursor = "grabbing"
                tab.button.style.opacity = "0.5"
                tab.button.style.transform = "scale(1.05)"
                let preview = self.createPreviewWindow(tab: tab, x: event.clientX, y: event.clientY)
                preview.style.opacity = "0.8"
                state.previewWindow = preview
            }
            if state.isDragging, let previewWindow = state.previewWindow {
                state.hasMoved = true
                event.preventDefault()
                previewWindow.style.left = "\(formatNumber(event.clientX - 200))px"
                previewWindow.style.top = "\(formatNumber(event.clientY - 20))px"
            }
        }
        tab.button.addEventListener("pointerup") { [weak self, weak tab] event in
            guard let self, let tab else { return }
            self.finishTabDrag(tab: tab, state: state, event: event)
        }
        tab.button.addEventListener("pointercancel") { [weak self, weak tab] event in
            guard let self, let tab else { return }
            self.finishTabDrag(tab: tab, state: state, event: event)
        }
        tab.button.style.cursor = "grab"
    }

    private func finishTabDrag(tab: Tab, state: PointerState, event: InspectorEvent) {
        if state.isDragging, state.hasMoved, let previewWindow = state.previewWindow {
            let finalX = (parsePixelValue(previewWindow.style.left) ?? 0) + 200
            let finalY = (parsePixelValue(previewWindow.style.top) ?? 0) + 20
            previewWindow.remove()
            detachTab(tab, x: finalX, y: finalY)
        } else if !state.hasMoved {
            setActiveTab(tab.id)
            state.previewWindow?.remove()
        } else {
            state.previewWindow?.remove()
        }
        tab.button.style.opacity = ""
        tab.button.style.transform = ""
        tab.button.style.cursor = ""
        state.isDragging = false
        state.hasMoved = false
        state.previewWindow = nil
        _ = event
    }

    /// Creates a preview window during tab dragging.
    public func createPreviewWindow(tab: Tab, x: Double, y: Double) -> InspectorElement {
        let windowPanel = InspectorElement(tag: "div", className: "detached-tab-panel")
        windowPanel.style.left = "\(formatNumber(x - 200))px"
        windowPanel.style.top = "\(formatNumber(y - 20))px"
        windowPanel.style.pointerEvents = "none"
        maxZIndex += 1
        windowPanel.style["z-index"] = String(maxZIndex)
        let windowHeader = InspectorElement(tag: "div", className: "detached-tab-header")
        let title = InspectorElement(tag: "span")
        title.textContent = (tab.button.textContent ?? "").replacingOccurrences(of: "⇱", with: "").trimmingCharacters(
            in: .whitespaces
        )
        windowHeader.appendChild(title)
        let headerControls = InspectorElement(tag: "div", className: "detached-header-controls")
        let reattachBtn = InspectorElement(tag: "button", className: "detached-reattach-btn")
        reattachBtn.innerHTML = "↩"
        headerControls.appendChild(reattachBtn)
        windowHeader.appendChild(headerControls)
        let windowContent = InspectorElement(tag: "div", className: "detached-tab-content")
        let resizer = InspectorElement(tag: "div", className: "detached-tab-resizer")
        windowPanel.appendChild(resizer)
        windowPanel.appendChild(windowHeader)
        windowPanel.appendChild(windowContent)
        domElement.appendChild(windowPanel)
        return windowPanel
    }

    /// Detaches a tab into a floating window.
    public func detachTab(_ tab: Tab, x: Double, y: Double) {
        if tab.isDetached { return }
        if !tab.allowDetach { return }
        let allButtons = tabsContainer.children
        let tabIdsInOrder = allButtons.compactMap { button in
            tabOrder.first { tabs[$0]?.button === button }
        }
        let currentIndex = tabIdsInOrder.firstIndex(of: tab.id) ?? 0
        var newActiveTab: String?
        if activeTabId == tab.id {
            tab.setActive(false)
            let remainingTabs = tabIdsInOrder.filter { id in
                id != tab.id && tabs[id]?.isDetached == false && tabs[id]?.isVisible == true
            }
            if !remainingTabs.isEmpty {
                if currentIndex > 0 {
                    for index in stride(from: currentIndex - 1, through: 0, by: -1)
                    where remainingTabs.contains(tabIdsInOrder[index]) {
                        newActiveTab = tabIdsInOrder[index]
                        break
                    }
                }
                if newActiveTab == nil {
                    for index in (currentIndex + 1)..<tabIdsInOrder.count
                    where remainingTabs.contains(tabIdsInOrder[index]) {
                        newActiveTab = tabIdsInOrder[index]
                        break
                    }
                }
                if newActiveTab == nil {
                    newActiveTab = remainingTabs.first
                }
            }
        }
        tab.button.remove()
        tab.content.remove()
        let detachedWindow = createDetachedWindow(tab: tab, x: x, y: y)
        detachedWindows.append(detachedWindow)
        tab.isDetached = true
        tab.detachedWindow = detachedWindow
        if let newActiveTab {
            setActiveTab(newActiveTab)
        } else if activeTabId == tab.id {
            activeTabId = nil
        }
        updatePanelSize()
        saveLayout()
    }

    /// Creates a detached window for a tab.
    public func createDetachedWindow(tab: Tab, x: Double, y: Double) -> DetachedWindow {
        let estimatedWidth = 400.0
        let estimatedHeight = 300.0
        var constrainedX = x - 200
        var constrainedY = y - 20
        if constrainedX + estimatedWidth > viewportWidth {
            constrainedX = viewportWidth - estimatedWidth
        }
        if constrainedX < 0 { constrainedX = 0 }
        if constrainedY + estimatedHeight > viewportHeight {
            constrainedY = viewportHeight - estimatedHeight
        }
        if constrainedY < 0 { constrainedY = 0 }
        let windowPanel = InspectorElement(tag: "div", className: "detached-tab-panel")
        windowPanel.style.left = "\(formatNumber(constrainedX))px"
        windowPanel.style.top = "\(formatNumber(constrainedY))px"
        windowPanel.style.width = "500px"
        windowPanel.style.height = "400px"
        if !tab.isVisible {
            windowPanel.isHidden = true
        }
        let windowHeader = InspectorElement(tag: "div", className: "detached-tab-header")
        let title = InspectorElement(tag: "span")
        title.textContent = (tab.button.textContent ?? "").replacingOccurrences(of: "⇱", with: "").trimmingCharacters(
            in: .whitespaces
        )
        windowHeader.appendChild(title)
        let headerControls = InspectorElement(tag: "div", className: "detached-header-controls")
        let reattachBtn = InspectorElement(tag: "button", className: "detached-reattach-btn")
        reattachBtn.innerHTML = "↩"
        reattachBtn.title = "Reattach to main panel"
        reattachBtn.addEventListener("click") { [weak self, weak tab] _ in
            guard let tab else { return }
            self?.reattachTab(tab)
        }
        headerControls.appendChild(reattachBtn)
        windowHeader.appendChild(headerControls)
        let windowContent = InspectorElement(tag: "div", className: "detached-tab-content")
        windowContent.appendChild(tab.content)
        tab.content.isHidden = false
        tab.content.classList.add("active")
        let resizerTop = InspectorElement(tag: "div", className: "detached-tab-resizer-top")
        let resizerRight = InspectorElement(tag: "div", className: "detached-tab-resizer-right")
        let resizerBottom = InspectorElement(tag: "div", className: "detached-tab-resizer-bottom")
        let resizerLeft = InspectorElement(tag: "div", className: "detached-tab-resizer-left")
        let resizerCorner = InspectorElement(tag: "div", className: "detached-tab-resizer")
        windowPanel.appendChild(resizerTop)
        windowPanel.appendChild(resizerRight)
        windowPanel.appendChild(resizerBottom)
        windowPanel.appendChild(resizerLeft)
        windowPanel.appendChild(resizerCorner)
        windowPanel.appendChild(windowHeader)
        windowPanel.appendChild(windowContent)
        domElement.appendChild(windowPanel)
        setupDetachedWindowDrag(windowPanel: windowPanel, header: windowHeader, tab: tab)
        setupDetachedWindowResize(
            windowPanel: windowPanel,
            resizerTop: resizerTop,
            resizerRight: resizerRight,
            resizerBottom: resizerBottom,
            resizerLeft: resizerLeft,
            resizerCorner: resizerCorner,
        )
        windowPanel.style["z-index"] = String(maxZIndex)
        return DetachedWindow(panel: windowPanel, tab: tab)
    }

    /// Brings a detached window to the front.
    public func bringWindowToFront(_ windowPanel: InspectorElement) {
        maxZIndex += 1
        windowPanel.style["z-index"] = String(maxZIndex)
    }

    /// Sets up detached window dragging.
    public func setupDetachedWindowDrag(windowPanel: InspectorElement, header: InspectorElement, tab: Tab) {
        let state = PointerState()
        windowPanel.addEventListener("pointerdown") { [weak self, weak windowPanel] _ in
            if let windowPanel { self?.bringWindowToFront(windowPanel) }
        }
        header.addEventListener("pointerdown") { [weak self, weak windowPanel] event in
            guard let self, let windowPanel else { return }
            if event.target?.classList.contains("detached-reattach-btn") == true { return }
            self.bringWindowToFront(windowPanel)
            state.isDragging = true
            header.style.cursor = "grabbing"
            state.startX = event.clientX
            state.startY = event.clientY
            state.startLeft = parsePixelValue(windowPanel.style.left) ?? 0
            state.startTop = parsePixelValue(windowPanel.style.top) ?? 0
        }
        header.addEventListener("pointermove") { [weak self, weak windowPanel] event in
            guard let self, let windowPanel else { return }
            if !state.isDragging { return }
            event.preventDefault()
            let panelWidth = parsePixelValue(windowPanel.style.width) ?? 500
            let panelHeight = parsePixelValue(windowPanel.style.height) ?? 400
            var newLeft = state.startLeft + (event.clientX - state.startX)
            var newTop = state.startTop + (event.clientY - state.startY)
            let halfWidth = panelWidth / 2
            let halfHeight = panelHeight / 2
            if newLeft + panelWidth > self.viewportWidth + halfWidth {
                newLeft = self.viewportWidth + halfWidth - panelWidth
            }
            if newLeft < -halfWidth { newLeft = -halfWidth }
            if newTop + panelHeight > self.viewportHeight + halfHeight {
                newTop = self.viewportHeight + halfHeight - panelHeight
            }
            if newTop < -halfHeight { newTop = -halfHeight }
            windowPanel.style.left = "\(formatNumber(newLeft))px"
            windowPanel.style.top = "\(formatNumber(newTop))px"
            if self.panelFrameContains(x: event.clientX, y: event.clientY) {
                windowPanel.style.opacity = "0.5"
                self.panel.style.outline = "2px solid var(--accent-color)"
            } else {
                windowPanel.style.opacity = ""
                self.panel.style.outline = ""
            }
        }
        header.addEventListener("pointerup") { [weak self, weak windowPanel, weak tab] event in
            guard let self, let windowPanel else { return }
            if !state.isDragging { return }
            state.isDragging = false
            header.style.cursor = ""
            windowPanel.style.opacity = ""
            self.panel.style.outline = ""
            if self.panelFrameContains(x: event.clientX, y: event.clientY), let tab {
                self.reattachTab(tab)
            } else {
                self.saveLayout()
            }
        }
        header.addEventListener("pointercancel") { [weak self, weak windowPanel] _ in
            guard let self, let windowPanel else { return }
            state.isDragging = false
            header.style.cursor = ""
            windowPanel.style.opacity = ""
            self.panel.style.outline = ""
            self.saveLayout()
        }
        header.style.cursor = "grab"
    }

    /// Sets up detached window resizing.
    public func setupDetachedWindowResize(
        windowPanel: InspectorElement,
        resizerTop: InspectorElement,
        resizerRight: InspectorElement,
        resizerBottom: InspectorElement,
        resizerLeft: InspectorElement,
        resizerCorner: InspectorElement,
    ) {
        configureResizer(resizerTop, direction: "top", windowPanel: windowPanel)
        configureResizer(resizerRight, direction: "right", windowPanel: windowPanel)
        configureResizer(resizerBottom, direction: "bottom", windowPanel: windowPanel)
        configureResizer(resizerLeft, direction: "left", windowPanel: windowPanel)
        configureResizer(resizerCorner, direction: "corner", windowPanel: windowPanel)
    }

    private func configureResizer(_ resizer: InspectorElement, direction: String, windowPanel: InspectorElement) {
        let minWidth = 250.0
        let minHeight = 150.0
        let state = PointerState()
        resizer.addEventListener("pointerdown") { [weak self, weak windowPanel] event in
            guard let self, let windowPanel else { return }
            event.preventDefault()
            event.stopPropagation()
            state.isDragging = true
            self.bringWindowToFront(windowPanel)
            state.startX = event.clientX
            state.startY = event.clientY
            state.startWidth = parsePixelValue(windowPanel.style.width) ?? 500
            state.startHeight = parsePixelValue(windowPanel.style.height) ?? 400
            state.startLeft = parsePixelValue(windowPanel.style.left) ?? 0
            state.startTop = parsePixelValue(windowPanel.style.top) ?? 0
            state.moveToken = resizer.addEventListener("pointermove") { [weak self, weak windowPanel] move in
                guard let self, let windowPanel else { return }
                if !state.isDragging { return }
                move.preventDefault()
                let deltaX = move.clientX - state.startX
                let deltaY = move.clientY - state.startY
                if direction == "right" || direction == "corner" {
                    let newWidth = state.startWidth + deltaX
                    let maxWidth = self.viewportWidth - state.startLeft
                    if newWidth >= minWidth && newWidth <= maxWidth {
                        windowPanel.style.width = "\(formatNumber(newWidth))px"
                    }
                }
                if direction == "bottom" || direction == "corner" {
                    let newHeight = state.startHeight + deltaY
                    let maxHeight = self.viewportHeight - state.startTop
                    if newHeight >= minHeight && newHeight <= maxHeight {
                        windowPanel.style.height = "\(formatNumber(newHeight))px"
                    }
                }
                if direction == "left" {
                    let newWidth = state.startWidth - deltaX
                    let maxLeft = state.startLeft + state.startWidth - minWidth
                    if newWidth >= minWidth {
                        let newLeft = state.startLeft + deltaX
                        if newLeft >= 0 && newLeft <= maxLeft {
                            windowPanel.style.width = "\(formatNumber(newWidth))px"
                            windowPanel.style.left = "\(formatNumber(newLeft))px"
                        }
                    }
                }
                if direction == "top" {
                    let newHeight = state.startHeight - deltaY
                    let maxTop = state.startTop + state.startHeight - minHeight
                    if newHeight >= minHeight {
                        let newTop = state.startTop + deltaY
                        if newTop >= 0 && newTop <= maxTop {
                            windowPanel.style.height = "\(formatNumber(newHeight))px"
                            windowPanel.style.top = "\(formatNumber(newTop))px"
                        }
                    }
                }
                self.notifyResize()
            }
            state.upToken = resizer.addEventListener("pointerup") { [weak self] _ in
                self?.finishDetachedResize(resizer: resizer, state: state)
            }
            state.cancelToken = resizer.addEventListener("pointercancel") { [weak self] _ in
                self?.finishDetachedResize(resizer: resizer, state: state)
            }
        }
    }

    private func finishDetachedResize(resizer: InspectorElement, state: PointerState) {
        state.isDragging = false
        if let token = state.moveToken {
            resizer.removeEventListener("pointermove", token)
        }
        if let token = state.upToken {
            resizer.removeEventListener("pointerup", token)
        }
        if let token = state.cancelToken {
            resizer.removeEventListener("pointercancel", token)
        }
        state.moveToken = nil
        state.upToken = nil
        state.cancelToken = nil
        saveLayout()
    }

    /// Reattaches a detached tab to the panel.
    public func reattachTab(_ tab: Tab) {
        if !tab.isDetached { return }
        if let detachedWindow = tab.detachedWindow {
            detachedWindows.removeAll { $0 === detachedWindow }
            detachedWindow.panel.remove()
            tab.detachedWindow = nil
        }
        tab.isDetached = false
        let allTabsSorted = tabs.values
            .filter { $0.originalIndex != nil && $0.isVisible }
            .sorted { ($0.originalIndex ?? 0) < ($1.originalIndex ?? 0) }
        let currentButtons = tabsContainer.children
        var insertIndex = 0
        for t in allTabsSorted {
            if t.id == tab.id { break }
            if !t.isDetached && !t.builtin {
                insertIndex += 1
            }
        }
        if insertIndex >= currentButtons.count || currentButtons.isEmpty {
            tabsContainer.appendChild(tab.button)
        } else {
            tabsContainer.insertBefore(tab.button, currentButtons[insertIndex])
        }
        contentWrapper.appendChild(tab.content)
        setActiveTab(tab.id)
        updatePanelSize()
        saveLayout()
    }

    /// Activates a tab by identifier.
    public func setActiveTab(_ id: String) {
        if let activeTabId, let tab = tabs[activeTabId], !tab.isDetached {
            tab.setActive(false)
        }
        activeTabId = id
        if let tab = tabs[id] {
            if !tab.isVisible {
                tab.show()
            }
            tab.setActive(true)
        }
        saveLayout()
        checkHeaderScroll()
    }

    /// Toggles the panel open state.
    public func togglePanel() {
        panel.classList.toggle("visible")
        toggleButton.classList.toggle("panel-open")
        miniPanel.classList.toggle("panel-open")
        if panel.classList.contains("visible"), let activeTabId, let tab = tabs[activeTabId] {
            tab.setActive(true)
        }
        updateWidgetPosition()
        notifyResize()
        saveLayout()
    }

    /// Toggles the panel position between bottom and right.
    public func togglePosition() {
        let newPosition = position == "bottom" ? "right" : "bottom"
        setPosition(newPosition)
    }

    /// Moves the panel to a position.
    public func setPosition(_ targetPosition: String) {
        if position == targetPosition { return }
        panel.style.transition = "none"
        let maximized = panel.classList.contains("maximized")
        if targetPosition == "right" {
            position = "right"
            floatingBtn.classList.add("active")
            floatingBtn.title = "Switch to Bottom"
            panel.classList.remove("position-bottom")
            panel.classList.add("position-right")
            panel.style.bottom = ""
            panel.style.top = "0"
            panel.style.right = "0"
            panel.style.left = ""
            if maximized {
                panel.style.width = "100%"
                panel.style.height = "100%"
            } else {
                panel.style.width = "\(formatNumber(lastWidthRight))px"
                panel.style.height = "100%"
            }
        } else {
            position = "bottom"
            floatingBtn.classList.remove("active")
            floatingBtn.title = "Switch to Right Side"
            panel.classList.remove("position-right")
            panel.classList.add("position-bottom")
            panel.style.top = ""
            panel.style.right = ""
            panel.style.bottom = "0"
            panel.style.left = "0"
            if maximized {
                panel.style.width = "100%"
                panel.style.height = "100%"
            } else {
                panel.style.width = "100%"
                panel.style.height = "\(formatNumber(lastHeightBottom))px"
            }
        }
        updateWidgetPosition()
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 50_000_000)
            self?.panel.style.transition = ""
        }
        updatePanelSize()
        saveLayout()
    }

    // MARK: Persistence

    /// Saves the panel layout to inspector storage.
    public func saveLayout() {
        if isLoadingLayout { return }
        var detachedTabs: [[String: Any]] = []
        for detachedWindow in detachedWindows {
            guard let tab = detachedWindow.tab else { continue }
            let panel = detachedWindow.panel
            let left = parsePixelValue(panel.style.left) ?? 0
            let top = parsePixelValue(panel.style.top) ?? 0
            let width = parsePixelValue(panel.style.width) ?? 500
            let height = parsePixelValue(panel.style.height) ?? 400
            detachedTabs.append([
                "tabId": tab.id,
                "originalIndex": tab.originalIndex ?? 0,
                "left": left,
                "top": top,
                "width": width,
                "height": height,
            ])
        }
        let layout: [String: Any] = [
            "position": position,
            "lastHeightBottom": lastHeightBottom,
            "lastWidthRight": lastWidthRight,
            "activeTabId": activeTabId ?? NSNull(),
            "detachedTabs": detachedTabs,
            "isVisible": panel.classList.contains("visible"),
        ]
        setItem("layout", layout)
    }

    /// Loads the panel layout from inspector storage.
    public func loadLayout() {
        isLoadingLayout = true
        defer { isLoadingLayout = false }
        let layout = getItem("layout")
        if layout.isEmpty { return }
        if let detachedTabs = layout["detachedTabs"] as? [[String: Any]] {
            var constrained: [DetachedTabLayout] = []
            for detachedTabData in detachedTabs {
                let tabId = detachedTabData["tabId"] as? String ?? ""
                let originalIndex = intValue(detachedTabData["originalIndex"]) ?? 0
                var left = numberValue(detachedTabData["left"]) ?? 0
                var top = numberValue(detachedTabData["top"]) ?? 0
                var width = numberValue(detachedTabData["width"]) ?? 500
                var height = numberValue(detachedTabData["height"]) ?? 400
                if width > viewportWidth { width = viewportWidth - 100 }
                if height > viewportHeight { height = viewportHeight - 100 }
                let halfWidth = width / 2
                let halfHeight = height / 2
                if left + width > viewportWidth + halfWidth {
                    left = viewportWidth + halfWidth - width
                }
                if left < -halfWidth { left = -halfWidth }
                if top + height > viewportHeight + halfHeight {
                    top = viewportHeight + halfHeight - height
                }
                if top < -halfHeight { top = -halfHeight }
                constrained.append(
                    DetachedTabLayout(
                        tabId: tabId,
                        originalIndex: originalIndex,
                        left: left,
                        top: top,
                        width: width,
                        height: height,
                    )
                )
            }
            if !constrained.isEmpty {
                pendingDetachedTabs = constrained
            }
        }
        if let savedPosition = layout["position"] as? String {
            position = savedPosition
        }
        if let height = numberValue(layout["lastHeightBottom"]) {
            lastHeightBottom = height
        }
        if let width = numberValue(layout["lastWidthRight"]) {
            lastWidthRight = width
        }
        if lastHeightBottom > viewportHeight - 50 {
            lastHeightBottom = viewportHeight - 50
        }
        if lastWidthRight > viewportWidth - 50 {
            lastWidthRight = viewportWidth - 50
        }
        if position == "right" {
            floatingBtn.classList.add("active")
            floatingBtn.title = "Switch to Bottom"
            panel.classList.remove("position-bottom")
            panel.classList.add("position-right")
            toggleButton.classList.add("position-right")
            miniPanel.classList.add("position-right")
            panel.style.bottom = ""
            panel.style.top = "0"
            panel.style.right = "0"
            panel.style.left = ""
            panel.style.width = "\(formatNumber(lastWidthRight))px"
            panel.style.height = "100%"
        } else {
            panel.style.height = "\(formatNumber(lastHeightBottom))px"
        }
        if layout["isVisible"] as? Bool == true {
            panel.classList.add("visible")
            toggleButton.classList.add("panel-open")
        }
        if let activeTabId = layout["activeTabId"] as? String {
            setActiveTab(activeTabId)
        }
        if let pendingDetachedTabs, !pendingDetachedTabs.isEmpty {
            self.pendingDetachedTabs = pendingDetachedTabs
            restoreDetachedTabs()
        }
        updatePanelSize()
        updateWidgetPosition()
        if panel.classList.contains("visible") {
            miniPanel.classList.add("panel-open")
        }
    }

    /// Restores detached tabs from a saved layout.
    public func restoreDetachedTabs() {
        guard let pendingDetachedTabs, !pendingDetachedTabs.isEmpty else { return }
        for detachedTabData in pendingDetachedTabs {
            guard let tab = tabs[detachedTabData.tabId], !tab.isDetached else { continue }
            tab.originalIndex = detachedTabData.originalIndex
            tab.button.remove()
            tab.content.remove()
            let detachedWindow = createDetachedWindow(tab: tab, x: 0, y: 0)
            detachedWindow.panel.style.left = "\(formatNumber(detachedTabData.left))px"
            detachedWindow.panel.style.top = "\(formatNumber(detachedTabData.top))px"
            detachedWindow.panel.style.width = "\(formatNumber(detachedTabData.width))px"
            detachedWindow.panel.style.height = "\(formatNumber(detachedTabData.height))px"
            constrainWindowToBounds(detachedWindow.panel)
            detachedWindows.append(detachedWindow)
            tab.isDetached = true
            tab.detachedWindow = detachedWindow
        }
        self.pendingDetachedTabs = nil
        for detachedWindow in detachedWindows {
            if let zIndex = Int(detachedWindow.panel.style.zIndex), zIndex > maxZIndex {
                maxZIndex = zIndex
            }
        }
        let needsNewActiveTab =
            activeTabId == nil
            || tabs[activeTabId ?? ""] == nil
            || tabs[activeTabId ?? ""]?.isDetached == true
            || tabs[activeTabId ?? ""]?.isVisible == false
        if needsNewActiveTab {
            let buttons = tabsContainer.children
            let orderedTabIds = buttons.compactMap { button in
                tabOrder.first { tabs[$0]?.button === button }
            }.filter { id in
                tabs[id]?.isDetached == false && tabs[id]?.isVisible == true
            }
            let availableTabs = tabOrder.filter { id in
                tabs[id]?.isDetached == false && tabs[id]?.isVisible == true
            }
            if let first = orderedTabIds.first ?? availableTabs.first {
                setActiveTab(first)
            } else {
                activeTabId = nil
            }
        }
        updatePanelSize()
    }

    // MARK: Widget positioning

    /// Sets the horizontal alignment of the toggle widget.
    @discardableResult
    public func setHorizontalAlign(_ value: String) -> Self {
        horizontalAlign = value
        updateWidgetPosition()
        return self
    }

    /// Sets the vertical alignment of the toggle widget.
    @discardableResult
    public func setVerticalAlign(_ value: String) -> Self {
        verticalAlign = value
        updateWidgetPosition()
        return self
    }

    /// Updates the toggle and mini panel alignment.
    public func updateWidgetPosition() {
        let isVisible = panel.classList.contains("visible")
        let maximized = panel.classList.contains("maximized")
        let isRight = position == "right"
        var horizontal = horizontalAlign
        var vertical = verticalAlign
        if isVisible {
            if isRight {
                if horizontalAlign == "right" {
                    horizontal = "left"
                }
            } else {
                if !maximized {
                    if verticalAlign == "bottom" {
                        vertical = "top"
                    }
                } else {
                    vertical = verticalAlign == "top" ? "bottom" : "top"
                }
            }
        }
        if horizontal == "left" {
            toggleButton.classList.add("toggle-left")
            miniPanel.classList.add("toggle-left")
        } else {
            toggleButton.classList.remove("toggle-left")
            miniPanel.classList.remove("toggle-left")
        }
        if vertical == "bottom" {
            toggleButton.classList.add("toggle-bottom")
            miniPanel.classList.add("toggle-bottom")
        } else {
            toggleButton.classList.remove("toggle-bottom")
            miniPanel.classList.remove("toggle-bottom")
        }
        notifyLayoutChange()
    }

    /// Returns true when the panel is vertical.
    public func isVertical() -> Bool {
        position == "left" || position == "right"
            || panel.classList.contains("position-left")
            || panel.classList.contains("position-right")
    }

    private func panelFrameContains(x: Double, y: Double) -> Bool {
        let frame = panelFrame()
        return x >= frame.left && x <= frame.right && y >= frame.top && y <= frame.bottom
    }

    private func panelFrame() -> (left: Double, right: Double, top: Double, bottom: Double) {
        if position == "right" {
            let left = viewportWidth - panelWidth
            return (left, viewportWidth, 0, viewportHeight)
        }
        let top = viewportHeight - panelHeight
        return (0, viewportWidth, top, viewportHeight)
    }

    /// Dispatches layout change events.
    public func notifyLayoutChange() {
        let isVert = isVertical()
        dispatch(ProfilerEvent(type: "orientationchange", position: position, isVertical: isVert))
        dispatch(ProfilerEvent(type: "layoutchange", position: position, isVertical: isVert))
    }

    /// Releases profiler resources.
    public func dispose() {
        for tab in tabs.values {
            tab.dispose()
        }
        domElement.remove()
        for detachedWindow in detachedWindows {
            detachedWindow.panel.remove()
        }
        detachedWindows.removeAll()
        tabs.removeAll()
        tabOrder.removeAll()
        listeners.removeAll()
        toggleGraph.dispose()
    }
}

// MARK: - Info helper

/// A native info icon with an interactive tooltip.
///
/// ```js
/// info( parentNode, '### Title\nDescription' );
/// ```
///
/// ```swift
/// info(parentNode, "### Title\nDescription")
/// ```
@MainActor
public final class InspectorInfoIcon: InspectorElement {
    /// The tooltip body text.
    public let tooltipText: String
    /// Whether the tooltip is visible.
    public private(set) var isTooltipVisible: Bool = false
    /// Whether the icon was clicked open.
    public private(set) var isClickedOpen: Bool = false
    /// The tooltip element.
    public private(set) var tooltip: InspectorElement?
    /// The tooltip horizontal position.
    public private(set) var tooltipLeft: Double = 0
    /// The tooltip vertical position.
    public private(set) var tooltipTop: Double = 0
    /// The parent span when the icon belongs to a value span.
    public weak var parentSpan: InspectorValueSpan?
    /// The viewport width used to constrain the tooltip.
    public var viewportWidth: Double = 1280

    /// Creates an info icon.
    public init(tooltipText: String) {
        self.tooltipText = tooltipText
        super.init(tag: "span", className: "info-icon")
        textContent = "i"
        addEventListener("pointerenter") { [weak self] _ in
            self?.showTooltip()
        }
        addEventListener("pointerleave") { [weak self] _ in
            guard let self else { return }
            if !self.isClickedOpen {
                self.hideTooltip()
            }
        }
        addEventListener("click") { [weak self] event in
            event.stopPropagation()
            self?.toggleClicked()
        }
    }

    /// Converts the tooltip text to HTML.
    public static func tooltipHTML(from text: String) -> String {
        var html = text.trimmingCharacters(in: .whitespacesAndNewlines)
        html = html.replacingOccurrences(
            of: "### (.*?)(?:\\r?\\n|$)",
            with: "<h3>$1</h3>",
            options: .regularExpression,
        )
        html = html.replacingOccurrences(
            of: "\\*\\*(.*?)\\*\\*",
            with: "<strong>$1</strong>",
            options: .regularExpression,
        )
        html = html.replacingOccurrences(of: "\\n", with: "<br/>")
        return html
    }

    /// Shows the tooltip and constrains it to the containing bounds.
    public func showTooltip() {
        let container: InspectorElement?
        if let parent = parent, let root = nearestInspectorRoot(parent) {
            container = root
        } else if let root = nearestInspectorRoot(self) {
            container = root
        } else {
            container = nil
        }
        let target = container ?? InspectorElement(tag: "div", className: "three-inspector-info-tooltip")
        var tooltipElement = target.querySelector(".three-inspector-info-tooltip")
        if tooltipElement == nil {
            let created = InspectorElement(tag: "div", className: "info-tooltip three-inspector-info-tooltip")
            created.innerHTML = Self.tooltipHTML(from: tooltipText)
            if let container {
                container.appendChild(created)
            }
            tooltipElement = created
            tooltip = created
        }
        let width = parsePixelValue(tooltipElement?.style.width) ?? 250
        let margin = 8.0
        let half = width / 2
        let center = max(margin + half, min(viewportWidth - margin - half, parentSpan == nil ? width / 2 : 0))
        tooltipLeft = center
        tooltipTop = 0
        tooltipElement?.style.left = "\(formatNumber(center))px"
        tooltipElement?.style.top = "\(formatNumber(tooltipTop))px"
        tooltipElement?.style.opacity = "1"
        tooltipElement?.style["visibility"] = "visible"
        isTooltipVisible = true
    }

    /// Hides the tooltip.
    public func hideTooltip() {
        tooltip?.style.opacity = "0"
        tooltip?.style["visibility"] = "hidden"
        isTooltipVisible = false
    }

    /// Toggles the clicked open state.
    public func toggleClicked() {
        isClickedOpen.toggle()
        if isClickedOpen {
            classList.add("active")
            showTooltip()
        } else {
            classList.remove("active")
            hideTooltip()
        }
    }

    /// Handles a pointer down outside the icon.
    public func handlePointerDownOutside() {
        if isClickedOpen {
            isClickedOpen = false
            classList.remove("active")
            hideTooltip()
        }
    }

    private func nearestInspectorRoot(_ element: InspectorElement?) -> InspectorElement? {
        var current = element
        while let candidate = current {
            if candidate.classList.contains("three-inspector") {
                return candidate
            }
            current = candidate.parent
        }
        return nil
    }
}

/// Adds an info icon to an inspector value span.
@MainActor
private var inspectorInfoIcons: [ObjectIdentifier: InspectorInfoIcon] = [:]

/// Adds an info icon to a value span and returns the icon.
///
/// ```js
/// info( description, '### Title\nDescription' );
/// ```
///
/// ```swift
/// info(description, "### Title\nDescription")
/// ```
@discardableResult
@MainActor
public func info(_ parentNode: InspectorValueSpan?, _ text: String) -> InspectorInfoIcon {
    let icon = InspectorInfoIcon(tooltipText: text)
    icon.parentSpan = parentNode
    if let parentNode {
        inspectorInfoIcons[ObjectIdentifier(parentNode)] = icon
    }
    return icon
}

/// Adds an info icon to an inspector element and returns the icon.
@discardableResult
@MainActor
public func info(_ parentNode: InspectorElement?, _ text: String) -> InspectorInfoIcon {
    let icon = InspectorInfoIcon(tooltipText: text)
    if let parentNode {
        if let existing = parentNode.querySelector(".info-icon") {
            let index = parentNode.children.firstIndex { $0 === existing } ?? parentNode.children.count
            existing.remove()
            parentNode.insertBefore(icon, index < parentNode.children.count ? parentNode.children[index] : nil)
        } else {
            parentNode.appendChild(icon)
        }
    }
    return icon
}

// MARK: - Internal helpers

@MainActor
private final class PointerState {
    var isPressed = false
    var isDragging = false
    var hasMoved = false
    var startX: Double = 0
    var startY: Double = 0
    var startWidth: Double = 0
    var startHeight: Double = 0
    var startLeft: Double = 0
    var startTop: Double = 0
    var startValue: Double = 0
    var previewWindow: InspectorElement?
    var moveToken: UUID?
    var upToken: UUID?
    var cancelToken: UUID?
}

private func defaultDevicePixelRatio() -> Double {
    #if os(macOS)
        return Double(NSScreen.main?.backingScaleFactor ?? 1)
    #elseif os(iOS)
        return Double(UIScreen.main.scale)
    #else
        return 1
    #endif
}

private func parsePixelValue(_ text: String?) -> Double? {
    guard let text else { return nil }
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasSuffix("px") {
        return Double(trimmed.dropLast(2))
    }
    return Double(trimmed)
}

private func formatNumber(_ value: Double) -> String {
    if value.isNaN { return "NaN" }
    if value.isInfinite { return value > 0 ? "Infinity" : "-Infinity" }
    if value == value.rounded(), abs(value) < 1e15 {
        return String(Int64(value))
    }
    return String(value)
}

private func formatFixed(_ value: Double, precision: Int) -> String {
    guard precision > 0 else { return formatNumber(value.rounded()) }
    let factor = pow(10.0, Double(precision))
    let rounded = (value * factor).rounded() / factor
    var text = String(format: "%.\(precision)f", rounded)
    if text.contains(".") {
        while text.hasSuffix("0") { text.removeLast() }
        if text.hasSuffix(".") { text.removeLast() }
    }
    return text
}

private func numericValue(_ value: Any?) -> Double? {
    if let value = value as? Double { return value }
    if let value = value as? Int { return Double(value) }
    if let value = value as? CGFloat { return Double(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    if let value = value as? String { return Double(value.trimmingCharacters(in: .whitespacesAndNewlines)) }
    return nil
}

private func numberValue(_ value: Any?) -> Double? {
    if let value = value as? Double { return value }
    if let value = value as? Int { return Double(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    if let value = value as? String { return Double(value) }
    return nil
}

private func intValue(_ value: Any?) -> Int? {
    if let value = value as? Int { return value }
    if let value = value as? NSNumber { return value.intValue }
    if let value = value as? Double { return Int(value) }
    if let value = value as? String { return Int(value) }
    return nil
}

private func extractNumbers(_ text: String) -> [Int] {
    var numbers: [Int] = []
    var current = ""
    for character in text {
        if character.isNumber {
            current.append(character)
        } else if !current.isEmpty {
            if let value = Int(current) { numbers.append(value) }
            current = ""
        }
    }
    if !current.isEmpty, let value = Int(current) {
        numbers.append(value)
    }
    return numbers
}

private func randomBase36String(length: Int) -> String {
    let alphabet = Array("0123456789abcdefghijklmnopqrstuvwxyz")
    var result = ""
    for _ in 0..<max(0, length) {
        result.append(alphabet[Int.random(in: 0..<alphabet.count)])
    }
    return result
}

extension String {
    fileprivate func leftPadded(to length: Int, with character: Character) -> String {
        if count >= length { return self }
        return String(repeating: character, count: length - count) + self
    }
}
