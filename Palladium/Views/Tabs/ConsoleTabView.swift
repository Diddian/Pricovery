import SwiftUI
import UIKit

struct ConsoleTabView: View {
    @ObservedObject var logStore: ConsoleLogStore
    @State private var searchText = ""
    @State private var sharePayload: SharePayload?
    @State private var showExportFailed = false

    var body: some View {
        let visibleEntries = logStore.filteredEntries
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let searchedEntries = filteredEntries(from: visibleEntries, matching: trimmedSearch)

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("console.title")
                    .font(.title2.bold())
                Spacer()
                Menu {
                    Button("Raw log archive (may contain URLs)", systemImage: "archivebox") { exportLogs() }
                } label: { Label("More", systemImage: "ellipsis.circle").labelStyle(.iconOnly) }
                .buttonStyle(.bordered)
                Button("common.clear") {
                    Diagnostics.clear()
                    logStore.clearAll()
                }
                .buttonStyle(.bordered)
            }

            Button {
                do { sharePayload = SharePayload(activityItems: [try Diagnostics.export(logStore.entries)]) }
                catch { showExportFailed = true }
            } label: {
                Label("Share diagnostics", systemImage: "doc.text")
            }
            .buttonStyle(.borderedProminent)
            .accessibilityHint("Share a single session report without links, account names or raw logs.")
            Picker("console.source.title", selection: $logStore.selectedFilter) {
                ForEach(ConsoleLogFilter.allCases) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)

            TextField(String(localized: "console.search.placeholder", bundle: .app), text: $searchText)
                .textFieldStyle(.roundedBorder)

            Text(String(format: String(localized: "console.lines.visible", bundle: .app), searchedEntries.count, logStore.entryCount))
                .font(.caption)
                .foregroundStyle(.secondary)

            Group {
                if visibleEntries.isEmpty {
                    Text("console.empty")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else if searchedEntries.isEmpty {
                    Text("console.search.empty")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else {
                    SelectableConsoleTextView(entries: searchedEntries)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            }
            .frame(maxHeight: .infinity)
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding()
        .alert("console.export.failed", isPresented: $showExportFailed) {
            Button("common.ok", role: .cancel) {}
        }
        .sheet(item: $sharePayload) { payload in
            ShareSheet(activityItems: payload.activityItems)
        }
    }

    private func exportLogs() {
        Task {
            do {
                let archiveURL = try await logStore.exportLogArchive()
                sharePayload = SharePayload(activityItems: [archiveURL])
            } catch {
                showExportFailed = true
            }
        }
    }

    private func filteredEntries(from entries: [ConsoleLogEntry], matching query: String) -> [ConsoleLogEntry] {
        guard !query.isEmpty else { return entries }
        return entries.filter { $0.text.localizedCaseInsensitiveContains(query) }
    }
}

private struct SelectableConsoleTextView: UIViewRepresentable {
    let entries: [ConsoleLogEntry]

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = true
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.adjustsFontForContentSizeCategory = true
        textView.alwaysBounceVertical = true
        textView.showsHorizontalScrollIndicator = false
        textView.textContainer.widthTracksTextView = true
        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        textView.attributedText = attributedText
        textView.textContainer.size = CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude)

        let lastEntryID = entries.last?.id
        if context.coordinator.lastEntryID != lastEntryID {
            context.coordinator.lastEntryID = lastEntryID
            DispatchQueue.main.async {
                let bottom = NSRange(location: max(textView.attributedText.length - 1, 0), length: 1)
                textView.scrollRangeToVisible(bottom)
            }
        }
    }

    private var attributedText: NSAttributedString {
        let text = NSMutableAttributedString()
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4

        for (index, entry) in entries.enumerated() {
            if index > 0 {
                text.append(NSAttributedString(string: "\n"))
            }

            text.append(
                NSAttributedString(
                    string: entry.text,
                    attributes: [
                        .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                        .foregroundColor: color(for: entry.source),
                        .paragraphStyle: paragraphStyle
                    ]
                )
            )
        }

        return text
    }

    private func color(for source: ConsoleLogSource) -> UIColor {
        switch source {
        case .app:
            return .label
        case .ffmpeg:
            return .systemOrange
        case .download:
            return .systemCyan
        }
    }

    final class Coordinator {
        var lastEntryID: Int?
    }
}

@MainActor
enum Diagnostics {
    private static let start = ProcessInfo.processInfo.systemUptime
    private static var events: [[String: Any]] = []
    private static var file: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("Pricovery-Build-11-Diagnostics.json")
    }
    static func note(_ event: String, _ value: Int = 0) {
        let since = start
        let ms = Int((ProcessInfo.processInfo.systemUptime - since) * 1000)
        events.append(["ms": ms, "event": event, "value": value])
        if events.count > 2000 { events.removeFirst(200) }
    }
    static func clear() {
        events.removeAll()
        try? FileManager.default.removeItem(at: file)
    }
    static func export(_ entries: [ConsoleLogEntry]) throws -> URL {
        var counts: [String: Int] = [:]
        for entry in entries {
            counts[entry.source.rawValue, default: 0] += 1
            if entry.text.localizedCaseInsensitiveContains("error") {
                counts[entry.source.rawValue + ".errorLines", default: 0] += 1
            }
        }
        let payload: [String: Any] = [
            "schema": 1, "build": Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "unknown",
            "commit": Bundle.main.infoDictionary?["GIT_COMMIT_ID"] as? String ?? "unknown",
            "iOS": UIDevice.current.systemVersion,
            "lowPowerMode": ProcessInfo.processInfo.isLowPowerModeEnabled,
            "consoleCounts": counts, "events": events,
            "scope": "Current session only. Event times are relative milliseconds. Raw console content omitted."
        ]
        let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: file, options: [.atomic, .completeFileProtection])
        return file
    }
}
