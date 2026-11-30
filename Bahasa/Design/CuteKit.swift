import SwiftUI

// Shared "cute" pieces, matching the Learn page: pastel tinted cards, glossy bobbing icon
// bubbles, and candy-style raised cards that press down when tapped.

// MARK: - Candy card (raised, presses down)

/// A raised card with a coloured base underneath, like a sweet. Pressing pushes it down onto the base.
/// Use for answer choices, chat replies, word tiles and any tappable card.
struct CandyCardStyle<S: Shape>: ButtonStyle {
    var tint: Color
    var shape: S
    var fill: Color = Theme.card
    var depth: CGFloat = 4
    /// Selected cards get a tinted fill and a stronger border.
    var selected: Bool = false
    /// Solid colour for the base layer (filled buttons). Nil = a soft tint of `tint`.
    var base: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .background(
                ZStack {
                    // Opaque underlay so the coloured base never shows through a soft tint.
                    if base == nil { shape.fill(Theme.card) }
                    shape.fill(selected ? tint.opacity(0.10) : fill)
                }
            )
            .overlay(shape.stroke(base != nil ? .clear : (selected ? tint : tint.opacity(0.28)), lineWidth: selected ? 2.2 : 1.6))
            .background(
                shape
                    .fill(base ?? (selected ? tint.opacity(0.55) : tint.opacity(0.22)))
                    .offset(y: pressed ? 1 : depth)
            )
            .offset(y: pressed ? depth - 1 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
            .padding(.bottom, depth)
    }
}

extension ButtonStyle where Self == CandyCardStyle<RoundedRectangle> {
    static func candy(_ tint: Color, selected: Bool = false, radius: CGFloat = 18) -> CandyCardStyle<RoundedRectangle> {
        CandyCardStyle(tint: tint, shape: RoundedRectangle(cornerRadius: radius, style: .continuous), selected: selected)
    }
}

// MARK: - Glossy icon bubble

/// A gradient circle with a white symbol and a soft glow; floats gently.
struct GlossyIcon: View {
    let symbol: String
    let tint: Color
    var size: CGFloat = 40
    var phase: Double = 0
    var floats: Bool = true

    var body: some View {
        let icon = Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                Circle().fill(LinearGradient(colors: [tint.lighter(0.18), tint.darker(0.04)],
                                             startPoint: .top, endPoint: .bottom))
            )
            .overlay(alignment: .top) {
                Ellipse()
                    .fill(.white.opacity(0.12))
                    .frame(width: size * 0.55, height: size * 0.22)
                    .offset(y: size * 0.1)
            }
            .shadow(color: tint.opacity(0.3), radius: 5, y: 3)
            .accessibilityHidden(true)
        if floats {
            icon.bob(2.5, period: 2.4, phase: phase, tilt: 5)
        } else {
            icon
        }
    }
}

// MARK: - Pastel card

struct PastelCard: ViewModifier {
    var tint: Color
    var padding: CGFloat = 16
    var radius: CGFloat = 22
    var flower: Bool = false

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: radius, style: .continuous).fill(tint.opacity(0.10))
                    if flower {
                        SpinningFlower(color: tint.opacity(0.13), period: 20)
                            .frame(width: 70, height: 70)
                            .offset(x: 16, y: 16)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            }
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(tint.opacity(0.18)))
    }
}

extension View {
    func pastelCard(_ tint: Color, padding: CGFloat = 16, radius: CGFloat = 22, flower: Bool = false) -> some View {
        modifier(PastelCard(tint: tint, padding: padding, radius: radius, flower: flower))
    }
}

// MARK: - Cute round speaker button

struct CuteSpeaker: View {
    let speaking: Bool
    let tint: Color
    var size: CGFloat = 34

    var body: some View {
        Image(systemName: speaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
            .font(.system(size: size * 0.4, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(LinearGradient(colors: [tint.lighter(0.15), tint], startPoint: .top, endPoint: .bottom)))
            .shadow(color: tint.opacity(0.3), radius: 4, y: 2)
            .scaleEffect(speaking ? 1.1 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: speaking)
            .accessibilityHidden(true)
    }
}
