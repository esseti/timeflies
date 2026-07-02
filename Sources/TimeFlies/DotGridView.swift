import SwiftUI

struct DotGridView: View {
    let total: Int
    let current: Int
    var columns: Int = 12
    var dotSize: CGFloat = 7
    var spacing: CGFloat = 7

    var body: some View {
        let rows = total > 0 ? Int(ceil(Double(total) / Double(columns))) : 0
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<columns, id: \.self) { col in
                        let index = row * columns + col
                        if index < total {
                            Circle()
                                .fill(color(for: index))
                                .frame(width: dotSize, height: dotSize)
                        } else {
                            Color.clear.frame(width: dotSize, height: dotSize)
                        }
                    }
                }
            }
        }
    }

    private func color(for index: Int) -> Color {
        if index == current {
            return .white
        } else if index < current {
            return Color.white.opacity(0.45)
        } else {
            return Color.white.opacity(0.15)
        }
    }
}
