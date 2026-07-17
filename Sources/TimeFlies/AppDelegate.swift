import AppKit
import SwiftUI
import Combine
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let model = TimeFliesViewModel()
    private var cancellable: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            button.target = self
            button.action = #selector(togglePopover)
        }

        popover = NSPopover()
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 320, height: 480)
        popover.contentViewController = NSHostingController(rootView: ContentView(model: model))

        updateMenuBarButton()

        cancellable = Publishers.CombineLatest4(
            model.$dayProgress, model.$birthdayProgress, model.$menuBarStyle, model.$birthdayIcon
        )
        .combineLatest(model.$dayIcon)
        .sink { [weak self] _ in
            self?.updateMenuBarButton()
        }

        if model.birthDate == nil {
            DispatchQueue.main.async { [weak self] in
                self?.showPopover()
            }
        }

        registerLoginItemIfNeeded()
    }

    private func registerLoginItemIfNeeded() {
        let key = "didRegisterLoginItem"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        do {
            try SMAppService.mainApp.register()
        } catch {
            print("Failed to register login item: \(error)")
        }
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            showPopover()
        }
    }

    private func showPopover() {
        if let button = statusItem.button {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    private func updateMenuBarButton() {
        guard let button = statusItem.button else { return }

        guard model.birthDate != nil else {
            button.image = nil
            button.attributedTitle = NSAttributedString(string: "🎂 imposta data")
            return
        }

        let bday = Int(model.birthdayProgress.percent * 100)
        let day = Int(model.dayProgress * 100)
        let festiveSuffix = model.isMonthlyAnniversary ? " 🎉" : ""

        switch model.menuBarStyle {
        case .emoji:
            button.image = nil
            button.attributedTitle = NSAttributedString(string: "\(model.birthdayIcon.emoji)\(bday)%  \(model.dayIcon.emoji)\(day)%\(festiveSuffix)")
        case .flat:
            button.image = nil
            button.attributedTitle = flatTitle(bdayPercent: bday, dayPercent: day, festiveSuffix: festiveSuffix)
        }
    }

    private func flatTitle(bdayPercent: Int, dayPercent: Int, festiveSuffix: String) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        let textAttrs: [NSAttributedString.Key: Any] = [.font: font]

        func appendIcon(_ symbolName: String) {
            let config = NSImage.SymbolConfiguration(pointSize: 12, weight: .medium)
            let image = (NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
                ?? NSImage(systemSymbolName: "circle.fill", accessibilityDescription: nil))?
                .withSymbolConfiguration(config)
            guard let image else { return }
            image.isTemplate = true
            let attachment = NSTextAttachment()
            attachment.image = image
            attachment.bounds = CGRect(x: 0, y: font.descender + 1, width: image.size.width, height: image.size.height)
            result.append(NSAttributedString(attachment: attachment))
        }

        appendIcon(model.birthdayIcon.sfSymbol)
        result.append(NSAttributedString(string: " \(bdayPercent)%  ", attributes: textAttrs))
        appendIcon(model.dayIcon.sfSymbol)
        result.append(NSAttributedString(string: " \(dayPercent)%\(festiveSuffix)", attributes: textAttrs))
        return result
    }
}
