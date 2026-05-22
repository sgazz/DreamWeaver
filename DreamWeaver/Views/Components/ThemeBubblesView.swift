import SwiftUI

struct ThemeBubblesView: View {
    let themes: [(word: String, count: Int)]

    private var maxCount: Int { themes.map(\.count).max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dream Themes")
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundStyle(.white)

            FlowLayout(spacing: 10) {
                ForEach(themes.indices, id: \.self) { index in
                    let theme = themes[index]
                    let size = 12 + CGFloat(theme.count) / CGFloat(maxCount) * 10
                    let colors: [Color] = [.neonCyan, .neonPurple, .glowCyan, Color(hex: "#FF6B9D")]
                    let color = colors[index % colors.count]

                    Text(theme.word)
                        .font(.system(size: size, weight: .semibold))
                        .foregroundStyle(color)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(color.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(color.opacity(0.4), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(16)
        .glass()
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            var rowMaxHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowMaxHeight + spacing
                    rowMaxHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowMaxHeight = max(rowMaxHeight, size.height)
                x += size.width + spacing
                rowHeight = y + rowMaxHeight
            }

            self.size = CGSize(width: maxWidth, height: rowHeight + (rowMaxHeight > 0 ? 0 : 0))
        }
    }
}
