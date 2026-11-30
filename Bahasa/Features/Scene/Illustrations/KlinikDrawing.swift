import SwiftUI

/// A small, calm clinic: a window with a palm outside, an eye chart, a ticking clock, a desk with a
/// laptop and a steaming cup, and Dokter Ayu in her white coat holding out a packet of medicine.
struct KlinikDrawing: PlaceDrawing {
    var speaking: Bool
    var expression: CharacterExpression
    var busy: Bool
    var compact: Bool

    private let wall = Color(hex: 0xE6EEF2)
    private let floor = Color(hex: 0xDCD3C2)
    private let wood = Color(hex: 0x9A6B48)

    func draw(_ ctx: inout GraphicsContext, frame f: IlloFrame, t: Double) {
        ctx.fill(Path(CGRect(x: f.left, y: f.top, width: f.width, height: 214 - f.top)), with: .color(wall))
        ctx.fill(Path(CGRect(x: f.left, y: 176, width: f.width, height: 38)), with: .color(Theme.laut.opacity(0.12)))
        ctx.fill(Path(CGRect(x: f.left, y: 206, width: f.width, height: max(60, f.bottomY - 196))), with: .color(floor))
        var tiles = Path()
        for x in stride(from: f.left, through: f.right, by: 30) {
            tiles.move(to: CGPoint(x: x, y: 206)); tiles.addLine(to: CGPoint(x: x, y: f.bottomY + 10))
        }
        ctx.stroke(tiles, with: .color(.black.opacity(0.05)), lineWidth: 1)

        window(&ctx, t: t)
        eyeChart(&ctx)
        clock(&ctx, t: t)
        plant(&ctx, at: CGPoint(x: 52, y: 232), t: t)

        Cast.figure("dokter-ayu")
            .draw(&ctx, head: CGPoint(x: 206, y: 112), t: t, speaking: speaking, expression: expression,
                  pace: busy ? 1.6 : 1,
                  gesture: .holding(CGPoint(x: 248, y: 160)) { ctx, p in packet(&ctx, at: p, t: t) })
        stethoscope(&ctx, t: t)
        desk(&ctx, t: t)
    }

