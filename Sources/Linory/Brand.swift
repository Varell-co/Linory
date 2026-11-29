import AppKit
import SwiftUI

/// Linory brand tokens and marks (Brand Identity Kit v1.0). The marks are drawn from the kit's SVG paths,
/// so they work without a resource bundle (`swift run`) and stay sharp at any size.
enum Brand {
    static let name = "Linory"
    static let ink = Color(red: 20/255, green: 22/255, blue: 27/255)
    static let waveBlue = Color(red: 67/255, green: 133/255, blue: 239/255)
    static let waveLight = Color(red: 175/255, green: 201/255, blue: 241/255)
    static let accent = Color(red: 177/255, green: 197/255, blue: 229/255)
    static let panelCornerRadius: CGFloat = 20

    /// Monochrome template glyph for the status item; macOS tints it for light, dark and highlighted states.
    /// The three ribbons are separated by thin cut-out gaps so the fold still reads at menu-bar size.
    static let menuBarImage: NSImage = {
        let size = NSSize(width: 23, height: 12) // symbol artboard 727×383
        let image = NSImage(size: size, flipped: true) { rect in
            guard let context = NSGraphicsContext.current else { return false }
            let transform = AffineTransform(scale: rect.width / RibbonShape.artboard.width)
            let paths = RibbonShape.Ribbon.allCases.map { ribbon -> NSBezierPath in
                let path = RibbonShape(ribbon: ribbon).nsPath
                path.transform(using: transform)
                path.lineWidth = 44 * rect.width / RibbonShape.artboard.width
                return path
            }
            NSColor.black.set()
            for (index, path) in paths.enumerated() {
                if index > 0 { // cut the gap in front of the ribbon behind
                    context.compositingOperation = .clear
                    path.fill()
                    path.stroke()
                    context.compositingOperation = .sourceOver
                }
                path.fill()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = name
        return image
    }()
}

/// The three-ribbon Linory symbol with its gradients, for the overlay header and Settings.
/// With `drift` > 0 it comes alive: a slow wave travels along the ribbons and a soft light glides across.
struct LinorySymbol: View, Animatable {
    /// Animation clock in seconds; only matters while `drift` > 0.
    var time: Double = 0
    /// 0 = at rest (the static logo), 1 = fully animated. Animatable so the ribbons can settle smoothly.
    var drift: Double = 0
    var animatableData: Double { get { drift } set { drift = newValue } }

    private static func rgb(_ hex: UInt32, _ opacity: Double = 1) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
            .opacity(opacity)
    }
    // Same fills as `Branding/Linory_Symbol_Gradient.svg`. SwiftUI spreads a shape's gradient over its whole frame,
    // so the SVG's per-ribbon bounding-box coordinates are mapped onto the full artboard here.
    private static let backFill = EllipticalGradient(stops: [
        .init(color: rgb(0xA8A3F6), location: 0), .init(color: rgb(0xC4C0F9), location: 0.55), .init(color: rgb(0xECEBFD), location: 1),
    ], center: UnitPoint(x: 0.747, y: 0.272), endRadiusFraction: 0.44)
    /// Runs across the band; the hard step at 0.28 is the seam where the back ribbon passes behind.
    private static let midFill = LinearGradient(stops: [
        .init(color: rgb(0xD3E8FD), location: 0), .init(color: rgb(0xA2CBF9), location: 0.14),
        .init(color: rgb(0x4F8BEC), location: 0.25), .init(color: rgb(0x2E6BE2), location: 0.28),
        .init(color: rgb(0x5A70E8), location: 0.282), .init(color: rgb(0x4555DC), location: 0.42),
        .init(color: rgb(0x5B56E9), location: 0.62), .init(color: rgb(0x9386F5), location: 0.8), .init(color: rgb(0xD6D0FA), location: 1),
    ], startPoint: UnitPoint(x: 0.165, y: 0.366), endPoint: UnitPoint(x: 0.770, y: 1.198))
    private static let midShade = LinearGradient(stops: [
        .init(color: rgb(0x14209E, 0.3), location: 0), .init(color: rgb(0x14209E, 0), location: 0.45),
        .init(color: .white.opacity(0), location: 0.6), .init(color: .white.opacity(0.5), location: 1),
    ], startPoint: UnitPoint(x: 0.5, y: 0.345), endPoint: UnitPoint(x: 0.5, y: 0.796))
    private static let frontFill = LinearGradient(stops: [
        .init(color: rgb(0x1C86FA), location: 0), .init(color: rgb(0x0A3FD8), location: 0.55), .init(color: rgb(0x001C9E), location: 1),
    ], startPoint: UnitPoint(x: 0.014, y: 0.974), endPoint: UnitPoint(x: 0.257, y: 0.658))
    private static let frontGlow = LinearGradient(stops: [
        .init(color: rgb(0x7F9BF3, 0), location: 0.45), .init(color: rgb(0x8FA8F5, 0.75), location: 1),
    ], startPoint: UnitPoint(x: 0.014, y: 0.85), endPoint: UnitPoint(x: 0.499, y: 0.85))

    /// Wave phase: one swell travels along the ribbons every 4.8 s. All ribbons share it so their seams stay closed.
    private var phase: Double { time * 2 * .pi / 4.8 }
    private func ribbon(_ ribbon: RibbonShape.Ribbon) -> RibbonShape {
        RibbonShape(ribbon: ribbon, ripple: 11 * drift, phase: phase)
    }

    var body: some View {
        ZStack {
            ribbon(.back).fill(Self.backFill)
            ribbon(.mid).fill(Self.midFill)
            ribbon(.mid).fill(Self.midShade)
            ribbon(.front).fill(Self.frontFill)
            ribbon(.front).fill(Self.frontGlow)
        }
        .overlay { if drift > 0 { sheen } }
        .aspectRatio(RibbonShape.artboard, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// A soft band of light crossing the ribbons once every 6 s, clipped to their shape.
    private var sheen: some View {
        GeometryReader { geo in
            let cycle = time.truncatingRemainder(dividingBy: 6) / 1.8 // sweep takes 1.8 s, then rests
            let band = geo.size.width * 0.6
            LinearGradient(colors: [.white.opacity(0), .white.opacity(0.3), .white.opacity(0)],
                           startPoint: .leading, endPoint: .trailing)
                .frame(width: band)
                .rotationEffect(.degrees(18))
                .offset(x: -band + (geo.size.width + band) * Motion.easeInOut(min(1, cycle)))
                .opacity(cycle < 1 ? drift : 0)
                .blendMode(.plusLighter)
        }
        .mask { ZStack { ForEach(RibbonShape.Ribbon.allCases, id: \.self) { ribbon($0) } } }
        .allowsHitTesting(false)
    }
}

/// One ribbon from the 727×383 symbol artboard (`Branding/Linory_Symbol_Gradient.svg`), scaled to the frame.
/// `ripple` bends it along a travelling sine wave (in artboard units); every point moves vertically by the
/// same function of x, so shared edges between ribbons stay together.
private struct RibbonShape: Shape {
    enum Ribbon: CaseIterable { case back, mid, front }
    static let artboard = CGSize(width: 727, height: 383)

    let ribbon: Ribbon
    var ripple: Double = 0
    var phase: Double = 0

    /// Start point, then segments: 2 values = line to, 6 values = cubic curve (control 1, control 2, end).
    private var outline: [[CGFloat]] {
        switch ribbon {
        // Runs on behind the middle band down to the front one; its left edge is the seam seen through the band.
        case .back: [[205, 282], [290, 165, 380, 10, 520, 10], [717, 10], [645, 150], [625, 190, 575, 305, 480, 305],
                     [415, 305, 365, 293, 325, 280], [280, 266, 240, 262, 205, 282]]
        case .mid: [[75, 267], [115, 185, 175, 132, 265, 132], [385, 132, 505, 185, 585, 185], [615, 185, 635, 165, 645, 150],
                    [625, 190, 575, 305, 480, 305], [415, 305, 365, 293, 325, 280], [245, 255, 155, 245, 75, 267]]
        case .front: [[10, 373], [30, 340, 50, 305, 75, 267], [155, 245, 245, 255, 325, 280], [363, 292], [335, 340, 295, 373, 215, 373]]
        }
    }

    private func trace(_ point: (CGFloat, CGFloat) -> CGPoint, move: (CGPoint) -> Void, line: (CGPoint) -> Void,
                       curve: (CGPoint, CGPoint, CGPoint) -> Void) {
        let o = outline
        move(point(o[0][0], o[0][1]))
        for s in o.dropFirst() {
            if s.count == 2 { line(point(s[0], s[1])) }
            else { curve(point(s[0], s[1]), point(s[2], s[3]), point(s[4], s[5])) }
        }
    }

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / Self.artboard.width, sy = rect.height / Self.artboard.height
        var path = Path()
        trace({ x, y in
            let bend = ripple * sin(Double(x) / Self.artboard.width * 2 * .pi - phase)
            return CGPoint(x: rect.minX + x * sx, y: rect.minY + (y + bend) * sy)
        }, move: { path.move(to: $0) }, line: { path.addLine(to: $0) },
           curve: { path.addCurve(to: $2, control1: $0, control2: $1) })
        path.closeSubpath()
        return path
    }

    /// Unscaled, unrippled outline in artboard units, for AppKit drawing.
    var nsPath: NSBezierPath {
        let path = NSBezierPath()
        trace({ CGPoint(x: $0, y: $1) }, move: { path.move(to: $0) }, line: { path.line(to: $0) },
              curve: { path.curve(to: $2, controlPoint1: $0, controlPoint2: $1) })
        path.close()
        return path
    }
}

/// Frosted glass behind the overlay and Settings: real behind-window blur plus the brand's ink-blue tint.
struct GlassBackground: View {
    var cornerRadius: CGFloat
    /// 0 = no glass at all (floating text), 1 = full glass.
    var strength: Double

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            VisualEffectBlur().opacity(strength)
            shape.fill(LinearGradient(colors: [Color(red: 0.16, green: 0.19, blue: 0.27), Brand.ink],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
                .opacity(0.72 * strength)
            // Light catching the top edge, as in the brand concept.
            shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.28), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                .opacity(strength)
        }
        .clipShape(shape)
    }
}

private struct VisualEffectBlur: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        view.appearance = NSAppearance(named: .darkAqua)
        return view
    }
    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}

