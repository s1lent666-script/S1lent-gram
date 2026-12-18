import SwiftUI
import CoreMotion

@MainActor
final class S1lentGramMotionController: ObservableObject {
    @Published var isScattered = false
    @Published var tilt = CGSize.zero

    private let manager = CMMotionManager()
    private var lastShake = Date.distantPast

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let x = motion.gravity.x
            let y = motion.gravity.y
            self.tilt = CGSize(width: x, height: -y)

            let acceleration = motion.userAcceleration
            let magnitude = sqrt(
                acceleration.x * acceleration.x +
                acceleration.y * acceleration.y +
                acceleration.z * acceleration.z
            )
            if magnitude > 2.15, Date().timeIntervalSince(self.lastShake) > 1.1 {
                self.lastShake = Date()
                withAnimation(.spring(response: 0.62, dampingFraction: 0.78)) {
                    self.isScattered.toggle()
                }
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }
}

private struct GravityFragment: Identifiable {
    let id: Int
    let symbol: String
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let rotation: Double
    let delay: Double
}

public struct S1lentGramGravityOverlay: View {
    @ObservedObject var motion: S1lentGramMotionController
    let accentColor: Color
    @State private var startDate = Date()

    private let fragments: [GravityFragment] = (0..<34).map { index in
        let symbols = ["bubble.left.fill", "person.crop.circle.fill", "paperplane.fill",
                       "photo.fill", "gearshape.fill", "heart.fill", "message.fill",
                       "puzzlepiece.extension.fill", "magnifyingglass", "bell.fill"]
        return GravityFragment(
            id: index,
            symbol: symbols[index % symbols.count],
            x: CGFloat((index * 47 + 13) % 97) / 100,
            y: CGFloat((index * 29 + 7) % 91) / 100,
            width: CGFloat(34 + (index * 11 % 58)),
            height: CGFloat(22 + (index * 7 % 35)),
            rotation: Double((index * 37) % 50 - 25),
            delay: Double(index % 8) * 0.025
        )
    }

    public var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !motion.isScattered)) { timeline in
                let elapsed = timeline.date.timeIntervalSince(startDate)
                Canvas { context, size in
                    guard motion.isScattered else { return }
                    for fragment in fragments {
                        let gravityX = motion.tilt.width * 175
                        let gravityY = max(0.35, motion.tilt.height + 0.55) * 230
                        let t = max(0, elapsed - fragment.delay)
                        let rawX = fragment.x * size.width + gravityX * t * t * 0.5
                        let rawY = fragment.y * size.height + gravityY * t * t * 0.5
                        let x = reflected(rawX, limit: max(1, size.width - fragment.width))
                        let y = reflected(rawY, limit: max(1, size.height - fragment.height))
                        let rect = CGRect(x: x, y: y, width: fragment.width, height: fragment.height)
                        let angle = Angle(degrees: fragment.rotation + t * 95)
                        var piece = context
                        piece.translateBy(x: rect.midX, y: rect.midY)
                        piece.rotate(by: angle)
                        let local = CGRect(x: -rect.width / 2, y: -rect.height / 2,
                                           width: rect.width, height: rect.height)
                        piece.fill(Path(roundedRect: local, cornerRadius: 9),
                                   with: .color(Color(uiColor: .secondarySystemBackground).opacity(0.92)))
                        piece.stroke(Path(roundedRect: local, cornerRadius: 9),
                                     with: .color(.white.opacity(0.24)), lineWidth: 1)
                        piece.fill(
                            Path(ellipseIn: CGRect(x: local.minX + 9, y: local.midY - 5, width: 10, height: 10)),
                            with: .color(accentColor.opacity(0.9))
                        )
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .allowsHitTesting(false)
        .opacity(motion.isScattered ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.82), value: motion.isScattered)
        .onChange(of: motion.isScattered) { scattered in
            if scattered { startDate = Date() }
        }
        .accessibilityHidden(true)
    }

    private func reflected(_ value: CGFloat, limit: CGFloat) -> CGFloat {
        let period = max(1, limit * 2)
        let wrapped = value.truncatingRemainder(dividingBy: period)
        return wrapped <= limit ? wrapped : period - wrapped
    }
}
