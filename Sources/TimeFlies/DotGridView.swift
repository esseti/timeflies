import SwiftUI

struct DotGridView: View {
    let total: Int
    let current: Int
    var columns: Int = 15
    var dotSize: CGFloat = 6
    var rowSpacing: CGFloat = 6
    var currentColor: Color = .white

    var body: some View {
        let rows = total > 0 ? Int(ceil(Double(total) / Double(columns))) : 0
        VStack(alignment: .leading, spacing: rowSpacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<columns, id: \.self) { col in
                        let index = row * columns + col
                        Group {
                            if index < total {
                                Circle().fill(color(for: index))
                            } else {
                                Color.clear
                            }
                        }
                        .frame(width: dotSize, height: dotSize)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func color(for index: Int) -> Color {
        if index == current {
            return currentColor
        } else if index < current {
            // days already gone: dim
            return Color.white.opacity(0.15)
        } else {
            // days still to come: brighter
            return Color.white.opacity(0.45)
        }
    }
}
