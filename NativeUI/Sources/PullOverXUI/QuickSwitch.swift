import SwiftUI
import UIKit

struct AppIcon: View {
    let app: POXApp
    var body: some View {
        Group {
            if let icon = app.icon {
                Image(uiImage: icon).resizable().scaledToFit()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 9).fill(Color.indigo.gradient)
                    Text(String(app.name.prefix(1)).uppercased()).font(.headline).foregroundStyle(.white)
                }
            }
        }
        .frame(width: 34, height: 34)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityHidden(true)
    }
}

struct FavoritesPicker: View {
    @ObservedObject var store: Store
    @State private var query = ""
    var matches: [POXApp] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.apps.filter { app in
            q.isEmpty || app.name.localizedStandardContains(q) || app.id.localizedStandardContains(q)
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
    var body: some View {
        List {
            if query.isEmpty && !store.favorites.isEmpty {
                Section("Đã chọn · kéo để sắp xếp") {
                    ForEach(store.favorites) { app in
                        HStack {
                            AppIcon(app: app)
                            Text(app.name)
                            Spacer()
                            Button { store.toggle(app) } label: {
                                Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                            }.buttonStyle(.borderless).accessibilityLabel("Bỏ " + app.name)
                        }
                    }.onMove { indices, destination in
                        var ids = store.favorites.map { $0.id }
                        ids.move(fromOffsets: indices, toOffset: destination)
                        let missing = store.options.favorites.filter { store.byID[$0] == nil }
                        store.options.favorites = ids + missing
                    }
                }.environment(\.editMode, .constant(.active))
            }
            Section("Ứng dụng") {
                if matches.isEmpty {
                    Text(store.apps.isEmpty ? "JinSB chưa cung cấp danh sách ứng dụng." : "Không tìm thấy ứng dụng.")
                        .foregroundStyle(.secondary)
                }
                ForEach(matches) { app in
                    let checked = store.options.favorites.contains(app.id)
                    Button { store.toggle(app) } label: {
                        HStack {
                            AppIcon(app: app)
                            VStack(alignment: .leading) {
                                Text(app.name).foregroundStyle(.primary)
                                Text(app.id).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checked ? Color.accentColor : Color.secondary)
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityValue(checked ? "Đã chọn" : "Chưa chọn")
                }
            }
        }
        .searchable(text: $query, prompt: "Tên hoặc mã ứng dụng")
        .navigationTitle("Ứng dụng yêu thích")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct QuickSwitch: View {
    @ObservedObject var store: Store
    @State private var page = 0
    @State private var hover: Int?
    @State private var revealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var items: [POXApp] { store.visible }
    private var pages: Int { max(1, (items.count + store.options.slots - 1) / store.options.slots) }
    private var current: Int { min(page, pages - 1) }
    private var chunk: [POXApp] {
        Array(items.dropFirst(current * store.options.slots).prefix(store.options.slots))
    }
    private func pick(_ i: Int) {
        guard chunk.indices.contains(i) else { return }
        store.choose(chunk[i])
        hover = nil
        revealed = false
    }
    var body: some View {
        VStack(spacing: 16) {
            if items.isEmpty {
                Text(store.options.favoritesMode ? "Hãy chọn ứng dụng yêu thích trước." : "Chưa có ứng dụng gần đây.")
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 12) {
                    if !store.options.left { Spacer(minLength: 0) }
                    if store.options.left { handle; rail }
                    if let app = store.selected, items.contains(where: { $0.id == app.id }) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Đã chọn").font(.caption).foregroundStyle(.secondary)
                            Text(app.name).font(.headline)
                        }
                    }
                    if store.options.left { Spacer(minLength: 0) } else { rail; handle }
                }
                if pages > 1 {
                    HStack {
                        Button { page = current - 1 } label: { Image(systemName: "chevron.left") }
                            .disabled(current == 0).accessibilityLabel("Trang trước")
                        Spacer()
                        Text("Trang \(current + 1)/\(pages)").font(.footnote).monospacedDigit()
                        Spacer()
                        Button { page = current + 1 } label: { Image(systemName: "chevron.right") }
                            .disabled(current + 1 == pages).accessibilityLabel("Trang sau")
                    }.buttonStyle(.borderless)
                }
            }
        }
        .onChange(of: items.map { $0.id }) { _ in page = 0; hover = nil }
        .onChange(of: store.options.slots) { _ in page = 0; hover = nil }
    }
    private var handle: some View {
        let side = CGFloat(store.options.size)
        let visible = max(10, side * (1 - CGFloat(store.options.hidden) / 100))
        let left = store.options.left
        return Button {
            if !revealed && store.options.guardTap { revealed = true }
            else if let selected = store.selected, items.contains(where: { $0.id == selected.id }) {
                store.choose(selected)
                revealed = false
            } else { pick(0) }
        } label: {
            Image(systemName: left ? "chevron.right" : "chevron.left")
                .foregroundStyle(.white).frame(width: side, height: side)
                .background(Color.indigo.gradient, in: RoundedRectangle(cornerRadius: side * 8 / 34))
                .frame(width: revealed ? side : visible, alignment: left ? .trailing : .leading).clipped()
                .frame(width: max(44, side), height: max(48, side), alignment: left ? .leading : .trailing)
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel("Thanh kéo QuickSwitch")
    }
    private var rail: some View {
        let left = store.options.left
        return VStack(spacing: 0) {
            ForEach(Array(chunk.enumerated()), id: \.element.id) { i, app in
                Button { pick(i) } label: {
                    HStack(spacing: 8) {
                        if left { AppIcon(app: app) }
                        Text(app.name).lineLimit(1).frame(maxWidth: .infinity, alignment: left ? .leading : .trailing)
                        if !left { AppIcon(app: app) }
                    }
                    .padding(.horizontal, 8).frame(height: 48)
                    .background(hover == i ? Color.accentColor.opacity(0.22) : .clear, in: RoundedRectangle(cornerRadius: 12))
                    .contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 240)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .simultaneousGesture(DragGesture(minimumDistance: 8, coordinateSpace: .local)
            .onChanged { value in
                let index = Int(floor(value.location.y / 48))
                hover = chunk.indices.contains(index) ? index : nil
            }.onEnded { value in
                let index = Int(floor(value.location.y / 48))
                hover = nil
                if abs(value.translation.width) < 100 { pick(index) }
            })
        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: hover)
    }
}
