import SwiftUI
import AppKit

// Renders the app's Canvas drawings to PNGs for the website (site/assets).
//   face <character-id>:<accent> …   → face-<id>.png, 540×540, neutral expression, tinted disc
//   place <name> …                   → place-<name>.png, 1200×700, still frame (t = 2.2)
// Run through tools/art-export/export.sh.

let accents: [String: Color] = ["sambal": Theme.sambal, "indigo": Theme.indigo, "kunyit": Theme.kunyit, "sawah": Theme.sawah,
                                "jambu": Theme.jambu, "laut": Theme.laut, "kopi": Theme.kopi]

@MainActor
func write(_ view: some View, scale: CGFloat, to url: URL) {
    let r = ImageRenderer(content: view)
    r.scale = scale
    guard let cg = r.cgImage, let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
        print("✗ \(url.lastPathComponent)"); return
    }
    try? png.write(to: url)
    print("wrote \(url.lastPathComponent) \(cg.width)×\(cg.height)")
}

@MainActor
func place(_ d: some PlaceDrawing) -> some View {
    Canvas { ctx, size in
        let frame = Illo.fit(&ctx, size: size, groundPad: 0)
        d.draw(&ctx, frame: frame, t: 2.2)
    }
    .frame(width: 600, height: 350)
}

@MainActor
func drawing(_ name: String) -> AnyView? {
    switch name {
    case "apotek": return AnyView(place(ApotekDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "bengkel": return AnyView(place(BengkelDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "jalan": return AnyView(place(JalanDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "kafe": return AnyView(place(KafeDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "kos": return AnyView(place(KosDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "laundry": return AnyView(place(LaundryDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "ngopi": return AnyView(place(NgopiDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "pasar": return AnyView(place(PasarDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "pura": return AnyView(place(PuraDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "rental": return AnyView(place(RentalDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "tetangga": return AnyView(place(TetanggaDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "klinik": return AnyView(place(KlinikDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "rumah": return AnyView(place(RumahDrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    case "wa": return AnyView(place(WADrawing(speaking: false, expression: .neutral, busy: false, compact: false)))
    default: return nil
    }
}

var args = Array(CommandLine.arguments.dropFirst())
let out = URL(fileURLWithPath: args.removeFirst())
let mode = args.isEmpty ? "" : args.removeFirst()
MainActor.assumeIsolated {
    for item in args {
        if mode == "face" {
            let parts = item.split(separator: ":").map(String.init)
            let tint = accents[parts.count > 1 ? parts[1] : "kopi"] ?? Theme.kopi
            write(CharacterPortrait(characterID: parts[0], tint: tint, size: 168, expression: .neutral, animated: false)
                    .frame(width: 168, height: 168).padding(6),
                  scale: 3, to: out.appendingPathComponent("face-\(parts[0]).png"))
        } else if mode == "place", let v = drawing(item) {
            write(v, scale: 2, to: out.appendingPathComponent("place-\(item).png"))
        } else {
            print("? \(mode) \(item)")
        }
    }
}
