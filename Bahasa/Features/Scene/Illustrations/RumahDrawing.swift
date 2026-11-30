import SwiftUI

/// Outside a rented house on a hot afternoon: a tiled roof edge, a window with curtains, a tired
/// air-con unit dripping into a puddle, a frangipani tree, a red toolbox, and Pak Ketut with a screwdriver.
struct RumahDrawing: PlaceDrawing {
    var speaking: Bool
    var expression: CharacterExpression
    var busy: Bool
    var compact: Bool

    private let wall = Color(hex: 0xF1E4CB)
    private let roof = Color(hex: 0xB9532F)
    private let tile = Color(hex: 0xD8C9AC)

    func draw(_ ctx: inout GraphicsContext, frame f: IlloFrame, t: Double) {
        Illo.sky(&ctx, f, top: Color(hex: 0xF4D9A6), bottom: Color(hex: 0xF6EBD7))
        Illo.sun(&ctx, t: t, center: CGPoint(x: 356, y: 38))
        Illo.clouds(&ctx, f, t: t, count: compact ? 1 : 2)

        // The house wall and roof edge.
        let house = CGRect(x: f.left, y: 46, width: 310 - f.left, height: 172)
        ctx.fill(Path(house), with: .color(wall))
        ctx.fill(Path(CGRect(x: f.left, y: 30, width: 322 - f.left, height: 18)), with: .color(roof))
        var ridges = Path()
        for x in stride(from: f.left, through: 322, by: 14) {
            ridges.move(to: CGPoint(x: x, y: 30)); ridges.addLine(to: CGPoint(x: x, y: 48))
        }
        ctx.stroke(ridges, with: .color(.black.opacity(0.12)), lineWidth: 1)
        ctx.fill(Path(CGRect(x: f.left, y: 196, width: 310 - f.left, height: 22)), with: .color(Theme.kopi.opacity(0.18)))

        window(&ctx, t: t)
        airCon(&ctx, t: t)
        frangipani(&ctx, t: t)
        Illo.ground(&ctx, f, y: 214, color: tile)
        var joints = Path()
        for x in stride(from: f.left, through: f.right, by: 26) {
            joints.move(to: CGPoint(x: x, y: 214)); joints.addLine(to: CGPoint(x: x, y: f.bottomY + 10))
        }
        ctx.stroke(joints, with: .color(.black.opacity(0.06)), lineWidth: 1)
        puddle(&ctx, t: t)

        Cast.figure("pak-ketut")
            .draw(&ctx, head: CGPoint(x: 252, y: 112), t: t, speaking: speaking, expression: expression,
                  pace: busy ? 1.6 : 1,
                  gesture: .holding(CGPoint(x: 292, y: 136)) { ctx, p in screwdriver(&ctx, at: p, t: t) })
        lowWall(&ctx, t: t)
        toolbox(&ctx, at: CGPoint(x: 318, y: 232))
    }

    /// A low garden wall with potted plants, in front of Pak Ketut.
    private func lowWall(_ ctx: inout GraphicsContext, t: Double) {
        let r = CGRect(x: 192, y: 160, width: 104, height: 58)
        ctx.fill(Path(r), with: .color(Color(hex: 0xC9B79A)))
        var bricks = Path()
        for (row, y) in stride(from: r.minY + 12, to: r.maxY, by: 12).enumerated() {
            bricks.move(to: CGPoint(x: r.minX, y: y)); bricks.addLine(to: CGPoint(x: r.maxX, y: y))
            for x in stride(from: r.minX + (row % 2 == 0 ? 0 : 12), to: r.maxX, by: 24) {
                bricks.move(to: CGPoint(x: x, y: y - 12)); bricks.addLine(to: CGPoint(x: x, y: y))
            }
        }
        ctx.stroke(bricks, with: .color(.black.opacity(0.08)), lineWidth: 1)
        ctx.fill(Path(roundedRect: CGRect(x: r.minX - 4, y: r.minY - 6, width: r.width + 8, height: 8), cornerRadius: 2), with: .color(Color(hex: 0xB3A285)))
        for (k, x) in [206.0].enumerated() {
            for leaf in 0..<4 {
                let a = -Double.pi / 2 + (Double(leaf) - 1.5) * 0.45 + sin(t * 1.2 + Double(k + leaf)) * 0.05
                var l = Path()
                l.move(to: CGPoint(x: x, y: r.minY - 16))
                l.addLine(to: CGPoint(x: x + cos(a) * 18, y: r.minY - 16 + sin(a) * 18))
                ctx.stroke(l, with: .color(Theme.sawah), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            }
            ctx.fill(Path(roundedRect: CGRect(x: x - 9, y: r.minY - 18, width: 18, height: 14), cornerRadius: 3), with: .color(Theme.sambal.opacity(0.85)))
        }
    }

    private func window(_ ctx: inout GraphicsContext, t: Double) {
        let r = CGRect(x: 30, y: 82, width: 70, height: 84)
        ctx.fill(Path(r), with: .color(Color(hex: 0x6E8E9A).opacity(0.55)))
        let breeze = sin(t * 1.3) * 3
        var left = Path()
        left.move(to: CGPoint(x: r.minX, y: r.minY))
        left.addLine(to: CGPoint(x: r.minX + 22 + breeze, y: r.minY))
        left.addQuadCurve(to: CGPoint(x: r.minX + 12, y: r.maxY), control: CGPoint(x: r.minX + 8 + breeze, y: r.midY))
        left.addLine(to: CGPoint(x: r.minX, y: r.maxY)); left.closeSubpath()
        var right = Path()
        right.move(to: CGPoint(x: r.maxX, y: r.minY))
        right.addLine(to: CGPoint(x: r.maxX - 22 + breeze, y: r.minY))
        right.addQuadCurve(to: CGPoint(x: r.maxX - 12, y: r.maxY), control: CGPoint(x: r.maxX - 8 + breeze, y: r.midY))
        right.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); right.closeSubpath()
        ctx.fill(left, with: .color(Theme.jambu.opacity(0.75)))
        ctx.fill(right, with: .color(Theme.jambu.opacity(0.75)))
        ctx.stroke(Path(r), with: .color(Color(hex: 0x8A5E3F)), lineWidth: 4)
        ctx.fill(Path(CGRect(x: r.minX - 6, y: r.maxY, width: r.width + 12, height: 5)), with: .color(Color(hex: 0x8A5E3F)))
    }

