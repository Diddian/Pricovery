import Foundation
import CryptoKit

struct BatchQualitySelection: Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case video
        case audio
    }

    let kind: Kind
    let height: Int?
    let photosCompatible: Bool
    let label: String

    init(
        kind: Kind,
        height: Int?,
        photosCompatible: Bool,
        label: String
    ) {
        self.kind = kind
        self.height = height
        self.photosCompatible = photosCompatible
        self.label = label
    }

    init(from format: YTDLPFormat) {
        if format.hasVideo {
            self.init(
                kind: .video,
                height: format.displayHeight,
                photosCompatible: format.isPhotosCompatible,
                label: format.qualityHeading
            )
        } else {
            self.init(
                kind: .audio,
                height: nil,
                photosCompatible: false,
                label: format.qualityHeading
            )
        }
    }

    func formatArguments(usesQualitySettings: Bool) -> String {
        var arguments: String
        switch kind {
        case .video:
            let base = "bv*[height=\(height ?? 0)]"
            let combined = photosCompatible
                ? "\(base)+bestaudio[ext=m4a]/\(base)+bestaudio"
                : "\(base)+bestaudio"
            arguments = "--format \(combined)/b[height=\(height ?? 0)]"
        case .audio:
            arguments = "--format ba/b"
        }
        if kind == .audio, !usesQualitySettings {
            arguments += " --extract-audio --audio-format best"
        }
        return arguments
    }

    static func outputIndicatesUnavailableFormat(_ output: String) -> Bool {
        output.localizedCaseInsensitiveContains("requested format is not available")
    }
}

struct TapesDownloadIdentity: Codable, Equatable, Sendable {
    let profileID: UUID
    let sourceKey: String
    let postKey: String
    let child: Int?
    let kind: String
}
struct DownloadFileEvidence: Codable, Equatable, Sendable {
    let relativePath: String
    let byteCount: Int64
    let sha256: String
    nonisolated static func capture(_ file: URL, root: URL) -> Self? {
        let base = root.resolvingSymlinksInPath().standardizedFileURL.path
        let actual = file.resolvingSymlinksInPath().standardizedFileURL
        guard actual.path.hasPrefix(base + "/"), let values = try? actual.resourceValues(forKeys:[.isRegularFileKey,.fileSizeKey]),
              values.isRegularFile == true, let count=values.fileSize, count>0,
              let handle=try? FileHandle(forReadingFrom:actual) else { return nil }
        defer { try? handle.close() }
        var digest=SHA256(); var size:Int64=0
        do { while let bytes=try handle.read(upToCount:1_048_576), !bytes.isEmpty { digest.update(data:bytes); size += Int64(bytes.count) } }
        catch { return nil }
        guard size == Int64(count) else { return nil }
        return Self(relativePath:String(actual.path.dropFirst(base.count+1)),byteCount:size,sha256:Data(digest.finalize()).base64EncodedString())
    }
    nonisolated func verifiedURL(root: URL) -> URL? {
        let file=root.appendingPathComponent(relativePath)
        return Self.capture(file,root:root)==self ? file : nil
    }
}
struct DownloadPreparedExport: Codable, Equatable, Sendable {
    let files: [DownloadFileEvidence]
    let primaryIndex: Int?
    let title: String?
    let partial: Bool
    var sourceHost:String? = nil
}
struct DownloadDestinationReceipt: Codable, Equatable, Sendable {
    enum Destination:String,Codable,Sendable { case applicationFolder, photos, shared }
    let itemID:UUID
    let destination:Destination
    let files:[DownloadFileEvidence]
    let count:Int
    let rootKey:String?
    let completedAt:Date
}
enum QueuedFileExporter {
    nonisolated static func copyVerified(files:[URL],prepared:[DownloadFileEvidence],sourceRoot:URL,destinationRoot:URL,directory:URL,name:String,folder:Bool) throws -> [DownloadFileEvidence] {
        let fm=FileManager.default
        let base=destinationRoot.resolvingSymlinksInPath().standardizedFileURL.path
        let resolved=directory.resolvingSymlinksInPath().standardizedFileURL.path
        guard resolved==base || resolved.hasPrefix(base+"/"),!name.isEmpty,
              URL(fileURLWithPath:name).lastPathComponent==name,name != ".",name != "..",
              !files.isEmpty,folder || files.count==1,
              files.compactMap({DownloadFileEvidence.capture($0,root:sourceRoot)})==prepared else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let target=directory.appendingPathComponent(name,isDirectory:folder)
        func snapshot(_ path:URL) -> [DownloadFileEvidence]? {
            let entries:[URL]
            if folder { guard let rows=try? fm.contentsOfDirectory(at:path,includingPropertiesForKeys:nil,options:[.skipsHiddenFiles]) else {return nil};entries=rows }
            else {entries=[path]}
            let receipts=entries.compactMap {DownloadFileEvidence.capture($0,root:destinationRoot)}
            return receipts.count==entries.count ? receipts.sorted{$0.relativePath<$1.relativePath}:nil
        }
        func matches(_ receipts:[DownloadFileEvidence]?) -> Bool {
            guard let receipts,receipts.count==prepared.count else {return false}
            return receipts.map{$0.sha256+":"+String($0.byteCount)}.sorted()==prepared.map{$0.sha256+":"+String($0.byteCount)}.sorted()
        }
        if !fm.fileExists(atPath:target.path) {
            let staging=directory.appendingPathComponent(".palladium-stage-"+UUID().uuidString,isDirectory:folder)
            defer {try? fm.removeItem(at:staging)}
            if folder {
                try fm.createDirectory(at:staging,withIntermediateDirectories:false)
                for (index,source) in files.enumerated() {
                    let direct=staging.appendingPathComponent(source.lastPathComponent)
                    let dest=fm.fileExists(atPath:direct.path) ? staging.appendingPathComponent(String(index)+"-"+source.lastPathComponent) : direct
                    try fm.copyItem(at:source,to:dest)
                }
            } else {try fm.copyItem(at:files[0],to:staging)}
            guard matches(snapshot(staging)) else {throw CocoaError(.fileReadCorruptFile)}
            try fm.moveItem(at:staging,to:target)
        }
        guard let receipts=snapshot(target),matches(receipts) else {throw CocoaError(.fileWriteUnknown)}
        return receipts
    }
}
struct QueuedDownloadConfiguration: Codable, Equatable {
    let presetRawValue: String
    let presetArgumentsJSON: String
    let extraArguments: String
    let downloadPlaylist: Bool
    let downloadSubtitles: Bool
    let embedThumbnail: Bool
    let autoRetryFailedDownloads: Bool
    let subtitleLanguagePattern: String
    let useCookies: Bool
    let cookieFileName: String
    let afterDownloadBehaviorRawValue: String
    var batchQuality: BatchQualitySelection?
    var postProcessing: PostProcessingPreferences?
    var filenameExportPresetRawValue: String?
    var customFilenameTemplate: String?
    var removeSponsorSegments: Bool?
    var embedSubtitles: Bool?
    var tapesDirectImage: Bool? = nil
    var tapesMedia: Bool? = nil
    var tapesIdentity: TapesDownloadIdentity? = nil