/// The highlight behind the current lyric line: a soft glass pill.
struct LyricHighlight: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        shape.fill(LinearGradient(colors: [.white.opacity(0.16), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom))
            .overlay(shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.3), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: 1))
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
    }
}

/// Native panel background: Liquid Glass on macOS 26+, the standard popover material before that.
/// Follows the system Light/Dark appearance.
struct SystemPanelBackground: View {
    var cornerRadius: CGFloat
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            Color.clear.glassEffect(.regular, in: shape)
        } else {
            SystemMaterial().clipShape(shape)
        }
        #else
        SystemMaterial().clipShape(shape)
        #endif
    }
}

private struct SystemMaterial: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }
    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}

/// Motion tokens. Strong ease-out for things appearing; an interruptible spring for lines that move.
enum Motion {
    static func easeOut(_ duration: Double) -> Animation { .timingCurve(0.23, 1, 0.32, 1, duration: duration) }
    /// New song: rare, so it may take a little longer and feel special.
    static let reveal = easeOut(0.55)
    /// Line changes happen every few seconds: a spring keeps velocity when lines come quickly.
    static let lineChange = Animation.spring(response: 0.48, dampingFraction: 0.88)
    static let press = easeOut(0.14)
    /// Smoothstep easing for values driven by a clock rather than by a SwiftUI animation.
    static func easeInOut(_ x: Double) -> Double { x * x * (3 - 2 * x) }
}