    private func window(_ ctx: inout GraphicsContext, t: Double) {
        let r = CGRect(x: 292, y: 36, width: 84, height: 96)
        ctx.fill(Path(roundedRect: r, cornerRadius: 4), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xBFE1EA), Color(hex: 0xF3E6C8)]), startPoint: CGPoint(x: 0, y: r.minY), endPoint: CGPoint(x: 0, y: r.maxY)))
        var inside = ctx
        inside.clip(to: Path(roundedRect: r, cornerRadius: 4))
        // A palm frond swaying outside.
        let sway = sin(t * 1.2) * 4
        for k in 0..<5 {
            var leaf = Path()
            let base = CGPoint(x: r.maxX - 6, y: r.minY + 20)
            let a = Double.pi * (0.75 + Double(k) * 0.12)
            leaf.move(to: base)
            leaf.addQuadCurve(to: CGPoint(x: base.x + cos(a) * 56 + sway, y: base.y + sin(a) * 40 + 10),
                              control: CGPoint(x: base.x + cos(a) * 30, y: base.y - 10))
            inside.stroke(leaf, with: .color(Theme.sawah.opacity(0.75)), style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
        // Blinds, half down.
        for k in 0..<5 {
            inside.fill(Path(CGRect(x: r.minX, y: r.minY + Double(k) * 7, width: r.width, height: 4)), with: .color(Theme.card.opacity(0.9)))
        }
        ctx.stroke(Path(roundedRect: r, cornerRadius: 4), with: .color(Theme.card), lineWidth: 5)
        ctx.fill(Path(CGRect(x: r.midX - 1.5, y: r.minY + 36, width: 3, height: r.height - 36)), with: .color(Theme.card))
    }

    private func eyeChart(_ ctx: inout GraphicsContext) {
        let r = CGRect(x: 30, y: 34, width: 56, height: 84)
        ctx.fill(Path(roundedRect: r, cornerRadius: 3), with: .color(.white))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 3), with: .color(Theme.line.darker(0.1)), lineWidth: 1.2)
        let rows: [(String, CGFloat)] = [("E", 18), ("F P", 12), ("T O Z", 8.5), ("L P E D", 6.5), ("P E C F D", 5)]
        var y = r.minY + 13
        for (k, (letters, size)) in rows.enumerated() {
            ctx.draw(Text(letters).font(.system(size: size, weight: .heavy, design: .rounded)).foregroundColor(Theme.ink), at: CGPoint(x: r.midX, y: y))
            if k == 3 { ctx.fill(Path(CGRect(x: r.minX + 8, y: y + 5, width: r.width - 16, height: 1.5)), with: .color(Theme.sambal.opacity(0.7))) }
            y += size + 5
        }
    }

    private func clock(_ ctx: inout GraphicsContext, t: Double) {
        let c = CGPoint(x: 142, y: 50)
        ctx.fill(Path(ellipseIn: CGRect(x: c.x - 15, y: c.y - 15, width: 30, height: 30)), with: .color(.white))
        ctx.stroke(Path(ellipseIn: CGRect(x: c.x - 15, y: c.y - 15, width: 30, height: 30)), with: .color(Theme.laut), lineWidth: 2.5)
        let minute = t * 0.6, hour = t * 0.05
        var hands = Path()
        hands.move(to: c); hands.addLine(to: CGPoint(x: c.x + sin(minute) * 11, y: c.y - cos(minute) * 11))
        hands.move(to: c); hands.addLine(to: CGPoint(x: c.x + sin(hour) * 7, y: c.y - cos(hour) * 7))
        ctx.stroke(hands, with: .color(Theme.ink), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
    }

    private func stethoscope(_ ctx: inout GraphicsContext, t: Double) {
        let bob = sin(t * 1.6 * (busy ? 1.6 : 1)) * 1.2
        var tube = Path()
        tube.move(to: CGPoint(x: 194, y: 136 + bob))
        tube.addQuadCurve(to: CGPoint(x: 200, y: 168 + bob), control: CGPoint(x: 188, y: 156 + bob))
        tube.move(to: CGPoint(x: 218, y: 136 + bob))
        tube.addQuadCurve(to: CGPoint(x: 204, y: 168 + bob), control: CGPoint(x: 222, y: 158 + bob))
        ctx.stroke(tube, with: .color(Theme.indigo), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
        ctx.fill(Path(ellipseIn: CGRect(x: 197, y: 166 + bob, width: 10, height: 10)), with: .color(Color(hex: 0xB9C0C8)))
    }

    private func desk(_ ctx: inout GraphicsContext, t: Double) {
        let top = CGRect(x: 104, y: 180, width: 196, height: 8)
        ctx.fill(Path(CGRect(x: top.minX + 6, y: top.maxY, width: top.width - 12, height: 46)), with: .color(wood.darker(0.1)))
        ctx.fill(Path(roundedRect: top, cornerRadius: 3), with: .color(wood))
        // Laptop.
        var lid = Path()
        lid.move(to: CGPoint(x: 126, y: 180)); lid.addLine(to: CGPoint(x: 120, y: 152))
        lid.addLine(to: CGPoint(x: 160, y: 152)); lid.addLine(to: CGPoint(x: 166, y: 180)); lid.closeSubpath()
        ctx.fill(lid, with: .color(Color(hex: 0x5B606A)))
        ctx.fill(Path(CGRect(x: 118, y: 178, width: 52, height: 3)), with: .color(Color(hex: 0x8C919A)))
        // A cup of tea, steaming.
        ctx.fill(Path(roundedRect: CGRect(x: 270, y: 166, width: 16, height: 14), cornerRadius: 3), with: .color(Theme.card))
        ctx.stroke(Path(roundedRect: CGRect(x: 270, y: 166, width: 16, height: 14), cornerRadius: 3), with: .color(Theme.line.darker(0.15)), lineWidth: 1)
        Illo.puffs(&ctx, from: CGPoint(x: 278, y: 162), t: t)
        // Name plate.
        ctx.fill(Path(roundedRect: CGRect(x: 176, y: 194, width: 52, height: 14), cornerRadius: 2), with: .color(Theme.card))
        ctx.draw(Text("dr. AYU").font(.system(size: 8, weight: .black, design: .rounded)).foregroundColor(Theme.laut), at: CGPoint(x: 202, y: 201))
    }

    private func plant(_ ctx: inout GraphicsContext, at p: CGPoint, t: Double) {
        for k in 0..<6 {
            let a = -Double.pi / 2 + (Double(k) - 2.5) * 0.32 + sin(t * 1.1 + Double(k)) * 0.04
            let len = 40.0 + Double(k % 2) * 10
            var leaf = Path()
            leaf.move(to: CGPoint(x: p.x, y: p.y - 22))
            leaf.addQuadCurve(to: CGPoint(x: p.x + cos(a) * len, y: p.y - 22 + sin(a) * len),
                              control: CGPoint(x: p.x + cos(a) * len * 0.4 - 4, y: p.y - 30))
            ctx.stroke(leaf, with: .color(Theme.sawah), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }
        ctx.fill(Path(roundedRect: CGRect(x: p.x - 15, y: p.y - 26, width: 30, height: 28), cornerRadius: 6), with: .color(Theme.card))
        ctx.fill(Path(CGRect(x: p.x - 15, y: p.y - 16, width: 30, height: 4)), with: .color(Theme.laut.opacity(0.6)))
    }

    private func packet(_ ctx: inout GraphicsContext, at p: CGPoint, t: Double) {
        var c = ctx
        c.translateBy(x: p.x + 2, y: p.y - 8)
        c.rotate(by: .radians(-0.08 + sin(t * 2.4) * 0.05))
        let r = CGRect(x: 0, y: -8, width: 20, height: 15)
        c.fill(Path(roundedRect: r, cornerRadius: 2), with: .color(.white))
        c.stroke(Path(roundedRect: r, cornerRadius: 2), with: .color(Theme.line.darker(0.2)), lineWidth: 0.8)
        var plus = Path()
        plus.addRect(CGRect(x: 8.5, y: -5, width: 3, height: 9))
        plus.addRect(CGRect(x: 5.5, y: -2, width: 9, height: 3))
        c.fill(plus, with: .color(Theme.jambu))
    }
}