    init(
        presetRawValue: String,
        presetArgumentsJSON: String,
        extraArguments: String,
        downloadPlaylist: Bool,
        downloadSubtitles: Bool,
        embedThumbnail: Bool,
        autoRetryFailedDownloads: Bool,
        subtitleLanguagePattern: String,
        useCookies: Bool,
        cookieFileName: String,
        afterDownloadBehaviorRawValue: String,
        batchQuality: BatchQualitySelection? = nil,
        postProcessing: PostProcessingPreferences? = nil,
        filenameExportPreset: FilenameExportPreset = .default,
        customFilenameTemplate: String = "",
        removeSponsorSegments: Bool = false,
        embedSubtitles: Bool = false
    ) {
        self.presetRawValue = presetRawValue
        self.presetArgumentsJSON = presetArgumentsJSON
        self.extraArguments = extraArguments
        self.downloadPlaylist = downloadPlaylist
        self.downloadSubtitles = downloadSubtitles
        self.embedThumbnail = embedThumbnail
        self.autoRetryFailedDownloads = autoRetryFailedDownloads
        self.subtitleLanguagePattern = subtitleLanguagePattern
        self.useCookies = useCookies
        self.cookieFileName = cookieFileName
        self.afterDownloadBehaviorRawValue = afterDownloadBehaviorRawValue
        self.batchQuality = batchQuality
        self.postProcessing = postProcessing
        self.filenameExportPresetRawValue = filenameExportPreset.rawValue
        self.customFilenameTemplate = customFilenameTemplate
        self.removeSponsorSegments = removeSponsorSegments
        self.embedSubtitles = embedSubtitles
    }

    var preset: DownloadPreset {
        DownloadPreset(rawValue: presetRawValue) ?? .autoVideo
    }

    var afterDownloadBehavior: AfterDownloadBehavior {
        AfterDownloadBehavior(rawValue: afterDownloadBehaviorRawValue) ?? .ask
    }

    var filenameExportPreset: FilenameExportPreset {
        FilenameExportPreset(rawValue: filenameExportPresetRawValue ?? "") ?? .default
    }
}

enum DownloadQueueItemStatus: String, Codable, Equatable {
    case pending
    case running
    case awaitingAction
    case succeeded
    case partial
    case failed
    case cancelled

