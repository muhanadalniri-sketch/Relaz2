
import SwiftUI

struct ParallaxCard<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var content: () -> Content
    
    var body: some View {
        content()
            .padding()
            .background(
                ThemedGradient(angle: .degrees( reduceMotion ? 0 : 22 ))
                    .opacity(0.15)
                    .background(DesignTokens.Semantic.bg)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            )
            .modifier(InnerShadowModifier(cornerRadius: 16, blur: 10, opacity: 0.12))
            .parallaxY(CGFloat.random(in: DesignTokens.Anim.parallaxY))
            .padding(.horizontal)
    }
}
