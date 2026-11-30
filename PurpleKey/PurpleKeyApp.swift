import SwiftUI

@main
struct PurpleKeyApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

enum SnippetStore {
    static let groupID = "group.com.example.PurpleKey"
    static let key = "snippets"

    static var defaults: UserDefaults? { UserDefaults(suiteName: groupID) }

    static func load() -> [String] {
        defaults?.stringArray(forKey: key) ?? []
    }

    static func save(_ snippets: [String]) {
        defaults?.set(snippets, forKey: key)
    }
}

struct ContentView: View {
    @State private var snippets = SnippetStore.load()
    @State private var draft = ""
    @State private var showKeyboardHelp = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.10, green: 0.04, blue: 0.20),
                                        Color(red: 0.28, green: 0.08, blue: 0.48),
                                        Color(red: 0.07, green: 0.04, blue: 0.15)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PURPLEKEY").font(.system(size: 28, weight: .black, design: .rounded))
                        Text("你的自訂文字中心").foregroundStyle(.white.opacity(0.7))
                    }.frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 10) {
                        TextField("輸入要儲存的文字…", text: $draft, axis: .vertical)
                            .lineLimit(1...4)
                            .padding(13)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                        Button {
                            let value = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !value.isEmpty else { return }
                            snippets.append(value)
                            SnippetStore.save(snippets)
                            draft = ""
                        } label: {
                            Image(systemName: "plus")
                                .font(.bold)
                                .frame(width: 46, height: 46)
                                .background(Color.purple, in: RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    HStack {
                        Text("已儲存文字").font(.headline)
                        Spacer()
                        Text("\(snippets.count) 組").foregroundStyle(.white.opacity(0.65))
                    }.frame(maxWidth: .infinity, alignment: .leading)

                    if snippets.isEmpty {
                        ContentUnavailableView("尚無文字", systemImage: "text.quote",
                                               description: Text("在上方輸入文字並按 + 新增"))
                            .foregroundStyle(.white)
                    } else {
                        List {
                            ForEach(Array(snippets.enumerated()), id: \.offset) { index, item in
                                Text(item)
                                    .lineLimit(3)
                                    .listRowBackground(Color.white.opacity(0.09))
                                    .foregroundStyle(.white)
                                    .swipeActions {
                                        Button(role: .destructive) {
                                            snippets.remove(at: index)
                                            SnippetStore.save(snippets)
                                        } label: { Label("刪除", systemImage: "trash") }
                                    }
                            }
                        }
                        .scrollContentBackground(.hidden)
                        .listStyle(.plain)
                    }

                    Button {
                        showKeyboardHelp = true
                    } label: {
                        Label("如何啟用 PurpleKey 鍵盤", systemImage: "keyboard")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .alert("啟用鍵盤", isPresented: $showKeyboardHelp) {
                        Button("知道了", role: .cancel) { }
                    } message: {
                        Text("設定 → 一般 → 鍵盤 → 鍵盤 → 加入新鍵盤 → PurpleKey。選取 PurpleKey 後，切換到它即可使用。若需要跨 App 共用資料，請在鍵盤設定中允許完整取用（若系統提示）。")
                    }
                }
                .padding()
                .foregroundStyle(.white)
            }
        }
        .preferredColorScheme(.dark)
    }
}
