import SwiftUI
import UIKit

public struct POXApp: Identifiable {
    public let id: String
    public let name: String
    public let icon: UIImage?
    public init(id: String, name: String, icon: UIImage? = nil) {
        self.id = id
        self.name = name
        self.icon = icon
    }
}

struct Options: Codable, Equatable {
    var enabled = true
    var favoritesMode = false
    var favorites: [String] = []
    var slots = 8
    var recentCount = 12
    var size = 34.0
    var hidden = 67.0
    var left = false
    var guardTap = false
    var haptics = true
    var hideOnScreenshot = true

    mutating func normalize() {
        slots = min(12, max(1, slots))
        recentCount = min(99, max(1, recentCount))
        size = min(50, max(34, size))
        hidden = min(80, max(0, hidden))
        var seen = Set<String>()
        favorites = favorites.filter { !$0.isEmpty && seen.insert($0).inserted }
    }
}

@MainActor
final class Store: ObservableObject {
    let apps: [POXApp]
    let byID: [String: POXApp]
    let recents: [String]
    let defaults: UserDefaults
    let key = "vn.pox.ui.preferences.v1"
    let onSelect: ((String) -> Void)?
    let onChange: ((NSDictionary) -> Void)?
    @Published var selected: POXApp?
    @Published var options: Options {
        didSet {
            guard let data = try? JSONEncoder().encode(options) else { return }
            defaults.set(data, forKey: key)
            if let dict = try? JSONSerialization.jsonObject(with: data) as? NSDictionary {
                onChange?(dict)
            }
        }
    }
    init(apps: [POXApp], recents: [String], defaults: UserDefaults,
         onSelect: ((String) -> Void)?, onChange: ((NSDictionary) -> Void)?) {
        self.defaults = defaults
        self.onSelect = onSelect
        self.onChange = onChange
        var seen = Set<String>()
        let unique = apps.filter { !$0.id.isEmpty && seen.insert($0.id).inserted }
        self.apps = unique
        self.byID = Dictionary(uniqueKeysWithValues: unique.map { ($0.id, $0) })
        var used = Set<String>()
        self.recents = recents.filter { seen.contains($0) && used.insert($0).inserted }
        var saved = defaults.data(forKey: "vn.pox.ui.preferences.v1")
            .flatMap { try? JSONDecoder().decode(Options.self, from: $0) } ?? Options()
        saved.normalize()
        self.options = saved
    }
    var favorites: [POXApp] { options.favorites.compactMap { byID[$0] } }
    var visible: [POXApp] {
        if options.favoritesMode { return favorites }
        return recents.prefix(options.recentCount).compactMap { byID[$0] }
    }
    func toggle(_ app: POXApp) {
        if options.favorites.contains(app.id) { options.favorites.removeAll { $0 == app.id } }
        else { options.favorites.append(app.id) }
    }
    func choose(_ app: POXApp) {
        guard options.enabled else { return }
        selected = app
        if options.haptics { UISelectionFeedbackGenerator().selectionChanged() }
        onSelect?(app.id)
    }
}
