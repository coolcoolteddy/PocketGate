import SwiftUI

extension View {
    @ViewBuilder
    func interactiveGlassCard(cornerRadius: CGFloat = 20, tint: Color? = nil, reduceTransparency: Bool) -> some View {
        if reduceTransparency {
            self.background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else if let tint {
            self.glassEffect(.regular.tint(tint).interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    @ViewBuilder
    func interactiveGlassCapsule(reduceTransparency: Bool) -> some View {
        if reduceTransparency {
            self.background(.regularMaterial, in: Capsule())
        } else {
            self.glassEffect(.regular.interactive(), in: Capsule())
        }
    }
}
