import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: TimeFliesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var date: Date

    init(model: TimeFliesViewModel) {
        self.model = model
        _date = State(initialValue: model.birthDate ?? Date())
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Data di nascita")
                .font(.headline)
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
            HStack {
                Button("Annulla") { dismiss() }
                Spacer()
                Button("Salva") {
                    model.birthDate = date
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 320)
    }
}
