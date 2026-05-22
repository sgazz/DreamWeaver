import SwiftUI

struct ModeDistributionView: View {
    let realistic: Int
    let cinematic: Int
    let surreal: Int

    private var total: Int { realistic + cinematic + surreal }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Reconstruction Modes")
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundStyle(.white)

            HStack(spacing: 16) {
                modeBar(label: "Realistic", count: realistic, color: .neonCyan, icon: "person.fill")
                modeBar(label: "Cinematic", count: cinematic, color: .glowCyan, icon: "film.fill")
                modeBar(label: "Surreal", count: surreal, color: .neonPurple, icon: "eye.fill")
            }
        }
        .padding(16)
        .glass()
    }

    private func modeBar(label: String, count: Int, color: Color, icon: String) -> some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.glassWhite)
                    .frame(width: 36, height: 100)

                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.7))
                    .frame(width: 36, height: total > 0 ? CGFloat(count) / CGFloat(total) * 100 : 0)
                    .animation(.easeInOut(duration: 0.8), value: count)
            }

            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)

            Text("\(count)")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)

            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.textSecondary)
        }
    }
}
