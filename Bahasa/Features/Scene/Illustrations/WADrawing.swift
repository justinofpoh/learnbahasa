import SwiftUI

/// Planning by text: a beach at golden hour with lazy waves, Putu on the sand with his phone,
/// and a big phone screen where the chat bubbles pop in one by one.
struct WADrawing: PlaceDrawing {
    var speaking: Bool
    var expression: CharacterExpression
    var busy: Bool
    var compact: Bool

    private let sea = Color(hex: 0x4FA3B5)
    private let sand = Color(hex: 0xEBD9B4)
    private let chatGreen = Color(hex: 0xD6F2C4)

    func draw(_ ctx: inout GraphicsContext, frame f: IlloFrame, t: Double) {
        Illo.sky(&ctx, f, top: Color(hex: 0xF6C99A), bottom: Color(hex: 0xF7E7CC))
        Illo.sun(&ctx, t: t, center: CGPoint(x: 70, y: 70), color: Color(hex: 0xEE8F4A))
        Illo.clouds(&ctx, f, t: t, count: compact ? 1 : 2)

        // Sea with slow waves, then the sand.
        ctx.fill(Path(CGRect(x: f.left, y: 140, width: f.width, height: 70)), with: .color(sea))
        for k in 0..<3 {
            var wave = Path()
            let y = 154.0 + Double(k) * 16
            let shift = (t * (8 + Double(k) * 4)).truncatingRemainder(dividingBy: 40)
            wave.move(to: CGPoint(x: f.left - 40 + shift, y: y))
            for x in stride(from: f.left - 40 + shift, through: f.right + 40, by: 20) {
                wave.addQuadCurve(to: CGPoint(x: x + 20, y: y), control: CGPoint(x: x + 10, y: y - 4))
            }
            ctx.stroke(wave, with: .color(.white.opacity(0.45)), lineWidth: 1.6)
        }
        Illo.ground(&ctx, f, y: 204, color: sand, pebbles: Theme.kopi.opacity(0.18))
        Illo.palm(&ctx, t: t, base: CGPoint(x: 26, y: 214), height: 160, phase: 0.4)

        Cast.figure("putu")
            .draw(&ctx, head: CGPoint(x: 126, y: 112), t: t, speaking: speaking, expression: expression,
                  pace: busy ? 1.6 : 1,
                  gesture: .holding(CGPoint(x: 164, y: 152)) { ctx, p in littlePhone(&ctx, at: p) })
        dune(&ctx, t: t)
        phone(&ctx, t: t)
    }

