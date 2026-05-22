import SwiftUI

struct RingCounterView: View {
    let value: Int
    let label: String
    let color: Color

    @State private var animatedValue: Int = 0
    @State private var ringProgress: CGFloat = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.glassWhite, lineWidth: 12)

            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    AngularGradient(
                        colors: [color, color.opacity(0.3)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text("\(animatedValue)")
                    .font(.system(size: 42, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                    .textCase(.uppercase)
            }
        }
        .frame(width: 140, height: 140)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                ringProgress = min(CGFloat(value) / 50, 1.0)
            }
            animateValue()
        }
        .onChange(of: value) { _, new in
            ringProgress = min(CGFloat(new) / 50, 1.0)
            animateValue()
        }
    }

    private func animateValue() {
        let target = value
        animatedValue = 0
        let step = max(1, target / 30)
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            animatedValue += step
            if animatedValue >= target {
                animatedValue = target
                timer.invalidate()
            }
        }
    }
}