    var isOutstanding: Bool {
        self == .pending || self == .running || self == .awaitingAction
    }

    var isActive: Bool {
        self == .running || self == .awaitingAction
    }

    var isTerminal: Bool {
        !isOutstanding
    }
}

struct DownloadQueueItem: Codable, Identifiable, Equatable {
    let id: UUID
    var url: String
    var configuration: QueuedDownloadConfiguration
    let createdAt: Date
    var status: DownloadQueueItemStatus
    var title: String?
    var errorMessage: String?
    var completedAt: Date?
    var preparedExport: DownloadPreparedExport? = nil
    var destinationReceipt: DownloadDestinationReceipt? = nil
    var exportInFlight: DownloadDestinationReceipt.Destination? = nil
}

struct DownloadQueue: Codable, Equatable {
    private(set) var items: [DownloadQueueItem]
    private(set) var isActive: Bool
    private(set) var destinationReceipts: [DownloadDestinationReceipt]? = nil

    init(items: [DownloadQueueItem] = [], isActive: Bool = false, destinationReceipts: [DownloadDestinationReceipt]? = nil) {
        self.items = items
        self.isActive = isActive
        self.destinationReceipts = destinationReceipts
    }

    var outstandingCount: Int {
        items.filter { $0.status.isOutstanding }.count
    }

    var currentItem: DownloadQueueItem? {
        items.first(where: { $0.status.isActive })
    }

    var nextPendingItem: DownloadQueueItem? {
        items.first(where: { $0.status == .pending })
    }

    var pendingItems: [DownloadQueueItem] {
        items.filter { $0.status == .pending }
    }

    var hasPendingItems: Bool {
        nextPendingItem != nil
    }

    var hasTerminalItems: Bool {
        items.contains(where: { $0.status.isTerminal })
    }

