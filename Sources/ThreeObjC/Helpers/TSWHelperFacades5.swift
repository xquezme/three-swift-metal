import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWValueButton)
@MainActor
public class TSWValueButton: NSObject {
    var storage: ThreeHelpers.ValueButton
    init(storage: ThreeHelpers.ValueButton) {
        self.storage = storage
        super.init()
    }
    @objc public var button: TSWInspectorElement { TSWInspectorElement(storage: storage.button) }
    @objc public var action: () -> Void {
        get { (({ (callback: @escaping () -> Void) in { () in callback() } }))(storage.action) }
        set { storage.action = (({ (callback: @escaping () -> Void) in { () in callback() } }))(newValue) }
    }
    @objc public var text: String {
        get { storage.text }
        set { storage.text = newValue }
    }
    @objc(initWithOptions:) public init(options: TSWValueButtonOptions) {
        storage = ThreeHelpers.ValueButton(options: options.storage)
        super.init()
    }
    @objc(initWithText:value:) public init(text: String, value: @escaping () -> Void) {
        storage = ThreeHelpers.ValueButton(
            text: text,
            value: (({ (callback: @escaping () -> Void) in { () in callback() } }))(value),
        )
        super.init()
    }
    @objc(click) public func click() { storage.click() }
}

@objc(TSWValueButtonOptions)
@MainActor
public class TSWValueButtonOptions: NSObject {
    var storage: ThreeHelpers.ValueButtonOptions
    init(storage: ThreeHelpers.ValueButtonOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueButtonOptions()
        super.init()
    }
    @objc public var text: String {
        get { storage.text }
        set { storage.text = newValue }
    }
    @objc public var value: () -> Void {
        get { (({ (callback: @escaping () -> Void) in { () in callback() } }))(storage.value) }
        set { storage.value = (({ (callback: @escaping () -> Void) in { () in callback() } }))(newValue) }
    }
    @objc(initWithText:value:) public init(text: String, value: @escaping () -> Void) {
        storage = ThreeHelpers.ValueButtonOptions(
            text: text,
            value: (({ (callback: @escaping () -> Void) in { () in callback() } }))(value),
        )
        super.init()
    }
}

