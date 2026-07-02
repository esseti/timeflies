import SwiftUI

struct ContentView: View {
    @ObservedObject var model: TimeFliesViewModel
    @State private var showingSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                (Text("\(model.birthdayProgress.daysElapsed)")
                    .foregroundColor(.white)
                 + Text("/\(model.birthdayProgress.totalDays)")
                    .foregroundColor(.gray))
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                Spacer()
                Text("\(Int(model.birthdayProgress.percent * 100))%")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }

            DotGridView(total: model.birthdayProgress.totalDays, current: model.birthdayProgress.daysElapsed)

            Divider().background(Color.gray.opacity(0.3))

            HStack(spacing: 6) {
                ForEach(0..<24, id: \.self) { hour in
                    Circle()
                        .fill(
                            hour == model.currentHour ? Color.white :
                            (hour < model.currentHour ? Color.white.opacity(0.45) : Color.white.opacity(0.15))
                        )
                        .frame(width: 6, height: 6)
                }
            }

            HStack {
                Button(action: { showingSettings = true }) {
                    Image(systemName: "gearshape")
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
                Spacer()
                Text("\(Int(model.dayProgress * 100))%")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.gray)
            }
        }
        .padding(20)
        .frame(width: 320)
        .background(Color.black)
        .sheet(isPresented: $showingSettings) {
            SettingsView(model: model)
        }
    }
}
