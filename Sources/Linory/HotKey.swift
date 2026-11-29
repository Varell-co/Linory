import Carbon

/// A global ⌥⇧ hotkey via Carbon, the only API that works without Accessibility permission.
final class HotKey {
    private let keyCode: Int
    private let id: UInt32
    private var ref: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private var handler: (() -> Void)?
    private static let signature: OSType = 0x4C595243

    /// `keyCode` is a `kVK_` position, so the shortcut sits on the same key on every layout.
    init(keyCode: Int, id: UInt32) {
        self.keyCode = keyCode
        self.id = id
    }

    /// Returns false when the handler or the key combination could not be registered.
    func register(handler: @escaping () -> Void) -> Bool {
        unregister()
        self.handler = handler
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let context = Unmanaged.passUnretained(self).toOpaque()
        let handlerStatus = InstallEventHandler(GetApplicationEventTarget(), { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            let hotKey = Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue()
            var eventID = EventHotKeyID()
            let status = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &eventID)
            // Every HotKey sees every press; each handles only its own id.
            guard status == noErr, eventID.signature == HotKey.signature, eventID.id == hotKey.id else { return OSStatus(eventNotHandledErr) }
            hotKey.handler?()
            return noErr
        }, 1, &eventType, context, &handlerRef)
        guard handlerStatus == noErr else { return false }
        let hotKeyID = EventHotKeyID(signature: Self.signature, id: id)
        guard RegisterEventHotKey(UInt32(keyCode), UInt32(optionKey | shiftKey), hotKeyID, GetApplicationEventTarget(), 0, &ref) == noErr else {
            unregister()
            return false
        }
        return true
    }

    func unregister() {
        if let ref { UnregisterEventHotKey(ref) }
        if let handlerRef { RemoveEventHandler(handlerRef) }
        ref = nil; handlerRef = nil
    }
}
