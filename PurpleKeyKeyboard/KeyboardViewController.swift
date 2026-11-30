import UIKit
import SwiftUI

final class KeyboardViewController: UIInputViewController {
    private var host: UIHostingController<KeyboardRootView>?
    private var snippets: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        loadSnippets()
        let root = KeyboardRootView(
            snippetsProvider: { [weak self] in self?.loadSnippets() ?? [] },
            insert: { [weak self] text in self?.textDocumentProxy.insertText(text) },
            switchKeyboard: { [weak self] in self?.advanceToNextInputMode() }
        )
        let controller = UIHostingController(rootView: root)
        host = controller
        addChild(controller)
        view.addSubview(controller.view)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            controller.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controller.view.topAnchor.constraint(equalTo: view.topAnchor),
            controller.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        controller.didMove(toParent: self)
        view.backgroundColor = UIColor(red: 0.10, green: 0.04, blue: 0.20, alpha: 1)
    }

    private func loadSnippets() -> [String] {
        let result = UserDefaults(suiteName: "group.com.example.PurpleKey")?
            .stringArray(forKey: "snippets") ?? []
        snippets = result
        return result
    }
}

struct KeyboardRootView: View {
    let snippetsProvider: () -> [String]
    let insert: (String) -> Void
    let switchKeyboard: () -> Void

    @State private var snippets: [String] = []
    @State private var selected = 0
    @State private var interval = 0.1
    @State private var repeatCount = 10
    @State private var running = false
    @State private var completed = 0
    @State private var timer: Timer?

    private let purple = Color(red: 0.55, green: 0.25, blue: 0.95)

    var body: some View {
        VStack(spacing: 9) {
            HStack {
                Text("PURPLEKEY").font(.system(size: 15, weight: .black, design: .rounded))
                Spacer()
                Button("重新載入") { snippets = snippetsProvider() }
                    .font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            .foregroundStyle(.white)

            if snippets.isEmpty {
                Text("尚無文字，請先到 PurpleKey 主程式新增")
                    .font(.caption).foregroundStyle(.white.opacity(0.7))
                    .frame(maxWidth: .infinity, minHeight: 54)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(Array(snippets.enumerated()), id: \.offset) { index, item in
                            Button {
                                selected = index
                                stop()
                                insert(item)
                            } label: {
                                Text(item).lineLimit(2).font(.system(size: 12, weight: .medium))
                                    .padding(9).frame(width: 112, height: 48)
                                    .background(selected == index ? purple : Color.white.opacity(0.12),
                                                in: RoundedRectangle(cornerRadius: 10))
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                }
            }

            HStack {
                Text("間隔").font(.caption)
                Slider(value: $interval, in: 0.001...1, step: 0.001)
                    .tint(purple)
                Text(String(format: "%.3fs", interval))
                    .font(.system(size: 11, design: .monospaced))
                    .frame(width: 57, alignment: .trailing)
            }.foregroundStyle(.white)

            HStack {
                Text("重複次數").font(.caption)
                Stepper("\(repeatCount) 次", value: $repeatCount, in: 1...9999)
                    .font(.caption).tint(.white)
                Spacer()
                Text("已輸入 \(completed)")
                    .font(.caption2).foregroundStyle(.white.opacity(0.7))
            }.foregroundStyle(.white)

            HStack(spacing: 8) {
                Button {
                    guard !snippets.isEmpty else { return }
                    if running { pause() } else { start() }
                } label: {
                    Label(running ? "暫停" : "開始連續輸入",
                          systemImage: running ? "pause.fill" : "play.fill")
                        .frame(maxWidth: .infinity).padding(10)
                        .background(purple, in: RoundedRectangle(cornerRadius: 12))
                }
                .disabled(snippets.isEmpty)
                Button { stop() } label: {
                    Label("停止", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity).padding(10)
                        .background(Color.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .font(.caption.weight(.bold)).foregroundStyle(.white)

            HStack {
                Button("空白") { insert(" ") }
                Spacer()
                Button("換行") { insert("\n") }
                Spacer()
                Button("切換鍵盤") { switchKeyboard() }
            }
            .font(.caption).foregroundStyle(.white.opacity(0.85))
        }
        .padding(10)
        .background(LinearGradient(colors: [Color(red: 0.12, green: 0.05, blue: 0.23),
                                             Color(red: 0.28, green: 0.08, blue: 0.48)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .onAppear { snippets = snippetsProvider() }
        .onDisappear { stop() }
    }

    private func start() {
        guard selected < snippets.count else { return }
        running = true
        scheduleNext()
    }

    private func scheduleNext() {
        timer?.invalidate()
        guard running else { return }
        timer = Timer.scheduledTimer(withTimeInterval: max(interval, 0.001), repeats: false) { _ in
            guard running, selected < snippets.count else { stop(); return }
            insert(snippets[selected])
            completed += 1
            if completed >= repeatCount {
                stop()
            } else {
                scheduleNext()
            }
        }
    }

    private func pause() {
        running = false
        timer?.invalidate()
        timer = nil
    }

    private func stop() {
        running = false
        timer?.invalidate()
        timer = nil
        completed = 0
    }
}
