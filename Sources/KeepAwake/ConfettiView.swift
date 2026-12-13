import AppKit
import QuartzCore
import SwiftUI

struct ConfettiView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !reduceMotion {
            ConfettiEmitterRepresentable()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
        }
    }
}

private struct ConfettiEmitterRepresentable: NSViewRepresentable {
    func makeNSView(context: Context) -> ConfettiEmitterView {
        ConfettiEmitterView()
    }

    func updateNSView(_ nsView: ConfettiEmitterView, context: Context) {}
}

private final class ConfettiEmitterView: NSView {
    private let emitter = CAEmitterLayer()
    private var didStart = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.addSublayer(emitter)
        configureEmitter()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        emitter.frame = bounds
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.minY + 16)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard window != nil, !didStart else { return }
        didStart = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.startBurst()
        }
    }

    private func configureEmitter() {
        emitter.emitterShape = .point
        emitter.renderMode = .unordered
        emitter.birthRate = 0
        emitter.beginTime = CACurrentMediaTime()

        let colors = [
            NSColor(red: 0.16, green: 0.48, blue: 0.96, alpha: 1),
            NSColor(red: 0.98, green: 0.72, blue: 0.18, alpha: 1),
            NSColor(red: 0.20, green: 0.78, blue: 0.82, alpha: 1),
            NSColor(red: 0.96, green: 0.36, blue: 0.34, alpha: 1),
            NSColor(red: 0.62, green: 0.42, blue: 0.90, alpha: 1),
            NSColor(red: 0.98, green: 0.88, blue: 0.60, alpha: 1),
            NSColor.white
        ]

        emitter.emitterCells = colors.enumerated().map { index, color in
            let cell = CAEmitterCell()
            cell.birthRate = 80
            cell.lifetime = 2
            cell.lifetimeRange = 0.35
            cell.velocity = 520
            cell.velocityRange = 180
            cell.emissionLongitude = .pi / 2
            cell.emissionRange = .pi / 3
            cell.yAcceleration = -650
            cell.spin = 3
            cell.spinRange = 5
            cell.scale = 0.75
            cell.scaleRange = 0.35
            cell.scaleSpeed = -0.08
            cell.alphaSpeed = -0.45
            cell.contents = particleImage(color: color, kind: index % 3)
            return cell
        }
    }

    private func startBurst() {
        emitter.frame = bounds
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.minY + 16)
        emitter.birthRate = 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.emitter.birthRate = 0
        }
    }

    private func particleImage(color: NSColor, kind: Int) -> CGImage? {
        let size = NSSize(width: 12, height: 12)
        let image = NSImage(size: size)
        image.lockFocus()
        color.setFill()

        switch kind {
        case 0:
            NSBezierPath(roundedRect: NSRect(x: 2, y: 1, width: 8, height: 10), xRadius: 1, yRadius: 1).fill()
        case 1:
            NSBezierPath(ovalIn: NSRect(x: 2, y: 2, width: 8, height: 8)).fill()
        default:
            NSBezierPath(roundedRect: NSRect(x: 4, y: 0, width: 4, height: 12), xRadius: 1, yRadius: 1).fill()
        }

        image.unlockFocus()
        var proposedRect = NSRect(origin: .zero, size: size)
        return image.cgImage(forProposedRect: &proposedRect, context: nil, hints: nil)
    }
}