    /// A low dune with beach grass, in front of Putu.
    private func dune(_ ctx: inout GraphicsContext, t: Double) {
        var d = Path()
        d.move(to: CGPoint(x: 52, y: 214))
        d.addQuadCurve(to: CGPoint(x: 206, y: 214), control: CGPoint(x: 128, y: 118))
        d.closeSubpath()
        ctx.fill(d, with: .color(sand.darker(0.04)))
        var grass = Path()
        for (k, x) in [84.0, 96, 150, 164, 176].enumerated() {
            let sway = sin(t * 1.5 + Double(k)) * 3
            let base = CGPoint(x: x, y: 214 - (x < 120 ? (x - 52) * 0.55 : (206 - x) * 0.55))
            grass.move(to: base); grass.addQuadCurve(to: CGPoint(x: base.x + sway - 4, y: base.y - 18), control: CGPoint(x: base.x - 2, y: base.y - 10))
            grass.move(to: base); grass.addQuadCurve(to: CGPoint(x: base.x + sway + 5, y: base.y - 14), control: CGPoint(x: base.x + 3, y: base.y - 8))
        }
        ctx.stroke(grass, with: .color(Theme.sawah.opacity(0.8)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
    }

    private func littlePhone(_ ctx: inout GraphicsContext, at p: CGPoint) {
        let r = CGRect(x: p.x - 2, y: p.y - 18, width: 11, height: 20)
        ctx.fill(Path(roundedRect: r, cornerRadius: 2.5), with: .color(Theme.ink))
        ctx.fill(Path(roundedRect: r.insetBy(dx: 1.4, dy: 2), cornerRadius: 1.5), with: .color(chatGreen))
    }

    private func phone(_ ctx: inout GraphicsContext, t: Double) {
        let body = CGRect(x: 214, y: 22, width: 128, height: 214)
        ctx.fill(Path(roundedRect: body.offsetBy(dx: 4, dy: 6), cornerRadius: 22), with: .color(.black.opacity(0.12)))
        ctx.fill(Path(roundedRect: body, cornerRadius: 22), with: .color(Theme.ink))
        let screen = body.insetBy(dx: 7, dy: 8)
        ctx.fill(Path(roundedRect: screen, cornerRadius: 16), with: .color(Color(hex: 0xF3ECE0)))
        var inner = ctx
        inner.clip(to: Path(roundedRect: screen, cornerRadius: 16))

        // Header with Putu's name.
        inner.fill(Path(CGRect(x: screen.minX, y: screen.minY, width: screen.width, height: 30)), with: .color(Theme.sawah))
        inner.fill(Path(ellipseIn: CGRect(x: screen.minX + 8, y: screen.minY + 7, width: 16, height: 16)), with: .color(Color(hex: 0xBC8455)))
        inner.draw(Text("Putu").font(.system(size: 10, weight: .heavy, design: .rounded)).foregroundColor(.white),
                   at: CGPoint(x: screen.minX + 42, y: screen.minY + 15))

        // The chat, one bubble at a time, looping slowly.
        let lines: [(String, Bool)] = [("Besok jadi?", false), ("Jadi, dong!", true), ("Jam 4 di pantai", false), ("Sip! otw 🙏", true)]
        let cycle = 10.0
        // Offset so a still frame (t = 2.2) shows most of the conversation.
        let phase = (t + 5.5).truncatingRemainder(dividingBy: cycle)
        var y = screen.minY + 42
        for (k, line) in lines.enumerated() {
            let appear = 1.2 + Double(k) * 1.8
            guard phase > appear else {
                if phase > appear - 0.9 { typing(&inner, at: CGPoint(x: line.1 ? screen.maxX - 26 : screen.minX + 22, y: y + 8), t: t) }
                break
            }
            let pop = min(1, (phase - appear) / 0.25)
            let width = Double(line.0.count) * 5.6 + 16
            let x = line.1 ? screen.maxX - 8 - width : screen.minX + 8
            let r = CGRect(x: x, y: y, width: width, height: 20)
            var b = inner
            b.translateBy(x: r.midX, y: r.midY); b.scaleBy(x: pop, y: pop); b.translateBy(x: -r.midX, y: -r.midY)
            b.fill(Path(roundedRect: r, cornerRadius: 9), with: .color(line.1 ? chatGreen : .white))
            b.draw(Text(line.0).font(.system(size: 9, weight: .semibold, design: .rounded)).foregroundColor(Theme.ink),
                   at: CGPoint(x: r.midX, y: r.midY))
            y += 28
        }
        // Home bar.
        ctx.fill(Path(roundedRect: CGRect(x: body.midX - 20, y: body.maxY - 6, width: 40, height: 3), cornerRadius: 1.5),
                 with: .color(.white.opacity(0.5)))
    }

    private func typing(_ ctx: inout GraphicsContext, at p: CGPoint, t: Double) {
        ctx.fill(Path(roundedRect: CGRect(x: p.x - 14, y: p.y - 8, width: 28, height: 16), cornerRadius: 8), with: .color(.white))
        for k in 0..<3 {
            let up = max(0, sin(t * 8 - Double(k) * 0.9)) * 2
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - 8 + Double(k) * 6, y: p.y - 2 - up, width: 4, height: 4)),
                     with: .color(Theme.inkSoft.opacity(0.7)))
        }
    }
}
