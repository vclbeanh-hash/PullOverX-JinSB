import SwiftUI
import UIKit

/// Standalone settings controller for a UIKit host. No private system APIs.
@MainActor
@objc(POXSettingsFactory)
public final class POXSettingsFactory: NSObject {
    @objc(controllerWithApps:recentIDs:onSelect:onChange:)
    public static func controller(apps: [NSDictionary], recentIDs: [String],
                                  onSelect: ((String) -> Void)?,
                                  onChange: ((NSDictionary) -> Void)?) -> UIViewController {
        let catalog = apps.compactMap { row -> POXApp? in
            guard let id = row["id"] as? String, !id.isEmpty else { return nil }
            return POXApp(id: id, name: row["name"] as? String ?? id, icon: row["icon"] as? UIImage)
        }
        return make(apps: catalog, recentIDs: recentIDs, onSelect: onSelect, onChange: onChange)
    }

    public static func make(apps: [POXApp], recentIDs: [String],
                            defaults: UserDefaults = .standard,
                            onSelect: ((String) -> Void)? = nil,
                            onChange: ((NSDictionary) -> Void)? = nil) -> UIViewController {
        let model = Store(apps: apps, recents: recentIDs, defaults: defaults,
                          onSelect: onSelect, onChange: onChange)
        return UIHostingController(rootView: Settings(store: model).environment(\.locale, Locale(identifier: "vi_VN")))
    }
}

private struct Settings: View {
    @ObservedObject var store: Store
    @State private var reset = false
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "rectangle.on.rectangle")
                            .font(.title2.bold()).foregroundStyle(.white).frame(width: 52, height: 52)
                            .background(LinearGradient(colors: [.teal, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        in: RoundedRectangle(cornerRadius: 15))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("PullOver X").font(.title3.bold())
                            Text("Chọn nhanh ứng dụng từ cạnh màn hình").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    Toggle("Bật QuickSwitch", isOn: $store.options.enabled)
                }
                Section {
                    Picker("Danh sách", selection: $store.options.favoritesMode) {
                        Text("Gần đây").tag(false)
                        Text("Yêu thích").tag(true)
                    }.pickerStyle(.segmented)
                    Stepper("Hiện \(store.options.slots) ô mỗi trang", value: $store.options.slots, in: 1...12)
                    Stepper("Lấy \(store.options.recentCount) app gần đây", value: $store.options.recentCount, in: 1...99)
                    NavigationLink {
                        FavoritesPicker(store: store)
                    } label: {
                        HStack {
                            Text("Chọn ứng dụng yêu thích")
                            Spacer()
                            Text("\(store.favorites.count)").foregroundStyle(.secondary)
                        }
                    }
                } header: { Text("Chuyển nhanh") }
                if store.options.enabled {
                    Section {
                        QuickSwitch(store: store)
                    } header: { Text("QuickSwitch") } footer: {
                        Text("Chạm vào ứng dụng hoặc kéo dọc danh sách rồi thả để chọn.")
                    }
                }
                Section("Giao diện") {
                    meter("Kích thước thanh", value: $store.options.size, range: 34...50, suffix: " pt")
                    meter("Phần bị ẩn", value: $store.options.hidden, range: 0...80, suffix: "%")
                    Toggle("Đặt thanh bên trái", isOn: $store.options.left)
                }
                Section {
                    Toggle("Chạm lần đầu để hiện thanh", isOn: $store.options.guardTap)
                    Toggle("Rung khi chọn ứng dụng", isOn: $store.options.haptics)
                    if store.onChange != nil {
                        Toggle("Ẩn thanh khi chụp màn hình", isOn: $store.options.hideOnScreenshot)
                    }
                } header: { Text("Thao tác") } footer: {
                    if store.onChange != nil { Text("JinSB nhận tùy chọn ẩn thanh và quyết định cách áp dụng.") }
                }
            }
            .navigationTitle("PullOver X")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Mặc định") { reset = true } }
            }
            .confirmationDialog("Khôi phục cả cài đặt và danh sách yêu thích?", isPresented: $reset, titleVisibility: .visible) {
                Button("Khôi phục mặc định", role: .destructive) { store.selected = nil; store.options = Options() }
                Button("Hủy", role: .cancel) {}
            }
        }
    }
    private func meter(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, suffix: String) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                Spacer()
                Text(String(Int(value.wrappedValue)) + suffix).monospacedDigit().foregroundStyle(.secondary)
            }
            Slider(value: value, in: range, step: 1).accessibilityLabel(label)
        }
    }
}

#if DEBUG
struct PullOverXPreview: PreviewProvider {
    @MainActor static var previews: some View {
        let apps = ["Tin nhắn", "Ảnh", "Lịch", "Bản đồ", "Ghi chú", "Máy tính", "Đồng hồ", "Nhạc", "Tệp"].enumerated()
            .map { POXApp(id: "demo.\($0.offset)", name: $0.element) }
        return Settings(store: Store(apps: apps, recents: apps.map(\.id),
            defaults: UserDefaults(suiteName: "vn.pox.preview")!, onSelect: nil, onChange: nil))
            .preferredColorScheme(.dark)
    }
}
#endif
