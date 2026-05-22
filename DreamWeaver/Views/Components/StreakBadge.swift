import SwiftUI

struct StreakBadge: View {
    let streak: Int
    let label: String

    @State private var flameScale: CGFloat = 1.0

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 28))
                .foregroundStyle(streak > 0 ? Color.orange : Color.textSecondary)
                .scaleEffect(flameScale)
                .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: flameScale)
                .onAppear {
                    if streak > 0 { flameScale = 1.15 }
                }

            VStack(alignment: .leading, spacing: 2) {
                Text("\(streak)")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(streak > 0 ? .white : Color.textSecondary)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                    .textCase(.uppercase)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(streak > 0 ? Color.orange.opacity(0.1) : Color.glassWhite)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(streak > 0 ? Color.orange.opacity(0.4) : Color.glassBorder, lineWidth: 1)
        )
    }
}