    static func parsedLinks(from text: String) -> [String] {
        text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    @discardableResult
    mutating func append(
        linksText: String,
        configuration: QueuedDownloadConfiguration,
        now: Date = Date()
    ) -> [DownloadQueueItem] {
        let newItems = Self.parsedLinks(from: linksText).map { link in
            DownloadQueueItem(
                id: UUID(),
                url: link,
                configuration: configuration,
                createdAt: now,
                status: .pending
            )
        }
        items.append(contentsOf: newItems)
        return newItems
    }

    @discardableResult
    mutating func applyBatchQualityToPending(_ selection: BatchQualitySelection) -> Int {
        var updatedCount = 0
        for index in items.indices where items[index].status == .pending && items[index].configuration.tapesMedia != true {
            items[index].configuration.batchQuality = selection
            updatedCount += 1
        }
        return updatedCount
    }

    @discardableResult
    mutating func clearBatchQualityFromPending() -> Int {
        var clearedCount = 0
        for index in items.indices where items[index].status == .pending {
            if items[index].configuration.batchQuality != nil {
                items[index].configuration.batchQuality = nil
                clearedCount += 1
            }
        }
        return clearedCount
    }

    mutating func start() {
        guard hasPendingItems else {
            isActive = false
            return
        }
        isActive = true
    }

    mutating func pause() {
        isActive = false
    }

    mutating func markRunning(_ id: UUID) {
        guard currentItem == nil,
              let index = index(of: id),
              items[index].status == .pending else {
            return
        }
        items[index].status = .running
        items[index].errorMessage = nil
        items[index].completedAt = nil
    }

    mutating func markAwaitingAction(_ id: UUID, title: String? = nil, prepared: DownloadPreparedExport? = nil) {
        guard let index = index(of: id), items[index].status == .running else { return }
        items[index].status = .awaitingAction
        items[index].title = title
        items[index].preparedExport = prepared
    }

    mutating func beginExport(_ id:UUID,destination:DownloadDestinationReceipt.Destination) {
        guard let i=index(of:id),items[i].status == .awaitingAction else { return };items[i].exportInFlight=destination
    }
    mutating func clearExportAttempt(_ id:UUID) {
        guard let i=index(of:id),items[i].status == .awaitingAction else {return};items[i].exportInFlight=nil
    }
    mutating func recordDestination(_ receipt:DownloadDestinationReceipt) {
        guard let i=index(of:receipt.itemID),items[i].status == .awaitingAction else { return };items[i].destinationReceipt=receipt;items[i].exportInFlight=nil
    }

    mutating func markCompleted(
        _ id: UUID,
        partial: Bool,
        title: String? = nil,
        now: Date = Date()
    ) {
        guard let index = index(of: id), items[index].status.isActive else { return }
        items[index].status = partial ? .partial : .succeeded
        items[index].title = title ?? items[index].title
        items[index].errorMessage = nil
        items[index].completedAt = now
        if let receipt=items[index].destinationReceipt {
            var history=destinationReceipts ?? [];history.removeAll { $0.itemID==receipt.itemID };history.append(receipt)
            destinationReceipts=Array(history.suffix(100))
        }
        stopIfFinished()
    }

    mutating func markFailed(
        _ id: UUID,
        errorMessage: String?,
        now: Date = Date()
    ) {
        guard let index = index(of: id), items[index].status.isActive else { return }
        items[index].status = .failed
        items[index].errorMessage = errorMessage
        items[index].completedAt = now
        stopIfFinished()
    }

    mutating func markCancelled(_ id: UUID, now: Date = Date()) {
        guard let index = index(of: id), items[index].status.isActive else { return }
        items[index].status = .cancelled
        items[index].completedAt = now
        isActive = false
    }

    @discardableResult
    mutating func restart(_ id: UUID) -> DownloadQueueItem? {
        guard let index = index(of: id),
              currentItem == nil, !items[index].url.isEmpty, items[index].preparedExport == nil,
              items[index].status == .failed || items[index].status == .cancelled else {
            return nil
        }
        items[index].status = .running
        items[index].errorMessage = nil
        items[index].completedAt = nil
        return items[index]
    }

    mutating func requeue(_ id: UUID) {
        guard let index = index(of: id), items[index].status == .running else {
            return
        }
        items[index].status = .pending
        items[index].title = nil
        items[index].errorMessage = nil
        items[index].completedAt = nil
    }

    mutating func remove(_ id: UUID) {
        guard let index = index(of: id), !items[index].status.isActive else { return }
        items.remove(at: index)
        stopIfFinished()
    }

    mutating func clearTerminalItems() {
        items.removeAll(where: { $0.status.isTerminal })
    }

    mutating func movePending(fromOffsets source: IndexSet, toOffset destination: Int) {
        var pending = pendingItems
        guard source.allSatisfy({ pending.indices.contains($0) }),
              destination >= 0,
              destination <= pending.count else {
            return
        }

        let moving = source.sorted().map { pending[$0] }
        for index in source.sorted(by: >) {
            pending.remove(at: index)
        }
        let adjustedDestination = destination - source.filter { $0 < destination }.count
        pending.insert(contentsOf: moving, at: adjustedDestination)

        var pendingIterator = pending.makeIterator()
        for index in items.indices where items[index].status == .pending {
            if let nextItem = pendingIterator.next() {
                items[index] = nextItem
            }
        }
    }

    func restoredPaused() -> DownloadQueue {
        let restoredItems = items.compactMap { item -> DownloadQueueItem? in
            switch item.status {
            case .succeeded, .partial:
                return nil
            case .awaitingAction:
                return item
            case .running:
                var restored = item
                restored.status = .pending
                restored.title = nil
                restored.errorMessage = nil
                restored.completedAt = nil
                return restored
            case .pending, .failed, .cancelled:
                return item
            }
        }
        return DownloadQueue(items: restoredItems, isActive: false,destinationReceipts:destinationReceipts)
    }

    func persistableState() -> DownloadQueue {
        DownloadQueue(
            items: items.filter { $0.status != .succeeded && $0.status != .partial }.map { item in
                guard item.configuration.tapesMedia==true, URLComponents(string:item.url)?.query != nil else { return item }
                var safe=item;safe.url=""
                if safe.status == .running || safe.status == .pending {
                    safe.status = .failed
                    safe.errorMessage="Private media address expired after restart. Open the exact post and download it again."
                }
                return safe
            },
            isActive: false,destinationReceipts:destinationReceipts
        )
    }

    private func index(of id: UUID) -> Int? {
        items.firstIndex(where: { $0.id == id })
    }

    private mutating func stopIfFinished() {
        if !hasPendingItems && currentItem == nil {
            isActive = false
        }
    }
}

enum DownloadQueuePersistence {
    static let defaultsKey = "palladium.downloadQueue"

    static func load(from defaults: UserDefaults = .standard) -> DownloadQueue {
        guard let data = defaults.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode(DownloadQueue.self, from: data) else {
            return DownloadQueue()
        }
        return decoded.restoredPaused()
    }

    @discardableResult
    static func save(_ queue: DownloadQueue, to defaults: UserDefaults = .standard) -> Bool {
        let state = queue.persistableState()
        guard !state.items.isEmpty || state.destinationReceipts?.isEmpty == false else {
            defaults.removeObject(forKey:defaultsKey)
            return defaults.object(forKey:defaultsKey) == nil
        }
        guard let data = try? JSONEncoder().encode(state) else { return false }
        defaults.set(data,forKey:defaultsKey)
        return defaults.data(forKey:defaultsKey) == data
    }
}
