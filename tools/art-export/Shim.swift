// macOS stand-ins for the iOS-only helpers the drawings use (Theme shades, Kawung, expressions).
import SwiftUI
import AppKit

enum CharacterExpression: Equatable { case neutral, happy, confused }

extension Color {
    func lighter(_ amount: CGFloat) -> Color { shifted(amount) }
    func darker(_ amount: CGFloat) -> Color { shifted(-amount) }
    private func shifted(_ amount: CGFloat) -> Color {
        let c = NSColor(self).usingColorSpace(.sRGB) ?? .black
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, o: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &o)
        func f(_ c: CGFloat) -> CGFloat { amount > 0 ? c + (1 - c) * amount : c * (1 + amount) }
        return Color(.sRGB, red: f(r), green: f(g), blue: f(b), opacity: o)
    }
}

enum Kawung {
    /// Draws one four-petal kawung flower centred on `center`, `size` across.
    static func draw(
        in ctx: GraphicsContext,
        center: CGPoint,
        size: CGFloat,
        angle: Angle = .zero,
        color: Color,
        filled: Bool,
        lineWidth: CGFloat = 1.4
    ) {
        var ctx = ctx
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: angle)
        let s = size / 0.9
        let petals: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (-0.2, 0, 0.30, 0.50),
            (0.2, 0, 0.30, 0.50),
            (0, -0.2, 0.50, 0.30),
            (0, 0.2, 0.50, 0.30)
        ]
        for (dx, dy, w, h) in petals {
            let rect = CGRect(x: (dx - w / 2) * s, y: (dy - h / 2) * s, width: w * s, height: h * s)
            let path = Path(ellipseIn: rect)
            if filled {
                ctx.fill(path, with: .color(color))
            } else {
                ctx.stroke(path, with: .color(color), lineWidth: lineWidth)
            }
        }
        let dot = CGRect(x: -s * 0.045, y: -s * 0.045, width: s * 0.09, height: s * 0.09)
        ctx.fill(Path(ellipseIn: dot), with: .color(color))
    }
}