@objc(TSWValueCheckbox)
@MainActor
public class TSWValueCheckbox: NSObject {
    var storage: ThreeHelpers.ValueCheckbox
    init(storage: ThreeHelpers.ValueCheckbox) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueCheckbox()
        super.init()
    }
    @objc public var checkbox: TSWInspectorElement { TSWInspectorElement(storage: storage.checkbox) }
    @objc public var label: TSWInspectorElement { TSWInspectorElement(storage: storage.label) }
    @objc(initWithOptions:) public init(options: TSWValueCheckboxOptions) {
        storage = ThreeHelpers.ValueCheckbox(options: options.storage)
        super.init()
    }
    @objc(initWithValue:) public init(value: Bool) {
        storage = ThreeHelpers.ValueCheckbox(value: value)
        super.init()
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueCheckbox {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: Bool) -> TSWValueCheckbox {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> Bool { storage.getValue() }
}

@objc(TSWValueCheckboxOptions)
@MainActor
public class TSWValueCheckboxOptions: NSObject {
    var storage: ThreeHelpers.ValueCheckboxOptions
    init(storage: ThreeHelpers.ValueCheckboxOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueCheckboxOptions()
        super.init()
    }
    @objc public var value: Bool {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc(initWithValue:) public init(value: Bool) {
        storage = ThreeHelpers.ValueCheckboxOptions(value: value)
        super.init()
    }
}

@objc(TSWValueColor)
@MainActor
public class TSWValueColor: NSObject {
    var storage: ThreeHelpers.ValueColor
    init(storage: ThreeHelpers.ValueColor) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueColor()
        super.init()
    }
    @objc public var colorInput: TSWInspectorElement { TSWInspectorElement(storage: storage.colorInput) }
    @objc public var colorValue: TSWInspectorColorValue {
        get { TSWInspectorColorValue(storage: storage.colorValue) }
        set { storage.colorValue = newValue.storage }
    }
    @objc(initWithOptions:) public init(options: TSWValueColorOptions) {
        storage = ThreeHelpers.ValueColor(options: options.storage)
        super.init()
    }
    @objc(initWithValue:) public init(value: TSWColor) {
        storage = ThreeHelpers.ValueColor(value: value.value)
        super.init()
    }
    @objc(initWithValue2:) public init(value: Int) {
        storage = ThreeHelpers.ValueColor(value: value)
        super.init()
    }
    @objc(initWithValue3:) public init(value: String) {
        storage = ThreeHelpers.ValueColor(value: value)
        super.init()
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueColor {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: TSWColor) -> TSWValueColor {
        storage.setValue(val.value)
        return self
    }
    @objc(setValue3:) @discardableResult public func setValue(_ val: Int) -> TSWValueColor {
        storage.setValue(val)
        return self
    }
    @objc(setValue4:) @discardableResult public func setValue(_ val: String) -> TSWValueColor {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> Int { storage.getValue() }
    @objc(getColor) public func getColor() -> TSWColor { TSWColor(value: storage.getColor()) }
}

@objc(TSWValueColorOptions)
@MainActor
public class TSWValueColorOptions: NSObject {
    var storage: ThreeHelpers.ValueColorOptions
    init(storage: ThreeHelpers.ValueColorOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueColorOptions()
        super.init()
    }
    @objc public var value: TSWInspectorColorValue {
        get { TSWInspectorColorValue(storage: storage.value) }
        set { storage.value = newValue.storage }
    }
    @objc(initWithValue:) public init(value: TSWInspectorColorValue) {
        storage = ThreeHelpers.ValueColorOptions(value: value.storage)
        super.init()
    }
    @objc(initWithValue2:) public init(value: TSWColor) {
        storage = ThreeHelpers.ValueColorOptions(value: value.value)
        super.init()
    }
    @objc(initWithValue3:) public init(value: Int) {
        storage = ThreeHelpers.ValueColorOptions(value: value)
        super.init()
    }
    @objc(initWithValue4:) public init(value: String) {
        storage = ThreeHelpers.ValueColorOptions(value: value)
        super.init()
    }
}

@objc(TSWValueNumber)
@MainActor
public class TSWValueNumber: NSObject {
    var storage: ThreeHelpers.ValueNumber
    init(storage: ThreeHelpers.ValueNumber) {
        self.storage = storage
        super.init()
    }
    @objc public var input: TSWInspectorElement { TSWInspectorElement(storage: storage.input) }
    @objc public var step: Double {
        get { storage.step }
        set { storage.step = newValue }
    }
    @objc public var min: Double {
        get { storage.min }
        set { storage.min = newValue }
    }
    @objc public var max: Double {
        get { storage.max }
        set { storage.max = newValue }
    }
    @objc(initWithOptions:) public init(options: TSWValueNumberOptions) {
        storage = ThreeHelpers.ValueNumber(options: options.storage)
        super.init()
    }
    @objc(initWithValue:step:min:max:) public init(value: Double, step: Double, min: Double, max: Double) {
        storage = ThreeHelpers.ValueNumber(value: value, step: step, min: min, max: max)
        super.init()
    }
    @objc(commitInput) public func commitInput() { storage.commitInput() }
    @objc(handleDragMoveX:y:) public func handleDragMove(x: Double, y: Double) { storage.handleDragMove(x: x, y: y) }
    @objc(handleDragEnd) public func handleDragEnd() { storage.handleDragEnd() }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueNumber {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: Double) -> TSWValueNumber {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> Double { storage.getValue() }
}

@objc(TSWValueNumberOptions)
@MainActor
public class TSWValueNumberOptions: NSObject {
    var storage: ThreeHelpers.ValueNumberOptions
    init(storage: ThreeHelpers.ValueNumberOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueNumberOptions()
        super.init()
    }
    @objc public var value: Double {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc public var step: Double {
        get { storage.step }
        set { storage.step = newValue }
    }
    @objc public var min: Double {
        get { storage.min }
        set { storage.min = newValue }
    }
    @objc public var max: Double {
        get { storage.max }
        set { storage.max = newValue }
    }
    @objc(initWithValue:step:min:max:) public init(value: Double, step: Double, min: Double, max: Double) {
        storage = ThreeHelpers.ValueNumberOptions(value: value, step: step, min: min, max: max)
        super.init()
    }
}

@objc(TSWValueSelect)
@MainActor
public class TSWValueSelect: NSObject {
    var storage: ThreeHelpers.ValueSelect
    init(storage: ThreeHelpers.ValueSelect) {
        self.storage = storage
        super.init()
    }
    @objc public var options: TSWValueSelectOptions { TSWValueSelectOptions(storage: storage.options) }
    @objc public var select: TSWInspectorElement { TSWInspectorElement(storage: storage.select) }
    @objc(initWithOptions:) public init(options: TSWValueSelectConfiguration) {
        storage = ThreeHelpers.ValueSelect(options: options.storage)
        super.init()
    }
    @objc(initWithOptions:value:) public init(options: TSWValueSelectOptions, value: String) {
        storage = ThreeHelpers.ValueSelect(options: options.storage, value: value)
        super.init()
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueSelect {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: String) -> TSWValueSelect {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> String? { storage.getValue() }
}

@objc(TSWValueSelectConfiguration)
@MainActor
public class TSWValueSelectConfiguration: NSObject {
    var storage: ThreeHelpers.ValueSelectConfiguration
    init(storage: ThreeHelpers.ValueSelectConfiguration) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueSelectConfiguration()
        super.init()
    }
    @objc public var options: TSWValueSelectOptions {
        get { TSWValueSelectOptions(storage: storage.options) }
        set { storage.options = newValue.storage }
    }
    @objc public var value: String {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc(initWithOptions:value:) public init(options: TSWValueSelectOptions, value: String) {
        storage = ThreeHelpers.ValueSelectConfiguration(options: options.storage, value: value)
        super.init()
    }
    @objc(initWithOptions:value2:) public init(options: [String], value: String) {
        storage = ThreeHelpers.ValueSelectConfiguration(options: options, value: value)
        super.init()
    }
    @objc(initWithOptions:value3:) public init(options: [String: String], value: String) {
        storage = ThreeHelpers.ValueSelectConfiguration(options: options, value: value)
        super.init()
    }
}

@objc(TSWValueSelectOptions)
@MainActor
public class TSWValueSelectOptions: NSObject {
    var storage: ThreeHelpers.ValueSelectOptions
    init(storage: ThreeHelpers.ValueSelectOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .list([])
        super.init()
    }
    @objc(initWithList:) public convenience init(list: [String]) { self.init(storage: .list(list)) }
    @objc(initWithMap:) public convenience init(map: [String: String]) { self.init(storage: .map(map)) }
}

@objc(TSWValueSlider)
@MainActor
public class TSWValueSlider: NSObject {
    var storage: ThreeHelpers.ValueSlider
    init(storage: ThreeHelpers.ValueSlider) {
        self.storage = storage
        super.init()
    }
    @objc public var slider: TSWInspectorElement { TSWInspectorElement(storage: storage.slider) }
    @objc public var numberInput: TSWInspectorElement { TSWInspectorElement(storage: storage.numberInput) }
    @objc(initWithOptions:) public init(options: TSWValueSliderOptions) {
        storage = ThreeHelpers.ValueSlider(options: options.storage)
        super.init()
    }
    @objc(initWithValue:min:max:step:) public init(value: Double, min: Double, max: Double, step: Double) {
        storage = ThreeHelpers.ValueSlider(value: value, min: min, max: max, step: step)
        super.init()
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueSlider {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: Double) -> TSWValueSlider {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> Double { storage.getValue() }
    @objc(step:) @discardableResult public func step(_ value: Double) -> TSWValueSlider {
        storage.step(value)
        return self
    }
}

@objc(TSWValueSliderOptions)
@MainActor
public class TSWValueSliderOptions: NSObject {
    var storage: ThreeHelpers.ValueSliderOptions
    init(storage: ThreeHelpers.ValueSliderOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueSliderOptions()
        super.init()
    }
    @objc public var value: Double {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc public var min: Double {
        get { storage.min }
        set { storage.min = newValue }
    }
    @objc public var max: Double {
        get { storage.max }
        set { storage.max = newValue }
    }
    @objc public var step: Double {
        get { storage.step }
        set { storage.step = newValue }
    }
    @objc(initWithValue:min:max:step:) public init(value: Double, min: Double, max: Double, step: Double) {
        storage = ThreeHelpers.ValueSliderOptions(value: value, min: min, max: max, step: step)
        super.init()
    }
}

@objc(TSWValueString)
@MainActor
public class TSWValueString: NSObject {
    var storage: ThreeHelpers.ValueString
    init(storage: ThreeHelpers.ValueString) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueString()
        super.init()
    }
    @objc public var input: TSWInspectorElement { TSWInspectorElement(storage: storage.input) }
    @objc(initWithOptions:) public init(options: TSWValueStringOptions) {
        storage = ThreeHelpers.ValueString(options: options.storage)
        super.init()
    }
    @objc(initWithValue:) public init(value: String) {
        storage = ThreeHelpers.ValueString(value: value)
        super.init()
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueString {
        storage.setValue(val)
        return self
    }
    @objc(setValue2:) @discardableResult public func setValue(_ val: String) -> TSWValueString {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(getValue2) public func getValue2() -> String { storage.getValue() }
}

@objc(TSWValueStringOptions)
@MainActor
public class TSWValueStringOptions: NSObject {
    var storage: ThreeHelpers.ValueStringOptions
    init(storage: ThreeHelpers.ValueStringOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ValueStringOptions()
        super.init()
    }
    @objc public var value: String {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc(initWithValue:) public init(value: String) {
        storage = ThreeHelpers.ValueStringOptions(value: value)
        super.init()
    }
}

@objc(TSWVibranceModule)
@MainActor
public class TSWVibranceModule: NSObject {
    var storage: ThreeHelpers.VibranceModule
    init(storage: ThreeHelpers.VibranceModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VibranceModule()
        super.init()
    }
    @objc public var params: TSWVibranceParams {
        get { TSWVibranceParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWVibranceParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.VibranceModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.VibranceModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWVibranceParams)
@MainActor
public class TSWVibranceParams: NSObject {
    var storage: ThreeHelpers.VibranceParams
    init(storage: ThreeHelpers.VibranceParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VibranceParams()
        super.init()
    }
    @objc public var vibrance: Double {
        get { storage.vibrance }
        set { storage.vibrance = newValue }
    }
    @objc(initWithVibrance:) public init(vibrance: Double) {
        storage = ThreeHelpers.VibranceParams(vibrance: vibrance)
        super.init()
    }
}

@objc(TSWViewer)
@MainActor
public class TSWViewer: NSObject {
    var storage: ThreeHelpers.Viewer
    init(storage: ThreeHelpers.Viewer) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Viewer()
        super.init()
    }
    @objc public var nodeList: TSWList { TSWList(storage: storage.nodeList) }
    @objc public var fullViewerContainer: TSWInspectorElement {
        TSWInspectorElement(storage: storage.fullViewerContainer)
    }
    @objc public var scrollWrapper: TSWInspectorElement { TSWInspectorElement(storage: storage.scrollWrapper) }
    @objc public var select: TSWInspectorElement { TSWInspectorElement(storage: storage.select) }
    @objc public var backBtn: TSWInspectorElement { TSWInspectorElement(storage: storage.backBtn) }
    @objc public var nodes: TSWItem { TSWItem(storage: storage.nodes) }
    @objc public var currentDataList: [TSWViewerCanvasData] {
        get { (storage.currentDataList).map { TSWViewerCanvasData(storage: $0) } }
        set { storage.currentDataList = (newValue).map { $0.storage } }
    }
    @objc public var activeFullNodeId: String? {
        get { storage.activeFullNodeId }
        set { storage.activeFullNodeId = newValue }
    }
    @objc public var pendingRestoreView: Bool {
        get { storage.pendingRestoreView }
        set { storage.pendingRestoreView = newValue }
    }
    @objc public var splitActive: Bool {
        get { storage.splitActive }
        set { storage.splitActive = newValue }
    }
    @objc public var splitCanvasData: TSWViewerCanvasData? {
        get { (storage.splitCanvasData).map { TSWViewerCanvasData(storage: $0) } }
        set { storage.splitCanvasData = (newValue).map { $0.storage } }
    }
    @objc public var splitFullscreen: Bool {
        get { storage.splitFullscreen }
        set { storage.splitFullscreen = newValue }
    }
    @objc public var splitX: Double {
        get { storage.splitX }
        set { storage.splitX = newValue }
    }
    @objc public var splitOverlay: TSWInspectorElement? {
        get { (storage.splitOverlay).map { TSWInspectorElement(storage: $0) } }
        set { storage.splitOverlay = (newValue).map { $0.storage } }
    }
    @objc public var splitLine: TSWInspectorElement? {
        get { (storage.splitLine).map { TSWInspectorElement(storage: $0) } }
        set { storage.splitLine = (newValue).map { $0.storage } }
    }
    @objc public var splitCanvas: TSWInspectorElement? {
        get { (storage.splitCanvas).map { TSWInspectorElement(storage: $0) } }
        set { storage.splitCanvas = (newValue).map { $0.storage } }
    }
    @objc public var splitCanvasTarget: TSWInspectorCanvasTarget? {
        get { (storage.splitCanvasTarget).map { TSWInspectorCanvasTarget(storage: $0) } }
        set { storage.splitCanvasTarget = (newValue).map { $0.storage } }
    }
    @objc public var isDraggingThumbnail: Bool {
        get { storage.isDraggingThumbnail }
        set { storage.isDraggingThumbnail = newValue }
    }
    @objc public var activeSourceCanvas: TSWInspectorElement? {
        get { (storage.activeSourceCanvas).map { TSWInspectorElement(storage: $0) } }
        set { storage.activeSourceCanvas = (newValue).map { $0.storage } }
    }
    @objc public var onSplitChange: ((Double) -> Void)? {
        get {
            (storage.onSplitChange).map {
                (({ (callback: @escaping (Double) -> Void) in { (a0: Double) in callback(a0) } }))($0)
            }
        }
        set {
            storage.onSplitChange = (newValue).map {
                (({ (callback: @escaping (Double) -> Void) in { (a0: Double) in callback(a0) } }))($0)
            }
        }
    }
    @objc public var onSplitRender: ((TSWInspectorCanvasTarget, TSWViewerCanvasData, Double) -> Void)? {
        get {
            (storage.onSplitRender).map {
                (({
                    (
                        callback:
                            @escaping (ThreeHelpers.InspectorCanvasTarget, ThreeHelpers.ViewerCanvasData, Double) ->
                            Void
                    ) in
                    { (a0: TSWInspectorCanvasTarget, a1: TSWViewerCanvasData, a2: Double) in
                        callback(a0.storage, a1.storage, a2)
                    }
                }))($0)
            }
        }
        set {
            storage.onSplitRender = (newValue).map {
                (({ (callback: @escaping (TSWInspectorCanvasTarget, TSWViewerCanvasData, Double) -> Void) in
                    { (a0: ThreeHelpers.InspectorCanvasTarget, a1: ThreeHelpers.ViewerCanvasData, a2: Double) in
                        callback(TSWInspectorCanvasTarget(storage: a0), TSWViewerCanvasData(storage: a1), a2)
                    }
                }))($0)
            }
        }
    }
    @objc public var onCanvasRender: ((TSWViewerCanvasData) -> Void)? {
        get {
            (storage.onCanvasRender).map {
                (({ (callback: @escaping (ThreeHelpers.ViewerCanvasData) -> Void) in
                    { (a0: TSWViewerCanvasData) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onCanvasRender = (newValue).map {
                (({ (callback: @escaping (TSWViewerCanvasData) -> Void) in
                    { (a0: ThreeHelpers.ViewerCanvasData) in callback(TSWViewerCanvasData(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var maximizedByFullscreenButton: Bool {
        get { storage.maximizedByFullscreenButton }
        set { storage.maximizedByFullscreenButton = newValue }
    }
    @objc public var isActive: Bool {
        get { storage.isActive }
        set { storage.isActive = newValue }
    }
    @objc(initWithOptions:) public init(options: TSWTabOptions) {
        storage = ThreeHelpers.Viewer(options: options.storage)
        super.init()
    }
    @objc(getFolder:) public func getFolder(_ name: String) -> TSWItem { TSWItem(storage: storage.getFolder(name)) }
    @objc(hide) public func hide() { storage.hide() }
    @objc(addNodeItem:) public func addNodeItem(_ canvasData: TSWViewerCanvasData) -> TSWItem {
        TSWItem(storage: storage.addNodeItem(canvasData.storage))
    }
    @objc(setupEventForwarding:) public func setupEventForwarding(_ sourceCanvas: TSWInspectorElement) {
        storage.setupEventForwarding(sourceCanvas.storage)
    }
    @objc(forwardEvent:sourceCanvas:targetCanvas:) public func forwardEvent(
        _ event: TSWInspectorEvent,
        _ sourceCanvas: TSWInspectorElement,
        _ targetCanvas: TSWInspectorElement,
    ) { storage.forwardEvent(event.storage, sourceCanvas.storage, targetCanvas.storage) }
    @objc(initializeInspector:) public func initialize(inspector: TSWInspector) {
        storage.initialize(inspector: inspector.storage)
    }
    @objc(setViewMode:) public func setViewMode(_ mode: String) { storage.setViewMode(mode) }
    @objc(showListView) public func showListView() { storage.showListView() }
    @objc(showNodeView:) public func showNodeView(_ nodeId: String) { storage.showNodeView(nodeId) }
    @objc(startSplitMode:) public func startSplitMode(_ canvasData: TSWViewerCanvasData) {
        storage.startSplitMode(canvasData.storage)
    }
    @objc(stopSplitMode) public func stopSplitMode() { storage.stopSplitMode() }
    @objc(updateSplitButtonsState) public func updateSplitButtonsState() { storage.updateSplitButtonsState() }
    @objc(getCanvasDataByNode:node:) public func getCanvasDataByNode(
        _ renderer: TSWInspectorRendererSource,
        _ node: AnyObject,
    ) -> TSWViewerCanvasData { TSWViewerCanvasData(storage: storage.getCanvasDataByNode(renderer.storage, node)) }
    @objc(updateInspector:) public func update(inspector: TSWInspector) { storage.update(inspector: inspector.storage) }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(saveLastView) public func saveLastView() { storage.saveLastView() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWViewerCanvasData)
@MainActor
public class TSWViewerCanvasData: NSObject {
    var storage: ThreeHelpers.ViewerCanvasData
    init(storage: ThreeHelpers.ViewerCanvasData) {
        self.storage = storage
        super.init()
    }
    @objc public var id: String { storage.id }
    @objc public var name: String { storage.name }
    @objc public var path: String { storage.path }
    @objc public var node: AnyObject? { storage.node }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var canvasTarget: TSWInspectorCanvasTarget { TSWInspectorCanvasTarget(storage: storage.canvasTarget) }
    @objc public var wrapperElement: TSWInspectorElement? {
        get { (storage.wrapperElement).map { TSWInspectorElement(storage: $0) } }
        set { storage.wrapperElement = (newValue).map { $0.storage } }
    }
    @objc public var splitBtn: TSWInspectorElement? {
        get { (storage.splitBtn).map { TSWInspectorElement(storage: $0) } }
        set { storage.splitBtn = (newValue).map { $0.storage } }
    }
    @objc public var fullscreenBtn: TSWInspectorElement? {
        get { (storage.fullscreenBtn).map { TSWInspectorElement(storage: $0) } }
        set { storage.fullscreenBtn = (newValue).map { $0.storage } }
    }
    @objc public var viewBtn: TSWInspectorElement? {
        get { (storage.viewBtn).map { TSWInspectorElement(storage: $0) } }
        set { storage.viewBtn = (newValue).map { $0.storage } }
    }
    @objc(initWithId:name:path:node:canvasTarget:) public init(
        id: String,
        name: String,
        path: String,
        node: AnyObject?,
        canvasTarget: TSWInspectorCanvasTarget,
    ) {
        storage = ThreeHelpers.ViewerCanvasData(
            id: id,
            name: name,
            path: path,
            node: node,
            canvasTarget: canvasTarget.storage,
        )
        super.init()
    }
}

@objc(TSWVisibilityBufferDrawingPipeline)
@MainActor
public class TSWVisibilityBufferDrawingPipeline: NSObject {
    var storage: ThreeHelpers.VisibilityBufferDrawingPipeline
    init(storage: ThreeHelpers.VisibilityBufferDrawingPipeline) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VisibilityBufferDrawingPipeline()
        super.init()
    }
    @objc public static var MAX_TRIANGLES: Int { ThreeHelpers.VisibilityBufferDrawingPipeline.MAX_TRIANGLES }
    @objc public static var MAX_VISIBILITY_INSTANCES: Int {
        ThreeHelpers.VisibilityBufferDrawingPipeline.MAX_VISIBILITY_INSTANCES
    }
    @objc public static var MAX_HW_TRIANGLES: Int { ThreeHelpers.VisibilityBufferDrawingPipeline.MAX_HW_TRIANGLES }
    @objc public var isVisibilityBufferDrawingPipeline: Bool { storage.isVisibilityBufferDrawingPipeline }
    @objc public var maxRasterSize: Int {
        get { storage.maxRasterSize }
        set { storage.maxRasterSize = newValue }
    }
    @objc public var maxInstances: Int { storage.maxInstances }
    @objc(initWithLodThreshold:shadowLodThreshold:maxRasterSize:debug:occlusionCulling:) public init(
        lodThreshold: CGFloat,
        shadowLodThreshold: CGFloat,
        maxRasterSize: Int,
        debug: Bool,
        occlusionCulling: Bool,
    ) {
        storage = ThreeHelpers.VisibilityBufferDrawingPipeline(
            lodThreshold: lodThreshold,
            shadowLodThreshold: shadowLodThreshold,
            maxRasterSize: maxRasterSize,
            debug: debug,
            occlusionCulling: occlusionCulling,
        )
        super.init()
    }
    @objc(createViewWidth:height:occlusion:) public func createView(
        width: Int,
        height: Int,
        occlusion: Bool,
    ) -> TSWVisibilityBufferView {
        TSWVisibilityBufferView(storage: storage.createView(width: width, height: height, occlusion: occlusion))
    }
    @objc(resolve:instanceColors:clearColor:debug:) public func resolve(
        _ view: TSWVisibilityBufferView,
        instanceColors: [TSWColor],
        clearColor: TSWColor,
        debug: Bool,
    ) -> TSWMeshletRenderResult {
        TSWMeshletRenderResult(
            storage: storage.resolve(
                view.storage,
                instanceColors: (instanceColors).map { $0.value },
                clearColor: clearColor.value,
                debug: debug,
            )
        )
    }
}

@objc(TSWVisibilityBufferRenderResult)
@MainActor
public class TSWVisibilityBufferRenderResult: NSObject {
    var storage: ThreeHelpers.VisibilityBufferRenderResult
    init(storage: ThreeHelpers.VisibilityBufferRenderResult) {
        self.storage = storage
        super.init()
    }
    @objc public var result: TSWMeshletRenderResult { TSWMeshletRenderResult(storage: storage.result) }
    @objc public var view: TSWVisibilityBufferView { TSWVisibilityBufferView(storage: storage.view) }
    @objc public var softwareTriangleCount: Int { storage.softwareTriangleCount }
    @objc public var hardwareTriangleCount: Int { storage.hardwareTriangleCount }
}

@objc(TSWVisibilityBufferView)
@MainActor
public class TSWVisibilityBufferView: NSObject {
    var storage: ThreeHelpers.VisibilityBufferView
    init(storage: ThreeHelpers.VisibilityBufferView) {
        self.storage = storage
        super.init()
    }
    @objc public static var TRIANGLE_INDEX_BITS: Int { ThreeHelpers.VisibilityBufferView.TRIANGLE_INDEX_BITS }
    @objc public static var INSTANCE_INDEX_BITS: Int { ThreeHelpers.VisibilityBufferView.INSTANCE_INDEX_BITS }
    @objc public static var TRIANGLE_INDEX_MASK: UInt32 { ThreeHelpers.VisibilityBufferView.TRIANGLE_INDEX_MASK }
    @objc public static var INSTANCE_INDEX_MASK: UInt32 { ThreeHelpers.VisibilityBufferView.INSTANCE_INDEX_MASK }
    @objc public static var DEPTH_TRI_MAX: UInt32 { ThreeHelpers.VisibilityBufferView.DEPTH_TRI_MAX }
    @objc public static var DEPTH_INST_MAX: UInt32 { ThreeHelpers.VisibilityBufferView.DEPTH_INST_MAX }
    @objc public static var MAX_TRIANGLES: Int { ThreeHelpers.VisibilityBufferView.MAX_TRIANGLES }
    @objc public static var MAX_INSTANCES: Int { ThreeHelpers.VisibilityBufferView.MAX_INSTANCES }
    @objc public var width: Int { storage.width }
    @objc public var height: Int { storage.height }
    @objc public var screenTri: [UInt32] { storage.screenTri }
    @objc public var screenInst: [UInt32] { storage.screenInst }
    @objc public var occlusion: TSWMeshletOcclusion? {
        get { (storage.occlusion).map { TSWMeshletOcclusion(storage: $0) } }
        set { storage.occlusion = (newValue).map { $0.storage } }
    }
    @objc public var computeNodes: [String] { storage.computeNodes }
    @objc(unpackDepth:maxValue:) public static func unpackDepth(_ bits: UInt32, maxValue: UInt32) -> CGFloat {
        ThreeHelpers.VisibilityBufferView.unpackDepth(bits, maxValue: maxValue)
    }
    @objc(packDepth:maxValue:) public static func packDepth(_ depth: CGFloat, maxValue: UInt32) -> UInt32 {
        ThreeHelpers.VisibilityBufferView.packDepth(depth, maxValue: maxValue)
    }
    @objc(clear) public func clear() { storage.clear() }
    @objc(writeX:y:triangleIndex:instanceIndex:depth:) public func write(
        x: Int,
        y: Int,
        triangleIndex: UInt32,
        instanceIndex: UInt32,
        depth: CGFloat,
    ) { storage.write(x: x, y: y, triangleIndex: triangleIndex, instanceIndex: instanceIndex, depth: depth) }
    @objc(packedTriangleX:y:) public func packedTriangle(x: Int, y: Int) -> UInt32 {
        storage.packedTriangle(x: x, y: y)
    }
    @objc(packedInstanceX:y:) public func packedInstance(x: Int, y: Int) -> UInt32 {
        storage.packedInstance(x: x, y: y)
    }
    @objc(triangleIndexX:y:) public func triangleIndex(x: Int, y: Int) -> NSNumber? {
        (storage.triangleIndex(x: x, y: y)).map { NSNumber(value: $0) }
    }
    @objc(instanceIndexX:y:) public func instanceIndex(x: Int, y: Int) -> NSNumber? {
        (storage.instanceIndex(x: x, y: y)).map { NSNumber(value: $0) }
    }
    @objc(depthX:y:) public func depth(x: Int, y: Int) -> NSNumber? {
        (storage.depth(x: x, y: y)).map { NSNumber(value: $0) }
    }
    @objc(uploadTextures) public func uploadTextures() { storage.uploadTextures() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWVolumeError)
@MainActor
public class TSWVolumeError: NSObject {
    var storage: ThreeHelpers.VolumeError
    init(storage: ThreeHelpers.VolumeError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .invalidDimensions
        super.init()
    }
    @objc public static var invalidDimensions: TSWVolumeError { TSWVolumeError(storage: .invalidDimensions) }
    @objc public var localizedDescription: String { storage.localizedDescription }
}

@objc(TSWWhiteBalanceModule)
@MainActor
public class TSWWhiteBalanceModule: NSObject {
    var storage: ThreeHelpers.WhiteBalanceModule
    init(storage: ThreeHelpers.WhiteBalanceModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.WhiteBalanceModule()
        super.init()
    }
    @objc public var params: TSWWhiteBalanceParams {
        get { TSWWhiteBalanceParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWWhiteBalanceParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.WhiteBalanceModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.WhiteBalanceModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWWhiteBalanceParams)
@MainActor
public class TSWWhiteBalanceParams: NSObject {
    var storage: ThreeHelpers.WhiteBalanceParams
    init(storage: ThreeHelpers.WhiteBalanceParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.WhiteBalanceParams()
        super.init()
    }
    @objc public var temperature: Double {
        get { storage.temperature }
        set { storage.temperature = newValue }
    }
    @objc public var tint: Double {
        get { storage.tint }
        set { storage.tint = newValue }
    }
    @objc(initWithTemperature:tint:) public init(temperature: Double, tint: Double) {
        storage = ThreeHelpers.WhiteBalanceParams(temperature: temperature, tint: tint)
        super.init()
    }
}