    private func airCon(_ ctx: inout GraphicsContext, t: Double) {
        let r = CGRect(x: 138, y: 62, width: 96, height: 30)
        ctx.fill(Path(roundedRect: r, cornerRadius: 6), with: .color(.white))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 6), with: .color(Theme.line.darker(0.2)), lineWidth: 1.5)
        var vents = Path()
        for k in 0..<3 {
            vents.move(to: CGPoint(x: r.minX + 10, y: r.maxY - 10 + Double(k) * 3))
            vents.addLine(to: CGPoint(x: r.maxX - 10, y: r.maxY - 10 + Double(k) * 3))
        }
        ctx.stroke(vents, with: .color(Theme.inkSoft.opacity(0.5)), lineWidth: 1)
        // A red light: it's broken.
        let blink = sin(t * 4) > 0 ? 1.0 : 0.35
        ctx.fill(Path(ellipseIn: CGRect(x: r.maxX - 14, y: r.minY + 7, width: 5, height: 5)), with: .color(Theme.salah.opacity(blink)))
        // Drips falling from the corner.
        for k in 0..<3 {
            let phase = (t * 0.7 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            let y = r.maxY + 4 + phase * 116
            ctx.fill(Path(ellipseIn: CGRect(x: r.minX + 18, y: y, width: 4, height: 6)), with: .color(Theme.laut.opacity(0.75 * (1 - phase * 0.4))))
        }
    }

    private func puddle(_ ctx: inout GraphicsContext, t: Double) {
        let w = 34 + sin(t * 2) * 3
        ctx.fill(Path(ellipseIn: CGRect(x: 158 - w / 2 + 2, y: 218, width: w, height: 7)), with: .color(Theme.laut.opacity(0.3)))
    }

    private func frangipani(_ ctx: inout GraphicsContext, t: Double) {
        var trunk = Path()
        trunk.move(to: CGPoint(x: 362, y: 218))
        trunk.addQuadCurve(to: CGPoint(x: 352, y: 120), control: CGPoint(x: 372, y: 170))
        trunk.move(to: CGPoint(x: 360, y: 160))
        trunk.addQuadCurve(to: CGPoint(x: 392, y: 118), control: CGPoint(x: 384, y: 150))
        ctx.stroke(trunk, with: .color(Color(hex: 0x9C8A78)), style: StrokeStyle(lineWidth: 7, lineCap: .round))
        for (x, y) in [(352.0, 112.0), (392, 110), (336, 128), (376, 98)] {
            ctx.fill(Path(ellipseIn: CGRect(x: x - 18, y: y - 10, width: 36, height: 22)), with: .color(Theme.sawah.opacity(0.85)))
        }
        for (k, p) in [(352.0, 104.0), (370, 112), (392, 102), (340, 122), (380, 92)].enumerated() {
            let s = 1 + sin(t * 1.5 + Double(k)) * 0.06
            for petal in 0..<5 {
                let a = Double(petal) * 2 * .pi / 5 + t * 0.1
                let c = CGPoint(x: p.0 + cos(a) * 3.2 * s, y: p.1 + sin(a) * 3.2 * s)
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - 2.6, y: c.y - 2.6, width: 5.2, height: 5.2)), with: .color(.white))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: p.0 - 1.6, y: p.1 - 1.6, width: 3.2, height: 3.2)), with: .color(Theme.kunyit))
        }
    }

    private func toolbox(_ ctx: inout GraphicsContext, at p: CGPoint) {
        let r = CGRect(x: p.x - 22, y: p.y - 18, width: 44, height: 20)
        ctx.fill(Path(roundedRect: r, cornerRadius: 3), with: .color(Theme.sambal))
        ctx.fill(Path(CGRect(x: r.minX, y: r.minY + 6, width: r.width, height: 2)), with: .color(.black.opacity(0.15)))
        var handle = Path()
        handle.addRoundedRect(in: CGRect(x: p.x - 10, y: r.minY - 7, width: 20, height: 9), cornerSize: CGSize(width: 3, height: 3))
        ctx.stroke(handle, with: .color(Theme.inkSoft), lineWidth: 2.5)
    }

    private func screwdriver(_ ctx: inout GraphicsContext, at p: CGPoint, t: Double) {
        var c = ctx
        c.translateBy(x: p.x, y: p.y - 4)
        c.rotate(by: .radians(-0.6 + sin(t * 3) * 0.08))
        c.fill(Path(roundedRect: CGRect(x: -3, y: -4, width: 12, height: 8), cornerRadius: 3), with: .color(Theme.kunyit))
        c.fill(Path(CGRect(x: 9, y: -1, width: 14, height: 2)), with: .color(Color(hex: 0xA7ABB2)))
    }
}
