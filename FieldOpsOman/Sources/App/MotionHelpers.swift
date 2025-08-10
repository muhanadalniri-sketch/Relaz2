
import SwiftUI
import CoreMotion

final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()
    @Published var pitch: Double = 0
    @Published var roll: Double = 0
    
    func start() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        if manager.isDeviceMotionAvailable {
            manager.deviceMotionUpdateInterval = 1/60
            manager.startDeviceMotionUpdates(to: .main) { motion, _ in
                guard let m = motion else { return }
                self.pitch = m.attitude.pitch
                self.roll = m.attitude.roll
            }
        }
    }
    func stop() {
        manager.stopDeviceMotionUpdates()
    }
}

struct TiltEffect: ViewModifier {
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    var maxDegrees: Double
    
    func body(content: Content) -> some View {
        Group {
            if reduceMotion {
                content
            } else {
                content
                    .rotation3DEffect(.degrees(maxDegrees/2), axis: (x: 0, y: 0, z: 1))
            }
        }
    }
}

struct ParallaxMotion: ViewModifier {
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @StateObject private var motion = MotionManager()
    var maxOffsetY: CGFloat
    
    func body(content: Content) -> some View {
        content
            .offset(y: reduceMotion ? 0 : CGFloat(motion.pitch) * maxOffsetY)
            .onAppear { motion.start() }
            .onDisappear { motion.stop() }
    }
}

extension View {
    func parallaxY(_ max: CGFloat) -> some View {
        modifier(ParallaxMotion(maxOffsetY: max))
    }
}
