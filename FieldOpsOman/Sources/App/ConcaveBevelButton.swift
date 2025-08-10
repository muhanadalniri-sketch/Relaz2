
import SwiftUI

struct InnerShadowModifier: ViewModifier {
    var cornerRadius: CGFloat
    var blur: CGFloat
    var opacity: Double
    
    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.black.opacity(opacity), lineWidth: 1)
                    .blur(radius: blur)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    .blendMode(.multiply)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(opacity * 0.7), lineWidth: 1)
                    .blur(radius: blur * 0.7)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    .blendMode(.screen)
            )
    }
}

struct ConcaveBevelButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appTheme) private var theme
    @State private var angle: Angle = .degrees(0)
    @State private var brightness: Double = 0
    private let corner: CGFloat = 14
    
    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        let pressAnim = Animation.interpolatingSpring(stiffness: 220, damping: 22).speed(1.0)
        let tilt = reduceMotion ? 0 : Double.random(in: DesignTokens.Anim.pressTiltDegRange)
        let angleDelta = Double.random(in: DesignTokens.Anim.gradientAngleDelta)
        let brightDelta = Double.random(in: DesignTokens.Anim.gradientBrightnessDelta)
        
        let baseAngle: Angle = theme == .omanOil ? .degrees(12) : .degrees(168)
        
        return configuration.label
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .background(
                ThemedGradient(angle: isPressed ? baseAngle + .degrees(angleDelta) : baseAngle)
                    .brightness(isPressed ? -brightDelta : 0)
                    .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            )
            .modifier(InnerShadowModifier(cornerRadius: corner,
                                          blur: isPressed ? DesignTokens.InnerShadow.pressedBlur : DesignTokens.InnerShadow.idleBlur,
                                          opacity: isPressed ? DesignTokens.InnerShadow.pressedOpacity : DesignTokens.InnerShadow.idleOpacity))
            .scaleEffect(isPressed ? DesignTokens.Anim.pressScale : 1.0)
            .rotationEffect(.degrees(isPressed && !reduceMotion ? tilt : 0))
            .offset(y: isPressed && !reduceMotion ? 1.5 : 0)
            .animation(pressAnim, value: isPressed)
            .onChange(of: isPressed) { pressed in
                if pressed { HapticsService.lightImpact() }
            }
            .accessibilityAddTraits(.isButton)
    }
}

struct ConcaveBevelButton<Content: View>: View {
    let enabled: Bool
    var action: () -> Void
    var content: () -> Content
    
    init(enabled: Bool = true, action: @escaping () -> Void, @ViewBuilder content: @escaping () -> Content) {
        self.enabled = enabled
        self.action = action
        self.content = content
    }
    
    var body: some View {
        Button(action: { if enabled { action() } }) {
            content()
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(ConcaveBevelButtonStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.6)
        .accessibilityLabel(Text("Button"))
    }
}
