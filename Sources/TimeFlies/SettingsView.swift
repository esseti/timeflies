import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: TimeFliesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var month: Int
    @State private var day: Int

    // Leap year used only as a storage placeholder so Feb 29 stays selectable;
    // the year is never read back (BirthdayModel only extracts month/day).
    private let referenceYear = 2000

    init(model: TimeFliesViewModel) {
        self.model = model
        let cal = Calendar.current
        let comps = cal.dateComponents([.month, .day], from: model.birthDate ?? Date())
        _month = State(initialValue: comps.month ?? 1)
        _day = State(initialValue: comps.day ?? 1)
    }

    private func dayRange(for month: Int) -> [Int] {
        var comps = DateComponents()
        comps.year = referenceYear
        comps.month = month
        comps.day = 1
        let cal = Calendar.current
        let date = cal.date(from: comps) ?? Date()
        let range = cal.range(of: .day, in: .month, for: date) ?? (1..<29)
        return Array(range)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Data di nascita")
                .font(.headline)
            Text("Solo giorno e mese: servono per calcolare il compleanno ogni anno.")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .frame(width: 240)

            HStack(spacing: 12) {
                Picker("Mese", selection: $month) {
                    ForEach(1...12, id: \.self) { m in
                        Text(Calendar.current.monthSymbols[m - 1].capitalized).tag(m)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 150)
                .labelsHidden()
                .onChange(of: month) { newMonth in
                    let valid = dayRange(for: newMonth)
                    if !valid.contains(day) { day = valid.last ?? 1 }
                }

                Picker("Giorno", selection: $day) {
                    ForEach(dayRange(for: month), id: \.self) { d in
                        Text("\(d)").tag(d)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 70)
                .labelsHidden()
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Aspetto barra menu")
                    .font(.subheadline).bold()

                Picker("Stile", selection: $model.menuBarStyle) {
                    ForEach(MenuBarStyle.allCases) { style in
                        Text(style.label).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()

                Text("Icona compleanno")
                    .font(.caption)
                    .foregroundColor(.gray)
                HStack(spacing: 8) {
                    ForEach(IconCatalog.birthdayOptions) { option in
                        iconButton(option, selected: model.birthdayIcon.id == option.id) {
                            model.birthdayIcon = option
                        }
                    }
                }

                Text("Icona giornata")
                    .font(.caption)
                    .foregroundColor(.gray)
                HStack(spacing: 8) {
                    ForEach(IconCatalog.dayOptions) { option in
                        iconButton(option, selected: model.dayIcon.id == option.id) {
                            model.dayIcon = option
                        }
                    }
                }
            }

            HStack {
                Button("Annulla") { dismiss() }
                Spacer()
                Button("Salva") {
                    var comps = DateComponents()
                    comps.year = referenceYear
                    comps.month = month
                    comps.day = day
                    model.birthDate = Calendar.current.date(from: comps)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 300)
    }

    private func iconButton(_ option: IconOption, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(option.emoji)
                .font(.system(size: 18))
                .frame(width: 34, height: 34)
                .background(selected ? Color.white.opacity(0.15) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(selected ? Color.white.opacity(0.6) : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