/// Fades, lifts and un-blurs content in when it appears. Give the container a new `.id` to replay it
/// (e.g. per song), so each song gets its own entrance.
struct Reveal: ViewModifier {
    var delay: Double = 0
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let moving = !shown && !reduceMotion
        content
            .opacity(shown ? 1 : 0)
            .offset(y: moving ? 8 : 0)
            .blur(radius: moving ? 6 : 0)
            .onAppear { withAnimation(Motion.reveal.delay(delay)) { shown = true } }
    }
}

/// The old song drifts up and blurs away while the new one comes in.
private struct ExitEffect: ViewModifier {
    let progress: Double
    func body(content: Content) -> some View {
        content.opacity(1 - progress).offset(y: -10 * progress).blur(radius: 6 * progress)
    }
}

extension AnyTransition {
    /// Insertion is handled by `Reveal` (staggered); removal drifts up and blurs out.
    static var songSwap: AnyTransition {
        .asymmetric(insertion: .identity, removal: .modifier(active: ExitEffect(progress: 1), identity: ExitEffect(progress: 0)))
    }
}

/// Lets the borderless overlay be dragged from any spot that is not a control.
/// (`isMovableByWindowBackground` does not reach through SwiftUI content.)
struct WindowDragArea: NSViewRepresentable {
    final class DragView: NSView {
        override func mouseDown(with event: NSEvent) { window?.performDrag(with: event) }
        override var mouseDownCanMoveWindow: Bool { true }
    }
    func makeNSView(context: Context) -> DragView { DragView() }
    func updateNSView(_ view: DragView, context: Context) {}
}

/// Subtle scale-down while pressed, so every click feels heard.
struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.94
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// Three dots that fill one after another while waiting for singing (intro, instrumental break),
/// breathing gently so the wait feels alive.
struct BreakDots: View {
    let progress: Double
    let time: TimeInterval
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let breathe = reduceMotion ? 1 : 1 + 0.06 * sin(time * 2 * .pi / 1.8)
        HStack(spacing: size * 0.3) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(.primary)
                    .frame(width: size * 0.32, height: size * 0.32)
                    .opacity(0.22 + 0.78 * min(1, max(0, progress * 3 - Double(i))))
            }
        }
        .scaleEffect(breathe, anchor: .leading)
        .frame(height: size * 1.2, alignment: .leading)
        .accessibilityLabel("♪")
    }
}
