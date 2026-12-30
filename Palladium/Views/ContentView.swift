//
//  ContentView.swift
//  Palladium
//
//  Created by TfourJ on 3. 3. 26.
//

import SwiftUI
import AVKit
import WebKit
import Combine
import OSLog
import Foundation

struct ContentView: View {
    enum AppTab: Hashable {
        case discover
        case explore
        case download
        case downloads
        case settings
        case console
    }

    enum PhotosMediaType: Equatable {
        case video
        case image
    }

    enum PhotosCompatibilityState: Equatable {
        case checking
        case compatible(PhotosMediaType)
        case incompatible(String)

        var isCompatible: Bool {
            if case .compatible = self {
                return true
            }
            return false
        }
    }

    static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.diddian.pricovery",
        category: "python"
    )

    static let presetDefaultsKey = "palladium.selectedPreset"
    static let customArgsDefaultsKey = "palladium.customArgs"
    static let showCustomDownloadOptionDefaultsKey = "palladium.showCustomDownloadOption"
    static let downloadPresetSettingsDefaultsKey = "palladium.downloadPresetSettings"
    static let extraArgsDefaultsKey = "palladium.extraArgs"
    static let filenameExportPresetDefaultsKey = "palladium.filenameExportPreset"
    static let customFilenameTemplateDefaultsKey = "palladium.customFilenameTemplate"
    static let afterDownloadBehaviorDefaultsKey = "palladium.afterDownloadBehavior"
    static let askUserAfterDownloadDefaultsKey = "palladium.askUserAfterDownload"
    static let selectedPostDownloadActionDefaultsKey = "palladium.selectedPostDownloadAction"
    static let notificationsEnabledDefaultsKey = "palladium.notificationsEnabled"
    static let rememberSelectedPresetDefaultsKey = "palladium.rememberSelectedPreset"
    static let autoDownloadOnPasteDefaultsKey = "palladium.autoDownloadOnPaste"
    static let shareSheetDownloadModeDefaultsKey = "palladium.shareSheetDownloadMode"
    static let showShareSheetFormatButtonDefaultsKey = "palladium.showShareSheetFormatButton"
    static let showShareSheetFillURLButtonDefaultsKey = "palladium.showShareSheetFillURLButton"
    static let autoPasteLinkEnabledDefaultsKey = "palladium.autoPasteLinkEnabled"
    static let autoPasteDownloadModeDefaultsKey = "palladium.autoPasteDownloadMode"
    static let autoPasteLastChangeCountDefaultsKey = "palladium.autoPasteLastChangeCount"
    static let autoPasteLastLinkDefaultsKey = "palladium.autoPasteLastLink"
    static let downloadPlaylistDefaultsKey = "palladium.downloadPlaylist"
    static let downloadSubtitlesDefaultsKey = "palladium.downloadSubtitles"
    static let embedSubtitlesDefaultsKey = "palladium.embedSubtitles"
    static let embedThumbnailDefaultsKey = "palladium.embedThumbnail"
    static let removeSponsorSegmentsDefaultsKey = "palladium.removeSponsorSegments"
    static let defaultDownloadPlaylistDefaultsKey = "palladium.defaultDownloadPlaylist"
    static let defaultDownloadSubtitlesDefaultsKey = "palladium.defaultDownloadSubtitles"
    static let defaultEmbedThumbnailDefaultsKey = "palladium.defaultEmbedThumbnail"
    static let defaultRemoveSponsorSegmentsDefaultsKey = "palladium.defaultRemoveSponsorSegments"
    static let defaultUseCookiesDefaultsKey = "palladium.defaultUseCookies"
    static let restoreDownloadDefaultsDefaultsKey = "palladium.restoreDownloadDefaults"
    static let autoRetryFailedDownloadsDefaultsKey = "palladium.autoRetryFailedDownloads"
    static let saveIncompleteDownloadsToHistoryDefaultsKey = "palladium.saveIncompleteDownloadsToHistory"
    static let detailedProgressEnabledDefaultsKey = "palladium.detailedProgressEnabled"
    static let linkPreviewEnabledDefaultsKey = "palladium.linkPreviewEnabled"
    static let overwriteDownloadFolderDefaultsKey = "palladium.overwriteDownloadFolder"
    static let backgroundDownloadsEnabledDefaultsKey = "palladium.backgroundDownloadsEnabled"
    static let backgroundDownloadModeDefaultsKey = "palladium.backgroundDownloadMode"
    static let subtitleLanguagePatternDefaultsKey = "palladium.subtitleLanguagePattern"
    static let customSubtitleLanguagePatternDefaultsKey = "palladium.customSubtitleLanguagePattern"
    static let useCookiesDefaultsKey = "palladium.useCookies"
    static let selectedCookieFileNameDefaultsKey = "palladium.selectedCookieFileName"
    static let linkHistoryEnabledDefaultsKey = "palladium.linkHistoryEnabled"
    static let linkHistoryLimitDefaultsKey = "palladium.linkHistoryLimit"
    static let linkHistoryEntriesDefaultsKey = "palladium.linkHistoryEntries"
    static let hideHistoryCountDefaultsKey = "palladium.hideHistoryCount"
    static let appAppearanceModeDefaultsKey = "palladium.appAppearanceMode"
    static let showTemporaryDownloadsDefaultsKey = "palladium.showTemporaryDownloads"
    static let packageVersionsTextDefaultsKey = "palladium.packageVersionsText"
    static let checkPackageUpdatesOnLaunchDefaultsKey = "palladium.checkPackageUpdatesOnLaunch"
    static let autoUpdatePackagesOnLaunchDefaultsKey = "palladium.autoUpdatePackagesOnLaunch"
    static let packageSourceModeDefaultsKey = "palladium.packageSourceMode"
    static let customPackageSpecsDefaultsKey = "palladium.customPackageSpecs"
    static let additionalManagedPackagesDefaultsKey = "palladium.additionalManagedPackages"
    static let lockedPackageVersionsDefaultsKey = "palladium.lockedPackageVersions"
    static let disableWebKitJSIPatchDefaultsKey = "palladium.disableWebKitJSIPatch"
    static let youtubePatchModeDefaultsKey = "palladium.youtubePatchMode"
    static let defaultLinkHistoryLimit = 10
    static let maxLinkHistoryLimit = 50

    @Environment(\.scenePhase) var scenePhase
    @Environment(\.locale) var appLocale
    @State var isRunning = false
    @State var statusText = "idle"
    @State var urlText: String
    @State var progressText = String(localized: "download.prompt.idle", bundle: .app)
    @State var playlistProgress: PlaylistProgressSnapshot?
    @State var downloadErrorText: String?
    @State var selectedPreset: DownloadPreset
    @State var customArgsText: String
    @State var downloadPresetSettings: [DownloadPresetSetting]
    @State var extraArgsText: String
    @State var filenameExportPreset: FilenameExportPreset
    @State var customFilenameTemplate: String
    @State var afterDownloadBehavior: AfterDownloadBehavior
    @State var notificationsEnabled: Bool
    @State var rememberSelectedPreset: Bool
    @State var autoDownloadOnPaste: Bool
    @State var shareSheetDownloadMode: ShareSheetDownloadMode
    @State var showShareSheetFormatButton: Bool
    @State var showShareSheetFillURLButton: Bool
    @State var autoPasteLinkEnabled: Bool
    @State var autoPasteDownloadMode: ShareSheetDownloadMode
    @State var downloadPlaylist: Bool
    @State var downloadSubtitles: Bool
    @State var embedSubtitles: Bool
    @State var embedThumbnail: Bool
    @State var removeSponsorSegments: Bool
    @State var defaultDownloadPlaylist: Bool
    @State var defaultDownloadSubtitles: Bool
    @State var defaultEmbedThumbnail: Bool
    @State var defaultRemoveSponsorSegments: Bool
    @State var defaultUseCookies: Bool
    @State var restoreDownloadDefaults: Bool
    @State var autoRetryFailedDownloads: Bool
    @State var saveIncompleteDownloadsToHistory: Bool
    @State var detailedProgressEnabled: Bool
    @State var linkPreviewEnabled: Bool
    @State var overwriteDownloadFolder: Bool
    @State var backgroundDownloadsEnabled: Bool
    @State var backgroundDownloadMode: BackgroundDownloadMode
    @State var subtitleLanguagePattern: String
    @State var customSubtitleLanguagePattern: String
    @State var useCookies: Bool
    @State var selectedCookieFileName: String
    @State var importedCookieFiles: [ImportedCookieFile]
    @State var linkHistoryEnabled: Bool
    @State var linkHistoryLimit: Int
    @State var linkHistoryEntries: [LinkHistoryEntry]
    @State var hideHistoryCount: Bool
    @State var appAppearanceMode: AppAppearanceMode
    @State var showTemporaryDownloads: Bool
    @State var selectedTab: AppTab = .discover
    @StateObject private var feed = PricoveryFeedModel()
    @State private var tapeContext: PricoveryTapeContext?
    // In-memory only. Capture the *actual* Library screen before leaving it, never recreate its state.
    @State private var libraryBackSnapshot: UIImage?
    @StateObject private var bookmarks = PricoveryBookmarks()
    @State var packageStatusText = "idle"
    @State var versionsText: String
    @State var packageUpdatesAvailable = false
    @State var runtimePackagesMissing = false
    @State var packageUpdatesSummaryText = String(localized: "packages.summary.idle", bundle: .app)
    @State var availablePackageVersions: [String: [String]] = [:]
    @State var isLoadingPackageVersions = false
    @State var isPackageRunning = false
    @State var isAutomaticallyUpdatingPackages = false
    @State var packageActivityText: String?
    @State var packageFlowStartDate: Date?
    @State var showsSlowPackageUpdateActions = false
    @State var hasLoadedPackageStatus = false
    @State var checkPackageUpdatesOnLaunch: Bool
    @State var autoUpdatePackagesOnLaunch: Bool
    @State var packageSourceMode: PackageSourceMode
    @State var customPackageSpecsText: String
    @State var additionalManagedPackageNames: [String]
    @State var lockedPackageVersions: [String: String]
    @State var youtubePatchMode: YouTubePatchMode
    @State var storageSummary: StorageManagementSummary = .empty
    @StateObject var consoleLogStore: ConsoleLogStore
    @State var completedDownloadResult: CompletedDownloadResult?
    @State var pendingPostDownloadResults: [CompletedDownloadResult] = []
    @State var completedDownloadAllowsSaveToApplicationFolder = true
    @State var completedPhotosCompatibility: PhotosCompatibilityState = .checking
    @State var showDownloadActionSheet = false
    @State var advancePostDownloadAfterActionSheetDismissal = false
    @State var advancePostDownloadAfterSharing = false
    @State var sharedPostDownloadFolderID: UUID?
    @State var sharedPostDownloadFolderURL: URL?
    @State var alertMessage: String?
    @State var showAlert = false
    @State var reopenDownloadActionAfterAlert = false
    @State var toastMessage: String?
    @State var showToastMessage = false
    @State var sharePayload: SharePayload?
    @State var currentDownloadTask: Task<Void, Never>?
    @State var currentPackageTask: Task<Void, Never>?
    @State var cancelMarkerURL: URL?
    @State var downloadCancelRequested = false
    @State var downloadStoppedByBackgroundTask = false
    @State var lastDownloadProgressPercent: Double?
    @State var backgroundDownloadProgress = BackgroundDownloadProgress()
    @State var ffmpegProgressDurationSeconds: Double?
    @State var pendingDownloadProgressLine = ""
    @State var isInstallingPackagesDuringDownload = false
    @State var galleryDownloadExpectedCount = 0
    @State var galleryDownloadCompletedCount = 0
    @State var galleryDownloadFailedCount = 0
    @State var galleryDownloadFailedItems: [String] = []
    @State var galleryDownloadedOutputPaths = Set<String>()
    @State var pendingConsoleChunks = ""
    @State var isConsoleFlushScheduled = false
    @State var keyboardDismissTapInstalled = false
    @State var showShareSheetDownloadPicker = false
    @State var shareSheetURL = ""
    @State var pendingSharedFormatURL = ""
    @State var pendingSharedDownloadURL = ""
    @State var pendingSharedDownloadPreset: DownloadPreset?
    @State var lastConsumedShortcutRequestID: UUID?
    @State var galleryItems: [GalleryItem] = []
    @State var selectedGalleryItemIndices = Set<Int>()
    @State var showGalleryPicker = false
    @State var isResolvingGallery = false
    @State var availableFormats: [YTDLPFormat] = []
    @State var formatPickerTitle = ""
    @State var showFormatPicker = false
    @State var isResolvingFormats = false
    @State var linkPreviewState: LinkPreviewState?
    @State var linkPreviewTask: Task<Void, Never>?
    @State var linkPreviewCache: [LinkPreviewRequest: CachedLinkPreview] = [:]
    @State var downloadQueue: DownloadQueue
    @State var awaitingQueueItemID: UUID?
    @State var awaitingQueueItemWasPartial = false
    @State var queueConsoleInitialized = false
    @State var shareSheetCompletion: (() -> Void)?
    @State var showDownloadQueueSheet = false
    @State var isResolvingQueueQuality = false
    @State var queueQualityFormats: [YTDLPFormat] = []
    @State var queueQualityPickerTitle = ""
    @State var showQueueQualityPicker = false
    @State var pendingBatchRepickItemID: UUID?
    @State var perLinkQualityActive = false
    @State var pendingPerLinkQualityItemID: UUID?

    init() {
        let rememberPreset = Self.loadRememberSelectedPreset()
        let downloadPresetSettings = Self.loadDownloadPresetSettings()
        let visiblePresets = DownloadOptions.visiblePresets(from: downloadPresetSettings)
        let selectedPreset = Self.loadSelectedPreset(rememberSelection: rememberPreset)
        let shareSheetDownloadMode = Self.loadShareSheetDownloadMode()
        _urlText = State(initialValue: "")
        _selectedPreset = State(initialValue: visiblePresets.contains(selectedPreset) ? selectedPreset : (visiblePresets.first ?? .autoVideo))
        _customArgsText = State(initialValue: Self.loadCustomArgs())
        _downloadPresetSettings = State(initialValue: downloadPresetSettings)
        _extraArgsText = State(initialValue: Self.loadExtraArgs())
        _filenameExportPreset = State(initialValue: Self.loadFilenameExportPreset())
        _customFilenameTemplate = State(initialValue: Self.loadCustomFilenameTemplate())
        _afterDownloadBehavior = State(initialValue: Self.loadAfterDownloadBehavior())
        _notificationsEnabled = State(initialValue: Self.loadNotificationsEnabled())
        _rememberSelectedPreset = State(initialValue: rememberPreset)
        _autoDownloadOnPaste = State(initialValue: Self.loadAutoDownloadOnPaste())
        _shareSheetDownloadMode = State(initialValue: Self.clampShareSheetMode(shareSheetDownloadMode, visiblePresets: visiblePresets))
        _showShareSheetFormatButton = State(initialValue: Self.loadShowShareSheetFormatButton())
        _showShareSheetFillURLButton = State(initialValue: Self.loadShowShareSheetFillURLButton())
        _autoPasteLinkEnabled = State(initialValue: Self.loadAutoPasteLinkEnabled())
        _autoPasteDownloadMode = State(
            initialValue: Self.clampShareSheetMode(Self.loadAutoPasteDownloadMode(), visiblePresets: visiblePresets)
        )
        let restoreDefaults = Self.loadRestoreDownloadDefaults()
        let defPlaylist = Self.loadDefaultDownloadPlaylist()
        let defSubtitles = Self.loadDefaultDownloadSubtitles()
        let defThumbnail = Self.loadDefaultEmbedThumbnail()
        let defSponsorBlock = Self.loadDefaultRemoveSponsorSegments()
        let defCookies = Self.loadDefaultUseCookies()
        _downloadPlaylist = State(initialValue: restoreDefaults ? defPlaylist : Self.loadDownloadPlaylist())
        _downloadSubtitles = State(initialValue: restoreDefaults ? defSubtitles : Self.loadDownloadSubtitles())
        _embedSubtitles = State(initialValue: Self.loadEmbedSubtitles())
        _embedThumbnail = State(initialValue: restoreDefaults ? defThumbnail : Self.loadEmbedThumbnail())
        _removeSponsorSegments = State(
            initialValue: restoreDefaults ? defSponsorBlock : Self.loadRemoveSponsorSegments()
        )
        _defaultDownloadPlaylist = State(initialValue: defPlaylist)
        _defaultDownloadSubtitles = State(initialValue: defSubtitles)
        _defaultEmbedThumbnail = State(initialValue: defThumbnail)
        _defaultRemoveSponsorSegments = State(initialValue: defSponsorBlock)
        _defaultUseCookies = State(initialValue: defCookies)
        _restoreDownloadDefaults = State(initialValue: restoreDefaults)
        _autoRetryFailedDownloads = State(initialValue: Self.loadAutoRetryFailedDownloads())
        _saveIncompleteDownloadsToHistory = State(initialValue: Self.loadSaveIncompleteDownloadsToHistory())
        _detailedProgressEnabled = State(initialValue: Self.loadDetailedProgressEnabled())
        _linkPreviewEnabled = State(initialValue: Self.loadLinkPreviewEnabled())
        _overwriteDownloadFolder = State(initialValue: Self.loadOverwriteDownloadFolder())
        _backgroundDownloadsEnabled = State(initialValue: Self.loadBackgroundDownloadsEnabled())
        _backgroundDownloadMode = State(initialValue: Self.loadBackgroundDownloadMode())
        _subtitleLanguagePattern = State(initialValue: Self.loadSubtitleLanguagePattern())
        _customSubtitleLanguagePattern = State(initialValue: Self.loadCustomSubtitleLanguagePattern())
        _useCookies = State(initialValue: restoreDefaults ? defCookies : Self.loadUseCookies())
        _selectedCookieFileName = State(initialValue: Self.loadSelectedCookieFileName())
        _importedCookieFiles = State(initialValue: [])
        _linkHistoryEnabled = State(initialValue: Self.loadLinkHistoryEnabled())
        let linkHistoryLimit = Self.loadLinkHistoryLimit()
        _linkHistoryLimit = State(initialValue: linkHistoryLimit)
        _linkHistoryEntries = State(initialValue: Self.loadLinkHistoryEntries(limit: linkHistoryLimit))
        _hideHistoryCount = State(initialValue: Self.loadHideHistoryCount())
        _appAppearanceMode = State(initialValue: Self.loadAppAppearanceMode())
        _showTemporaryDownloads = State(initialValue: Self.loadShowTemporaryDownloads())
        _versionsText = State(initialValue: Self.loadCachedPackageVersionsText())
        _checkPackageUpdatesOnLaunch = State(initialValue: Self.loadCheckPackageUpdatesOnLaunch())
        _autoUpdatePackagesOnLaunch = State(initialValue: Self.loadAutoUpdatePackagesOnLaunch())
        _packageSourceMode = State(initialValue: Self.loadPackageSourceMode())
        _customPackageSpecsText = State(initialValue: Self.loadCustomPackageSpecsText())
        let additionalManagedPackageNames = Self.loadAdditionalManagedPackageNames()
        _additionalManagedPackageNames = State(initialValue: additionalManagedPackageNames)
        _lockedPackageVersions = State(
            initialValue: Self.loadLockedPackageVersions(
                additionalManagedPackageNames: additionalManagedPackageNames
            )
        )
        _youtubePatchMode = State(initialValue: Self.loadYouTubePatchMode())
        _consoleLogStore = StateObject(wrappedValue: ConsoleLogStore())
        _downloadQueue = State(initialValue: DownloadQueuePersistence.load())
        _awaitingQueueItemID = State(initialValue: nil)
        _shareSheetCompletion = State(initialValue: nil)
    }

    private func captureBackSnapshot() -> UIImage? {
        guard let window = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
            .first(where:{ $0.activationState == .foregroundActive })?.windows.first(where:{ $0.isKeyWindow }),
              window.bounds.width > 0, window.bounds.height > 0 else { return nil }
        // The image is transient view-state, never written to disk, exported, or fetched.
        let renderer = UIGraphicsImageRenderer(bounds:window.bounds)
        var drew = false
        let image = renderer.image { _ in drew = window.drawHierarchy(in:window.bounds,afterScreenUpdates:false) }
        return drew ? image : nil
    }
    private var tapeTabSelection: Binding<AppTab> {
        Binding(get:{ selectedTab }, set:{ tab in
            if selectedTab == .downloads && tab != .downloads { libraryBackSnapshot = captureBackSnapshot() }
            selectedTab = tab
        })
    }
    private func closeTapeContext() {
        guard let context = tapeContext else { return }
        context.model.setEnabled(false)
        tapeContext = nil
    }
    private func returnFromTapes() {
        closeTapeContext()
        selectedTab = .downloads
    }
    private func openExploreTapes(_ selected: String?) {
        guard selected == nil || feed.chosen else { return }
        closeTapeContext()
        if let selected { feed.jump(selected) }
        selectedTab = .discover
    }
    private func syncExploreScanning() {
        let engineBusy = isRunning || isPackageRunning
        feed.setExploreBrowsing(selectedTab == .explore && scenePhase == .active && !engineBusy,
                               resumeTapes:selectedTab == .discover && tapeContext == nil && scenePhase == .active && !engineBusy)
    }
    private func openLikedTapes(_ entries: [PricoveryBookmarks.Entry], selected: String) {
        guard feed.chosen, bookmarks.owner == feed.profileID else { return }
        let player = PricoveryFeedModel(replayProfile:feed.activeProfile)
        guard player.startLikedContext(entries, selected:selected) else { return }
        closeTapeContext()
        feed.setEnabled(false)
        libraryBackSnapshot = captureBackSnapshot()
        tapeContext = .init(origin:.library, owner:feed.profileID, model:player,
                            returnSnapshot:libraryBackSnapshot)
        selectedTab = .discover
    }

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: tapeTabSelection) {
                Group {
                    if let context = tapeContext, context.owner == feed.profileID {
                        PricoveryFeedView(engineBusy:isRunning || isPackageRunning, onDownload:{ link, image in
                            enqueueTapesMedia(link, image:image)
                        }, model:context.model, onSearch:{}, contextOrigin:context.origin, onBack:returnFromTapes,
                                           backSnapshot:context.returnSnapshot)
                            .id(context.id)
                    } else {
                        PricoveryFeedView(engineBusy: isRunning || isPackageRunning, onDownload: { link, image in
                            enqueueTapesMedia(link, image:image)
                        }, model:feed, onSearch:{ feed.requestExploreSearch(); selectedTab = .explore }, onBack:returnFromTapes,
                                           backSnapshot:libraryBackSnapshot)
                    }
                }
                .tabItem { Label("Tapes", systemImage: "play.rectangle") }
                .tag(AppTab.discover)

                PricoveryExplore(model:feed, play:openExploreTapes)
                    .id(feed.profileID)
                    .tabItem { Label("Explore",systemImage:"square.grid.2x2") }
                    .tag(AppTab.explore)

                DownloadTabView(
                    statusText: $statusText,
                    urlText: $urlText,
                    selectedPreset: $selectedPreset,
                    visibleDownloadPresets: visibleDownloadPresets,
                    downloadPlaylist: $downloadPlaylist,
                    downloadSubtitles: $downloadSubtitles,
                    embedSubtitles: $embedSubtitles,
                    embedThumbnail: $embedThumbnail,
                    removeSponsorSegments: $removeSponsorSegments,
                    subtitleLanguagePattern: $subtitleLanguagePattern,
                    customSubtitleLanguagePattern: $customSubtitleLanguagePattern,
                    useCookies: $useCookies,
                    selectedCookieFileName: $selectedCookieFileName,
                    importedCookieFiles: importedCookieFiles,
                    isRunning: isRunning,
                    progressText: progressText,
                    playlistProgress: playlistProgress,
                    downloadErrorText: downloadErrorText,
                    linkPreviewState: linkPreviewState,
                    linkPreviewIsInHistory: linkPreviewIsInHistory,
                    onDownload: { runDownloadFlow() },
                    onChooseFormat: resolveFormatSelection,
                    onCancel: cancelDownloadFlow,
                    onPastedURL: handlePastedURL,
                    linkHistoryEnabled: linkHistoryEnabled,
                    historyEntries: linkHistoryEntries,
                    hideHistoryCount: hideHistoryCount,
                    onSelectHistoryEntry: handleHistoryEntrySelection,
                    onDeleteHistoryEntry: removeHistoryEntry,
                    onCopyHistoryLink: copyHistoryLink,
                    downloadQueue: downloadQueue,
                    showDownloadQueueSheet: $showDownloadQueueSheet,
                    galleryItems: galleryItems,
                    selectedGalleryItemIndices: $selectedGalleryItemIndices,
                    showGalleryPicker: $showGalleryPicker,
                    isResolvingGallery: isResolvingGallery,
                    onDownloadGallerySelection: { runDownloadFlow(gallerySelectionOverride: selectedGalleryItemIndices) },
                    availableFormats: availableFormats,
                    formatPickerTitle: formatPickerTitle,
                    formatPickerEmbedsThumbnail: formatPickerEmbedsThumbnail,
                    showFormatPicker: $showFormatPicker,
                    isResolvingFormats: isResolvingFormats || isResolvingQueueQuality,
                    onDownloadFormat: { format in
                        handleDownloadFormatSelection(format)
                    },
                    onPreviewLoadFailure: { item, message in
                        appendConsoleText(
                            "[palladium] gallery preview failed to load item \(item.index): \(item.url) (\(message))\n"
                        )
                    }
                )
                .tabItem {
                    Label(String(localized: "tab.download", bundle: .app), systemImage: "arrow.down.circle")
                }
                .tag(AppTab.download)

                SavedDownloadsTabView(
                    savedDirectory: savedDownloadsDirectoryForView(),
                    temporaryDirectory: temporaryDownloadsDirectoryForView(),
                    showsTemporaryDownloads: showTemporaryDownloads,
                    onOpenOptions: openSavedDownloadActions,
                    profileName: feed.chosen ? feed.activeProfile.name : "Choose profile",
                    profileChoices:feed.profiles,
                    selectedProfile:feed.chosen ? feed.profileID : nil,
                    onSelectProfile:{ id in
                        closeTapeContext()
                        feed.selectProfile(id)
                        bookmarks.sync(feed.profiles,current:feed.chosen ? feed.profileID : nil)
                    },
                    onPlayLiked:openLikedTapes
                )
                .tabItem {
                    Label("Library",systemImage:"rectangle.stack")
                }
                .tag(AppTab.downloads)

                SettingsTabView(
                    checkPackageUpdatesOnLaunch: $checkPackageUpdatesOnLaunch,
                    autoUpdatePackagesOnLaunch: $autoUpdatePackagesOnLaunch,
                    customArgsText: $customArgsText,
                    extraArgsText: $extraArgsText,
                    filenameExportPreset: $filenameExportPreset,
                    customFilenameTemplate: $customFilenameTemplate,
                    selectedPreset: $selectedPreset,
                    afterDownloadBehavior: $afterDownloadBehavior,
                    notificationsEnabled: $notificationsEnabled,
                    rememberSelectedPreset: $rememberSelectedPreset,
                    autoDownloadOnPaste: $autoDownloadOnPaste,
                    autoPasteLinkEnabled: $autoPasteLinkEnabled,
                    autoPasteDownloadMode: $autoPasteDownloadMode,
                    autoRetryFailedDownloads: $autoRetryFailedDownloads,
                    saveIncompleteDownloadsToHistory: $saveIncompleteDownloadsToHistory,
                    detailedProgressEnabled: $detailedProgressEnabled,
                    linkPreviewEnabled: $linkPreviewEnabled,
                    overwriteDownloadFolder: $overwriteDownloadFolder,
                    backgroundDownloadsEnabled: $backgroundDownloadsEnabled,
                    backgroundDownloadMode: $backgroundDownloadMode,
                    downloadPresetSettings: $downloadPresetSettings,
                    shareSheetDownloadMode: $shareSheetDownloadMode,
                    showShareSheetFormatButton: $showShareSheetFormatButton,
                    showShareSheetFillURLButton: $showShareSheetFillURLButton,
                    linkHistoryEnabled: $linkHistoryEnabled,
                    linkHistoryLimit: $linkHistoryLimit,
                    hideHistoryCount: $hideHistoryCount,
                    appAppearanceMode: $appAppearanceMode,
                    showTemporaryDownloads: $showTemporaryDownloads,
                    useCookies: $useCookies,
                    selectedCookieFileName: $selectedCookieFileName,
                    defaultDownloadPlaylist: $defaultDownloadPlaylist,
                    defaultDownloadSubtitles: $defaultDownloadSubtitles,
                    defaultEmbedThumbnail: $defaultEmbedThumbnail,
                    defaultRemoveSponsorSegments: $defaultRemoveSponsorSegments,
                    defaultUseCookies: $defaultUseCookies,
                    restoreDownloadDefaults: $restoreDownloadDefaults,
                    importedCookieFiles: importedCookieFiles,
                    storageSummary: storageSummary,
                    packageSourceMode: $packageSourceMode,
                    customPackageSpecsText: $customPackageSpecsText,
                    additionalManagedPackageNames: $additionalManagedPackageNames,
                    lockedPackageVersions: $lockedPackageVersions,
                    youtubePatchMode: $youtubePatchMode,
                    packageStatusText: packageStatusText,
                    versionsText: versionsText,
                    updatesSummaryText: packageUpdatesSummaryText,
                    updatesAvailable: packageUpdatesAvailable,
                    runtimePackagesMissing: runtimePackagesMissing,
                    availablePackageVersions: availablePackageVersions,
                    isLoadingPackageVersions: isLoadingPackageVersions,
                    isRunning: isRunning,
                    isPackageRunning: isPackageRunning,
                    onRefreshVersions: refreshPackageVersions,
                    onCancelPackages: cancelPackageFlow,
                    onUpdatePackages: updatePackages,
                    onInstallPackagePayloadZip: installPackagePayloadZip,
                    onRestorePipPackages: restorePipPackages,
                    onRemoveManagedPackage: removeManagedPackage,
                    onReinstallPackages: reinstallPackages,
                    onCustomUpdatePackages: updatePackagesWithCustomVersions,
                    onFetchPackageVersions: fetchPackageIndexVersions,
                    onOpenPackageManager: loadPackageStatusIfNeeded,
                    onRefreshStorage: refreshStorageSummary,
                    onClearDownloadsStorage: clearTemporaryDownloadsStorage,
                    onClearSavedStorage: clearSavedDownloadsStorage,
                    onClearCacheStorage: clearYtDlpCacheStorage,
                    onPruneDownloadsStorage: pruneTemporaryDownloadsStorage,
                    onPruneSavedStorage: pruneSavedDownloadsStorage,
                    onPruneCacheStorage: pruneYtDlpCacheStorage,
                    onOpenStorageManager: refreshStorageSummary,
                    onRefreshCookieFiles: refreshImportedCookieFiles,
                    onImportCookieFile: importCookieFile,
                    onImportCookiesFromWebsite: importBrowserCookies,
                    onPasteCookieFile: pasteCookieFile,
                    onRenameCookieFile: renameImportedCookieFile,
                    onDeleteCookieFile: deleteImportedCookieFile
                )
                .tabItem {
                    Label(String(localized: "tab.settings", bundle: .app), systemImage: "slider.horizontal.3")
                }
                .badge(packageUpdatesAvailable ? Text(verbatim: "!") : nil)
                .tag(AppTab.settings)

            }
            .environmentObject(consoleLogStore)
            .onChange(of:selectedTab, initial:true) { _,tab in
                if tab != .discover { closeTapeContext() }
                if tab == .console { selectedTab = .settings }
                syncExploreScanning()
            }
            .onChange(of:isRunning || isPackageRunning) { _,_ in syncExploreScanning() }
            .onChange(of:feed.profileID) { _,_ in
                libraryBackSnapshot = nil
                closeTapeContext()
                if selectedTab == .explore { syncExploreScanning() }
            }
            .onChange(of:scenePhase) { _,phase in
                if phase != .active { libraryBackSnapshot = nil; tapeContext?.returnSnapshot = nil }
                syncExploreScanning()
            }
            .environmentObject(bookmarks)
            .environmentObject(feed)

            if showToastMessage, let toastMessage {
                Text(toastMessage)
                    .font(.headline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .shadow(radius: 8)
                    .padding(.top, 18)
                    .transition(.opacity)
            }

            if isAutomaticallyUpdatingPackages {
                automaticPackageUpdateOverlay
            }
        }
        .onChange(of: selectedTab, initial: true) { _, tab in Diagnostics.note("tab." + String(describing: tab)) }
        .onChange(of: downloadErrorText) { _, value in if value != nil { Diagnostics.note("download.error") } }
        .onChange(of: selectedPreset, initial: false) {
            persistPreferences()
        }
        .onChange(of: rememberSelectedPreset, initial: false) { _, isEnabled in
            if !isEnabled {
                UserDefaults.standard.removeObject(forKey: Self.presetDefaultsKey)
            }
            persistPreferences()
        }
        .onChange(of: customArgsText, initial: false) {
            persistPreferences()
        }
        .onChange(of: extraArgsText, initial: false) {
            persistPreferences()
        }
        .onChange(of: filenameExportPreset, initial: false) {
            persistPreferences()
        }
        .onChange(of: customFilenameTemplate, initial: false) {
            persistPreferences()
        }
        .onChange(of: downloadPresetSettings, initial: false) {
            let visiblePresets = DownloadOptions.visiblePresets(from: downloadPresetSettings)
            if !visiblePresets.contains(selectedPreset) {
                selectedPreset = visiblePresets.first ?? .autoVideo
            }
            if let mode = shareSheetDownloadMode.preset, !visiblePresets.contains(mode) {
                shareSheetDownloadMode = .ask
            }
            if let mode = autoPasteDownloadMode.preset, !visiblePresets.contains(mode) {
                autoPasteDownloadMode = .ask
            }
            persistPreferences()
        }
        .onChange(of: afterDownloadBehavior, initial: false) {
            persistPreferences()
        }
        .onChange(of: notificationsEnabled, initial: false) {
            persistPreferences()
            debugNotification("setting changed notificationsEnabled=\(notificationsEnabled)")
            if notificationsEnabled {
                requestNotificationAuthorizationIfNeeded()
            }
        }
        .onChange(of: autoDownloadOnPaste, initial: false) {
            persistPreferences()
        }
        .onChange(of: detailedProgressEnabled, initial: false) {
            persistPreferences()
        }
        .onChange(of: linkPreviewEnabled, initial: false) {
            persistPreferences()
        }
        .onChange(of: overwriteDownloadFolder, initial: false) {
            persistPreferences()
        }
        .onChange(of: linkPreviewInput, initial: true) { oldInput, newInput in
            refreshLinkPreview(debounce: LinkPreviewPolicy.shouldDebounce(from: oldInput.text, to: newInput.text))
        }
        .onChange(of: backgroundDownloadsEnabled, initial: false) {
            persistPreferences()
        }
        .onChange(of: backgroundDownloadMode, initial: false) {
            persistPreferences()
        }
        .onChange(of: shareSheetDownloadMode, initial: false) {
            persistPreferences()
        }
        .onChange(of: showShareSheetFormatButton, initial: false) {
            persistPreferences()
        }
        .onChange(of: showShareSheetFillURLButton, initial: false) {
            persistPreferences()
        }
        .onChange(of: autoPasteLinkEnabled, initial: false) {
            persistPreferences()
        }
        .onChange(of: autoPasteDownloadMode, initial: false) {
            persistPreferences()
        }
        .onChange(of: downloadPlaylist, initial: false) {
            persistPreferences()
        }
        .onChange(of: downloadSubtitles, initial: false) {
            persistPreferences()
        }
        .onChange(of: embedSubtitles, initial: false) {
            persistPreferences()
        }
        .onChange(of: embedThumbnail, initial: false) {
            persistPreferences()
        }
        .onChange(of: removeSponsorSegments, initial: false) {
            persistPreferences()
        }
        .onChange(of: defaultDownloadPlaylist, initial: false) {
            if restoreDownloadDefaults { downloadPlaylist = defaultDownloadPlaylist }
            persistPreferences()
        }
        .onChange(of: defaultDownloadSubtitles, initial: false) {
            if restoreDownloadDefaults { downloadSubtitles = defaultDownloadSubtitles }
            persistPreferences()
        }
        .onChange(of: defaultEmbedThumbnail, initial: false) {
            if restoreDownloadDefaults { embedThumbnail = defaultEmbedThumbnail }
            persistPreferences()
        }
        .onChange(of: defaultRemoveSponsorSegments, initial: false) {
            if restoreDownloadDefaults { removeSponsorSegments = defaultRemoveSponsorSegments }
            persistPreferences()
        }
        .onChange(of: defaultUseCookies, initial: false) {
            if restoreDownloadDefaults { useCookies = defaultUseCookies }
            persistPreferences()
        }
        .onChange(of: restoreDownloadDefaults, initial: false) {
            if restoreDownloadDefaults {
                downloadPlaylist = defaultDownloadPlaylist
                downloadSubtitles = defaultDownloadSubtitles
                embedThumbnail = defaultEmbedThumbnail
                removeSponsorSegments = defaultRemoveSponsorSegments
                useCookies = defaultUseCookies
            }
            persistPreferences()
        }
        .onChange(of: autoRetryFailedDownloads, initial: false) {
            persistPreferences()
        }
        .onChange(of: saveIncompleteDownloadsToHistory, initial: false) {
            persistPreferences()
        }
        .onChange(of: subtitleLanguagePattern, initial: false) {
            persistPreferences()
        }
        .onChange(of: customSubtitleLanguagePattern, initial: false) {
            persistPreferences()
        }
        .onChange(of: useCookies, initial: false) {
            persistPreferences()
        }
        .onChange(of: selectedCookieFileName, initial: false) {
            persistPreferences()
        }
        .onChange(of: linkHistoryEnabled, initial: false) {
            persistPreferences()
        }
        .onChange(of: linkHistoryLimit, initial: false) {
            trimLinkHistoryEntriesIfNeeded()
            persistPreferences()
        }
        .onChange(of: hideHistoryCount, initial: false) {
            persistPreferences()
        }
        .onChange(of: appAppearanceMode, initial: false) {
            persistPreferences()
        }
        .onChange(of: showTemporaryDownloads, initial: false) {
            persistPreferences()
        }
        .onChange(of: checkPackageUpdatesOnLaunch, initial: false) {
            persistPreferences()
        }
        .onChange(of: autoUpdatePackagesOnLaunch, initial: false) {
            persistPreferences()
        }
        .onChange(of: packageSourceMode, initial: false) {
            persistPreferences()
        }
        .onChange(of: customPackageSpecsText, initial: false) {
            persistPreferences()
        }
        .onChange(of: additionalManagedPackageNames, initial: false) {
            persistPreferences()
        }
        .onChange(of: lockedPackageVersions, initial: false) {
            persistPreferences()
        }
        .onChange(of: youtubePatchMode, initial: false) {
            persistPreferences()
        }
        .sheet(item: $sharePayload, onDismiss: handleShareSheetDismissal) { payload in
            ShareSheet(activityItems: payload.activityItems)
        }
        .sheet(isPresented: $showDownloadQueueSheet) {
            DownloadQueueSheetView(
                queue: downloadQueue,
                selectedPreset: selectedPreset,
                isOperationBusy: isRunning || isPackageRunning || completedDownloadResult != nil,
                isResolvingQuality: isResolvingQueueQuality,
                showQualityPicker: $showQueueQualityPicker,
                qualityFormats: queueQualityFormats,
                qualityPickerTitle: queueQualityPickerTitle,
                onPickQualityStart: handlePickQualityAndStart,
                onSelectQuality: applyQueueStartQuality,
                onAddLinks: addLinksToDownloadQueue,
                onStart: startDownloadQueue,
                onPause: pauseDownloadQueue,
                onRetry: retryDownloadQueueItem,
                onDelete: removeDownloadQueueItem,
                onMovePending: movePendingDownloadQueueItems,
                onClearFinished: clearFinishedDownloadQueueItems
            )
        }
        .sheet(isPresented: $showShareSheetDownloadPicker, onDismiss: {
            resolvePendingSharedFormatSelection()
        }) {
            shareSheetModePickerSheet
        }
        .sheet(isPresented: $showDownloadActionSheet, onDismiss: {
            guard advancePostDownloadAfterActionSheetDismissal else { return }
            advancePostDownloadAfterActionSheetDismissal = false
            advancePostDownloadPromptSequence()
        }) {
            downloadCompleteActionSheet
                .interactiveDismissDisabled(true)
        }
        .alert(String(localized: "common.result", bundle: .app), isPresented: $showAlert) {
            Button(String(localized: "common.ok", bundle: .app), role: .cancel) {
                if reopenDownloadActionAfterAlert, completedDownloadResult != nil {
                    reopenDownloadActionAfterAlert = false
                    showDownloadActionSheet = true
                } else {
                    reopenDownloadActionAfterAlert = false
                }
            }
        } message: {
            Text(alertMessage ?? "")
        }
        .onAppear {
            installKeyboardDismissTapIfNeeded()
            syncIdleTimerDisabled()
            if notificationsEnabled {
                requestNotificationAuthorizationIfNeeded()
            }
            refreshImportedCookieFiles()
            consumePendingShortcutDownloadRequestIfNeeded()
            if checkPackageUpdatesOnLaunch {
                runPackageFlow(action: .check, updateWhenAvailable: autoUpdatePackagesOnLaunch)
            }
        }
        .onDisappear {
            clearIdleTimerOverride()
        }
        .onChange(of: isRunning, initial: true) { _, _ in
            Diagnostics.note("download.running", isRunning ? 1 : 0)
            syncIdleTimerDisabled()
            BackgroundShortcutDownloader.shared.isAppBusy = isRunning || isPackageRunning
            if !isRunning { runNextQueuedDownloadIfNeeded() }
        }
        .onChange(of: isPackageRunning, initial: true) { _, _ in
            Diagnostics.note("packages.running", isPackageRunning ? 1 : 0)
            syncIdleTimerDisabled()
            BackgroundShortcutDownloader.shared.isAppBusy = isRunning || isPackageRunning
            consumePendingSharedDownloadIfNeeded()
            if !isPackageRunning { runNextQueuedDownloadIfNeeded() }
        }
        .onChange(of: completedDownloadResult != nil) { _, awaiting in
            if !awaiting { runNextQueuedDownloadIfNeeded() }
        }
        .onChange(of: appLocale) { _, _ in
            if statusText == "idle" {
                progressText = String(localized: "download.prompt.idle", bundle: .app)
            }
        }
        .onChange(of: scenePhase, initial: true) { _, newPhase in
            if newPhase == .background {
                rememberClipboardChangeCount()
            }
            guard newPhase == .active else { return }
            SavedDownloadLocationStore.shared.reloadIfUnavailable()
            syncIdleTimerDisabled()
            consumePendingShortcutDownloadRequestIfNeeded()
            checkClipboardForAutoPasteLink()
        }
        .onReceive(NotificationCenter.default.publisher(for: .linkHistoryDidChange)) { _ in
            linkHistoryEntries = Self.loadLinkHistoryEntries(limit: linkHistoryLimit)
        }
        .onOpenURL { incomingURL in
            handleIncomingURL(incomingURL)
            consumePendingShortcutDownloadRequestIfNeeded()
        }
        .preferredColorScheme(appAppearanceMode.preferredColorScheme)
    }
}

private extension ContentView {
    var automaticPackageUpdateOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                automaticPackageUpdateDetails

                if showsSlowPackageUpdateActions {
                    automaticPackageUpdateSlowActions
                        .transition(.opacity)
                }
            }
            .padding(24)
            .frame(maxWidth: 280)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
            .shadow(radius: 18)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .animation(.default, value: showsSlowPackageUpdateActions)
        }
        .contentShape(Rectangle())
        .accessibilityIdentifier("automaticPackageUpdateOverlay")
        .task {
            try? await Task.sleep(for: Self.slowPackageUpdateDelay)
            guard !Task.isCancelled else { return }
            showsSlowPackageUpdateActions = true
        }
    }

    var automaticPackageUpdateDetails: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)

            Text("packages.auto_update.title")
                .font(.headline)

            Text("packages.auto_update.message")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let packageNames = automaticPackageUpdatePackageNamesText {
                Text(
                    String(
                        format: String(localized: "packages.auto_update.packages", bundle: .app),
                        packageNames
                    )
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)
            }

            if let packageActivityText {
                Text(verbatim: packageActivityText)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .truncationMode(.middle)
                    .frame(maxWidth: .infinity)
            }

            if let packageFlowStartDate {
                Label {
                    Text(packageFlowStartDate, style: .timer)
                        .monospacedDigit()
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    var automaticPackageUpdateSlowActions: some View {
        VStack(spacing: 10) {
            Text(String(localized: "packages.auto_update.slow_message", bundle: .app))
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                hideAutomaticPackageUpdate()
            } label: {
                Text(String(localized: "packages.auto_update.continue_in_background", bundle: .app))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("automaticPackageUpdateContinueInBackgroundButton")

            Button(role: .destructive) {
                cancelAutomaticPackageUpdate()
            } label: {
                Text(String(localized: "common.cancel", bundle: .app))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("automaticPackageUpdateCancelButton")
        }
    }

    var automaticPackageUpdatePackageNamesText: String? {
        let updatePackageNames = packageUpdatesSummaryText
            .components(separatedBy: .newlines)
            .compactMap { updateLinePackageName($0) }

        let packageNames: [String]
        if packageSourceMode == .custom {
            packageNames = customPackageSpecs().compactMap { customSpecPackageName($0) }
        } else {
            packageNames = updatePackageNames
        }

        var seenPackageNames = Set<String>()
        let uniqueNames = packageNames.filter { seenPackageNames.insert($0).inserted }
        guard !uniqueNames.isEmpty else { return nil }
        return uniqueNames.joined(separator: ", ")
    }

    func updateLinePackageName(_ line: String) -> String? {
        let prefix = line.split(separator: ":", maxSplits: 1).first
            .map(String.init)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let prefix, allManagedPackageNames.contains(prefix) else {
            return nil
        }
        return prefix
    }

    func customSpecPackageName(_ spec: String) -> String? {
        let trimmed = spec.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var nameEnd = trimmed.endIndex
        for delimiter in ["==", ">=", "<=", "~=", "!=", ">", "<", " @ ", "[", ";"] {
            if let range = trimmed.range(of: delimiter), range.lowerBound < nameEnd {
                nameEnd = range.lowerBound
            }
        }

        let name = trimmed[..<nameEnd].trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : String(name)
    }
}

#Preview {
    ContentView()
}


// MARK: - Pricovery · Discover
import CryptoKit
import AVFoundation
import CoreMedia
import CoreVideo
import CoreImage
import AVFAudio
import ImageIO

struct PricoverySource: Codable, Identifiable, Hashable {
    let url: String
    var useSession = false
    var enabled: Bool? = nil
    var hideImages: Bool? = nil
    var isEnabled: Bool { enabled ?? true }
    // Keep source identity, order and session permission stable across lessons.
    var taughtPage: String? = nil
    // Profile/source-local hashes only. No raw demonstration media, post URLs or session credentials.
    var demonstrationKeys: Set<String>? = nil
    // Control paths and verification digests belong to this exact profile/source.
    var interestControls: [String:String]? = nil
    var interestControlSignatures: [String:String]? = nil
    var taughtFeed: Bool { demonstrationKeys != nil }
    var id: String { url }
    var listing: String { taughtPage ?? url }
}
struct PricoveryProfile: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var sources: [PricoverySource]
    var preferredTags: [String] = []
    var learnedTags: [String: Int] = [:]
    struct Feedback: Codable, Equatable {
        let value: Int
        let contribution: [String:Int]
        let exclusion: String?
    }
    var feedback: [String:Feedback]? = nil
    init(id: UUID, name: String, sources: [PricoverySource], preferredTags: [String] = [], learnedTags: [String: Int] = [:]) {
        self.id = id; self.name = name; self.sources = sources
        self.preferredTags = preferredTags; self.learnedTags = learnedTags
    }
    private enum CodingKeys: String, CodingKey { case id, name, sources, preferredTags, learnedTags, feedback }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        sources = try c.decode([PricoverySource].self, forKey: .sources)
        preferredTags = try c.decodeIfPresent([String].self, forKey: .preferredTags) ?? []
        learnedTags = try c.decodeIfPresent([String: Int].self, forKey: .learnedTags) ?? [:]
        feedback = try c.decodeIfPresent([String:Feedback].self,forKey:.feedback)
    }
}
enum PricoveryProfilePolicy {
    static func isYouTube(_ address: URL) -> Bool {
        ["www.youtube.com","m.youtube.com","youtube.com"].contains(address.host?.lowercased() ?? "")
    }
    static func youtubeID(_ source: String) -> String? {
        guard let address = URL(string:source), isYouTube(address) else { return nil }
        let parts = address.pathComponents.filter { $0 != "/" }
        let value: String?
        if parts.count == 2, ["shorts","embed"].contains(parts[0]) { value = parts[1] }
        else if parts == ["watch"] {
            value = URLComponents(url:address,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{ $0.name == "v" })?.value
        } else { return nil }
        guard let value, value.range(of:#"^[A-Za-z0-9_-]{11}$"#,options:.regularExpression) != nil else { return nil }
        return value
    }
    static func shortWatchPage(_ address: URL) -> URL? {
        guard address.scheme == "https", address.port == nil, address.user == nil, address.password == nil,
              address.pathComponents.dropFirst().first == "shorts",
              let id = youtubeID(address.absoluteString), let host = address.host else { return nil }
        return URL(string:"https://" + host + "/watch?v=" + id)
    }
    static func publicDesktopWatch(from mobile: URL) -> URL? {
        guard mobile.host?.lowercased() == "m.youtube.com", let watch = shortWatchPage(mobile),
              var page = URLComponents(url:watch,resolvingAgainstBaseURL:false) else { return nil }
        page.host = "www.youtube.com"
        return page.url
    }
    static func youtubePlaybackPost(_ media: String, attributedPost: String? = nil) -> URL? {
        func identify(_ raw: String?) -> (URL, String)? {
            guard let raw, let page = URL(string:raw), page.scheme == "https",
                  page.port == nil, page.user == nil, page.password == nil, let id = youtubeID(raw) else { return nil }
            if page.path == "/watch",
               URLComponents(url:page,resolvingAgainstBaseURL:false)?.queryItems?.filter({ $0.name == "v" }).count != 1 {
                return nil
            }
            return (page,id)
        }
        let direct = identify(media), attributed = identify(attributedPost)
        if let direct, let attributed, direct.1 != attributed.1 { return nil }
        guard let (page,id) = direct ?? attributed, let host = page.host else { return nil }
        let canonical = shortWatchPage(page) == nil ? "/watch?v=" + id : "/shorts/" + id
        return URL(string:"https://" + host + canonical)
    }

    static func threadsPost(_ address: URL) -> URL? {
        guard address.scheme == "https", address.user == nil, address.password == nil, address.port == nil,
              let host = address.host?.lowercased(), ["threads.com","www.threads.com","threads.net","www.threads.net"].contains(host),
              address.path.range(of:#"^/(?:@[A-Za-z0-9_.]{1,60}/post|t)/[A-Za-z0-9_-]{5,32}/?$"#,options:.regularExpression) != nil
        else { return nil }
        return URL(string:"https://" + host + "/" + address.path.trimmingCharacters(in:CharacterSet(charactersIn:"/")))
    }

    static func playlist(_ address: URL) -> Bool {
        let path = address.pathComponents.map { $0.lowercased() }
        if path.contains("playlist") || path.contains("playlists") || path.contains("sets") { return true }
        return playlistID(address)
    }
    static func playlistID(_ address: URL) -> Bool {
        return URLComponents(url:address,resolvingAgainstBaseURL:false)?.queryItems?.contains {
            ["playlist","playlist_id","playlistid","list"].contains($0.name.lowercased()) && !($0.value ?? "").isEmpty
        } == true
    }

    static func listingURL(_ page: URL) -> URL? {
        guard page.scheme?.lowercased() == "https", page.user == nil, page.password == nil, page.port == nil,
              let host = page.host, !host.isEmpty,
              var c = URLComponents(url:page,resolvingAgainstBaseURL:false) else { return nil }
        // Save navigation parameters only. Ignore trackers, session keys,
        // playback credentials and redirect targets obtained while browsing.
        let allowed: Set<String> = ["q","s","search","query","category","sort","sort_by","order","type","tag","filter","sub","section","view","tab","topic","channel","id","v","vid","video_id","videoid","clip_id","reel_id","lang","page","p","list","playlist","playlist_id","playlistid"]
        let args = (c.queryItems ?? []).filter {
            let value = $0.value ?? ""
            return allowed.contains($0.name.lowercased()) && value.count <= 120 && !value.contains("://") &&
                !value.contains("&") && !value.contains("=")
        }
        c.queryItems = args.isEmpty ? nil : Array(args.prefix(12))
        if let route = c.fragment, !route.hasPrefix("/") || route.contains("?") || route.contains("=") || route.count > 240 {
            c.fragment = nil
        }
        c.host = host.lowercased()
        if c.path.isEmpty { c.path = "/" }
        return c.url
    }
    // Keep an entry point when a carousel updates history with the visible ID.
    // Never infer a listing from a signed CDN asset or switch origins.
    static func feedEntry(start: URL, current: URL, parent: URL? = nil) -> URL? {
        guard let page = listingURL(current) else { return nil }
        func listing(_ raw: URL) -> URL? {
            guard let u = listingURL(raw), u.host == page.host,
                  !["jpeg","jpg","png","avif","gif","webp","m4v","mov","mp4","m3u8","webm","mpd","ts","m4s"].contains(u.pathExtension.lowercased())
            else { return nil }
            return u
        }
        if let parent, let owner = listing(parent) { return owner }
        if let first = listing(start) {
            let path = first.path.lowercased().trimmingCharacters(in:CharacterSet(charactersIn:"/"))
            let now = page.path.lowercased().trimmingCharacters(in:CharacterSet(charactersIn:"/"))
            let keys = ["id","vid","video_id","videoid","clip_id","reel_id","v"]
            let args = URLComponents(url:first,resolvingAgainstBaseURL:false)?.queryItems ?? []
            if playlist(first) { return first }
            if path == now && args.contains(where:{ keys.contains($0.name.lowercased()) && ($0.value ?? "").isEmpty }) { return first }
            if ["shorts","reels","reel","clips","foryou","feed","explore","spotlight"].contains(path),
               now.hasPrefix(path + "/") || now == path { return first }
        }
        return listing(page)
    }
    static func cookieMatches(host: String, scheme: String, domain: String, secure: Bool) -> Bool {
        let target = host.lowercased(), value = domain.lowercased()
        guard !target.isEmpty, !value.isEmpty, !secure || scheme == "https" else { return false }
        if value.hasPrefix(".") {
            let suffix = String(value.dropFirst())
            return !suffix.isEmpty && (target == suffix || target.hasSuffix("." + suffix))
        }
        return target == value
    }
    static func normalizeTag(_ value: String) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().prefix(60))
    }
    // Do this before tokenizing. Splitting "www.site.com/watch" on
    // punctuation first irreversibly turns an address into four topics.
    private static let addressPattern = try? NSRegularExpression(
        pattern: #"(?i)(?:\b(?:https?://|www\.)|(?:[\p{L}\d._+-]+@)?(?:[\p{L}\d][\p{L}\d_-]*\.)+(?:[\p{L}]{2,63}|mp[34]|m3u8|m4v|webm|[0-9]{1,3})(?=[^a-z0-9]|$)|(?:^|[\s(\[])\/[^\s/]|(?:^|\s)[\w.-]+[?&][^\s]*=)[^\s<>()\[\]，。！？]*"#
    )
    private static let nonTopics: Set<String> = [
        "the","and","for","with","this","that","from","what","you","your",
        "www","http","https","com","org","net","html","htm","php","index","cdn",
        "video","videos","watch","shorts","reels","clip","clips","playlist",
        "mp4","m4v","mov","m3u8","webm","jpeg","jpg","png","gif","webp","avif",
        "preview","thumbnail","embed","stream","player","download","autoplay","default site keywords","site keywords","keywords","default","username"
    ]
    static func topicText(_ raw: String) -> String {
        let input = String(raw.prefix(2048)).lowercased()
        guard input.contains(".") || input.contains("/") || input.contains("?") || input.contains("%") else { return input }
        let value = input.removingPercentEncoding ?? input
        guard let regex = addressPattern else { return "" }
        return regex.stringByReplacingMatches(in:value,range:NSRange(value.startIndex...,in:value),withTemplate:" ")
    }
    static func hostWords(_ addresses: [String?]) -> Set<String> {
        var words = Set<String>()
        for case let address? in addresses {
            guard let host = URL(string:address)?.host?.lowercased() else { continue }
            words.insert(host)
            for part in host.split(separator:".") {
                words.insert(String(part))
                for label in part.split(separator:"-") { words.insert(String(label)) }
            }
        }
        return words
    }
    static func usable(_ tag: String, excluding site: Set<String>) -> Bool {
        guard !tag.isEmpty, !nonTopics.contains(tag), !site.contains(tag),
              tag.unicodeScalars.contains(where: { CharacterSet.letters.contains($0) }) else { return false }
        return true
    }
    static func cleanLegacy(_ profile: PricoveryProfile) -> [String:Int] {
        let old = profile.learnedTags
        guard !old.isEmpty else { return old }
        var site = Set<String>()
        // Old scores have no per-item provenance. Match bare site names only
        // when there is also evidence of URL fragments in the old weights.
        for source in profile.sources {
            guard let host = URL(string:source.url)?.host?.lowercased(), let suffix = host.split(separator:".").last else { continue }
            if old["www"] != nil || old[String(suffix)] != nil || old[host] != nil {
                site.formUnion(hostWords([source.url]))
            }
        }
        return old.filter { name,_ in
            let key = normalizeTag(name)
            return usable(key,excluding:site) && topicText(key) == key
        }
    }

    static func applyFeedback(_ weights: [String: Int], tags: [String], delta: Int) -> [String: Int] {
        var result = weights
        for tag in Set(tags.map(normalizeTag).filter { !$0.isEmpty }.prefix(24)) {
            result[tag] = max(-20, min(20, (result[tag] ?? 0) + delta))
        }
        let ranked = result.filter { $0.value != 0 }.sorted {
            abs($0.value) == abs($1.value) ? $0.key < $1.key : abs($0.value) > abs($1.value)
        }
        return Dictionary(uniqueKeysWithValues: ranked.prefix(200).map { ($0.key, $0.value) })
    }
    static func interleave<T>(_ arrays: [[T]]) -> [T] {
        let maxCount = arrays.map(\.count).max() ?? 0
        return (0..<maxCount).flatMap { index in arrays.compactMap { index < $0.count ? $0[index] : nil } }
    }
}
private enum PricoveryListPolicy {
    struct Removal {
        let profiles: [PricoveryProfile]
        let active: UUID
        let defaultProfile: UUID?
    }
    static func removeProfile(_ id: UUID, profiles: [PricoveryProfile], active: UUID, defaultProfile: UUID?) -> Removal? {
        guard profiles.count > 1, profiles.contains(where:{ $0.id == id }), profiles.contains(where:{ $0.id == active }) else { return nil }
        let remaining = profiles.filter { $0.id != id }
        let nextDefault = remaining.contains(where:{ $0.id == defaultProfile }) ? defaultProfile : nil
        let nextActive = active == id ? (nextDefault ?? remaining[0].id) : active
        return Removal(profiles:remaining,active:nextActive,defaultProfile:nextDefault)
    }
    static func profileKey(_ key: String, owner: UUID) -> Bool {
        let id = owner.uuidString
        if key == "pricovery.discovery.v1." + id || key == "pricovery.warm.v1." + id || key == "pricovery.excluded.v1." + id { return true }
        return ["pricovery.choices.","pricovery.route.","pricovery.privacy.v1.","pricovery.tryPlay.","pricovery.pair.method.v1."].contains { key.hasPrefix($0 + id + ".") }
    }
    static func replacement(_ old: PricoverySource, url: URL) -> PricoverySource? {
        guard let scheme = url.scheme?.lowercased(), ["http","https"].contains(scheme), let host = url.host?.lowercased(),
              url.user == nil, url.password == nil, url.absoluteString != old.url else { return nil }
        let previous = URL(string:old.url)
        // Permission belongs to this exact HTTPS origin. A different host/protocol/port never inherits it.
        let sameOrigin = scheme == "https" && previous?.scheme?.lowercased() == scheme && previous?.host?.lowercased() == host &&
            (previous?.port ?? 443) == (url.port ?? 443)
        // URL identity changed, so source-specific taught page and example hashes must be rebuilt.
        return PricoverySource(url:url.absoluteString,useSession:sameOrigin && old.useSession,enabled:old.enabled)
    }
}


@MainActor
private enum PricoverySessions {
    static func store(profileID: UUID) -> WKWebsiteDataStore {
        WKWebsiteDataStore(forIdentifier: profileID)
    }
    static func temporaryCookieFile(profileID: UUID, url: URL, authorized: Bool) async -> URL? {
        guard authorized, url.scheme?.lowercased() == "https", let host = url.host else { return nil }
        let allCookies = await store(profileID: profileID).httpCookieStore.allCookies()
        let cookies = allCookies.filter {
            PricoveryProfilePolicy.cookieMatches(host: host, scheme: "https", domain: $0.domain, secure: $0.isSecure)
        }
        guard !Task.isCancelled, let text = try? NetscapeCookieExporter.text(from: cookies) else { return nil }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("Pricovery-session-\(UUID().uuidString).txt")
        do {
            try Data(text.utf8).write(to: file, options: [.atomic, .completeFileProtection])
            return file
        } catch { try? FileManager.default.removeItem(at: file); return nil }
    }
    static func clearStaleTemporaryFiles() {
        let root = FileManager.default.temporaryDirectory
        guard let entries = try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) else { return }
        for file in entries where (file.lastPathComponent.hasPrefix("Pricovery-session-") && file.pathExtension == "txt") ||
            (file.lastPathComponent.hasPrefix("Pricovery-") && file.pathExtension == "mp4" &&
             UUID(uuidString: String(file.deletingPathExtension().lastPathComponent.dropFirst(10))) != nil) {
            let modified = try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
            if let modified, Date().timeIntervalSince(modified) > 3600 { try? FileManager.default.removeItem(at: file) }
        }
    }
    static func remove(_ file: URL?) { if let file { try? FileManager.default.removeItem(at: file) } }
}

private enum PlaybackPolicy {
    static func scrubTime(x: Double, width: Double, duration: Double) -> Double? {
        guard width.isFinite, width > 0, x.isFinite, duration.isFinite, duration > 0 else { return nil }
        return max(0, min(duration - 0.01, (duration * min(1,max(0,x / width))).rounded()))
    }
    static let ahead = 4
    static let bufferSeconds = 5.0
    static let sustainedBufferSeconds = 30.0
    // A busy main thread can miss several ticks. Attribute only the media
    // progress corroborated by elapsed real time, rejecting seeks and stalls.
    static func watchCredit(elapsed: Double, mediaDelta: Double, rate: Double, playing: Bool) -> Double {
        guard playing, elapsed.isFinite, elapsed > 0, rate.isFinite, rate > 0,
              mediaDelta.isFinite, mediaDelta > 0, mediaDelta <= elapsed * rate + 0.18 else { return 0 }
        return min(elapsed, mediaDelta / rate)
    }
    static func depth(position: Double, ranges: [(Double, Double)]) -> Double {
        guard position.isFinite else { return 0 }
        var end = position
        for (start, stop) in ranges.sorted(by: { $0.0 < $1.0 }) where start.isFinite && stop.isFinite {
            if start > end + 0.001 { break }
            end = max(end, stop)
        }
        return end - position
    }
    static func buffered(_ depth: Double, remaining: Double) -> Bool {
        let target = remaining.isFinite && remaining > 0 ? min(bufferSeconds, remaining) : bufferSeconds
        return depth >= target
    }
    static func shouldPromote(watched: Double) -> Bool { watched >= 2.5 }
    static func upcoming(index: Int, count: Int, depth: Int = ahead) -> Range<Int> {
        guard index >= 0, index < count else { return 0..<0 }
        return (index + 1)..<min(count, index + 1 + max(0,depth))
    }
    static func edge(x: CGFloat, width: CGFloat) -> Bool {
        guard width > 0, x >= 0, x <= width else { return false }
        let margin = min(90, width * 0.18)
        return x <= margin || x >= width - margin
    }
}

private struct ShortDestination: Identifiable {
    let name: String
    let address: String
    var id: String { address }
    static func match(_ url: URL) -> Self? {
        guard url.path.isEmpty || url.path == "/", url.query == nil, url.fragment == nil,
              url.port == nil, url.user == nil, url.password == nil else { return nil }
        switch url.host?.lowercased() {
        case "www.youtube.com", "youtube.com", "m.youtube.com":
            return Self(name: "YouTube Shorts", address: "https://www.youtube.com/shorts/")
        case "instagram.com", "www.instagram.com":
            return Self(name: "Instagram Reels", address: "https://www.instagram.com/reels/")
        case "facebook.com", "www.facebook.com", "m.facebook.com":
            return Self(name: "Facebook Reels", address: "https://www.facebook.com/reel/")
        case "tiktok.com", "www.tiktok.com", "m.tiktok.com":
            return Self(name: "TikTok For You", address: "https://www.tiktok.com/foryou")
        case "snapchat.com", "www.snapchat.com":
            return Self(name: "Snapchat Spotlight", address: "https://www.snapchat.com/spotlight")
        default: return nil
        }
    }
}

// Display-only labels. The feed's host identity, ranking and stored URLs are untouched.
private enum PricoveryDisplayMetadata {
    static func nonblank(_ value: String?) -> String? {
        guard let value else { return nil }
        let clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? nil : String(clean.prefix(160))
    }
    static func host(_ address: String?) -> String? {
        guard let address else { return nil }
        return URL(string: address)?.host?.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
    static func domain(_ host: String) -> String {
        let parts = host.split(separator: ".").map(String.init)
        guard parts.count > 1, !parts.allSatisfy({ Int($0) != nil }), !host.contains(":") else { return host }
        let countrySuffixes: Set<String> = ["co", "com", "org", "net", "gov", "ac", "edu", "mil", "ne", "or", "go"]
        let suffixCount = parts.count >= 3 && parts.last?.count == 2 && countrySuffixes.contains(parts[parts.count - 2]) ? 2 : 1
        return parts.suffix(suffixCount + 1).joined(separator: ".")
    }
    static func label(_ metadata: String?, addresses: [String?]) -> String {
        if let value = nonblank(metadata) { return value }
        guard let host = addresses.compactMap({ host($0) }).first else { return "Website" }
        let registered = domain(host)
        guard registered != host || host.contains("."),
              !host.contains(":"), !host.split(separator: ".").allSatisfy({ Int($0) != nil }) else { return host }
        let first = registered.split(separator: ".").first.map(String.init) ?? registered
        return first.prefix(1).uppercased() + String(first.dropFirst())
    }
    static func caption(_ value: String, site: String, addresses: [String?]) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let hosts = addresses.compactMap { host($0) }
        let candidates = Set([site] + hosts + hosts.map { domain($0) }).filter { !$0.isEmpty }
        for prefix in candidates.sorted(by: { $0.count > $1.count }) {
            // Require a separator at the exact leading label boundary. A bare
            // hyphen inside an ordinary word (NASA-related) is not a separator.
            let escaped = NSRegularExpression.escapedPattern(for: prefix)
            let pattern = "^" + escaped + #"(?:(?:\s+[-–—]\s*|\s*[-–—]\s+)|\s*[:|]\s*)"#
            if let range = trimmed.range(of: pattern, options: [.regularExpression, .caseInsensitive]) {
                let remainder = String(trimmed[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !remainder.isEmpty { return remainder }
            }
        }
        return trimmed
    }
}

// Local-only Explore matching; no requests, remote search guesses or changes to ranking.
private enum PricoveryLoadedSearch {
    static func normalize(_ value: String) -> String {
        value.folding(options:[.caseInsensitive,.diacriticInsensitive,.widthInsensitive],locale:Locale(identifier:"en_US_POSIX")).lowercased()
    }
    struct Query {
        let terms: [String]
        init(_ value: String) {
            terms = PricoveryLoadedSearch.normalize(value).split(whereSeparator: { $0.isWhitespace })
                .map { String($0).trimmingCharacters(in:CharacterSet(charactersIn:"#@")) }
                .filter { !$0.isEmpty }
        }
        func matches(_ fields: [String]) -> Bool {
            let text = fields.filter { !$0.isEmpty }.map(PricoveryLoadedSearch.normalize)
            return terms.allSatisfy { term in text.contains { $0.contains(term) } }
        }
    }
    // A recognized account/post route is a search alias, not inferred creator
    // metadata. Never index arbitrary URL slugs, IDs, query strings or tokens.
    static func accountAlias(_ address: String?, source: Bool = false) -> String? {
        guard let address, let url = URL(string:address), ["https","http"].contains(url.scheme?.lowercased() ?? ""),
              url.user == nil, url.password == nil, let host = url.host?.lowercased() else { return nil }
        let parts = url.path.split(separator:"/").map(String.init)
        guard let head = parts.first else { return nil }
        func on(_ domain: String) -> Bool { host == domain || host.hasSuffix("."+domain) }
        func valid(_ raw: String) -> String? {
            guard raw.range(of:#"^[\p{L}\p{N}_.-]{1,100}$"#,options:.regularExpression) != nil else { return nil }
            return raw
        }
        if (on("youtube.com") || on("tiktok.com")), head.hasPrefix("@") {
            return valid(String(head.dropFirst()))
        }
        if on("youtube.com"), head == "user", parts.count >= 2 { return valid(parts[1]) }
        if (on("x.com") || on("twitter.com")), parts.count >= 3, parts[1] == "status",
           parts[2].allSatisfy({ $0.isNumber }) { return valid(head) }
        if on("reddit.com"), ["user","u"].contains(head), parts.count >= 2 { return valid(parts[1]) }
        if on("bsky.app"), head == "profile", parts.count >= 2 { return valid(parts[1]) }
        if on("instagram.com"), source, parts.count == 1 {
            let reserved: Set<String> = ["p","reel","reels","tv","stories","explore","accounts","direct","about","legal","developer","challenge","api","graphql","web","privacy","help","share","tags","locations","directory","download","oauth","login","terms","press","create","settings","emails","music","search","home","feed","shop","shopping","ads","business","contact","blog","support","static","safety","security","notifications"]
            guard !reserved.contains(head.lowercased()), head.range(of:#"^[A-Za-z0-9._]{1,30}$"#,options:.regularExpression) != nil else { return nil }
            return head
        }
        return nil
    }
}

private struct PricoveryClip: Codable, Identifiable, Hashable {
    let url: String
    var title: String
    var thumbnail: String?
    var kind: String? = nil
    var originalPage: String? = nil
    var accountSource: String? = nil
    var tags: [String]? = nil
    var width: Int? = nil
    var height: Int? = nil
    var portraitHint: Bool? = nil
    var mediaEvidence: Bool? = nil
    var taught: Bool? = nil
    var linkedVideo: Bool? = nil
    var previewURLs: [String]? = nil
    var live: Bool? = nil
    var postLink: String? = nil
    var creator: String? = nil
    var caption: String? = nil
    var evidencePath: String? = nil
    var gallery: [PricoveryClip]? = nil
    var galleryID: String? = nil
    var child: Int? = nil
    // In-memory saved entry ID only; do not replace the real media/post URL or stableKey.
    var replayIdentity: String? = nil
    var siteLabel: String? = nil
    var cardEvidence: FeedCardEvidence? = nil
    var labelledTitle: Bool? = nil
    var labelledCaption: Bool? = nil
    private var displayAddresses: [String?] { [accountSource, originalPage, postLink, url] }
    var displaySiteName: String { PricoveryDisplayMetadata.label(siteLabel, addresses: displayAddresses) }
    var displayTitle: String { PricoveryDisplayMetadata.caption(title, site: displaySiteName, addresses: displayAddresses) }
    var displayCaption: String? { caption.map { PricoveryDisplayMetadata.caption($0, site: displaySiteName, addresses: displayAddresses) } }
    var formatName: String {
        switch URL(string:url)?.pathExtension.lowercased() {
        case "gif": return "GIF"
        case "webp": return "WebP"
        default: return isImage ? "Photo" : "Video"
        }
    }
    var stableKey: String {
        let source = postLink ?? galleryID ?? url
        if let video = PricoveryProfilePolicy.youtubeID(source) { return "https://www.youtube.com/watch?v=" + video }
        guard var parts = URLComponents(string:source) else { return id }
        parts.fragment = nil
        let remove = ["token","expires","expire","signature","sig","policy","key-pair-id","auth","fbclid","gclid"]
        let clean = parts.queryItems?.filter { item in
            let key = item.name.lowercased()
            return !remove.contains(key) && !key.hasPrefix("utm_") && !key.hasPrefix("x-amz-")
        }
        parts.queryItems = clean?.isEmpty == true ? nil : clean
        return parts.string ?? id
    }
    func allowsPlayback(_ stream: URL) -> Bool {
        guard linkedVideo == true else { return true }
        if previewURLs?.contains(stream.absoluteString) == true { return false }
        let path = stream.path.lowercased()
        return path.range(of: #"(?:^|[/_.-])(?:previews?|hover|thumbs?|teaser)(?:[/_.-]|$)"#,options:.regularExpression) == nil
    }
    var portraitRank: Int {
        if let width, let height, width > 0, height > 0 { return height > width ? 0 : (height == width ? 1 : 2) }
        if portraitHint == true { return 0 }
        let link = URL(string: url)
        let path = link?.path.lowercased() ?? ""
        if path.contains("/shorts/") || path.contains("/reel/") || path.contains("/reels/") { return 0 }
        let host = link?.host?.lowercased() ?? ""
        if (host == "tiktok.com" || host.hasSuffix(".tiktok.com")) && path.contains("/video/") { return 0 }
        return 1
    }
    var id: String { replayIdentity ?? galleryID ?? url }
    var isImage: Bool { kind == "image" || kind != "directVideo" && ["jpg", "jpeg", "png", "gif", "webp", "heic", "avif"].contains(URL(string: url)?.pathExtension.lowercased() ?? "") }
    var sourceURL: String { postLink ?? originalPage ?? url }
    private var siteWords: Set<String> {
        PricoveryProfilePolicy.hostWords([url,originalPage,accountSource,thumbnail])
    }
    private func cleanMetadata(excluding site: Set<String>) -> [String] {
        var result: [String] = []
        let author = creator?.lowercased().trimmingCharacters(in:CharacterSet(charactersIn:"@"))
        for raw in (tags ?? []).prefix(40) {
            let topic = PricoveryProfilePolicy.topicText(raw)
            let tag = PricoveryProfilePolicy.normalizeTag(topic).trimmingCharacters(in:CharacterSet(charactersIn:"#"))
            guard !tag.hasPrefix("@"), tag != author,
                  PricoveryProfilePolicy.usable(tag,excluding:site) else { continue }
            result.append(tag)
        }
        return result
    }
    var displayTopics: [String] { cleanMetadata(excluding:siteWords) }
    func matchesLoadedSearch(_ query: PricoveryLoadedSearch.Query) -> Bool {
        // The displayed title/caption are trimmed suffixes of their raw values.
        // Skip their prefix-stripping regex for rows that cannot match any text
        // term; preserve raw caption hashtags, mentions and clean tags/creator.
        var fields = displayTopics + [caption ?? "", creator ?? ""]
        if query.matches(fields) { return true }
        let titleText = PricoveryLoadedSearch.normalize(title)
        let captionText = PricoveryLoadedSearch.normalize(caption ?? "")
        if query.terms.contains(where:{ titleText.contains($0) || captionText.contains($0) }) {
            fields += [displayTitle, displayCaption ?? ""]
            if query.matches(fields) { return true }
        }
        let site = displaySiteName
        if site != "Website" || siteLabel != nil { fields.append(site) }
        // Prefer originating account/post domains over delivery/CDN hosts.
        let origins = [accountSource,originalPage,postLink]
        let hosts = origins.compactMap { PricoveryDisplayMetadata.host($0) }
        fields += hosts.isEmpty ? [PricoveryDisplayMetadata.host(url)].compactMap { $0 } : hosts
        if query.matches(fields) { return true }
        fields += [PricoveryLoadedSearch.accountAlias(accountSource,source:true),
                   PricoveryLoadedSearch.accountAlias(originalPage),
                   PricoveryLoadedSearch.accountAlias(postLink),
                   PricoveryLoadedSearch.accountAlias(url)].compactMap { $0 }
        return query.matches(fields)
    }
    var topicTitle: String {
        PricoveryProfilePolicy.topicText(title).replacingOccurrences(of:"default site keywords",with:" ")
            .replacingOccurrences(of:"site keywords",with:" ")
    }
    var interestTags: [String] {
        let site = siteWords
        let author = creator?.lowercased().trimmingCharacters(in:CharacterSet(charactersIn:"@"))
        let words = topicTitle.components(separatedBy:CharacterSet.alphanumerics.union(CharacterSet(charactersIn:"_@")).inverted).filter { word in
            word.count >= 3 && !word.hasPrefix("@") && !word.contains("_") && word != author && PricoveryProfilePolicy.usable(word,excluding:site)
        }
        var seen = Set<String>()
        return Array((cleanMetadata(excluding:site) + words).filter { seen.insert($0).inserted }.prefix(24))
    }

}
// Keep only one profile's features in memory. Scores reflect the latest
// weights, while expensive tokenization and URL parsing are shared across votes.
private struct PricoveryRanker {
    private struct Entry {
        let clip: PricoveryClip
        let tags: Set<String>
        let explicitScore: Int
        let portrait: Int
    }
    private var entries: [String: Entry] = [:]
    private var preferred: [String] = []
    private var profile: UUID?
    func topics(for clip: PricoveryClip) -> Set<String> {
        if let item = entries[clip.id], item.clip == clip { return item.tags }
        return Set(clip.interestTags)
    }
    mutating func ordered(_ items: [PricoveryClip], profile current: PricoveryProfile, vertical: Bool) -> [PricoveryClip] {
        guard items.count > 1 else { return items }
        if current.id != profile || preferred != current.preferredTags || entries.count > 480 {
            entries.removeAll(keepingCapacity: true)
            preferred = current.preferredTags
            profile = current.id
        }
        var values: [(priority: Int, orientation: Int, score: Int)] = []
        values.reserveCapacity(items.count)
        for clip in items {
            let item: Entry
            if let cached = entries[clip.id], cached.clip == clip { item = cached }
            else {
                let tags = Set(clip.interestTags), title = clip.topicTitle
                let base = preferred.reduce(0) { $0 + ((tags.contains($1) || title.contains($1)) ? 10 : 0) }
                item = Entry(clip: clip, tags: tags, explicitScore: base, portrait: clip.portraitRank)
                entries[clip.id] = item
            }
            let score = item.tags.reduce(item.explicitScore) { $0 + (current.learnedTags[$1] ?? 0) }
            values.append((clip.taught == true ? 0 : 1, vertical ? item.portrait : 0, score))
        }
        return items.indices.sorted { left, right in
            let a = values[left], b = values[right]
            if a.priority != b.priority { return a.priority < b.priority }
            if a.orientation != b.orientation { return a.orientation < b.orientation }
            return a.score == b.score ? left < right : a.score > b.score
        }.map { items[$0] }
    }
}

private struct PricoveryImagePayload {
    let preview: UIImage
    let data: Data
    let mime: String
}
private struct PricoveryResponse: Decodable {
    let items: [PricoveryClip]?
    let stream: String?
    let error: String?
    var formatCount: Int? = nil
    var videoOnlyStreams: [String]? = nil
    let streams: [String]?
    var saverStreams: [String]? = nil
    var higherStreams: [String]? = nil
    func preferred(_ mode: String) -> [String] {
        switch mode {
        case "saver": return saverStreams ?? streams ?? []
        case "higher": return higherStreams ?? streams ?? []
        default: return streams ?? []
        }
    }
    let more: Bool?
    let cached: Bool?
}

// Shared admission boundary for fresh scan, retained cursor and extractor paths.
// A poster shared by two posts is not a post identity.
@MainActor
private enum PricoveryTeachingIdentity {
    static let lowWater = FeedRefillWindow.threshold
    static func post(_ url: URL) -> String? {
        let raw = "post:" + url.path + (url.query.map { "?" + $0 } ?? "")
        let row = PricoverySourceTrial.Candidate(id:0,url:url,method:"",host:"",post:raw,playing:false)
        let key = row.canonicalPost
        return key.hasPrefix("id:") ? key : nil
    }
    static func postDigest(_ value: String) -> String { "p:" + PricoveryBookmarks.fingerprint(value) }
    static func mediaDigest(_ value: String) -> String { "m:" + value }
    static func keys(_ clip: PricoveryClip) -> Set<String> {
        var result: Set<String> = ["s:" + PricoveryBookmarks.fingerprint(clip.stableKey)]
        if let address = URL(string:clip.postLink ?? clip.stableKey), let post = post(address) {
            result.insert(postDigest(post))
        }
        if let address = URL(string:clip.url), !clip.isImage, clip.kind == "directVideo" {
            result.insert(mediaDigest(PricoverySourceTrial.Candidate.identity(address)))
        }
        return result
    }
    static func excludes(_ clip: PricoveryClip, _ demonstration: Set<String>) -> Bool {
        !demonstration.isEmpty && !keys(clip).isDisjoint(with:demonstration)
    }
}

private struct PricoveryShadowSlot {
    struct Request: Equatable {
        fileprivate let id = UUID()
        fileprivate let explicit: Bool
    }

    struct Lease: Equatable {
        fileprivate let request: Request
    }

    private var waiting: [Request] = []
    private var active: Lease?
    var isIdle: Bool { active == nil }

    mutating func enqueue(explicit: Bool) -> Request {
        let request = Request(explicit:explicit)
        let index = explicit ? waiting.firstIndex(where:{ !$0.explicit }) ?? waiting.endIndex : waiting.endIndex
        waiting.insert(request,at:index)
        return request
    }

    mutating func claim(_ request: Request, browserBorrowed: Bool) -> Lease? {
        guard isIdle, !browserBorrowed, waiting.first == request else { return nil }
        waiting.removeFirst()
        let lease = Lease(request:request)
        active = lease
        return lease
    }

    mutating func abandon(_ request: Request) {
        waiting.removeAll { $0 == request }
    }

    @discardableResult
    mutating func release(_ lease: Lease) -> Bool {
        guard active == lease else { return false }
        active = nil
        return true
    }
}

private struct PricoveryTapeSelection: Equatable {
    let profile: UUID
    let generation: UUID
    let id: String
    let resource: String
    let revision: UInt64

    func matches(profile: UUID, generation: UUID, id: String?, resource: String?, revision: UInt64) -> Bool {
        self.profile == profile && self.generation == generation && self.id == id &&
            self.resource == resource && self.revision == revision
    }
}

// Source-local validated inventory is distinct from unvalidated backlog.
private struct FeedRefillWindow: Equatable {
    // The tenth-last item has nine validated items ahead of it.
    static let threshold = 9
    static let initialGoal = 12
    static let refillBatch = 5
    static let exploreThreshold = 24
    static let exploreBatch = 16
    static let exploreTailCount = 4
    static let tapesTailCount = 2
    static let backlogLimit = 12
    var playable = 0
    var awaitingValidation = 0
    var omitted = 0
    var needsRefill: Bool { playable <= Self.threshold }
    var validationBacklog: Bool {
        awaitingValidation >= Self.backlogLimit || playable + awaitingValidation >= Self.threshold + Self.refillBatch
    }
    mutating func add(ready: Bool, excluded: Bool) {
        if excluded { omitted += 1 }
        else if ready { playable += 1 }
        else { awaitingValidation += 1 }
    }
}
private struct FeedRefillRounds {
    struct Request {
        fileprivate let owner: URL
        fileprivate let cycle: UUID
        let appendOnly: Bool
    }

    private var cycle = UUID()
    private var anchors: [URL:[String]] = [:]
    private var tails: [String] = []
    private(set) var pending = Set<URL>()
    private(set) var tailPending = Set<URL>()

    mutating func offer(_ source: URL, anchor: String, window: FeedRefillWindow, owners: [URL]) -> Bool {
        guard window.needsRefill else { return false }
        return offer(source,anchor:anchor,owners:owners)
    }

    mutating func offer(_ source: URL, anchor: String, owners: [URL]) -> Bool {
        guard owners.contains(source), anchors[source]?.contains(anchor) != true else { return false }
        anchors[source] = Array(((anchors[source] ?? []) + [anchor]).suffix(64))
        pending.formUnion(owners)
        return true
    }
    mutating func offerTail(_ tailID: String, owners: [URL]) -> Bool {
        guard !tails.contains(tailID) else { return false }
        let idle = Set(owners).subtracting(pending)
        guard !idle.isEmpty else { return false }
        tails.append(tailID)
        if tails.count > 64 { tails.removeFirst() }
        pending.formUnion(idle)
        tailPending.formUnion(idle)
        return true
    }

    @discardableResult
    mutating func consume(_ owner: URL) -> Request? {
        guard pending.remove(owner) != nil else { return nil }
        return Request(owner:owner,cycle:cycle,appendOnly:tailPending.remove(owner) != nil)
    }

    mutating func resume(_ request: Request) {
        guard request.cycle == cycle else { return }
        pending.insert(request.owner)
        if request.appendOnly { tailPending.insert(request.owner) }
    }

    mutating func clear() {
        cycle = UUID()
        pending.removeAll()
        anchors.removeAll()
        tailPending.removeAll()
        tails.removeAll()
    }
}

private enum FeedRefillPhase: String {
    case aboveThreshold, validationBacklog, disabled, paused, capacity, running, cancelled
    case noContinuation, noSafeAdvance, stalled, exhausted, gate, duplicate, noPlayable, navigationFailed, readFailed, queued
    var text: String {
        switch self {
        case .aboveThreshold: return "Not triggered: above threshold"
        case .validationBacklog: return "Waiting for candidate validation (bounded backlog)"
        case .disabled: return "Blocked: continuous refill is off"
        case .paused: return "Blocked: feed is paused or hidden"
        case .capacity: return "Blocked: waiting for a scan or queue slot"
        case .running: return "Refill running"
        case .cancelled: return "Refill cancelled; resumes when feed is active"
        case .noContinuation: return "No continuation retained; retry or teach movement"
        case .noSafeAdvance: return "No safe next movement; teach scroll or Next"
        case .stalled: return "Movement observed, but no new media links"
        case .exhausted: return "Extractor confirmed no further pages"
        case .gate: return "Blocked by website prompt; open source"
        case .duplicate: return "Repeated or excluded candidates; retry source"
        case .noPlayable: return "No new admissible candidates; checking continuation"
        case .navigationFailed: return "Listing navigation failed; retry source"
        case .readFailed: return "Could not read the listing; retry source"
        case .queued: return "New candidates queued; validating media"
        }
    }
}
private enum FeedEvent: String {
    case saved, reopened, resumed, publicScan, sessionScan, selectorMatches, seenBefore, adMarks, newLinks, scroll, noMovement, nextPage
    case observedMedia, demonstrationSkipped, pairedPosterSkipped, nextControl, horizontalMove, advanceAttempt, noSafeAdvance, validated, freshPlayable
    case imageAuth, imageSize, imageType, imageDecode, previewed, continued, extractorPage, extractorEnd, extractorError
    case queued, playable, excluded, rejected, noMatch, exhausted, stalled, retry, limit, navigationFailed, readFailed, prompt, disabled, capacity, duplicateBatch, missingSource
}
private struct SourceActivity {
    let number: Int
    var last: FeedEvent?
    var counts: [FeedEvent:Int] = [:]
    var matches: Int?
    var lastAction: FeedEvent?
    var refillPhase: FeedRefillPhase?
    // A scanner can report its stop before the in-flight task's final cleanup.
    // Keep that attempt's reason separate from transient running/queue phases.
    var refillStop: FeedRefillPhase?
    mutating func recordRefillPhase(_ phase: FeedRefillPhase, attempt: Bool = false) {
        if attempt { refillStop = nil }
        switch phase {
        case .noSafeAdvance,.stalled,.exhausted,.gate,.duplicate,.navigationFailed,.readFailed,.cancelled:
            refillStop = phase
        default: break
        }
        refillPhase = phase
    }
    var finalRefillPhase: FeedRefillPhase { refillStop ?? .noContinuation }
    var refillWindow: FeedRefillWindow?
    var refillAttempts = 0
    var status: String {
        switch last {
        case .saved: return "Feed saved. Scanning this source."
        case .resumed: return "Continuing from the taught page."
        case .reopened, .publicScan: return "Scanning a fresh copy without the website session."
        case .sessionScan: return "Scanning with the profile’s website session."
        case .noMatch: return "The saved location found no more media. Check the page and teach it again."
        case .noSafeAdvance: return "No safe next movement confirmed. Browse the site and teach a scroll or Next video."
        case .exhausted: return "No further pages confirmed by the extractor."
        case .stalled: return "The page moved but exposed no new media links."
        case .duplicateBatch: return "The site returned the same or excluded items repeatedly."
        case .limit: return "Reached the scan limit. Retry to restart this source."
        case .capacity: return "This source paused to limit the number of open pages. Retry to resume it."
        case .navigationFailed: return "Could not load the listing page. Check it in the browser."
        case .readFailed: return "WebKit could not read the page."
        case .prompt: return "Use Open Original to troubleshoot the site’s prompt."
        case .disabled: return "Load more while swiping is off."
        case .missingSource: return "Choose a source first."
        case .imageAuth: return "The site declined an image request. Check the original page."
        case .imageType: return "The link did not return a supported image."
        case .imageSize: return "An image exceeds the size limit."
        case .imageDecode: return "An image could not be decoded."
        case .rejected: return "A candidate failed playback or image validation."
        case .excluded: return "An exclusion rule filtered an item."
        case .retry: return "Retrying this source."
        case .playable, .queued, .newLinks: return "Found media for this feed."
        case .scroll, .nextPage, .extractorPage, .nextControl, .horizontalMove: return "Looking for more media."
        case .continued: return "New candidates queued for validation."
        case .freshPlayable: return "A new post is ready to play."
        case .extractorEnd: return "No further playlist pages."
        case .extractorError: return "The extractor could not read this source."
        case .previewed: return "Checking for posts beyond the examples."
        default: return "Waiting for a scan."
        }
    }
    mutating func record(_ event: FeedEvent, _ count: Int) {
        counts[event,default:0] += count
        if [.scroll,.nextControl,.horizontalMove,.nextPage].contains(event) { lastAction = event }
        if event == .selectorMatches { matches = count; return }
        if [.adMarks,.seenBefore,.observedMedia,.demonstrationSkipped,.pairedPosterSkipped,.advanceAttempt,.validated,.noMovement,.previewed,.extractorPage,.extractorEnd,.extractorError].contains(event) { return }
        let stopped: [FeedEvent] = [.noMatch,.noSafeAdvance,.exhausted,.stalled,.duplicateBatch,.limit,.capacity,.navigationFailed,.readFailed,.prompt,.disabled]
        if let last, stopped.contains(last), [.playable,.queued,.rejected,.excluded,.newLinks].contains(event) { return }
        last = event
    }
}
// Keep structural choices across sessions. Example URLs and samples stay in memory.
private enum FeedDirection: String, Codable, CaseIterable {
    case auto, down, up, left, right, next, links
    var title: String {
        switch self {
        case .auto: return "Automatic"
        case .down: return "Scroll down"
        case .up: return "Scroll up"
        case .left: return "Scroll left (swipe right)"
        case .right: return "Scroll right (swipe left)"
        case .next: return "Next video button"
        case .links: return "Follow post links"
        }
    }
}

private struct ManualPairEvidence: Codable, Equatable {
    let posterRoute: String
    let posterIDKey: String
    let videoRoute: String
    let videoIDKey: String
    let sharedIdentity: Bool
    var confirmations = 1

    var safe: Bool {
        (1...100).contains(confirmations) &&
        FeedContinuation(route:posterRoute,idKey:posterIDKey).safe &&
        FeedContinuation(route:videoRoute,idKey:videoIDKey).safe
    }
    func sameShape(_ other:Self) -> Bool {
        posterRoute == other.posterRoute && posterIDKey == other.posterIDKey &&
        videoRoute == other.videoRoute && videoIDKey == other.videoIDKey && sharedIdentity == other.sharedIdentity
    }
}
// Exact user confirmations are stored as scoped digests, never CDN URLs or
// a guessed route relationship. Different post IDs can be paired manually.
private enum LearnedMediaIdentity {
    static func digest(_ value: String?) -> String? {
        guard let value, var parts = URLComponents(string:value),
              ["https","http"].contains(parts.scheme?.lowercased() ?? ""),
              parts.host != nil, parts.user == nil, parts.password == nil else { return nil }
        parts.fragment = nil
        let transient = Set(["token","expires","expire","signature","sig","policy","key-pair-id","auth","fbclid","gclid"])
        let clean = parts.queryItems?.filter { let k=$0.name.lowercased();return !transient.contains(k) && !k.hasPrefix("utm_") && !k.hasPrefix("x-amz-") }
        parts.queryItems = clean?.isEmpty == true ? nil : clean
        guard let canonical=parts.string else { return nil }
        return PricoveryBookmarks.fingerprint(canonical)
    }
    static func subject(_ clip:PricoveryClip) -> String? { digest(clip.postLink ?? clip.url) }
    static func valid(_ value:String) -> Bool { value.range(of:"^[A-Za-z0-9+/]{43}=$",options:.regularExpression) != nil }
}
private struct ExactMediaPair: Codable, Equatable {
    let poster:String
    let posterPost:String?
    let video:String
    static func make(_ pair:SnapshotPair) -> Self? {
        guard let poster=LearnedMediaIdentity.digest(pair.poster.url),let video=LearnedMediaIdentity.subject(pair.video) else { return nil }
        return Self(poster:poster,posterPost:LearnedMediaIdentity.digest(pair.poster.postLink),video:video)
    }
    var safe:Bool { LearnedMediaIdentity.valid(poster) && LearnedMediaIdentity.valid(video) && (posterPost.map(LearnedMediaIdentity.valid) ?? true) }
    func matchesPoster(_ clip:PricoveryClip) -> Bool {
        clip.isImage && clip.gallery == nil && LearnedMediaIdentity.digest(clip.url)==poster && LearnedMediaIdentity.digest(clip.postLink)==posterPost
    }
    var posterKey:String { poster+"|"+(posterPost ?? "") }
    func matchesVideo(_ clip:PricoveryClip) -> Bool { !clip.isImage && LearnedMediaIdentity.subject(clip)==video }
}
private struct ExactPhotoIntent: Codable, Equatable {
    let subject:String
    let resource:String
    var safe:Bool { LearnedMediaIdentity.valid(subject) && LearnedMediaIdentity.valid(resource) }
    func matches(_ clip:PricoveryClip) -> Bool {
        guard LearnedMediaIdentity.subject(clip)==subject,clip.gallery==nil else { return false }
        return LearnedMediaIdentity.digest(clip.isImage ? clip.url : clip.thumbnail)==resource
    }
}
// Scanner evidence describes a single observed card. Only the shape and
// confirmed role survive in a lesson, never the card's media address.
private struct FeedCardEvidence: Codable, Hashable {
    enum Role: String, Codable { case thumbnail, photo, ad }
    let shape: String
    let role: Role
    let stream: String?

    var pairingFamily: String? {
        guard role == .thumbnail, safe else { return nil }
        let parts = shape.split(separator:"|")
        // The middle component is where the image was seen. A taught cover
        // follows the card's evidence even if the image moves inside it.
        return String(parts[0]) + "|" + String(parts[2])
    }
    var safe: Bool {
        shape.range(of:#"^(article|post|video|label)[|](img|video|a)(>[a-z0-9-]{1,14}){0,4}[|](player|attribute|poster|text|photo|ad)$"#,
                    options:.regularExpression) != nil
    }
    var videoURL: URL? {
        guard role == .thumbnail, safe, let stream, let url = URL(string:stream),
              url.scheme == "https", url.host != nil, url.user == nil, url.password == nil, url.port == nil,
              ["mp4","m4v","mov","m3u8"].contains(url.pathExtension.lowercased()) else { return nil }
        return url
    }
}

private struct FeedCardRule: Codable, Equatable {
    enum Action: String, Codable { case pair, hide, photo, ad }
    let shape: String
    let role: FeedCardEvidence.Role
    let action: Action

    var safe: Bool {
        guard FeedCardEvidence(shape:shape,role:role,stream:nil).safe else { return false }
        switch action {
        case .pair, .hide: return role == .thumbnail
        case .photo: return role == .photo
        case .ad: return role == .ad
        }
    }

    func matches(_ clip: PricoveryClip) -> Bool {
        guard clip.gallery == nil, let evidence = clip.cardEvidence,
              evidence.safe, evidence.role == role else { return false }
        if action == .pair {
            let rule = FeedCardEvidence(shape:shape,role:role,stream:nil)
            return evidence.videoURL != nil && rule.pairingFamily == evidence.pairingFamily
        }
        return evidence.shape == shape
    }
}

private struct FeedContinuation: Codable, Equatable {
    var direction: FeedDirection = .auto
    var additionalDirections: [FeedDirection]? = nil
    var movements: [FeedDirection] {
        [direction] + (additionalDirections ?? []).filter { $0 != direction && $0 != .auto }
    }
    mutating func setMovements(_ values: [FeedDirection]) {
        var unique: [FeedDirection] = []
        for value in values where !unique.contains(value) && value != .auto { unique.append(value) }
        direction = unique.first ?? .auto
        additionalDirections = Array(unique.dropFirst())
    }
    var route = ""
    var idKey = ""
    var thumbnailGroup: String? = nil
    var explicitThumbnailPair: Bool? = nil
    var manualPairEvidence: [ManualPairEvidence]? = nil
    var exactMediaPairs: [ExactMediaPair]? = nil
    var exactPhotoIntents: [ExactPhotoIntent]? = nil
    var hiddenPhotoIntents: [ExactPhotoIntent]? = nil
    var exactAdIntents: [ExactPhotoIntent]? = nil
    var cardRules: [FeedCardRule]? = nil
    var hasPrivateMediaEvidence:Bool {
        manualPairEvidence?.isEmpty == false || exactMediaPairs?.isEmpty == false ||
            exactPhotoIntents?.isEmpty == false || hiddenPhotoIntents?.isEmpty == false ||
            exactAdIntents?.isEmpty == false || cardRules?.isEmpty == false
    }
    mutating func clearPrivateMediaEvidence() {
        additionalDirections = nil
        manualPairEvidence = nil
        exactMediaPairs = nil
        exactPhotoIntents = nil
        hiddenPhotoIntents = nil
        exactAdIntents = nil
        cardRules = nil
    }
    mutating func inheritPrivateMediaEvidence(_ previous:FeedContinuation?) {
        additionalDirections = previous?.additionalDirections
        manualPairEvidence = previous?.manualPairEvidence
        exactMediaPairs = previous?.exactMediaPairs
        exactPhotoIntents = previous?.exactPhotoIntents
        hiddenPhotoIntents = previous?.hiddenPhotoIntents
        exactAdIntents = previous?.exactAdIntents
        cardRules = previous?.cardRules
    }
    @discardableResult
    mutating func recordCard(_ clip: PricoveryClip, action: FeedCardRule.Action) -> Bool {
        guard clip.gallery == nil, let evidence = clip.cardEvidence else { return false }
        let rule = FeedCardRule(shape:evidence.shape,role:evidence.role,action:action)
        guard rule.safe else { return false }
        var rules = cardRules ?? []
        rules.removeAll {
            if action == .pair, $0.action == .pair {
                return FeedCardEvidence(shape:$0.shape,role:$0.role,stream:nil).pairingFamily == evidence.pairingFamily
            }
            return $0.shape == rule.shape && $0.role == rule.role
        }
        rules.append(rule)
        cardRules = Array(rules.suffix(24))
        return true
    }
    func cardAction(_ clip: PricoveryClip) -> FeedCardRule.Action? {
        cardRules?.last(where:{ $0.matches(clip) })?.action
    }
    func explicitPhoto(_ clip:PricoveryClip) -> Bool {
        exactPhotoIntents?.contains(where:{ $0.matches(clip) }) == true || cardAction(clip) == .photo
    }
    func excludedAd(_ clip: PricoveryClip) -> Bool {
        guard clip.gallery == nil else { return false }
        if cardAction(clip) == .ad { return true }
        return exactAdIntents?.contains(where:{ $0.subject == LearnedMediaIdentity.subject(clip) &&
            $0.resource == LearnedMediaIdentity.digest(clip.url) }) == true
    }
    mutating func recordAd(_ clip: PricoveryClip) -> Bool {
        guard clip.gallery == nil, let subject = LearnedMediaIdentity.subject(clip),
              let resource = LearnedMediaIdentity.digest(clip.url) else { return false }
        var ads = exactAdIntents ?? []
        ads.removeAll { $0.subject == subject && $0.resource == resource }
        ads.append(.init(subject:subject,resource:resource))
        exactAdIntents = Array(ads.suffix(64))
        recordCard(clip,action:.ad)
        return true
    }
    func observedPair(_ clip: PricoveryClip) -> URL? {
        guard clip.isImage, clip.gallery == nil, !explicitPhoto(clip), cardAction(clip) == .pair,
              let stream = clip.cardEvidence?.videoURL, stream.absoluteString != clip.url else { return nil }
        return stream
    }
    func suppressedPoster(_ clip:PricoveryClip) -> Bool {
        guard clip.isImage, !explicitPhoto(clip) else { return false }
        return cardAction(clip) == .hide || exactMediaPairs?.contains(where:{ $0.matchesPoster(clip) }) == true ||
            hiddenPhotoIntents?.contains(where:{ $0.matches(clip) }) == true
    }
    mutating func hidePhoto(_ clip: PricoveryClip) -> Bool {
        guard clip.isImage, clip.gallery == nil, let subject = LearnedMediaIdentity.subject(clip),
              let resource = LearnedMediaIdentity.digest(clip.url) else { return false }
        var hidden = hiddenPhotoIntents ?? []
        hidden.removeAll { $0.subject == subject }
        hidden.append(.init(subject:subject,resource:resource))
        hiddenPhotoIntents = Array(hidden.suffix(64))
        exactPhotoIntents?.removeAll { $0.subject == subject }
        recordCard(clip,action:.hide)
        return true
    }
    mutating func recordPhoto(_ clip:PricoveryClip,resource:String) -> Bool {
        guard clip.gallery==nil,let subject=LearnedMediaIdentity.subject(clip),let key=LearnedMediaIdentity.digest(resource) else { return false }
        let intent=ExactPhotoIntent(subject:subject,resource:key)
        hiddenPhotoIntents?.removeAll { $0.subject == subject }
        var intents=exactPhotoIntents ?? [];intents.removeAll { $0.subject==subject };intents.append(intent);exactPhotoIntents=Array(intents.suffix(64))
        exactMediaPairs?.removeAll { $0.poster==key && ($0.video==subject || $0.posterPost==subject || $0.posterPost==nil) }
        recordCard(clip,action:.photo)
        return true
    }
    // A card family consists of its parent path and an ID slot. Exclude
    // the post ID, account, query values, thumbnail, and any signed CDN URL.
    static func cardGroup(_ address: URL) -> String? {
        guard address.scheme == "https", address.user == nil, address.password == nil, address.port == nil,
              !["jpg","jpeg","png","gif","webp","avif","heic"].contains(address.pathExtension.lowercased()) else { return nil }
        let components = address.pathComponents.filter { $0 != "/" }
        let args = URLComponents(url:address,resolvingAgainstBaseURL:false)?.queryItems ?? []
        let id = args.first { keys.contains($0.name.lowercased()) || ["post","item","pid"].contains($0.name.lowercased()) }
        if id == nil && components.isEmpty { return nil }
        let route = id == nil ? components.dropLast().joined(separator:"/") : components.joined(separator:"/")
        return PricoveryBookmarks.fingerprint(route + "|" + (id?.name.lowercased() ?? "path"))
    }
    private static let words: Set<String> = ["watch","detail","v","p","play","reels","reel","post","posts",
        "shorts","short","player","clip","clips","video","videos","view","media","item","status","view_video.php"]
    private static let keys: Set<String> = ["id","video_id","videoid","v","vid","clip_id","reel_id"]
    var safe: Bool {
        if let additionalDirections, additionalDirections.count > 5 || additionalDirections.contains(.auto) ||
            Set(additionalDirections).count != additionalDirections.count { return false }
        if let thumbnailGroup, thumbnailGroup.range(of:"^[A-Za-z0-9+/]{43}=$", options:.regularExpression) == nil { return false }
        if explicitThumbnailPair == true && (thumbnailGroup == nil || route.isEmpty) { return false }
        if let manualPairEvidence, manualPairEvidence.count > 8 || !manualPairEvidence.allSatisfy(\.safe) { return false }
        if let exactMediaPairs, exactMediaPairs.count > 64 || !exactMediaPairs.allSatisfy(\.safe) { return false }
        if let exactPhotoIntents, exactPhotoIntents.count > 64 || !exactPhotoIntents.allSatisfy(\.safe) { return false }
        if let hiddenPhotoIntents, hiddenPhotoIntents.count > 64 || !hiddenPhotoIntents.allSatisfy(\.safe) { return false }
        if let exactAdIntents, exactAdIntents.count > 64 || !exactAdIntents.allSatisfy(\.safe) { return false }
        if let cardRules, cardRules.count > 24 || !cardRules.allSatisfy(\.safe) { return false }
        let parts = route.components(separatedBy:"/")
        return (route.isEmpty && idKey.isEmpty) ||
            (parts.count <= 5 && parts.contains(where:Self.words.contains) &&
             parts.allSatisfy { $0 == "*" || Self.words.contains($0) } &&
             (idKey.isEmpty ? parts.last == "*" : Self.keys.contains(idKey)))
    }
    static func collectionLink(_ address: URL, owner: URL) -> URL? {
        guard PricoveryProfilePolicy.playlist(address), !shortsRoot(owner), address.host?.lowercased() == owner.host?.lowercased(),
              PricoveryProfilePolicy.youtubeID(address.absoluteString) == nil,
              let clean = PricoveryProfilePolicy.listingURL(address), clean != owner,
              let parts = URLComponents(url:clean,resolvingAgainstBaseURL:false),
              !parts.path.lowercased().split(separator:"/").contains(where:{
                  ["delete","logout","register","report","remove","buy","signout","action","download","auth","redirect"].contains(String($0))
              }) else { return nil }
        let params = parts.queryItems ?? []
        if params.contains(where:{ keys.contains($0.name.lowercased()) && !($0.value ?? "").isEmpty }),
           !["playlist","playlists"].contains(clean.lastPathComponent.lowercased()) { return nil }
        // A watch link containing a list parameter identifies one child.
        // Never feed an outer playlist back into its own queue.
        return PricoveryProfilePolicy.playlist(clean) ? clean : nil
    }
    static func shortsRoot(_ address: URL) -> Bool {
        PricoveryProfilePolicy.isYouTube(address) && address.path.trimmingCharacters(in:CharacterSet(charactersIn:"/")) == "shorts"
    }
    // Store route vocabulary and a wildcard only. Never store an account,
    // a signed media URL, a watched ID or a pagination token in a layout.
    static func pattern(_ address: URL) -> FeedContinuation {
        var hint = FeedContinuation()
        let parts = address.pathComponents.filter { $0 != "/" }.map { $0.lowercased() }
        if shortsRoot(address) || (PricoveryProfilePolicy.isYouTube(address) && parts.last == "shorts") {
            hint.route = "shorts/*"
            return hint
        }
        let query = URLComponents(url:address,resolvingAgainstBaseURL:false)?.queryItems ?? []
        hint.idKey = query.first(where:{ keys.contains($0.name.lowercased()) })?.name.lowercased() ?? ""
        hint.route = parts.map { words.contains($0) ? $0 : "*" }.joined(separator:"/")
        return hint.safe ? hint : FeedContinuation()
    }
    static func learn(entry: URL, post: URL?, motion: FeedDirection) -> FeedContinuation {
        var result = pattern(entry)
        if let post, entry.host?.lowercased() == post.host?.lowercased(), !shortsRoot(entry) {
            let fromPost = pattern(post)
            if !fromPost.route.isEmpty { result = fromPost }
        }
        result.direction = motion
        return result
    }
}
private struct FeedPosition: Decodable {
    let x,y: Int
    let next,moved: Bool
    let links: [String]
}

private enum FeedScanMode: String, CaseIterable {
    case automatic = "Auto scan"
    case playing = "Playing now"
    case manual = "Follow my taps and swipes"
}

private struct FeedObservation: Identifiable {
    var clip: PricoveryClip
    let page: URL
    let method: String?
    let playing: Bool
    var id: String { clip.stableKey }
}

// Shared post identity permits conservative automatic replay. Manual pairs may
// connect different posts within the same explicitly selected source snapshot. A
// shared image URL, adjacency or autoplay alone never permits automatic pairing.
@MainActor
private enum FeedPairPolicy {
    static func post(_ clip: PricoveryClip, entry: URL) -> URL? {
        guard let raw = clip.postLink ?? (clip.linkedVideo == true ? clip.url : nil),
              let address = URL(string:raw), let clean = PricoveryProfilePolicy.listingURL(address),
              clean.host?.lowercased() == entry.host?.lowercased(), clean != entry,
              !["mp4","mov","m4v","m3u8","jpg","jpeg","png","gif","webp"].contains(clean.pathExtension.lowercased()),
              !PricoveryProfilePolicy.playlist(clean) else { return nil }
        return clean
    }
    static func match(poster: PricoveryClip, video: PricoveryClip, actual: URL, entry: URL) -> (URL,String)? {
        guard poster.isImage, !video.isImage, poster.url != actual.absoluteString, video.allowsPlayback(actual),
              let a = post(poster,entry:entry), let b = post(video,entry:entry),
              a == b || (PricoveryTeachingIdentity.post(a) != nil && PricoveryTeachingIdentity.post(a) == PricoveryTeachingIdentity.post(b)),
              let group = FeedContinuation.cardGroup(a) else { return nil }
        let plan = FeedContinuation.pattern(a)
        guard plan.safe, !plan.route.isEmpty else { return nil }
        return (a,group)
    }
    static func evidence(poster: PricoveryClip, video: PricoveryClip, actual: URL, entry: URL) -> ManualPairEvidence {
        let a = post(poster,entry:entry).map(FeedContinuation.pattern) ?? FeedContinuation()
        let b = post(video,entry:entry).map(FeedContinuation.pattern) ?? FeedContinuation()
        return .init(posterRoute:a.route,posterIDKey:a.idKey,videoRoute:b.route,videoIDKey:b.idKey,
                     sharedIdentity:match(poster:poster,video:video,actual:actual,entry:entry) != nil)
    }

}
private struct SnapshotVideo: Identifiable {
    let clip: PricoveryClip
    let actual: URL?
    var id: String { clip.id }
}

private struct SnapshotPair: Identifiable {
    let poster: PricoveryClip
    let video: PricoveryClip
    let actual: URL
    let post: URL?
    let group: String?
    var verifiedPlayer: AVPlayer? = nil
    var id: String { poster.id + "|" + (poster.postLink ?? "") }
}

@MainActor
private struct PairSnapshot: Identifiable {
    let id = UUID()
    let entry: URL
    let profile: UUID
    let posters: [PricoveryClip]
    let videos: [SnapshotVideo]
    var seed: PricoveryClip? = nil
    var correctionID: String? = nil
    var feedGeneration: UUID? = nil
    var isCorrection: Bool { correctionID != nil }
    var allowWithoutPairs = true

    func contains(_ poster:PricoveryClip, _ video:SnapshotVideo) -> Bool {
        let owner = entry.absoluteString
        func belongs(_ clip:PricoveryClip) -> Bool {
            guard let raw = clip.accountSource else { return !isCorrection }
            if isCorrection { return raw == owner }
            return URL(string:raw)?.host?.lowercased() == entry.host?.lowercased()
        }
        return posters.contains(where:{ $0.id == poster.id && $0.postLink == poster.postLink }) &&
            videos.contains(where:{ $0.id == video.id && $0.clip.stableKey == video.clip.stableKey &&
                ($0.actual == video.actual || FeedPairPolicy.post($0.clip,entry:entry) != nil) }) &&
            belongs(poster) && belongs(video.clip)
    }
    static func make(entry: URL, profile: UUID, rows: [PricoveryClip],
                     actual: (PricoveryClip) -> URL?, seed: PricoveryClip? = nil, correctionID: String? = nil, allowWithoutPairs: Bool = true) -> Self {
        var images = rows.filter(\.isImage).map { clip -> PricoveryClip in var copy=clip; copy.gallery=nil; return copy }
        var videos = [SnapshotVideo]()
        var used = Set<String>()
        for clip in rows where !clip.isImage {
            if used.insert(clip.id).inserted {
                var copy=clip; copy.gallery=nil; copy.child=nil
                videos.append(.init(clip:copy,actual:actual(clip)))
            }
            // Survey dedup can fold a poster into the same post's video candidate.
            // Retain visible covers from that immutable snapshot as separate choices.
            let imagePreviews = (clip.previewURLs ?? []).filter {
                ["jpg","jpeg","png","webp","gif","heic","avif"].contains(URL(string:$0)?.pathExtension.lowercased() ?? "")
            }
            for cover in ([clip.thumbnail].compactMap { $0 } + imagePreviews) {
                images.append(PricoveryClip(url:cover,title:clip.title,thumbnail:nil,kind:"image",
                    accountSource:clip.accountSource,postLink:clip.postLink,siteLabel:clip.siteLabel,cardEvidence:clip.cardEvidence))
            }
        }
        if let seed { images = [seed] }
        used.removeAll()
        images = images.filter { used.insert($0.id + "|" + ($0.postLink ?? "")).inserted }
        return Self(entry:entry,profile:profile,posters:images,videos:videos,seed:seed,correctionID:correctionID,allowWithoutPairs:allowWithoutPairs)
    }
}

// A narrow playback dependency for deterministic local native UI fixtures.
// Production defaults to the same guarded direct-stream AV probe as previews.
private struct SnapshotPairVerifierKey: EnvironmentKey {
    static let defaultValue: (@MainActor (PricoverySamplePlayer,URL) async -> PricoverySamplePlayer.Result)? = nil
}
private extension EnvironmentValues {
    var snapshotPairVerifier: (@MainActor (PricoverySamplePlayer,URL) async -> PricoverySamplePlayer.Result)? {
        get { self[SnapshotPairVerifierKey.self] }
        set { self[SnapshotPairVerifierKey.self] = newValue }
    }
}

@MainActor
private struct SnapshotMediaTile: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    let clip: PricoveryClip
    let actual: URL?
    let profile: UUID
    let label: String
    let identifier: String
    let marked: Bool
    let selectable: Bool
    let playing: AVPlayer?
    let action: () -> Void
    @State private var still: UIImage?
    @State private var loading = true
    @State private var attempt = UUID()
    private var fallback: String {
        let url = actual ?? URL(string:clip.url)
        let filename = url?.lastPathComponent ?? ""
        return [url?.host,filename.isEmpty ? nil : filename].compactMap { $0 }.joined(separator:" · ")
    }
    var body: some View {
        VStack(alignment:.leading,spacing:4) {
            Button(action:action) {
                VStack(alignment:.leading,spacing:4) {
                    ZStack {
                        Color(.secondarySystemBackground)
                        if let playing { VideoPlayer(player:playing).allowsHitTesting(false) }
                        else if let still { Image(uiImage:still).resizable().scaledToFill() }
                        else if loading { ProgressView() }
                        else { Image(systemName:clip.isImage ? "photo" : "play.rectangle").font(.title2).foregroundStyle(.secondary) }
                    }.frame(height:100).frame(maxWidth:.infinity).clipped().allowsHitTesting(false)
                    Text(label).font(.caption.weight(.semibold))
                    if !clip.displayTitle.isEmpty { Text(clip.displayTitle).font(.caption).lineLimit(2) }
                    if still == nil && !loading && !fallback.isEmpty {
                        Text(fallback).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                    }
                    if marked { Label("Selected",systemImage:"checkmark.circle.fill").font(.caption) }
                }.frame(maxWidth:.infinity,alignment:.leading).padding(6)
                    .background(marked ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.09),in:RoundedRectangle(cornerRadius:8))
                    .contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(!selectable)
                .accessibilityValue(playing != nil ? "Preview playing" : still != nil ? "Preview ready" : loading ? "Loading preview" : "Preview unavailable")
                .accessibilityIdentifier(identifier)
            if !loading && still == nil && playing == nil {
                Button("Retry preview",systemImage:"arrow.clockwise") { attempt = UUID() }
                    .font(.caption).frame(minHeight:44)
            }
        }
        .task(id:attempt) {
            loading = true
            let image = await model.thumbnail(clip,allowVideoFrame: !clip.isImage,snapshotURL:actual)
            guard !Task.isCancelled, model.profileID == profile else { return }
            still = image; loading = false
        }
    }
}

@MainActor
private struct SnapshotPairPicker: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.snapshotPairVerifier) private var verifier
    @StateObject private var preview = PricoverySamplePlayer()
    let snapshot: PairSnapshot
    let confirm: ([SnapshotPair]) -> Bool
    let findMore: (() -> Void)?
    @State private var poster: PricoveryClip?
    @State private var video: SnapshotVideo?
    @State private var pairs = [SnapshotPair]()
    @State private var busy = false
    @State private var status = "Choose a photo, then its full video."
    @State private var request = UUID()
    init(snapshot:PairSnapshot,findMore:(() -> Void)? = nil,confirm:@escaping ([SnapshotPair])->Bool) {
        self.snapshot = snapshot; self.confirm = confirm; self.findMore = findMore
        _poster = State(initialValue:snapshot.seed)
        _status = State(initialValue:snapshot.seed == nil ? "Choose a photo, then its full video." : "Choose the matching full video.")
    }
    private func choose(_ candidate: SnapshotVideo) {
        let post = FeedPairPolicy.post(candidate.clip,entry:snapshot.entry)
        guard !busy, let poster, let target = candidate.actual ?? post,
              snapshot.profile == model.profileID, snapshot.contains(poster,candidate) else {
            status = "Choose a photo and a video with a known source."
            return
        }
        guard !model.excluded(target) else { status = "This video is excluded."; return }
        video = candidate; busy = true; status = "Checking the selected full video…"
        let token = UUID(); request = token
        Task { @MainActor in
            let useSession = model.browserSessionAllowed(snapshot.entry)
            var result: PricoverySamplePlayer.Result
            if let verifier, candidate.actual != nil { result = await verifier(preview,target) }
            else {
                result = await preview.sample(target,post:candidate.actual == nil,model:model,
                    profile:snapshot.profile,keep:true,session:useSession,entry:snapshot.entry)
                if request == token, result != .video, result != .cancelled, candidate.actual != nil,
                   let post, post != target, !model.excluded(post) {
                    result = await preview.sample(post,post:true,model:model,profile:snapshot.profile,
                        keep:true,session:useSession,entry:snapshot.entry)
                }
            }
            guard request == token, snapshot.profile == model.profileID else { return }
            busy = false
            guard result == .video, let asset = preview.player.currentItem?.asset as? AVURLAsset,
                  asset.url.absoluteString != poster.url, !model.excluded(asset.url),
                  candidate.clip.allowsPlayback(asset.url) else {
                preview.reset()
                status = "This video could not play. Tap it to retry, choose another, or find more videos."
                return
            }
            let match = FeedPairPolicy.match(poster:poster,video:candidate.clip,actual:asset.url,entry:snapshot.entry)
            if snapshot.isCorrection { pairs.removeAll() }
            else { pairs.removeAll { ($0.poster.id == poster.id && $0.poster.postLink == poster.postLink) || $0.video.id == candidate.clip.id } }
            pairs.append(.init(poster:poster,video:candidate.clip,actual:asset.url,post:match?.0 ?? post,group:match?.1))
            self.poster = snapshot.seed
            let observedStream = LearnedMediaIdentity.digest(poster.cardEvidence?.videoURL?.absoluteString)
            let taughtCard = observedStream != nil && observedStream == LearnedMediaIdentity.digest(asset.url.absoluteString)
            status = match == nil && !taughtCard ? "Exact pair verified. Teach a cover with a video link or player in the same card to match future posts." :
                "Pair verified. Matching covers can open their full posts."
        }
    }
    private func tile(_ clip:PricoveryClip, actual:URL? = nil, label:String, identifier:String, marked:Bool, selectable:Bool, action:@escaping ()->Void) -> some View {
        SnapshotMediaTile(clip:clip,actual:actual,profile:snapshot.profile,label:label,identifier:identifier,marked:marked,selectable:selectable,
            playing:!clip.isImage && video?.clip.id == clip.id && !busy && preview.player.currentItem != nil ? preview.player : nil,
            action:action)
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:12) {
                    Text(status).font(.subheadline).accessibilityIdentifier("pair.status")
                    if !snapshot.allowWithoutPairs && snapshot.seed == nil && pairs.isEmpty {
                        Text("Verify a pair, or return to preview and check a playable item.").font(.caption).foregroundStyle(.secondary)
                    }
                    if busy { ProgressView() }
                    HStack(alignment:.top,spacing:10) {
                        LazyVStack(alignment:.leading,spacing:8) {
                            Text("Photo / Thumbnail").font(.headline)
                            if snapshot.posters.isEmpty { Text("No photos in this snapshot.").font(.caption) }
                            ForEach(Array(snapshot.posters.enumerated()),id:\.offset) { i,item in
                                tile(item,label:"Photo \(i+1)",identifier:"pair.photo.\(i)",marked:poster?.id == item.id && poster?.postLink == item.postLink,selectable:!busy && snapshot.seed == nil) { poster = item; status = "Choose its full video." }
                            }
                        }.frame(maxWidth:.infinity,alignment:.leading)
                        LazyVStack(alignment:.leading,spacing:8) {
                            Text("Video").font(.headline)
                            if snapshot.videos.isEmpty { Text("No video in this snapshot.").font(.caption) }
                            ForEach(Array(snapshot.videos.enumerated()),id:\.offset) { i,item in
                                let playable = item.actual != nil || FeedPairPolicy.post(item.clip,entry:snapshot.entry) != nil
                                tile(item.clip,actual:item.actual,label:playable ? "Video \(i+1)" : "Video \(i+1) · source unknown",identifier:"pair.video.\(i)",marked:video?.id == item.id,selectable:!busy && poster != nil && playable) { choose(item) }
                            }
                        }.frame(maxWidth:.infinity,alignment:.leading)
                    }
                    if let findMore {
                        Button("Find more videos") { request = UUID(); preview.reset(); findMore(); dismiss() }
                            .frame(minHeight:44).disabled(busy)
                    }
                    ForEach(pairs) { pair in
                        HStack {
                            let photoNumber = snapshot.posters.firstIndex(where:{ $0.id == pair.poster.id && $0.postLink == pair.poster.postLink }).map { $0+1 } ?? 1
                            let videoNumber = snapshot.videos.firstIndex(where:{ $0.id == pair.video.id }).map { $0+1 } ?? 1
                            Label("Photo \(photoNumber) → Video \(videoNumber)",systemImage:"link").font(.subheadline)
                            Spacer()
                            Button("Undo",systemImage:"arrow.uturn.backward") { pairs.removeAll { $0.id == pair.id }; status = "Pair removed." }.frame(minHeight:44)
                        }
                    }
                }.padding()
            }
            .navigationTitle(snapshot.isCorrection ? "Correct thumbnail" : "Pair media")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.cancellationAction) { Button("Cancel") { dismiss() } } }
            .safeAreaInset(edge:.bottom,spacing:0) {
                Button {
                    var confirmed = pairs
                    if snapshot.isCorrection || snapshot.seed != nil,
                       let asset = preview.player.currentItem?.asset as? AVURLAsset,
                       let index = confirmed.firstIndex(where:{ $0.actual == asset.url }) {
                        confirmed[index].verifiedPlayer = preview.detach()
                    }
                    if confirm(confirmed) { dismiss() }
                    else { status = model.message.isEmpty ? "Could not save this pair. Try again." : model.message }
                } label: {
                    Text(snapshot.isCorrection ? "Confirm" : (pairs.isEmpty ? "Teach without pairs" : "Confirm & Teach"))
                        .font(.headline).frame(maxWidth:.infinity,minHeight:44)
                }.buttonStyle(.borderedProminent)
                    .disabled(busy || (pairs.isEmpty && (snapshot.isCorrection || !snapshot.allowWithoutPairs)))
                    .accessibilityIdentifier("pair.confirm")
                    .padding(.horizontal,16).padding(.vertical,8).background(.bar)
            }
        }
        .onChange(of:model.profileID) { _,_ in dismiss() }
        .onDisappear { request = UUID(); preview.reset() }
    }
}
private extension FeedContinuation {
    @MainActor mutating func recordManualPairs(_ pairs:[SnapshotPair], entry:URL) {
        var evidence = manualPairEvidence ?? []
        for pair in pairs {
            if let stream = pair.poster.cardEvidence?.videoURL,
               LearnedMediaIdentity.digest(stream.absoluteString) == LearnedMediaIdentity.digest(pair.actual.absoluteString) {
                recordCard(pair.poster,action:.pair)
            }
            if let (post, group) = FeedPairPolicy.match(poster:pair.poster,video:pair.video,actual:pair.actual,entry:entry) {
                let pattern = FeedContinuation.pattern(post)
                route = pattern.route
                idKey = pattern.idKey
                thumbnailGroup = group
                explicitThumbnailPair = true
            }
            let item = FeedPairPolicy.evidence(poster:pair.poster,video:pair.video,actual:pair.actual,entry:entry)
            guard item.safe else { continue }
            if let i = evidence.firstIndex(where:{ $0.sameShape(item) }) {
                evidence[i].confirmations = min(100,evidence[i].confirmations+1)
            } else { evidence.append(item) }
        }
        manualPairEvidence = evidence.isEmpty ? nil : Array(evidence.suffix(8))
        var exact=exactMediaPairs ?? []
        for pair in pairs {
            guard let binding=ExactMediaPair.make(pair),binding.safe else { continue }
            exact.removeAll { $0.posterKey==binding.posterKey }
            exact.append(binding)
            exactPhotoIntents?.removeAll { $0.resource==binding.poster && ($0.subject==binding.video || $0.subject==binding.posterPost || binding.posterPost==nil) }
        }
        exactMediaPairs=exact.isEmpty ? nil : Array(exact.suffix(64))
    }
}
private enum ReviewedFeedPurpose: Equatable { case teach, add }

private struct ReviewedFeed {
    let rows: [PricoveryClip]
    let focus: PricoveryClip
    let ignored: [PricoveryClip]
    let actual: URL?
    let player: AVPlayer?
    let image: PricoveryImagePayload?
    let replace: Bool
    var direction: FeedDirection = .auto
    var additionalDirections: [FeedDirection]? = nil
    var confirmedThumbnailGroup: String? = nil
    var confirmedPairs: [SnapshotPair] = []
    var testedRules: SitePrivacy.Rules?
    var testedAssets = Set<String>()
}

@MainActor
private struct FeedSurvey: Identifiable {
    let id = UUID()
    let entry: URL
    var page: URL
    let mode: FeedScanMode
    var draft: SitePrivacy.Rules?
    var preferred: URL?
    var play: Bool?
    var samples = [FeedObservation]()
    var positions = [String:Set<Int>]()
    var identities = [String:Set<String>]()
    var recentRequests = Set<String>()
    // Session-local demonstration identities only; never saved with a lesson.
    var demonstrationPosts = Set<String>()
    var demonstrationMedia = Set<String>()
    var observedExampleKeys = Set<String>()
    var skipped = Set<String>()
    var sampleLimit = 120
    var direction: FeedDirection = .auto
    var additionalDirections: [FeedDirection]? = nil
    var lastPosition: FeedPosition?
    var gestureCounts: [FeedDirection:Int] = [:]
    mutating func recordGesture(_ gesture: SitePrivacy.Demonstration?) {
        guard let gesture else { return }
        if let move = gesture.move {
            gestureCounts[move,default:0] += 1
            if additionalDirections == nil, let best = gestureCounts.max(by:{ $0.value < $1.value }), best.value >= 2 { direction = best.key }
        }
        if let cover = gesture.cover, let source = gesture.source,
           let url = PricoveryFeedModel.webURL(cover), url.scheme == "https", url.port == nil,
           let video = samples.firstIndex(where:{ $0.playing && !$0.clip.isImage && $0.clip.url == source }) {
            samples[video].clip.thumbnail = cover
        }
    }
    mutating func moved(to point: FeedPosition?, from previous: Int) {
        guard let point else { return }
        defer { lastPosition = point }
        guard let last = lastPosition, !gestureCounts.values.contains(where:{ $0 >= 2 }),
              mode == .manual || total > previous else { return }
        let dx = point.x - last.x, dy = point.y - last.y
        if additionalDirections != nil { return }
        if abs(dx) >= 70 && abs(dx) > abs(dy) { direction = dx > 0 ? .right : .left }
        else if abs(dy) >= 90 && (mode == .manual || direction == .auto) { direction = dy > 0 ? .down : .up }
        else if total > previous && last.next && point.next && direction == .auto { direction = .next }
    }
    func repeated(_ method: String?) -> Bool {
        guard let method else { return false }
        return (positions[method]?.count ?? 0) > 1 && (identities[method]?.count ?? 0) > 1
    }
    var interrupted = false
    var total: Int { samples.count }
    var summary: String {
        let videos = samples.filter { !$0.clip.isImage }.count
        let gifs = samples.filter { $0.clip.formatName == "GIF" }.count
        return "\(videos) video candidates · \(samples.count - videos - gifs) photos · \(gifs) GIFs"
    }
    var first: Int {
        if let preferred, let index = samples.firstIndex(where:{ $0.clip.url == preferred.absoluteString }) { return index }
        if draft?.media != nil, let index = samples.firstIndex(where:{ $0.clip.taught == true }) { return index }
        if mode == .manual, let index = samples.lastIndex(where:{ $0.playing && !skipped.contains($0.id) }) { return index }
        return samples.firstIndex(where:{ $0.playing && repeated($0.method) }) ??
            samples.firstIndex(where:{ $0.playing }) ??
            samples.firstIndex(where:{ $0.method?.hasPrefix("resource:request:") == true }) ??
            samples.firstIndex(where:{ !$0.clip.isImage }) ?? 0
    }

    // Only attach a full-page player to its own post. A browsing address
    // shared by a rotating feed does not identify any one item.
    static func detail(_ page: URL, from entry: URL) -> URL? {
        guard let clean = PricoveryProfilePolicy.listingURL(page), clean != entry,
              clean.host == entry.host, clean.path != "/" || clean.query != nil else { return nil }
        if clean.path == entry.path && !PricoveryFeedModel.queryFeed(clean) { return nil }
        if clean.pathExtension.isEmpty || ["htm","html","php","aspx"].contains(clean.pathExtension.lowercased()) {
            return clean
        }
        return nil
    }
    mutating func record(_ items: [PricoveryClip], _ sample: PricoverySourceTrial.Snapshot?,
                         at visible: URL, position: Int) {
        guard PortraitScanner.sameListing(entry,visible,detail:false) else { return }
        if page != visible { recentRequests.removeAll() }
        page = visible
        let signals = sample?.rows ?? []
        for row in signals {
            if !row.post.isEmpty { demonstrationPosts.insert(row.canonicalPost) }
            demonstrationMedia.insert(row.mediaKey)
        }
        let players = signals.filter { $0.playing && ($0.resolvesPost || $0.method.hasPrefix("resource:player:")) }
        for row in players {
            let identity = row.post.isEmpty ? row.mediaKey : row.post
            if (identities[row.method]?.count ?? 0) < 60 && identities[row.method,default:[]].insert(identity).inserted {
                positions[row.method,default:[]].insert(position)
            }
        }
        let playing = Set(players.map { $0.url.absoluteString })
        let post = Self.detail(visible,from:entry)
        var pool = items
        // A MediaSource player may have no address of its own. Only expose
        // complete requests seen during playback, never fragments or a blob.
        // They are candidates for the user to verify, not proof of playback.
        let requests = signals.filter { $0.method.hasPrefix("resource:request:") }
        var candidateURLs = Set<String>()
        if players.allSatisfy({ $0.resolvesPost }), sample?.playing == true, sample?.opaque == true {
            let fresh = requests.prefix(12).filter { !recentRequests.contains($0.token) }
            for request in fresh.prefix(4).reversed() {
                guard candidateURLs.count < 4, candidateURLs.insert(request.url.absoluteString).inserted else { continue }
                if !pool.contains(where:{ $0.url == request.url.absoluteString }) {
                    pool.insert(PricoveryClip(url:request.url.absoluteString,title:"",thumbnail:nil,kind:"directVideo",
                        mediaEvidence:true,evidencePath:"Player request"),at:0)
                }
            }
        }
        if sample != nil { recentRequests = Set(requests.map { $0.token }) }
        // A live player or a resolvable public post may be missing from the
        // general page scan, especially just after a click or DOM replacement.
        for signal in players where !pool.contains(where:{ $0.url == signal.url.absoluteString }) {
            let raw = signal.url.absoluteString
            pool.insert(PricoveryClip(url:raw,title:"",thumbnail:nil,kind:signal.resolvesPost ? nil : "directVideo",
                                      mediaEvidence:true,linkedVideo:signal.resolvesPost,
                                      postLink:signal.resolvesPost ? raw : nil,evidencePath:"Active player"),at:0)
        }
        for var clip in pool {
            let active = playing.contains(clip.url)
            let requested = preferred?.absoluteString == clip.url || candidateURLs.contains(clip.url)
            guard let url = PricoveryFeedModel.webURL(clip.url), url.scheme == "https", url.port == nil,
                  clip.mediaEvidence == true || clip.linkedVideo == true || clip.taught == true ||
                    clip.kind == "directVideo" || active || requested || post == url else { continue }
            if mode == .playing && !playing.isEmpty && !active && !requested && draft == nil { continue }
            if mode == .manual && position > 0 && post != nil && !playing.isEmpty && !active && !requested { continue }
            if clip.kind == "directVideo" && !clip.allowsPlayback(url) { continue }
            if let post, active, playing.count == 1, clip.kind == "directVideo", clip.postLink == nil {
                clip.postLink = post.absoluteString
            }
            if !clip.isImage && clip.kind != "directVideo" && url.host == entry.host {
                clip.postLink = clip.url
                clip.linkedVideo = true
            }
            let method = signals.first(where:{ $0.url == url && ($0.playing || $0.resolvesPost || requested ||
                $0.method.hasPrefix("resource:player:")) })?.method
            let key = clip.stableKey
            let prior = samples.firstIndex { $0.id == key || $0.clip.url == clip.url }
            if let prior {
                let old = samples[prior]
                clip.siteLabel = clip.siteLabel ?? old.clip.siteLabel
                guard (!old.playing && active) || (old.clip.isImage && !clip.isImage) ||
                    (clip.kind == "directVideo" && old.clip.kind != "directVideo" && !old.playing) ||
                    (active && old.clip.url != clip.url && old.clip.kind == "directVideo") else { continue }
                if old.clip.url != clip.url && old.clip.kind != "directVideo" {
                    var previews = Set(old.clip.previewURLs ?? [])
                    if old.clip.isImage { previews.insert(old.clip.url) }
                    if let cover = old.clip.thumbnail { previews.insert(cover) }
                    previews.remove(clip.url)
                    clip.previewURLs = Array(previews.prefix(16))
                }
            }
            let evidence = FeedObservation(clip:clip,page:visible,method:method,playing:active)
            if let prior { samples[prior] = evidence }
            else if samples.count < sampleLimit { samples.append(evidence) }
            else if active || requested, let i = samples.lastIndex(where:{ !$0.playing }) { samples[i] = evidence }
            else { continue }
            observedExampleKeys.formUnion(PricoveryTeachingIdentity.keys(clip))
        }
    }
}

@MainActor
private struct BrowserFeed {
    let page: URL
    let profile: UUID
    let useSession: Bool
    let live: WKWebView?
    let reviewed: ReviewedFeed
    var savedOwner: URL? = nil
    var verifiedCursor: PortraitScanner? = nil
    var itemOnly = false
    // Non-nil means Teach, never import reviewed examples. Add keeps existing behavior.
    var demonstrationKeys: Set<String>? = nil
}

private struct PricoveryWarmEntry: Codable, Equatable {
    let url: String
    let identity: String
    let direct: Bool
    let saved: Date
}

private enum PricoveryTapeOrigin { case library
    var title: String { "Library" }
}
private struct PricoveryTapeContext {
    let id = UUID()
    let origin: PricoveryTapeOrigin
    let owner: UUID
    let model: PricoveryFeedModel
    var returnSnapshot: UIImage? = nil
}
private enum PricoveryTapeNavigation {
    static func edgeBack(x: Double, y: Double, dx: Double, dy: Double, height: Double, scrubbing: Bool) -> Bool {
        !scrubbing && x >= 0 && x <= 24 && y >= 0 && y < max(0,height - 88) && dx >= 65 && dx > abs(dy) * 1.6
    }
    // Lock intent on the first meaningful motion. Vertical/leftward/center/scrub remain in their owners.
    static func interactiveStart(x: Double, y: Double, dx: Double, dy: Double, height: Double, scrubbing: Bool) -> Bool {
        !scrubbing && x >= 0 && x <= 24 && y >= 0 && y < max(0,height - 88) && dx >= 10 && dx > abs(dy) * 1.6
    }
    static func progress(dx: Double, width: Double) -> Double { width > 0 ? min(1,max(0,dx/width)) : 0 }
    static func shouldFinish(dx: Double, predicted: Double, width: Double, scrubbing: Bool) -> Bool {
        guard !scrubbing, width > 0, dx >= 45, predicted >= dx - 30 else { return false }
        return dx >= width * 0.35 || (dx >= 65 && predicted >= width * 0.53)
    }
}

@MainActor
private final class PricoveryFeedModel: ObservableObject {
    @Published private(set) var activity: [String:SourceActivity] = [:]
    @Published private(set) var scanToast: String?
    private var scanToastTask: Task<Void,Never>?
    func clearScanToast() {
        scanToastTask?.cancel()
        scanToastTask = nil
        scanToast = nil
    }
    private var nextNumber = 0
    var hasCandidates: Bool { !pending.isEmpty || !restarts.isEmpty || !refills.isEmpty || !cursors.isEmpty || (automatic && !pageOffsets.isEmpty) }
    weak var library: PricoveryBookmarks?
    @Published var exploreQuery = ""
    @Published var exploreSearchOpen = false
    @Published var exploreAnchor: String?
    @Published private(set) var exploreBrowsing = false
    private var lastExploreRefillAnchor: String?
    private var websiteLikes: [(PricoveryClip,PricoveryInterestVisit)] = []
    private var websiteLikeWork: Task<Void,Never>?
    private var exploreFocusRequested = false
    func requestExploreSearch() { exploreFocusRequested = true; exploreSearchOpen = true }
    func consumeExploreFocusRequest() -> Bool {
        defer { exploreFocusRequested = false }
        return exploreFocusRequested
    }
    @Published private(set) var withheld = 0
    @Published private(set) var rejected: Set<String> = []
    @Published private(set) var avoided: Set<String> = []
    @Published private(set) var skipLive = false
    private var siteWeights: [String:Int] = [:]
    private var observed = Set<String>()
    private var stableIDs = Set<String>()
    private var showSeen = false
    private var postponed = Set<String>()
    private var selectedByUser: String?
    private var viewerSiteCounts: [String:Int] = [:]
    private var orderOffset = 0
    private var resumePaused: String?
    private var dragLock = false
    private var pressureTask: Task<Void,Never>?
    private var queuedRestores = Set<URL>()
    private var restored = Set<URL>()
    private var prefsPrefix: String { "pricovery.choices." + profileID.uuidString }
    private func readChoices() {
        avoided = Set(prefs.stringArray(forKey:prefsPrefix + ".less") ?? [])
        siteWeights = prefs.dictionary(forKey:prefsPrefix + ".weights") as? [String:Int] ?? [:]
        skipLive = prefs.bool(forKey:prefsPrefix + ".live")
    }
    func toggleLess(_ word: String) {
        guard !word.isEmpty else { return }
        if !avoided.insert(word).inserted { avoided.remove(word) }
        prefs.set(Array(avoided),forKey:prefsPrefix + ".less")
        rankPending()
    }
    func setSkipLive(_ value: Bool) {
        skipLive = value
        prefs.set(value,forKey:prefsPrefix + ".live")
        if value {
            let removed = Set(pages.filter { $0.live == true }.map(\.id))
            if let selected, removed.contains(selected) {
                stop()
                self.selected = pages.first { !removed.contains($0.id) }?.id
            }
            pending.removeAll { removed.contains($0.id) }
            clips.removeAll { removed.contains($0.id) }
            for key in removed { players.removeValue(forKey:key)?.pause(); pinned[key] = nil; images[key] = nil }
            if enabled { activate(selected); pump() }
        }
    }
    var pages: [PricoveryClip] { clips + pending }
    func siteName(_ clip: PricoveryClip) -> String {
        Self.webURL(clip.accountSource ?? clip.sourceURL)?.host?.lowercased() ?? "Website"
    }
    private func enabledSource(_ value: String) -> Bool {
        activeProfile.sources.first(where:{ $0.url == value })?.isEnabled ?? true
    }
    func setSourceEnabled(_ value: Bool, source: PricoverySource) {
        guard let i = profiles.firstIndex(where:{ $0.id == profileID }),
              let slot = profiles[i].sources.firstIndex(of:source), source.isEnabled != value else { return }
        var updated = profiles
        updated[i].sources[slot].enabled = value
        guard persistProfiles(updated) else { message = "Could not change this source."; return }
        profiles = updated
        if !value { clearWarmCache(source.url) }
        chosen = true
        prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile")
        library?.sync(profiles,current:profileID)
        Diagnostics.note("source.enabled",value ? 1 : 0)
        resetFeed()
    }
    @discardableResult
    func restoreSource(_ source: PricoverySource, at index: Int, owner: UUID? = nil, lesson: [String:Any] = [:]) -> Bool {
        guard owner == nil || owner == profileID, let i = profiles.firstIndex(where:{ $0.id == profileID }),
              !activeProfile.sources.contains(where:{ $0.id == source.id }) else { return false }
        var updated = profiles
        updated[i].sources.insert(source,at:min(index,updated[i].sources.count))
        guard persistProfiles(updated) else { return false }
        profiles = updated
        if let page = Self.webURL(source.listing) { SitePrivacy.restoreLesson(lesson,page:page,profile:profileID) }
        library?.sync(profiles,current:chosen ? profileID : nil)
        return true
    }
    func refreshFromTop(busy: Bool) async {
        guard enabled, !busy, scrubbingID == nil, !loading else { return }
        refresh(busy:false,manual:true)
        refreshPreviews()
        await discoveryTask?.value
    }
    func includeSeen() {
        showSeen = true
        refresh(busy:false)
    }
    func jump(_ id: String) {
        guard pages.contains(where:{ $0.id == id }) else { return }
        selectedByUser = id
        selected = id
        if enabled { activate(id) }
    }
    func stateLabel(_ clip: PricoveryClip) -> String {
        if rejected.contains(clip.id) || failedID == clip.id { return "Failed · Retry" }
        if waitingID == clip.id { return "Buffering" }
        if selected == clip.id && pausedID == clip.id { return "Paused" }
        if players[clip.id] != nil || images[clip.id] != nil { return selected == clip.id ? "Current" : "Ready" }
        if pending.first?.id == clip.id || selected == clip.id { return "Loading" }
        return "Queued"
    }
    private var pendingReorder = false
    func setDrag(_ value: Bool) {
        dragLock = value
        armPhotoAdvance()
        if !value && pendingReorder {
            pendingReorder = false
            rankPending()
        }
    }
    func selectChild(_ change: Int, of clip: PricoveryClip) {
        let n = (clip.child ?? 0) + change
        guard selected == clip.id, let gallery = clip.gallery, gallery.indices.contains(n),
              let index = clips.firstIndex(where:{ $0.id == clip.id }),
              Self.webURL(gallery[n].url) != nil, !isExcluded(gallery[n]),
              !(skipLive && gallery[n].live == true) else { return }
        stop()
        var child = gallery[n]
        child.gallery = gallery
        child.galleryID = clip.galleryID ?? clip.id
        child.replayIdentity = clip.replayIdentity
        child.postLink = clip.postLink ?? gallery.first?.postLink
        child.accountSource = clip.accountSource
        child.child = n
        players.removeValue(forKey:clip.id)?.pause()
        images[clip.id] = nil
        pinned[clip.id] = nil
        playbackRoutes[clip.id] = nil
        clips[index] = child
        selectionRevision &+= 1
        activate(clip.id)
    }
    func canCorrect(_ clip: PricoveryClip, photo: Bool) -> Bool {
        guard let raw = photo ? clip.thumbnail : clip.postLink, raw != clip.url,
              let url = Self.webURL(raw), !excluded(url) else { return false }
        if photo { return !clip.isImage }
        guard let origin = Self.webURL(clip.accountSource ?? clip.originalPage ?? clip.url) else { return false }
        return url.scheme == "https" && url.host?.lowercased() == origin.host?.lowercased()
    }
    // Apply the same correction to warm slots, the queue, future batches
    // and scans after relaunch. Never infer a post from the image URL alone.
    static func correctedCard(_ item: PricoveryClip, owner: URL, group: String, postIdentity: Bool = false) -> PricoveryClip? {
        guard item.accountSource == owner.absoluteString, item.gallery == nil,
              item.isImage || item.evidencePath == "Preview" || item.url.range(of:#"(?:^|[/_.-])(?:hover|preview|teaser|thumb)(?:[/_.-]|$)"#,options:[.regularExpression,.caseInsensitive]) != nil,
              !["Marked as photo","Full image link","Labelled full video","Labelled photo"].contains(item.evidencePath ?? ""),
              let value = item.postLink, value != item.url, value != owner.absoluteString,
              let post = Self.webURL(value), PortraitScanner.sameListing(owner,post,detail:false),
              FeedContinuation.cardGroup(post) == group else { return nil }
        let direct = ["mp4","m4v","mov","m3u8"].contains(post.pathExtension.lowercased())
        var replacement = PricoveryClip(url:value,title:item.title,thumbnail:item.isImage ? item.url : item.thumbnail,
            kind:direct ? "directVideo" : nil,originalPage:value,accountSource:item.accountSource,tags:item.tags)
        replacement.postLink = value
        replacement.siteLabel = item.siteLabel
        replacement.creator = item.creator
        replacement.caption = item.caption
        replacement.live = item.live
        replacement.portraitHint = item.portraitHint
        replacement.mediaEvidence = true
        replacement.linkedVideo = true
        replacement.previewURLs = Array(([item.url] + (item.previewURLs ?? [])).prefix(16))
        replacement.galleryID = postIdentity ? replacement.stableKey : item.id
        replacement.evidencePath = "Learned thumbnail → Full post"
        return replacement
    }
    private func learnedCard(_ item: PricoveryClip, owner: URL, plan: FeedContinuation) -> PricoveryClip? {
        guard item.accountSource == owner.absoluteString, !plan.explicitPhoto(item) else { return nil }
        if let stream = plan.observedPair(item), !excluded(stream) {
            var next = PricoveryClip(url:stream.absoluteString,title:item.title,thumbnail:item.url,kind:"directVideo",
                originalPage:item.originalPage,accountSource:item.accountSource,tags:item.tags,mediaEvidence:true,
                previewURLs:[item.url],postLink:item.postLink,creator:item.creator,caption:item.caption,
                evidencePath:"Learned thumbnail → Observed card video",galleryID:item.id,siteLabel:item.siteLabel,cardEvidence:item.cardEvidence)
            next.portraitHint = item.portraitHint
            return next
        }
        guard let group = plan.thumbnailGroup else { return nil }
        // A post route alone is insufficient to reclassify a known photo.
        if plan.explicitThumbnailPair == true && item.isImage && item.cardEvidence?.role != .thumbnail &&
            item.evidencePath != "Preview" { return nil }
        return Self.correctedCard(item,owner:owner,group:group)
    }

    private func upgradeCards(_ owner: URL, group: String, skip: String?) {
        guard let plan = SitePrivacy.rules(entryURL(owner),profileID).continuation,
              plan.thumbnailGroup == group else { return }
        reconcileCorrection(owner,plan:plan,skip:skip)
    }

    private var correctionTasks: [URL:Task<Void,Never>] = [:]
    private var discoveryStarted: [String:TimeInterval] = [:]

    private func reconcileCorrection(_ owner: URL, plan: FeedContinuation, skip: String? = nil) {
        let address = owner.absoluteString
        clearWarmCache(address)
        cursors[owner]?.learnedMedia = plan
        correctionTasks.removeValue(forKey:owner)?.cancel()
        let sourceVideos = clips.filter { $0.accountSource == address && !$0.isImage && isPlayableInFeed($0) }
        let decodedByPost = Dictionary(grouping:sourceVideos,by:\.stableKey)
        let decodedStreams = Dictionary(grouping:sourceVideos) { clip in
            LearnedMediaIdentity.digest(downloadURL(clip)?.absoluteString) ?? ""
        }
        let omitted = Set(pages.filter { item in
            guard item.accountSource == address, item.id != skip else { return false }
            if item.isImage && imagesHidden(for:owner) { return true }
            if plan.suppressedPoster(item) || plan.excludedAd(item) { return true }
            guard item.isImage, item.gallery == nil, !plan.explicitPhoto(item) else { return false }
            if let stream = plan.observedPair(item), let digest = LearnedMediaIdentity.digest(stream.absoluteString),
               let peers = decodedStreams[digest],
               peers.contains(where:{ $0.postLink == nil || item.postLink == nil || $0.stableKey == item.stableKey }) {
                return true
            }
            guard let post = item.postLink.flatMap(Self.webURL),
                  let group = plan.thumbnailGroup, FeedContinuation.cardGroup(post) == group,
                  let peers = decodedByPost[item.stableKey] else { return false }
            // The paired card disappears only when its decoded full video
            // already exists as a distinct slot with this exact cover attached.
            return peers.contains { $0.id != item.id && ($0.thumbnail == item.url || $0.previewURLs?.contains(item.url) == true) }
        }.map(\.id))
        if !omitted.isEmpty {
            let slot = clips.firstIndex(where:{ $0.id == selected }) ?? 0
            let changeSelection = selected.map(omitted.contains) == true
            if changeSelection { stop() }
            cancelAlternate()
            preloadTask?.cancel()
            preloadTask = nil
            validating = false
            for id in omitted {
                imageTasks.removeValue(forKey:id)?.cancel()
                players.removeValue(forKey:id)?.pause()
                captureJobs.removeValue(forKey:id)?.cancel()
                images[id] = nil
                firstFrames[id] = nil
                pinned[id] = nil
                validatedIDs.remove(id)
                queuedRefillAttempt[id] = nil
            }
            for item in pages where item.accountSource == address && omitted.contains(item.id) {
                seenIDs.remove(item.id)
                stableIDs.remove(item.stableKey)
            }
            clips.removeAll { $0.accountSource == address && omitted.contains($0.id) }
            pending.removeAll { $0.accountSource == address && omitted.contains($0.id) }
            if changeSelection {
                selected = clips.dropFirst(slot).first?.id ?? clips.last?.id
                activate(selected)
            }
        }
        var pendingMatches = 0
        for index in pending.indices where pending[index].id != skip {
            let prior = pending[index]
            guard let next = learnedCard(prior,owner:owner,plan:plan), next.url != prior.url,
                  !isExcluded(next) else { continue }
            if pendingMatches == 0 {
                cancelAlternate()
                preloadTask?.cancel()
                preloadTask = nil
                validating = false
            }
            imageTasks.removeValue(forKey:prior.id)?.cancel()
            images[prior.id] = nil
            pending[index] = next
            pendingMatches += 1
        }
        Diagnostics.note("lesson.omitted",omitted.count)
        Diagnostics.note("lesson.queued",pendingMatches)
        pump()
        let visible = clips.filter { $0.accountSource == address && $0.id != skip }
        let profile = profileID, stamp = generation, entry = entryURL(owner)
        let session = isSessionEnabled(address)
        guard visible.contains(where:{ learnedCard($0,owner:owner,plan:plan) != nil }) else { return }
        correctionTasks[owner] = Task(priority:.utility) { @MainActor [weak self] in
            guard let self else { return }
            @MainActor func current() -> Bool {
                !Task.isCancelled && self.profileID == profile && self.generation == stamp &&
                    self.enabledSource(address) && self.entryURL(owner) == entry && self.isSessionEnabled(address) == session &&
                    SitePrivacy.rules(entry,profile).continuation == plan
            }
            let sample = PricoverySamplePlayer()
            var changed = 0, unresolved = 0
            for prior in visible {
                guard current() else { return }
                guard let next = self.learnedCard(prior,owner:owner,plan:plan), next.url != prior.url,
                      !self.isExcluded(next), let url = Self.webURL(next.url) else { continue }
                let result = await sample.sample(url,post:next.kind != "directVideo",model:self,profile:profile,
                                                 keep:true,session:session,entry:entry)
                guard current() else { return }
                guard let slot = self.clips.firstIndex(where:{ $0.id == prior.id && $0.url == prior.url && $0.accountSource == address }),
                      result == .video, let asset = sample.player.currentItem?.asset as? AVURLAsset,
                      next.allowsPlayback(asset.url), !self.excluded(asset.url) else { unresolved += 1; continue }
                self.replaceMedia(at:slot,with:next,verifiedURL:asset.url,verifiedPlayer:sample.detach())
                self.trimValidatedPlayers()
                changed += 1
            }
            Diagnostics.note("lesson.upgraded",changed)
            Diagnostics.note("lesson.unresolved",unresolved)
            self.correctionTasks[owner] = nil
        }
    }

    private func saveCorrection(_ clip: PricoveryClip, _ change: (inout FeedContinuation) -> Bool) -> (URL,FeedContinuation)? {
        guard let source = clip.accountSource, let owner = Self.webURL(source),
              activeProfile.sources.contains(where:{ $0.url == source && $0.isEnabled }) else { return nil }
        let entry = entryURL(owner)
        var rules = SitePrivacy.rules(entry,profileID)
        var plan = rules.continuation ?? FeedContinuation.pattern(entry)
        guard change(&plan) else { return nil }
        rules.continuation = plan
        guard SitePrivacy.writeLesson([entry],profile:profileID,{
            SitePrivacy.save(rules,entry,profileID) ? true : nil
        }) == true else { return nil }
        return (owner,plan)
    }

    func correctAd(_ clip: PricoveryClip) {
        guard let (owner,plan) = saveCorrection(clip,{ $0.recordAd(clip) }) else {
            message = "Could not save an ad correction. Use Teach an ad layer to select the ad in this source."
            return
        }
        reconcileCorrection(owner,plan:plan)
        message = plan.cardAction(clip) == .ad ? "Ad rule saved for matching cards in this source." :
            "This ad is hidden. Use Teach an ad layer to identify its repeating position."
    }
    private func teachThumbnail(_ clip: PricoveryClip, post: URL) {
        guard clip.gallery == nil, let raw = clip.accountSource, let owner = Self.webURL(raw),
              PortraitScanner.sameListing(owner,post,detail:false), owner != post,
              let group = FeedContinuation.cardGroup(post) else { return }
        let entry = entryURL(owner)
        var rules = SitePrivacy.rules(entry,profileID)
        var plan = FeedContinuation.learn(entry:entry,post:post,motion:rules.continuation?.direction ?? .auto)
        plan.inheritPrivateMediaEvidence(rules.continuation)
        plan.thumbnailGroup = group
        rules.continuation = plan
        guard SitePrivacy.save(rules,entry,profileID) else {
            message = "Changed this item. Could not save the thumbnail rule."
            return
        }
        upgradeCards(owner,group:group,skip:clip.id)
        retryListing(owner)
    }
    private func rememberRealPhoto(_ clip:PricoveryClip,resource:String) -> Bool {
        guard let (owner,plan) = saveCorrection(clip,{ $0.recordPhoto(clip,resource:resource) }) else { return false }
        reconcileCorrection(owner,plan:plan,skip:clip.id)
        message = plan.cardAction(clip) == .photo ? "Photo rule saved for matching cards in this source." :
            "Photo saved. In Open Original, label its photo position to teach similar cards."
        return true
    }

    func hideThumbnail(_ clip: PricoveryClip) {
        guard let (owner,plan) = saveCorrection(clip,{ $0.hidePhoto(clip) }) else {
            message = "Could not save this thumbnail correction."
            return
        }
        reconcileCorrection(owner,plan:plan)
        message = plan.cardAction(clip) == .hide ? "Thumbnail rule saved for matching cards in this source." :
            "Thumbnail hidden. Use This is a thumbnail and choose its full video to teach similar cards."
    }

    func changeInterpretation(_ clip: PricoveryClip, photo: Bool) {
        if photo && clip.isImage {
            if !rememberRealPhoto(clip,resource:clip.url) { message = "Could not save this photo confirmation." }
            return
        }
        guard canCorrect(clip,photo:photo) else {
            message = "Review this source to find a playable match."
            return
        }
        if photo {
            guard let target = clip.thumbnail, Self.webURL(target) != nil, clip.gallery == nil else {
                message = "Choose a stand-alone photo or label its position in Open Original."
                return
            }
            var photoClip = PricoveryClip(url:target,title:clip.title,thumbnail:nil,kind:"image",
                originalPage:clip.originalPage,accountSource:clip.accountSource,tags:clip.tags,
                mediaEvidence:true,postLink:clip.postLink,creator:clip.creator,caption:clip.caption,
                evidencePath:"Marked as photo",galleryID:clip.id,siteLabel:clip.siteLabel,cardEvidence:clip.cardEvidence)
            photoClip.replayIdentity = clip.replayIdentity
            let profile = profileID, stamp = generation
            Task { @MainActor in
                let decoded = await loadImage(photoClip)
                guard !Task.isCancelled, profileID == profile, generation == stamp,
                      let slot = clips.firstIndex(where:{ $0.id == clip.id && $0.url == clip.url && $0.accountSource == clip.accountSource }) else { return }
                guard let decoded, !isExcluded(photoClip), rememberRealPhoto(clip,resource:target) else {
                    message = "This cover could not be verified and saved as a photo. Try another example in Open Original."
                    return
                }
                replaceMedia(at:slot,with:photoClip,verifiedImage:decoded)
            }
            return
        }
        if let slot = pending.firstIndex(where:{ $0.id == clip.id }) {
            clips.append(pending.remove(at:slot))
        }
        guard let index = clips.firstIndex(where:{ $0.id == clip.id }) else { return }
        let target = photo ? clip.thumbnail : clip.postLink
        guard let target, Self.webURL(target) != nil else {
            message = "No matching link. Review this source for more examples."
            return
        }
        var copy = PricoveryClip(url:target,title:clip.title,thumbnail:photo ? nil : (clip.isImage ? clip.url : clip.thumbnail),
                                 kind:photo ? "image" : nil,originalPage:clip.sourceURL,accountSource:clip.accountSource,tags:clip.tags)
        copy.linkedVideo = !photo
        copy.galleryID = clip.id
        copy.postLink = clip.postLink
        copy.siteLabel = clip.siteLabel
        copy.creator = clip.creator
        copy.caption = clip.caption
        copy.live = clip.live
        copy.evidencePath = photo ? "Marked as photo" : "Marked as thumbnail → Full post"
        copy.child = clip.child
        if !photo { copy.previewURLs = Array(([clip.url] + (clip.previewURLs ?? [])).prefix(16)) }
        if var children = clip.gallery, children.indices.contains(clip.child ?? 0) {
            var replacement = copy
            replacement.galleryID = nil
            replacement.child = nil
            children[clip.child ?? 0] = replacement
            copy.gallery = children
        }
        replaceMedia(at:index,with:copy)
        if !photo, let post = Self.webURL(target) {
            teachThumbnail(clip,post:post)
            pump()
        }
    }
    private func replaceMedia(at index: Int, with copy: PricoveryClip, verifiedURL: URL? = nil, verifiedPlayer: AVPlayer? = nil, verifiedImage: PricoveryImagePayload? = nil) {
        let clip = clips[index]
        guard clip.id == copy.id else { return }
        if selected == clip.id { stop() }
        rejected.remove(clip.id)
        if failedID == clip.id { failedID = nil }
        if let file = temporaryVideos.removeValue(forKey:clip.id) { try? FileManager.default.removeItem(at:file) }
        players.removeValue(forKey:clip.id)?.pause()
        captureJobs.removeValue(forKey:clip.id)?.cancel()
        firstFrames[clip.id] = nil
        frameOrder.removeAll { $0 == clip.id }
        images[clip.id] = nil
        pinned[clip.id] = verifiedURL
        playbackRoutes[clip.id] = verifiedURL == nil ? nil : "Confirmed snapshot stream"
        clips[index] = copy
        validatedIDs.remove(clip.id)
        if let verifiedPlayer, let item = verifiedPlayer.currentItem {
            decodedItems.add(item)
            players[clip.id] = verifiedPlayer
            validatedIDs.insert(clip.id)
        }
        if let verifiedImage {
            images[clip.id] = verifiedImage
            validatedIDs.insert(clip.id)
        }
        if selected == clip.id { activate(selected) }
    }
    // A site may recycle the same DOM slot while the browser is open. Do
    // not replace the visible item on proximity, list rank or URL host alone.
    private func applyConfirmedLink(_ links: [PricoveryClip], owner: String) {
        guard let id = selected,
              let index = clips.firstIndex(where:{ $0.id == id }) else { return }
        let clip = clips[index]
        guard clip.accountSource == owner, clip.gallery == nil else { return }
        let matches = links.filter { candidate in
            candidate.taught == true && !candidate.isImage && candidate.url != clip.url
                && Self.matchesPreview(clip,with:candidate)
        }
        guard matches.count == 1, var replacement = matches.first, !isExcluded(replacement),
              !(skipLive && replacement.live == true),
              let page = Self.webURL(owner), let link = Self.webURL(replacement.url),
              page.scheme == "https", link.scheme == "https", page.host == link.host, page.port == link.port,
              !clips.contains(where:{ $0.id != id && $0.stableKey == replacement.stableKey }) else { return }
        replacement.galleryID = id
        replacement.accountSource = owner
        if replacement.postLink == nil && replacement.kind != "directVideo" { replacement.postLink = replacement.url }
        replacement.siteLabel = replacement.siteLabel ?? clip.siteLabel
        replacement.creator = replacement.creator ?? clip.creator
        replacement.caption = replacement.caption ?? clip.caption
        if replacement.tags?.isEmpty != false { replacement.tags = clip.tags }
        if replacement.live == nil { replacement.live = clip.live }
        replacement.evidencePath = "Confirmed thumbnail → Full post"
        replaceMedia(at:index,with:replacement)
        seenIDs.insert(replacement.url)
        stableIDs.insert(replacement.stableKey)
        Diagnostics.note("lesson.replaced")
    }
    private var warmCacheKey: String { "pricovery.warm.v1." + profileID.uuidString }
    private func warmCache() -> [String:[PricoveryWarmEntry]] {
        guard let data = prefs.data(forKey:warmCacheKey), let cache = try? JSONDecoder().decode([String:[PricoveryWarmEntry]].self,from:data) else { return [:] }
        return cache
    }
    private func saveWarmCache(_ cache: [String:[PricoveryWarmEntry]]) {
        guard !replaying else { return }
        if let data = try? JSONEncoder().encode(cache) { prefs.set(data,forKey:warmCacheKey) }
    }
    private func clearWarmCache(_ owner: String) {
        var cache = warmCache(); cache[PricoveryBookmarks.fingerprint(owner)] = nil; saveWarmCache(cache)
    }
    fileprivate func teachingTapeStatus(_ observation: PricoveryClip, entry: URL) -> String {
        let owner = browserOwner ?? ownerURL(entry)
        guard let owner, owner.host == entry.host, entryURL(owner) == entry,
              enabledSource(owner.absoluteString) else { return "No enabled matching source" }
        // Never match on title: only a same-source exact resource or canonical post.
        let subject = LearnedMediaIdentity.subject(observation)
        let exact = pages.filter { item in
            guard item.accountSource == owner.absoluteString, item.isImage == observation.isImage else { return false }
            return item.url == observation.url || (subject != nil && LearnedMediaIdentity.subject(item) == subject)
        }
        guard exact.count <= 1 else { return "Ambiguous: multiple Tapes items" }
        guard let match = exact.first else { return "Not in Tapes yet; check after refresh" }
        if match.id == selected && clips.contains(where: { $0.id == match.id }) { return "Current Tapes item" }
        if clips.contains(where: { $0.id == match.id }) { return "Matching item loaded in Tapes" }
        return "Matching item queued; playback not verified"
    }
    fileprivate func invalidateTeachingMetadata(page: URL) {
        let exact = ownerURL(page)
        let owner = exact.flatMap { enabledSource($0.absoluteString) ? $0 : nil } ?? browserOwner
        guard let owner, owner.host == page.host, enabledSource(owner.absoluteString) else { return }
        clearWarmCache(owner.absoluteString)
    }
    private func removeWarmItem(_ clip: PricoveryClip) {
        guard let owner = clip.accountSource else { return }
        let key = PricoveryBookmarks.fingerprint(owner), id = PricoveryBookmarks.fingerprint(clip.stableKey)
        var cache = warmCache()
        guard let entries = cache[key], entries.contains(where:{ $0.identity == id }) else { return }
        cache[key] = entries.filter { $0.identity != id }; saveWarmCache(cache)
    }
    private func warmItem(_ clip: PricoveryClip) {
        guard !clip.isImage, clip.gallery == nil, let raw = clip.accountSource, let owner = Self.webURL(raw),
              activeProfile.sources.contains(where:{ $0.url == raw && $0.isEnabled }),
              library?.recent(key:clip.stableKey,profile:profileID) != true else { return }
        // Persist an authorized same-origin post, or a stable direct link already
        // supplied as the source. Never save a signed CDN stream, media bytes,
        // cookies, title, caption or account/session token.
        let direct = clip.kind == "directVideo" && clip.postLink == nil
        let chosen = clip.postLink ?? (clip.linkedVideo == true || direct ? clip.url : nil)
        guard let chosen, let url = Self.webURL(chosen), url.scheme == "https", url.port == nil,
              url.user == nil, url.password == nil, url.fragment == nil, url.host?.lowercased() == owner.host?.lowercased(),
              !excluded(url), !PricoveryProfilePolicy.playlist(url) else { return }
        let query = URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems ?? []
        let ids = ["id","v","vid","video_id","videoid","clip_id","reel_id"]
        guard query.allSatisfy({ ids.contains($0.name.lowercased()) && ($0.value?.range(of:#"^[A-Za-z0-9._-]{1,140}$"#,options:.regularExpression) != nil) }),
              !direct || (query.isEmpty && url == owner) else { return }
        let cached = PricoveryClip(url:url.absoluteString,title:"",thumbnail:nil,kind:direct ? "directVideo" : nil,
                                  accountSource:raw,mediaEvidence:true,linkedVideo:!direct,postLink:direct ? nil : url.absoluteString)
        let identity = PricoveryBookmarks.fingerprint(clip.stableKey)
        guard PricoveryBookmarks.fingerprint(cached.stableKey) == identity else { return }
        let key = PricoveryBookmarks.fingerprint(raw)
        var cache = warmCache(), entries = cache[key] ?? []
        entries.removeAll { $0.identity == identity }
        entries.append(PricoveryWarmEntry(url:url.absoluteString,identity:identity,direct:direct,saved:Date()))
        cache[key] = Array(entries.suffix(3))
        saveWarmCache(cache)
    }
    private func restoreWarmItems() {
        guard library != nil, enabled else { return }
        let now = Date(), active = activeProfile.sources.filter(\.isEnabled)
        var cache = warmCache(), rows = [PricoveryClip]()
        for source in active {
            guard let owner = Self.webURL(source.url) else { continue }
            let key = PricoveryBookmarks.fingerprint(source.url)
            guard let entries = cache[key] else { continue }
            var keep = [PricoveryWarmEntry]()
            for item in entries.suffix(3) {
                guard now.timeIntervalSince(item.saved) >= 0, now.timeIntervalSince(item.saved) < 7*24*3600,
                      let address = Self.webURL(item.url), address.scheme == "https", address.host?.lowercased() == owner.host?.lowercased(),
                      address.user == nil, address.password == nil, address.port == nil, address.fragment == nil,
                      !excluded(address), !item.direct || address == owner else { continue }
                let clip = PricoveryClip(url:item.url,title:"",thumbnail:nil,kind:item.direct ? "directVideo" : nil,
                    accountSource:source.url,mediaEvidence:true,linkedVideo:!item.direct,postLink:item.direct ? nil : item.url,evidencePath:"Warm source cache")
                guard PricoveryBookmarks.fingerprint(clip.stableKey) == item.identity,
                      library?.recent(key:clip.stableKey,profile:profileID) != true,
                      !PricoveryTeachingIdentity.excludes(clip,source.demonstrationKeys ?? []) else { continue }
                keep.append(item); rows.append(clip)
            }
            cache[key] = keep
        }
        let owners = Set(active.map { PricoveryBookmarks.fingerprint($0.url) })
        cache = cache.filter { owners.contains($0.key) }
        saveWarmCache(cache)
        // Restore metadata immediately; the existing playback pump revalidates
        // the actual stream before publishing it. Never replay a stale CDN URL.
        if !rows.isEmpty { append(rows); Diagnostics.note("warm.restored",rows.count) }
    }
    private func markViewed(_ clip: PricoveryClip) {
        guard !replaying, enabled, activeID == clip.id, observed.insert(clip.id).inserted else { return }
        if let source = clip.accountSource, let url = Self.webURL(source) { restored.remove(url) }
        viewerSiteCounts[siteName(clip),default:0] += 1
        orderOffset += 1
        library?.markViewed(clip,profile:profileID,actual:downloadURL(clip))
        removeWarmItem(clip)
        cachePoster(clip)
    }
    private func registerSite(_ clip: PricoveryClip, delta: Int) {
        let site = siteName(clip)
        let updated = max(-20,min(20,(siteWeights[site] ?? 0) + delta))
        siteWeights[site] = updated
        prefs.set(siteWeights,forKey:prefsPrefix + ".weights")
    }
    // Rotate among sources before advancing deeper into any one list.
    // The ranker has already sorted each source's own candidates.
    private func mixed(_ candidates: [PricoveryClip], held: PricoveryClip? = nil) -> [PricoveryClip] {
        guard candidates.count > 1 else { return candidates }
        let groups = Dictionary(grouping:candidates,by:{ $0.accountSource ?? "" })
        guard groups.count > 1 || !avoided.isEmpty else { return candidates }
        var seen = viewerSiteCounts
        let reserved = clips.firstIndex(where:{ $0.id == selected }).map { Array(clips.dropFirst($0 + 1)) } ?? []
        for clip in reserved { seen[siteName(clip),default:0] += 1 }
        if let held { seen[siteName(held),default:0] += 1 }
        var result: [PricoveryClip] = []
        result.reserveCapacity(candidates.count)
        let tags = activeProfile.learnedTags
        let picked = Set(activeProfile.preferredTags)
        var scores: [String:Double] = [:]
        var hosts: [String:String] = [:]
        for c in candidates {
            let key = c.accountSource ?? c.url
            let site = hosts[key] ?? siteName(c)
            hosts[key] = site
            let topics = ranking.topics(for:c)
            let disliked = !avoided.isDisjoint(with:topics) || avoided.contains(site) || avoided.contains(c.creator ?? "")
            let weight = topics.reduce(0) { $0 + (tags[$1] ?? 0) + (picked.contains($1) ? 5 : 0) }
            let score = Double(siteWeights[site] ?? 0) * 0.035 + Double(max(-10,min(10,weight))) * 0.055
            scores[c.id] = disliked ? 0.12 : min(2.2,max(0.35,1 + score))
        }
        // Preserve the ranker's order for ties. ArraySlice drops its head without moving all remaining clips.
        var pools = groups.mapValues { group in
            group.sorted { (scores[$0.id] ?? 0) > (scores[$1.id] ?? 0) }[...]
        }
        let preceding = orderOffset + reserved.count + (held == nil ? 0 : 1)
        while !pools.isEmpty {
            let variety = (preceding + result.count + 1).isMultiple(of:4)
            var winner: String?
            var best = -Double.infinity
            for (key,list) in pools {
                guard let next = list.first, let host = hosts[next.accountSource ?? next.url] else { continue }
                let count = Double(seen[host,default:0])
                let priority = variety ? -count : (scores[next.id] ?? 1) / (count + 1)
                let score = priority + Double.random(in:0..<0.00001)
                if score > best { winner = key; best = score }
            }
            guard let winner, let item = pools[winner]?.popFirst() else { break }
            if pools[winner]?.isEmpty == true { pools.removeValue(forKey:winner) }
            result.append(item)
            seen[hosts[item.accountSource ?? item.url] ?? siteName(item),default:0] += 1
        }
        return result
    }
    private static var pythonBusy = false
    private static func acquirePython() async -> Bool {
        while pythonBusy {
            do { try await Task.sleep(nanoseconds:40_000_000) } catch { return false }
        }
        guard !Task.isCancelled else { return false }
        pythonBusy = true
        return true
    }
    // One extra direct item can finish while the head waits on Python, WebKit
    // or a slow host. Never start a second extractor or exceed the six-slot window.
    private var alternateTask: Task<Void,Never>?
    private var checkingHead: String?
    private func cancelAlternate() {
        checkingHead = nil
        alternateTask?.cancel()
        alternateTask = nil
    }
    private func startAlternate() {
        guard alternateTask == nil, enabled, !dragLock, scrubbingID == nil,
              !ProcessInfo.processInfo.isLowPowerModeEnabled,
              let head = pending.first, head.id == checkingHead, pending.count > 1 else { return }
        let index = clips.firstIndex(where:{ $0.id == selected }) ?? -1
        guard clips.count - index - 1 + 2 <= PlaybackPolicy.ahead else { return }
        let choices = pending.dropFirst().prefix(PlaybackPolicy.ahead - 1).filter {
            ($0.isImage || $0.kind == "directVideo") && !($0.isImage && head.isImage)
            && !rejected.contains($0.id) && $0.id != selected && imageTasks[$0.id] == nil
        }
        guard let candidate = choices.first(where:{ $0.accountSource != head.accountSource }) ?? choices.first else { return }
        let owner = profileID, token = generation
        alternateTask = Task(priority:.utility) { [weak self] in
            // Preserve a fast head's rank. Avoid launching a decoder on a cache hit.
            do { try await Task.sleep(nanoseconds:220_000_000) } catch { return }
            guard let self, self.enabled, self.generation == token, self.profileID == owner,
                  self.checkingHead == head.id, self.pending.first?.id == head.id,
                  self.pending.contains(where:{ $0 == candidate }), self.selected != candidate.id,
                  !self.dragLock, self.scrubbingID == nil, !Task.isCancelled else { return }
            if candidate.isImage { await self.prepareImage(candidate,active:false) }
            else { _ = await self.prepare(candidate,active:false,directOnly:true) }
            guard !Task.isCancelled, self.enabled, self.generation == token, self.profileID == owner,
                  self.checkingHead == head.id, self.pending.first?.id == head.id,
                  self.selected != candidate.id, let position = self.pending.firstIndex(of:candidate),
                  self.images[candidate.id] != nil || self.players[candidate.id] != nil else { return }
            if self.isExcluded(candidate) {
                self.players.removeValue(forKey:candidate.id)?.pause()
                self.images[candidate.id] = nil
                self.pinned[candidate.id] = nil
                self.pending.remove(at:position)
                self.reportClip(candidate,.excluded)
                return
            }
            guard !self.dragLock, self.scrubbingID == nil, self.selected != head.id else { return }
            self.pending.remove(at:position)
            Diagnostics.note("queue.readyFirst")
            self.admitValidated(candidate)
        }
    }
    private func yieldSlowCandidate(_ id: String) {
        cancelAlternate()
        checkingHead = id
        startAlternate()
        pressureTask?.cancel()
        guard !postponed.contains(id) else { return }
        pressureTask = Task { [weak self] in
            do { try await Task.sleep(nanoseconds:1_800_000_000) } catch { return }
            guard let self, self.enabled, !self.dragLock, self.scrubbingID == nil,
                  self.pending.first?.id == id, self.selected != id, self.pending.count > 1,
                  self.players[id] == nil, self.images[id] == nil, !self.postponed.contains(id) else { return }
            self.postponed.insert(id)
            self.cancelAlternate()
            self.preloadTask?.cancel()
            self.preloadTask = nil
            let slow = self.pending.removeFirst()
            self.pending.insert(slow,at:min(3,self.pending.count))
            Diagnostics.note("queue.deferred")
            self.pump()
        }
    }


    private func report(_ owner: URL, _ event: FeedEvent, _ count: Int = 1) {
        let key = owner.absoluteString
        if activity[key] == nil { nextNumber += 1 }
        var state = activity[key] ?? SourceActivity(number:nextNumber)
        state.record(event,count)
        if let phase = refillPhase(for:event) {
            state.recordRefillPhase(phase)
            state.refillWindow = refillWindows()[key,default:FeedRefillWindow()]
        }
        activity[key] = state
        showScanToast(owner,state)
        // Only a session-local number, fixed event type and integer count
        // leave this model. Never put the account, URL or DOM path in logs.
        Diagnostics.note("source.\(state.number).\(event.rawValue)",count)
    }
    private func refillPhase(for event: FeedEvent) -> FeedRefillPhase? {
        switch event {
        case .noMatch: return .noPlayable
        case .noSafeAdvance: return .noSafeAdvance
        case .stalled: return .stalled
        case .exhausted,.extractorEnd: return .exhausted
        case .prompt: return .gate
        case .duplicateBatch: return .duplicate
        case .navigationFailed: return .navigationFailed
        case .readFailed,.extractorError: return .readFailed
        case .disabled: return .disabled
        case .capacity: return .capacity
        default: return nil
        }
    }
    private func showScanToast(_ owner: URL, _ state: SourceActivity) {
        guard PricoveryDebugToastPreference.enabled(), activeProfile.sources.contains(where:{ $0.url == owner.absoluteString }) else { return }
        let taught = activeProfile.sources.first(where:{ $0.url == owner.absoluteString })?.taughtFeed == true
        let mode = replaying ? "Replay" : !automatic ? "Automatic off" : taught ? "Taught" : "Standard"
        let direction = SitePrivacy.rules(entryURL(owner),profileID).continuation?.direction.title ?? "Automatic"
        let steps = state.counts[.scroll,default:0] + state.counts[.nextControl,default:0] + state.counts[.horizontalMove,default:0] + state.counts[.nextPage,default:0]
        let current = state.lastAction == .nextControl ? "Next video" : state.lastAction == .horizontalMove ? "Horizontal move" : state.lastAction == .scroll ? "Scroll" : state.lastAction == .nextPage ? "Next page" : direction
        let inventory = state.refillWindow ?? FeedRefillWindow()
        let phase = state.refillPhase?.text ?? "Waiting for refill decision"
        scanToast = "Source \(state.number) · \(mode) · attempt \(state.refillAttempts)\n\(phase)\nPlayable \(inventory.playable) / threshold \(FeedRefillWindow.threshold) · Pending \(inventory.awaitingValidation) · Omitted \(inventory.omitted)\n\(current) · step \(steps)/\(state.counts[.advanceAttempt,default:0])\nScanned \(state.counts[.observedMedia,default:0]) · Queued \(state.counts[.queued,default:0]) · Validated \(state.counts[.validated,default:0]) · Published \(state.counts[.playable,default:0])\nExamples \(state.counts[.demonstrationSkipped,default:0]) · Paired posters \(state.counts[.pairedPosterSkipped,default:0]) · Repeats \(state.counts[.seenBefore,default:0])\n\(state.status)"
        scanToastTask?.cancel()
        scanToastTask = Task { [weak self] in
            do { try await Task.sleep(nanoseconds:5_000_000_000) } catch { return }
            self?.scanToast = nil
        }
    }
    private func refillDecision(_ owner: URL, _ phase: FeedRefillPhase, _ window: FeedRefillWindow, attempt: Bool = false) {
        let key = owner.absoluteString
        if activity[key] == nil { nextNumber += 1 }
        var state = activity[key] ?? SourceActivity(number:nextNumber)
        guard attempt || state.refillPhase != phase || state.refillWindow != window else { return }
        if attempt { state.refillAttempts += 1 }
        state.recordRefillPhase(phase,attempt:attempt)
        state.refillWindow = window
        activity[key] = state
        showScanToast(owner,state)
        Diagnostics.note("source.\(state.number).refill.\(phase.rawValue)",window.playable)
    }
    private func reportClip(_ clip: PricoveryClip, _ event: FeedEvent) {
        if let value = clip.accountSource, let owner = Self.webURL(value) { report(owner,event) }
    }
    private func newScanner(_ url: URL, reusing cursor: PortraitScanner? = nil) -> PortraitScanner {
        let scanner = cursor ?? PortraitScanner()
        scanner.passive = true
        let learned = activeProfile.sources.first(where:{ $0.url == url.absoluteString })
        scanner.demonstrationKeys = learned?.demonstrationKeys ?? []
        scanner.learnedMedia = SitePrivacy.rules(entryURL(url),profileID).continuation
        scanner.taughtReplay = learned?.taughtFeed == true || scanner.learnedMedia?.explicitThumbnailPair == true
        let account = profileID, token = generation
        scanner.observe = { [weak self, weak scanner] event,value in
            guard let self, let scanner, !Task.isCancelled, self.profileID == account, self.enabledSource(url.absoluteString),
                  self.generation == token || self.cursors[url] === scanner else { return }
            self.report(url,event,value)
        }
        scanner.onDirect = { [weak self, weak scanner] rows in
            guard let self, let scanner, !Task.isCancelled, self.enabled, self.profileID == account,
                  self.generation == token || self.cursors[url] === scanner,
                  self.enabledSource(url.absoluteString) else { return }
            self.append(rows.map { row in
                var item = row
                item.accountSource = url.absoluteString
                return item
            })
        }
        return scanner
    }
    func retryListing(_ owner: URL) {
        guard activeProfile.sources.contains(where:{ $0.url == owner.absoluteString && $0.isEnabled }) else { return }
        if !automatic { report(owner,.disabled); return }
        // Keep the current clip, the other sources and recent history intact.
        cancelRefill(owner)
        refillMisses[owner] = 0
        probedListings.remove(owner)
        if activeProfile.sources.first(where:{ $0.url == owner.absoluteString })?.taughtFeed != true || PricoveryProfilePolicy.playlist(entryURL(owner)) { armExtractor(owner) }
        if let scanner = cursors[owner], scanner.canAdvance {
            cursorOrder.removeAll { $0 == owner }
            cursorOrder.insert(owner,at:0)
            _ = autoRefresh.offer(owner,anchor:"retry:" + UUID().uuidString,owners:[owner])
        } else {
            restarts.removeAll { $0 == owner }
            restarts.insert(owner,at:0)
        }
        report(owner,.retry)
        pump()
    }

    // Each cursor owns one live DOM, never the active AVPlayer. Stop once a
    // site dries up or a profile changes. No website is rendered in the pager.
    private var cursors: [URL:PortraitScanner] = [:]
    private var shadowSlot = PricoveryShadowSlot()
    private var shadowFollow: Task<Void,Never>?
    private var shadowCheckpoints: [URL:PortraitScanner.Checkpoint] = [:]
    private var focusedCheckpoints: [URL:(id:String, position:PortraitScanner.Checkpoint)] = [:]
    private var directTapeProofs: [String:URL] = [:]
    private var shadowRequiredTapes = Set<String>()
    private var cursorOrder: [URL] = []
    @Published private(set) var refilling = false
    private var refills: [URL:(id:UUID, task:Task<Void,Never>, request:FeedRefillRounds.Request?)] = [:] {
        didSet {
            if refilling != !refills.isEmpty { refilling = !refills.isEmpty }
        }
    }
    private func cancelRefill(_ owner: URL) {
        autoRefresh.consume(owner)
        freshRefillAttempt[owner.absoluteString] = nil
        if let job = refills.removeValue(forKey:owner) {
            job.task.cancel()
            refillDecision(owner,.cancelled,refillWindows()[owner.absoluteString,default:FeedRefillWindow()])
        }
    }
    private func cancelRefills(resumeRounds: Bool = false) {
        let interrupted = refills
        refills.removeAll()
        for (owner, job) in interrupted {
            job.task.cancel()
            if resumeRounds, enabledSource(owner.absoluteString), let request = job.request {
                autoRefresh.resume(request)
            }
            if freshRefillAttempt[owner.absoluteString] == job.id { freshRefillAttempt[owner.absoluteString] = nil }
            refillDecision(owner,.cancelled,refillWindows()[owner.absoluteString,default:FeedRefillWindow()])
        }
    }
    private var restarts: [URL] = []
    private var refillMisses: [URL:Int] = [:]
    // Source-local last selected identity, not a global index in the mixed feed.
    private var sourcePositions: [String:String] = [:]
    private var validatedIDs = Set<String>()
    // One background refresh round per low-water source position, coalesced
    // through the existing per-source refill owner. No reset of active playback.
    private var autoRefresh = FeedRefillRounds()
    // Source-local queue identities already present when a fresh round starts.
    private var freshRefillAttempt: [String:UUID] = [:]
    private var queuedRefillAttempt: [String:UUID] = [:]
    // Injectable page loader for deterministic local WebKit acceptance; production uses URLRequest.
    private var sourcePageLoader: (@MainActor (WKWebView,URL)->Void)?
    private var pinned: [String:URL] = [:]
    private var playbackRoutes: [String:String] = [:]
    func routeSummary(_ clip: PricoveryClip) -> String {
        let signal = clip.evidencePath ?? (clip.linkedVideo == true ? "Full post link" : clip.taught == true ? "Taught selector" : "Page candidate")
        if let route = playbackRoutes[clip.id] { return signal + " → " + route }
        if images[clip.id] != nil { return signal + " → Image decoder" }
        return signal
    }
    private var mute = UserDefaults.standard.object(forKey:"pricovery.muted") as? Bool ?? true
    private var audioActive = false
    fileprivate var automatic: Bool { !replaying && (prefs.object(forKey:"pricovery.continuous") as? Bool ?? true) }
    private var autoplay: Bool { prefs.object(forKey:"pricovery.autoplay") as? Bool ?? true }
    private var photoAdvanceTask: Task<Void,Never>?
    private var photoAdvanceToken = UUID()
    private var photoAdvanceHeld = false
    private var photoAdvanceEnabled: Bool { autoplay && prefs.bool(forKey:"pricovery.advance") }
    private func armPhotoAdvance() {
        photoAdvanceTask?.cancel()
        photoAdvanceTask = nil
        let stamp = UUID()
        photoAdvanceToken = stamp
        guard photoAdvanceEnabled, enabled, !replaying, !exploreBrowsing, !dragLock, !photoAdvanceHeld,
              let id = activeID, id == selected, pausedID != id, failedID != id,
              let clip = pages.first(where:{ $0.id == id }), clip.isImage, images[id] != nil else { return }
        let receipt = tapeSelection(clip)
        photoAdvanceTask = Task { @MainActor [weak self] in
            defer { if self?.photoAdvanceToken == stamp { self?.photoAdvanceTask = nil } }
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds:4_000_000_000) } catch { return }
                guard let self, !Task.isCancelled, self.photoAdvanceEnabled, self.enabled, !self.replaying,
                      !self.exploreBrowsing, !self.dragLock, !self.photoAdvanceHeld, self.activeID == id,
                      self.pausedID != id, self.failedID != id, self.ownsTapeSelection(receipt),
                      self.images[id] != nil else { return }
                if let index = self.pages.firstIndex(where:{ $0.id == id }),
                   let next = self.pages.dropFirst(index + 1).first(where:{ !self.rejected.contains($0.id) }) {
                    self.jump(next.id)
                    return
                }
                // A short queue may still be refilling; never jump backwards.
            }
        }
    }
    func holdPhotoAdvance(_ value: Bool) {
        guard photoAdvanceHeld != value else { return }
        photoAdvanceHeld = value
        armPhotoAdvance()
    }
    func togglePhotoAdvance(_ clip: PricoveryClip) {
        guard photoAdvanceEnabled, enabled, selected == clip.id, activeID == clip.id, clip.isImage, images[clip.id] != nil else { return }
        pausedID = pausedID == clip.id ? nil : clip.id
        armPhotoAdvance()
    }
    private var playbackQuality: String {
        let saved = prefs.string(forKey:"pricovery.quality") ?? "auto"
        return saved == "auto" && ProcessInfo.processInfo.isLowPowerModeEnabled ? "saver" : saved
    }
    private var filtersKey: String { "pricovery.excluded.v1." + profileID.uuidString }
    struct Exclusion: Identifiable, Codable, Equatable {
        let domain: String
        let key: String?
        var source: String? = nil
        var id: String { domain + "|" + (key ?? "*") + (source.map { "|" + $0 } ?? "") }
        var isDirectory: Bool { key?.hasPrefix("directory.v1.") == true }
        var scopeLabel: String {
            guard let key else { return "Entire host" }
            if isDirectory { return "Website path · " + String(key.suffix(7)) }
            return (source == nil ? "Single item · " : "Single item in this source · ") + String(key.prefix(6))
        }
    }
    struct DirectoryRule: Identifiable {
        let owner: UUID
        let label: String
        let exclusion: Exclusion
        var id: String { exclusion.id }
    }
    // A user-confirmed directory is bounded by slashes. Never store its raw
    // path, query or fragment. Old item and host keys retain their encoding.
    private func directoryKeys(for url: URL) -> [DirectoryRule] {
        guard let host = url.host?.lowercased(), let scheme = url.scheme?.lowercased(),
              let path = URLComponents(url:url,resolvingAgainstBaseURL:false)?.percentEncodedPath,
              !path.contains("//"), path.hasPrefix("/") else { return [] }
        let parent = path.split(separator:"/",omittingEmptySubsequences:false).dropFirst().dropLast()
        let origin = scheme + "://" + host + (url.port.map { ":" + String($0) } ?? "")
        var route = "/"
        var choices: [DirectoryRule] = []
        for segment in parent.prefix(5) {
            guard !segment.isEmpty, segment.count <= 64, segment != ".", segment != ".." else { break }
            route += String(segment) + "/"
            let key = "directory.v1." + PricoveryBookmarks.fingerprint(origin + route)
            choices.append(DirectoryRule(owner:profileID,label:origin + route,exclusion:Exclusion(domain:host,key:key)))
        }
        return choices
    }
    func directoryRule(_ clip: PricoveryClip) -> DirectoryRule? {
        guard let url = Self.webURL(clip.postLink ?? clip.url) else { return nil }
        return directoryKeys(for:url).last
    }
    func blockDirectory(_ option: DirectoryRule) {
        guard option.owner == profileID, option.exclusion.isDirectory else { return }
        applyExclusion(option.exclusion)
    }
    @Published private(set) var exclusions: [Exclusion] = []
    func isPlayableInFeed(_ clip: PricoveryClip) -> Bool {
        validatedIDs.contains(clip.id) && !rejected.contains(clip.id) && failedID != clip.id
    }
    var foundMedia: [PricoveryClip] {
        let index = clips.firstIndex { $0.id == selected } ?? 0
        return Array(clips.dropFirst(index)) + pending
    }
    func moveSources(_ indices: IndexSet, to target: Int) {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[i].sources.move(fromOffsets:indices, toOffset:target)
        saveProfiles()
        Diagnostics.note("source.order")
    }
    func downloadURL(_ clip: PricoveryClip) -> URL? {
        if let source = players[clip.id]?.currentItem?.asset as? AVURLAsset,
           let actual = Self.webURL(source.url.absoluteString) { return actual }
        if let saved = pinned[clip.id] { return saved }
        return clip.isImage || clip.kind == "directVideo" ? Self.webURL(clip.url) : nil
    }
    func authorizedDownloadURL(_ clip: PricoveryClip) async -> URL? {
        guard selected == clip.id, let url = downloadURL(clip),
              url.user == nil, url.password == nil else { return nil }
        if clip.isImage {
            guard images[clip.id] != nil else { return nil }
        } else {
            // Do not extract protected bytes or bypass asset authorization.
            guard let asset = players[clip.id]?.currentItem?.asset,
                  let protected = try? await asset.load(.hasProtectedContent), !protected,
                  selected == clip.id, downloadURL(clip) == url else { return nil }
        }
        return url
    }
    private func identifier(_ url: URL) -> String {
        var c = URLComponents(url:url, resolvingAgainstBaseURL:false)
        c?.fragment = nil
        let keys = ["sig","signature","expires","expire","token","policy","key-pair-id"]
        let items = c?.queryItems?.filter { !keys.contains($0.name.lowercased()) }
        c?.queryItems = items?.isEmpty == true ? nil : items
        let bytes = Data((c?.string ?? url.absoluteString).utf8)
        return Data(SHA256.hash(data:bytes)).base64EncodedString()
    }
    private func loadExclusions() {
        exclusions = prefs.data(forKey:filtersKey).flatMap { try? JSONDecoder().decode([Exclusion].self, from:$0) } ?? []
    }
    private func persistExclusions(_ value: [Exclusion]) -> Bool {
        guard let bytes = try? JSONEncoder().encode(value) else { return false }
        prefs.set(bytes,forKey:filtersKey)
        return prefs.data(forKey:filtersKey) == bytes
    }
    func excluded(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased(), !exclusions.isEmpty else { return false }
        let rules = self.exclusions.filter { $0.domain == host && $0.source == nil }
        guard !rules.isEmpty else { return false }
        if rules.contains(where:{ $0.key == nil }) { return true }
        let itemKey = identifier(url)
        if rules.contains(where:{ $0.key == itemKey }) { return true }
        guard rules.contains(where:{ $0.isDirectory }) else { return false }
        return directoryKeys(for:url).contains { rules.contains($0.exclusion) }
    }
    private func itemExclusion(_ clip: PricoveryClip) -> Exclusion? {
        guard let url = Self.webURL(clip.stableKey), let host = url.host?.lowercased() else { return nil }
        return Exclusion(domain:host,key:identifier(url),source:clip.accountSource.map(PricoveryBookmarks.fingerprint))
    }
    private func isExcluded(_ clip: PricoveryClip) -> Bool {
        guard !exclusions.isEmpty else { return false }
        if let item = itemExclusion(clip), exclusions.contains(item) { return true }
        let stable = clip.stableKey
        if let resource = Self.webURL(clip.url), excluded(resource) { return true }
        if stable != clip.url, let post = Self.webURL(stable), excluded(post) { return true }
        if let actual = downloadURL(clip), actual.absoluteString != clip.url, excluded(actual) { return true }
        return false
    }
    func unblock(_ item: Exclusion) {
        let remaining = exclusions.filter { $0.id != item.id }
        guard remaining.count != exclusions.count, persistExclusions(remaining) else { return }
        if let index = profiles.firstIndex(where:{ $0.id == profileID }) {
            var updated = profiles
            let matched = updated[index].feedback?.filter { $0.value.exclusion == item.id } ?? [:]
            for (key,receipt) in matched {
                Self.removeContribution(receipt,from:&updated[index].learnedTags)
                updated[index].feedback?[key] = nil
            }
            if !matched.isEmpty {
                guard persistProfiles(updated) else {
                    _ = persistExclusions(exclusions)
                    message = "Could not undo this feedback."
                    return
                }
                profiles = updated
                for clip in pages where matched[PricoveryBookmarks.fingerprint(clip.stableKey)] != nil {
                    reactions[clip.id] = nil
                }
                rankPending()
            }
        }
        exclusions = remaining
    }
    func block(_ clip: PricoveryClip, domain: Bool) {
        // An item exclusion follows the stable post, even when the CDN rotates its stream URL.
        if domain {
            guard let url = downloadURL(clip) ?? Self.webURL(clip.url), let host = url.host?.lowercased() else { return }
            applyExclusion(Exclusion(domain:host,key:nil))
        } else if let item = itemExclusion(clip) {
            applyExclusion(item)
        }
    }
    private func applyExclusion(_ rule: Exclusion) {
        if !exclusions.contains(rule) {
            let updated = exclusions + [rule]
            guard persistExclusions(updated) else { message = "Could not save this exclusion."; return }
            exclusions = updated
        }
        let before = clips.firstIndex { $0.id == selected } ?? 0
        let remove = Set(pages.filter { isExcluded($0) }.map(\.id))
        let next = pages.dropFirst(before).first { !remove.contains($0.id) }?.id
        if !remove.isEmpty {
            cancelAlternate()
            pressureTask?.cancel()
            preloadTask?.cancel()
            preloadTask = nil
            validating = false
        }
        if let selected, remove.contains(selected) {
            stop()
            self.selected = next
        }
        pending.removeAll { remove.contains($0.id) }
        clips.removeAll { remove.contains($0.id) }
        for id in remove {
            players.removeValue(forKey:id)?.pause()
            images[id] = nil
            pinned[id] = nil
            seenIDs.remove(id)
            imageTasks.removeValue(forKey:id)?.cancel()
            playbackRoutes[id] = nil
            rejected.remove(id)
        }
        if self.selected == nil { self.selected = clips.last?.id }
        if enabled { activate(self.selected); pump() }
        Diagnostics.note("media.excluded",remove.count)
    }
    func setMuted(_ value: Bool) {
        mute = value
        prefs.set(value,forKey:"pricovery.muted")
        for (key, player) in players {
            player.isMuted = value
            if !value && key == activeID && pausedID != key && (player.rate > 0 || player.timeControlStatus == .playing) { enableAudio(player) }
        }
        if value { releaseAudio() }
    }
    private func enableAudio(_ player: AVPlayer) {
        player.isMuted = mute
        guard !mute else { return }
        player.volume = 1
        guard !audioActive else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            // Tapes is usable without audio; ambient honours the device silent switch.
            try session.setCategory(.ambient,mode:.default)
            try session.setActive(true)
            audioActive = true
        } catch { Diagnostics.note("audio.error",(error as NSError).code) }
    }
    private func releaseAudio() {
        if audioActive {
            try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation)
            audioActive = false
        }
    }
    private func endCursors() {
        shadowFollow?.cancel()
        shadowFollow = nil
        shadowCheckpoints.removeAll()
        focusedCheckpoints.removeAll()
        cancelRefills()
        for cursor in cursors.values { cursor.close() }
        cursors.removeAll()
        cursorOrder.removeAll()
        restored.removeAll(); queuedRestores.removeAll()
        restarts.removeAll()
        autoRefresh.clear()
        freshRefillAttempt.removeAll()
        queuedRefillAttempt.removeAll()
        refillMisses.removeAll()
        pageOffsets.removeAll()
        probedListings.removeAll()
        extractorTurn.removeAll()
        lastPlaylist.removeAll()
        extractorMisses.removeAll()
        playlistPages.removeAll()
        activeCollection.removeAll()
        visitedPlaylists.removeAll()
    }
    private func acquireShadow(_ owner: URL, profile: UUID, token: UUID, explicit: Bool = false,
                               needed: @MainActor () -> Bool = { true }) async -> PricoveryShadowSlot.Lease? {
        let request = shadowSlot.enqueue(explicit:explicit)
        defer { shadowSlot.abandon(request) }
        while !Task.isCancelled, profileID == profile, generation == token, enabledSource(owner.absoluteString), needed() {
            if let lease = shadowSlot.claim(request,browserBorrowed:originalWebsiteWeb != nil || interestWebsiteWeb != nil) {
                for other in Array(cursors.keys) where other != owner {
                    parkShadow(other)
                    if !restored.contains(other) && !usesDirectSource(other) { queuedRestores.insert(other) }
                }
                return lease
            }
            do { try await Task.sleep(nanoseconds:50_000_000) } catch { return nil }
        }
        return nil
    }

    func suspendShadow() {
        shadowFollow?.cancel()
        shadowFollow = nil
        guard shadowSlot.isIdle, originalWebsiteWeb == nil, interestWebsiteWeb == nil else { return }
        for owner in Array(cursors.keys) { parkShadow(owner) }
    }

    private func releaseShadow(_ lease: PricoveryShadowSlot.Lease) {
        guard shadowSlot.release(lease) else { return }
        let selectedIsDirect = !exploreBrowsing && selected.flatMap { directTapeProofs[$0] } != nil
        if (!enabled || selectedIsDirect), originalWebsiteWeb == nil, interestWebsiteWeb == nil {
            for owner in Array(cursors.keys) { parkShadow(owner) }
        }
    }

    private func parkShadow(_ owner: URL) {
        guard let cursor = cursors.removeValue(forKey:owner) else { return }
        if let position = cursor.checkpoint { shadowCheckpoints[owner] = position }
        cursor.close()
        cursorOrder.removeAll { $0 == owner }
    }

    private func retainCursor(_ scanner: PortraitScanner, for url: URL) {
        guard !replaying, scanner.canAdvance || scanner.livePage(profile:profileID) != nil else { scanner.close(); return }
        for other in Array(cursors.keys) where other != url { parkShadow(other) }
        if let old = cursors[url], old !== scanner { old.close() }
        cursors[url] = scanner
        cursorOrder.removeAll { $0 == url }
        cursorOrder.append(url)
    }

    private func directIdentity(_ clip: PricoveryClip, owner: URL) -> URL? {
        if let post = PricoveryProfilePolicy.youtubePlaybackPost(clip.url,attributedPost:clip.postLink) { return post }
        if clip.evidencePath == "yt-dlp listing", let post = Self.webURL(clip.postLink ?? clip.url)
            .flatMap(PricoveryProfilePolicy.threadsPost) { return post }
        if Self.webURL(clip.url) == owner, owner.query == nil,
           ["mp4","m4v","mov","m3u8","jpg","jpeg","png","gif","webp"].contains(owner.pathExtension.lowercased()) { return owner }
        guard ["yt-dlp listing","Gallery extraction"].contains(clip.evidencePath ?? ""),
              let post = FeedPairPolicy.post(clip,entry:entryURL(owner)),
              PricoveryTeachingIdentity.post(post) != nil, post.fragment == nil else { return nil }
        return post
    }

    func sourceRouteLabel(_ owner: URL) -> String {
        if usesDirectSource(owner) { return "Direct URLs verified" }
        return cursors[owner] == nil ? "Shadow on demand" : "Live shadow available"
    }

    private func usesDirectSource(_ owner: URL) -> Bool {
        let loaded = clips.filter { $0.accountSource == owner.absoluteString }
        return !loaded.isEmpty && loaded.allSatisfy { directTapeProofs[$0.id] != nil } &&
            pending.filter { $0.accountSource == owner.absoluteString }
                .allSatisfy { !shadowRequiredTapes.contains($0.id) && directIdentity($0,owner:owner) != nil }
    }

    private func recordDirectProof(_ clip: PricoveryClip, verified: Bool) {
        guard !replaying, let owner = clip.accountSource.flatMap(Self.webURL) else { return }
        if verified, let post = directIdentity(clip,owner:owner) {
            directTapeProofs[clip.id] = post
            shadowRequiredTapes.remove(clip.id)
            if selected == clip.id, shadowSlot.isIdle, originalWebsiteWeb == nil, interestWebsiteWeb == nil {
                shadowFollow?.cancel()
                parkShadow(owner)
            }
        }
        else {
            directTapeProofs[clip.id] = nil
            if !verified { shadowRequiredTapes.insert(clip.id) }
        }
        if directTapeProofs.count + shadowRequiredTapes.count > 512 {
            let present = Set(pages.map(\.id))
            directTapeProofs = directTapeProofs.filter { present.contains($0.key) }
            shadowRequiredTapes.formIntersection(present)
        }
    }

    private func scanListing(_ url: URL, profile: UUID, signedIn: Bool, token: UUID, onGate: () -> Void) async -> [PricoveryClip] {
        guard enabledSource(url.absoluteString), let lease = await acquireShadow(url,profile:profile,token:token) else { return [] }
        defer { releaseShadow(lease) }
        let entry = entryURL(url)
        let authorized = signedIn && entry.host?.lowercased() == url.host?.lowercased()
        if !automatic {
            report(url,.disabled)
            return await PortraitScanner.collect(entry, profile:profile,signedIn:authorized,passive:true,onGate:onGate)
        }
        parkShadow(url)
        let scanner = newScanner(url)
        scanner.seed((clips + pending).filter { $0.accountSource == url.absoluteString })
        report(url,authorized ? .sessionScan : .publicScan)
        var gated = false
        let measured = ProcessInfo.processInfo.systemUptime
        if discoveryStarted[url.absoluteString] == nil { discoveryStarted[url.absoluteString] = measured }
        let first = await scanner.begin(entry,profile:profile,signedIn:authorized,onGate:{ gated = true; onGate() },load:sourcePageLoader ?? { web,url in web.load(URLRequest(url:url,timeoutInterval:8)) })
        guard generation == token, profileID == profile, !Task.isCancelled else { scanner.close(); return [] }
        var result = first
        if !gated, let saved = shadowCheckpoints[url] { await scanner.restore(saved,profile:profile) }
        if !gated, scanner.canAdvance, result.count < FeedRefillWindow.initialGoal {
            // Publish the first result before asking the same page to advance.
            append(first.map { row in
                var item = row
                item.accountSource = url.absoluteString
                return item
            })
            scanner.onFresh = { [weak self] rows in
                guard let self, self.profileID == profile, self.generation == token, self.enabledSource(url.absoluteString) else { return }
                self.acceptFeedResults(rows,owner:url,fixThumbnail:nil)
            }
            let remaining = await scanner.more(profile:profile,goal:FeedRefillWindow.initialGoal - first.count,maxPasses:4,onGate:{ gated = true; onGate() })
            result += remaining
            scanner.onFresh = nil
        }
        guard generation == token, profileID == profile, !Task.isCancelled else { scanner.close(); return [] }
        Diagnostics.note("discovery.initial.ms",Int((ProcessInfo.processInfo.systemUptime - measured) * 1000))
        Diagnostics.note("discovery.initial.candidates",result.count)
        if !gated {
            if activeProfile.sources.first(where:{ $0.url == url.absoluteString })?.taughtFeed != true || PricoveryProfilePolicy.playlist(entry) { armExtractor(url) }
        } else { resetListings(url) }
        if !result.isEmpty || scanner.canAdvance { retainCursor(scanner,for:url) } else { scanner.close() }
        return result
    }
    // The existing refresh task group owns the three source slots. For a newly
    // taught source, use its slot to replay movement immediately rather than
    // returning an all-demonstration first page and waiting for the group drain.
    // Register the work in the existing refill cancellation owner; no new scheduler.
    private func startTaughtArrival(_ owner: URL, profile: UUID, token: UUID,
                                    load: @escaping @MainActor (WKWebView,URL) -> Void = { web,url in web.load(URLRequest(url:url,timeoutInterval:8)) }) async -> Bool {
        let origin = owner.absoluteString, stamp = UUID()
        guard profileID == profile, generation == token, enabledSource(origin), refills[owner] == nil else { return false }
        guard enabled else {
            if !restarts.contains(owner) { restarts.append(owner) }
            return false
        }
        var received = false
        let job = Task { @MainActor [weak self] in
            guard let self else { return }
            received=await self.runTaughtArrival(owner,profile:profile,token:token,stamp:stamp,initial:true,load:load)
        }
        refills[owner] = (stamp,job,nil)
        await withTaskCancellationHandler(operation:{ await job.value },onCancel:{ job.cancel() })
        if refills[owner]?.id == stamp {
            refills[owner] = nil
            if generation == token, profileID == profile { refillListings() }
        }
        return received
    }
    private func runTaughtArrival(_ owner:URL,profile:UUID,token:UUID,stamp:UUID,initial:Bool = false,
                                  load:@escaping @MainActor (WKWebView,URL)->Void = { web,url in web.load(URLRequest(url:url,timeoutInterval:8)) }) async -> Bool {
        let origin=owner.absoluteString,entry=entryURL(owner)
        var received=false
        @MainActor func valid() -> Bool {
            !Task.isCancelled && self.enabled && self.generation == token && self.profileID == profile &&
                self.refills[owner]?.id == stamp && self.enabledSource(origin) && self.entryURL(owner) == entry
        }
        guard valid(), let lease = await acquireShadow(owner,profile:profile,token:token) else { return false }
        defer { releaseShadow(lease) }
        guard valid() else { return false }
        parkShadow(owner)
        if initial { discoveryStarted[origin] = ProcessInfo.processInfo.systemUptime }
        let scanner = self.newScanner(owner)
        scanner.seed((self.clips + self.pending).filter { $0.accountSource == origin })
        let authorized = self.isSessionEnabled(origin) && entry.host?.lowercased() == owner.host?.lowercased()
        let startCount = self.activity[origin]?.counts[.queued] ?? 0
        let existing = self.pending.filter { $0.accountSource == origin }.count
        let target = exploreBrowsing ? FeedRefillWindow.exploreBatch : initial ? FeedRefillWindow.initialGoal : FeedRefillWindow.refillBatch
        let goal = max(1,target - existing)
        var published = Set<String>(), gated = false
        @MainActor func publish(_ rows: [PricoveryClip]) {
            guard valid(), !gated else { return }
            let excluded = self.activeProfile.sources.first(where:{ $0.url == origin })?.demonstrationKeys ?? []
            let fresh = rows.filter { !PricoveryTeachingIdentity.excludes($0,excluded) && published.insert($0.id + "|" + $0.stableKey).inserted }
            guard !fresh.isEmpty else { return }
            self.acceptFeedResults(fresh,owner:owner,fixThumbnail:nil,refillAttempt:stamp)
            received = (self.activity[origin]?.counts[.queued] ?? 0) > startCount
        }
        @MainActor func admitted() -> Int { max(0,(self.activity[origin]?.counts[.queued] ?? 0) - startCount) }
        let originalDirect = scanner.onDirect
        scanner.onDirect = { rows in publish(rows) }
        scanner.onFresh = { rows in publish(rows) }
        defer {
            scanner.onDirect = originalDirect
            scanner.onFresh = nil
            if self.cursors[owner] !== scanner { scanner.close() }
        }
        self.report(owner,authorized ? .sessionScan : .publicScan)
        let first = await scanner.begin(entry,profile:profile,signedIn:authorized,onGate:{ gated = true },load:sourcePageLoader ?? load)
        guard valid() else { return false }
        publish(first)
        if !gated, let saved = shadowCheckpoints[owner] { await scanner.restore(saved,profile:profile) }
        // Publish each source's results before the remaining sources finish.
        for _ in 0..<2 {
            guard valid(), !gated, scanner.canAdvance, admitted() < goal else { break }
            let limit = exploreBrowsing ? FeedRefillWindow.exploreBatch : 4
            let next = await scanner.more(profile:profile,goal:goal-admitted(),maxPasses:8,batchLimit:limit,onGate:{ gated = true })
            guard valid() else { return false }
            publish(next)
        }
        guard valid() else { return false }
        if gated {
            self.freshRefillAttempt[origin] = nil
            self.review(owner); self.resetListings(owner); self.report(owner,.prompt)
        } else {
            if admitted() > 0 { self.report(owner,.continued,admitted()) }
            // A fresh pass with no additions must not discard a deeper live cursor.
            if scanner.canAdvance, self.automatic, admitted()>0 || self.cursors[owner]?.canAdvance != true { self.retainCursor(scanner,for:owner) }
            else if admitted() == 0 && self.cursors[owner]?.canAdvance != true { self.review(owner) }
            if PricoveryProfilePolicy.playlist(entry) { self.armExtractor(owner) }
        }
        return received
    }
    // A site may wait for DOM mutations for several seconds. It gets its own
    // cancellable task. A playlist page must never run inside the player pump.
    private func playableCandidate(_ clip:PricoveryClip) -> Bool {
        let poster=clip.isImage && (clip.linkedVideo==true || (clip.postLink != nil && clip.mediaEvidence != true))
        return !poster && !rejected.contains(clip.id) && !observed.contains(clip.id) && failedID != clip.id
    }
    private func refillWindows() -> [String:FeedRefillWindow] {
        let groups=Dictionary(grouping:pages,by:{ $0.accountSource ?? "" })
        var result=[String:FeedRefillWindow]()
        for (owner,rows) in groups {
            let anchor=sourcePositions[owner] ?? (rows.contains(where:{ $0.id==selected }) ? selected : nil)
            let position=rows.firstIndex(where:{ $0.id==anchor }) ?? -1
            for clip in rows.dropFirst(position+1) {
                let eligible=playableCandidate(clip)
                let ready=eligible && (validatedIDs.contains(clip.id) || (clip.isImage ? images[clip.id] != nil : players[clip.id] != nil))
                result[owner,default:FeedRefillWindow()].add(ready:ready,excluded:!eligible)
            }
        }
        return result
    }
    private func globalReadyAhead() -> Int {
        let index=pages.firstIndex(where:{ $0.id==selected }) ?? -1
        return pages.dropFirst(index+1).filter { playableCandidate($0) && ($0.isImage ? images[$0.id] != nil : players[$0.id] != nil) }.count
    }
    private func validatedReadyAhead() -> Int {
        let index = pages.firstIndex(where:{ $0.id == selected }) ?? -1
        return pages.dropFirst(index + 1).filter { playableCandidate($0) && validatedIDs.contains($0.id) }.count
    }
    private func refillListings() {
        guard originalWebsiteWeb == nil, interestWebsiteWeb == nil else { return }
        let windows = refillWindows()
        let owners = activeProfile.sources.filter(\.isEnabled).compactMap { Self.webURL($0.url) }
        func window(_ url: URL) -> FeedRefillWindow { windows[url.absoluteString,default:FeedRefillWindow()] }
        func needsRefill(_ url: URL) -> Bool { window(url).needsRefill && !window(url).validationBacklog }
        let limit = loading || ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 2
        if enabled, automatic, let waiting = queuedRestores.first(where:{ owner in
            window(owner).needsRefill && !window(owner).validationBacklog && cursors[owner] == nil
        }) {
            queuedRestores.remove(waiting)
            restored.insert(waiting)
            if enabledSource(waiting.absoluteString) { restarts.append(waiting) }
        }
        let inventory = pages
        let selectedSource = inventory.first(where:{ $0.id == selected })?.accountSource
        if enabled, automatic, !exploreBrowsing, !loading, let selected {
            if let tail = inventory.last, inventory.suffix(FeedRefillWindow.tapesTailCount).contains(where:{ $0.id == selected }) {
                queueTailRefill(tail.id,owners:owners)
            } else if let selectedSource, let current = owners.first(where:{ $0.absoluteString == selectedSource }),
                      window(current).playable + window(current).awaitingValidation <= FeedRefillWindow.threshold,
                      autoRefresh.offer(current,anchor:selected,window:window(current),owners:owners) {
                Diagnostics.note("refill.refresh.round",owners.count)
            }
        }
        let focused = owners.first(where:{ $0.absoluteString == selectedSource }) ?? owners.first
        if let focused {
            let w = window(focused)
            let phase: FeedRefillPhase
            if !automatic { phase = .disabled }
            else if !enabled { phase = .paused }
            else if refills[focused] != nil { phase = .running }
            else if !w.needsRefill && !restarts.contains(focused) && !autoRefresh.pending.contains(focused) { phase = .aboveThreshold }
            else if w.validationBacklog { phase = .validationBacklog }
            else if loading || pending.count >= 150 || refills.count >= limit { phase = .capacity }
            else if cursors[focused]?.canAdvance != true && pageOffsets[focused] == nil && !restarts.contains(focused) && !autoRefresh.pending.contains(focused) {
                phase = activity[focused.absoluteString]?.finalRefillPhase ?? .noContinuation
            } else { phase = .capacity }
            refillDecision(focused,phase,w)
            if enabled, automatic, !loading, refills.isEmpty, pending.isEmpty,
               let selected, pages.last?.id == selected,
               cursors[focused]?.canAdvance != true, pageOffsets[focused] == nil,
               !restarts.contains(focused), !autoRefresh.pending.contains(focused), message.isEmpty {
                message = phase.text
            }
        }
        guard enabled, automatic, pending.count < 150, refills.count < limit else { return }
        while refills.count < limit {
            let reload = restarts.first { !loading && refills[$0] == nil && enabledSource($0.absoluteString) }
                ?? owners.first { !loading && autoRefresh.pending.contains($0) && refills[$0]==nil }
            let cursor = cursorOrder.first { url in
                !exploreBrowsing && refills[url] == nil && cursors[url]?.canAdvance == true && enabledSource(url.absoluteString)
                    && needsRefill(url)
            }
            let page = pageOffsets.filter {
                guard !exploreBrowsing, !loading, refills[$0.key] == nil else { return false }
                let source = $0.key
                return enabledSource(source.absoluteString)
                    && needsRefill(source)
                    && (cursors[source]?.canAdvance != true || extractorTurn.contains(source))
            }.min { a,b in
                let left = window(a.key).playable, right = window(b.key).playable
                if left != right { return left < right }
                return a.value == b.value ? a.key.absoluteString < b.key.absoluteString : a.value < b.value
            }
            guard let url = reload ?? page?.key ?? cursor else { break }
            let request = reload != nil ? autoRefresh.consume(url) : nil
            let appendOnly = request?.appendOnly == true
            let explicitlyRestarting = restarts.contains(url)
            let retainedOffset = (exploreBrowsing || appendOnly) && cursors[url]?.canAdvance != true && !explicitlyRestarting ? pageOffsets[url] : nil
            let offset = retainedOffset ?? (reload == nil && page?.key == url ? page?.value : nil)
            refillDecision(url,.running,window(url),attempt:true)
            let reopen = reload != nil && (explicitlyRestarting || cursors[url]?.canAdvance != true)
            scheduleRefill(url,reopen:reopen,offset:offset,request:request)
        }
    }
    @discardableResult
    private func queueTailRefill(_ tailID: String, owners: [URL]) -> Bool {
        guard enabled, automatic, !loading, pending.count < 150 else { return false }
        let idle = owners.filter { refills[$0] == nil && !restarts.contains($0) }
        guard autoRefresh.offerTail(tailID,owners:idle) else { return false }
        Diagnostics.note("refill.tail.round",autoRefresh.tailPending.count)
        return true
    }

    private func scheduleRefill(_ url: URL, reopen: Bool, offset: Int?, request: FeedRefillRounds.Request?) {
        let stamp = UUID(), token = generation, profile = profileID
        let freshRound = request != nil
        if freshRound && request?.appendOnly != true { freshRefillAttempt[url.absoluteString] = stamp }
        let task = Task { @MainActor [weak self] in
            guard let self, !Task.isCancelled, self.refills[url]?.id == stamp else { return }
            defer {
                if self.refills[url]?.id == stamp {
                    self.refills[url] = nil
                    self.refillListings()
                    if !self.loading, self.refills.isEmpty, let selected = self.selected,
                       self.pages.last?.id == selected, !self.hasCandidates {
                        let currentOwner=self.pages.last?.accountSource ?? url.absoluteString
                        self.message = self.activity[currentOwner]?.refillPhase?.text ?? "No continuation retained. Retry or teach movement."
                    } else if self.pages.isEmpty && !self.loading && !self.hasCandidates && self.message == "Checking the next posts…" {
                        self.message = "No further posts. Check Source diagnostics or teach a source."
                    }
                }
            }
            var gated = false
            var batch: [PricoveryClip]
            let crossed = self.cursors[url]?.crossedExamples ?? 0
            let old = self.activity[url.absoluteString]?.counts[.queued] ?? 0
            // Complete the parent window before reading a nested collection.
            let child = offset == 0 ? self.playlistPages[url]?.first : self.activeCollection[url]
            if let offset {
                self.activeCollection[url] = child
                batch = await self.fetch(url,profile:profile,token:token,offset:offset,playlistOnly:true,collection:child)
            } else if reopen {
                if self.activeProfile.sources.first(where:{ $0.url==url.absoluteString })?.taughtFeed==true,
                   !self.usesDirectSource(url) {
                    _ = await self.runTaughtArrival(url,profile:profile,token:token,stamp:stamp)
                    gated=self.activity[url.absoluteString]?.refillStop == .gate
                    batch=[] // shared arrival publishes fresh rows incrementally
                } else {
                    batch=await self.fetch(url,profile:profile,token:token)
                    gated=self.activity[url.absoluteString]?.refillStop == .gate
                }
            } else if let lease = await self.acquireShadow(url,profile:profile,token:token) {
                guard !Task.isCancelled, self.refills[url]?.id == stamp else { self.releaseShadow(lease); return }
                guard let scanner = self.cursors[url] else {
                    self.releaseShadow(lease)
                    if self.activeProfile.sources.first(where:{ $0.url == url.absoluteString })?.taughtFeed == true,
                       !self.usesDirectSource(url) {
                        _ = await self.runTaughtArrival(url,profile:profile,token:token,stamp:stamp)
                        batch = []
                    } else { batch = await self.fetch(url,profile:profile,token:token) }
                    self.finishMissingShadowRefill(url,stamp:stamp,rows:batch)
                    return
                }
                let previous = scanner.onFresh
                var early = Set<String>()
                // Preserve discoveries immediately before a later scroll/cancellation.
                scanner.onFresh = { rows in
                    guard !Task.isCancelled, self.refills[url]?.id == stamp, self.generation == token,
                          self.profileID == profile, self.enabled, self.enabledSource(url.absoluteString) else { return }
                    let fresh = rows.filter { early.insert($0.id+"|"+$0.stableKey).inserted }
                    self.append(fresh.map { row in
                        var item = row; item.accountSource = url.absoluteString; return item
                    },refillAttempt:stamp)
                }
                defer { scanner.onFresh = previous }
                let goal = self.exploreBrowsing ? FeedRefillWindow.exploreBatch : FeedRefillWindow.refillBatch
                let rows = await scanner.more(profile:profile,goal:goal,batchLimit:self.exploreBrowsing ? goal : 4,onGate:{ gated = true })
                self.releaseShadow(lease)
                batch = rows.filter { !early.contains($0.id+"|"+$0.stableKey) }
                if freshRound, rows.isEmpty, early.isEmpty, !gated,
                   !Task.isCancelled, self.refills[url]?.id == stamp, self.generation == token, self.profileID == profile {
                    if self.activeProfile.sources.first(where:{ $0.url == url.absoluteString })?.taughtFeed == true {
                        _ = await self.runTaughtArrival(url,profile:profile,token:token,stamp:stamp)
                    } else {
                        batch = await self.fetch(url,profile:profile,token:token)
                    }
                    gated = self.activity[url.absoluteString]?.refillStop == .gate
                }
            } else { return }
            guard !Task.isCancelled, self.refills[url]?.id == stamp, self.generation == token,
                  self.profileID == profile, self.enabledSource(url.absoluteString) else { return }
            self.restarts.removeAll { $0 == url }
            self.cursorOrder.removeAll { $0 == url }
            if gated { self.review(url); self.report(url,.prompt); self.resetListings(url) }
            let mapped = batch.map { clip in
                var copy = clip
                copy.accountSource = url.absoluteString
                return copy
            }
            let following = self.pageOffsets[url]
            let completedChild = offset != nil && child != nil && following == nil
            if completedChild, self.playlistPages[url]?.first == child {
                self.playlistPages[url]?.removeFirst()
                self.activeCollection[url] = nil
            }
            if gated { self.freshRefillAttempt[url.absoluteString] = nil }
            self.append(mapped,refillAttempt:stamp)
            if gated { self.resetListings(url) }
            let admitted = max(0,(self.activity[url.absoluteString]?.counts[.queued] ?? 0) - old)
            if admitted > 0 {
                if !gated { self.refillDecision(url,.queued,self.refillWindows()[url.absoluteString,default:FeedRefillWindow()]) }
                self.report(url,.continued,admitted)
                self.reviewSites.removeAll { $0 == url && !gated }
                if self.message == "Checking the next posts…" || self.message == "Preview ready. Looking for more posts…" {
                    self.message = ""
                }
            }
            if let offset {
                self.extractorTurn.remove(url)
                // An entire page may be watched or excluded. Advance when
                // the server supplied different IDs, even with zero admissions.
                let ids = Set(batch.map(\.stableKey))
                let identical = ids.isEmpty || ids == self.lastPlaylist[url]
                self.lastPlaylist[url] = ids
                self.extractorMisses[url] = identical ? (self.extractorMisses[url] ?? 0) + 1 : 0
                if following == offset || (self.extractorMisses[url] ?? 0) >= 3 {
                    self.pageOffsets[url] = nil
                    if !completedChild, let child, self.playlistPages[url]?.first == child { self.playlistPages[url]?.removeFirst() }
                    self.activeCollection[url] = nil
                    if self.cursors[url]?.canAdvance != true { self.report(url,.duplicateBatch) }
                }
                if self.pageOffsets[url] == nil || following == nil {
                    self.lastPlaylist[url] = nil
                    self.extractorMisses[url] = nil
                    if self.playlistPages[url]?.isEmpty == false { self.pageOffsets[url] = 0 }
                }
                if self.cursors[url]?.canAdvance == true { self.cursorOrder.append(url) }
                return
            }
            if self.pageOffsets[url] != nil { self.extractorTurn.insert(url) }
            let clearedExamples = (self.cursors[url]?.crossedExamples ?? 0) > crossed
            if admitted == 0 && !reopen && !clearedExamples {
                self.refillMisses[url,default:0] += 1
                if self.cursors[url]?.canAdvance == true && !gated {
                    self.refillDecision(url,.noPlayable,self.refillWindows()[url.absoluteString,default:FeedRefillWindow()])
                }
            } else if admitted > 0 || clearedExamples { self.refillMisses[url] = 0 }
            let repeated = (self.refillMisses[url] ?? 0) >= 3
            if self.cursors[url]?.canAdvance == true, !gated, !repeated {
                self.cursorOrder.append(url)
            } else {
                if !gated && repeated && self.pageOffsets[url] == nil { self.report(url,.duplicateBatch) }
                if gated || self.cursors[url]?.livePage(profile:profile) == nil { self.parkShadow(url) }
            }
        }
        refills[url] = (stamp,task,request)
    }
    private func finishMissingShadowRefill(_ owner: URL, stamp: UUID, rows: [PricoveryClip]) {
        guard !Task.isCancelled, refills[owner]?.id == stamp, enabledSource(owner.absoluteString) else { return }
        restarts.removeAll { $0 == owner }
        append(rows,refillAttempt:stamp)
    }

    func continuousChanged(_ value: Bool) {
        guard !replaying else { return }
        if !value {
            endCursors()
            for item in activeProfile.sources {
                if let url = Self.webURL(item.url) { report(url,.disabled) }
            }
        } else if chosen {
            for item in activeProfile.sources where item.isEnabled {
                if let url = Self.webURL(item.url), !restarts.contains(url) { restarts.append(url) }
            }
            pump()
        }
    }

    @Published var clips: [PricoveryClip] = []
    @Published var players: [String: AVPlayer] = [:]
    @Published var images: [String: PricoveryImagePayload] = [:]
    @Published var message = ""
    @Published var loading = false
    private var selectionRevision: UInt64 = 0
    @Published var selected: String? {
        didSet { if selected != oldValue { selectionRevision &+= 1 } }
    }
    enum Correction { case thumbnail, ad }
    private(set) var correction: Correction?
    private(set) var pairingSeed: PricoveryClip?
    @Published var browserURL: URL?
    private(set) var originalWebsite: URL?
    private(set) var originalWebsiteWeb: WKWebView?
    fileprivate var interestWebsiteWeb: WKWebView?
    @Published private(set) var reviewSites: [URL] = []
    private func review(_ url: URL) {
        if !reviewSites.contains(url) { reviewSites.append(url) }
        Diagnostics.note("privacy.review")
    }
    func retryUsingSession(_ url: URL, busy: Bool) {
        guard !busy else { message = "Wait for the current download before retrying."; return }
        guard let source = activeProfile.sources.first(where: { $0.url == url.absoluteString }) else { return }
        guard setSession(true,source:source) else { return }
        reviewSites.removeAll { $0 == url }
        discover(url.absoluteString, busy: false)
    }
    @Published private(set) var profiles: [PricoveryProfile]
    @Published private(set) var profileID: UUID
    var activeProfile: PricoveryProfile { profiles.first(where: { $0.id == profileID }) ?? profiles[0] }
    private static let profileKey = "pricovery.profiles.v1"
    private static let defaultKey = "pricovery.defaultProfile.v1"
    private var profileRegistryReadable = true
    private static let pendingDeletionKey = "pricovery.profileDeletion.pending.v1"
    @Published private(set) var pendingProfileDeletions: [UUID] = []
    @Published private(set) var cleaningProfiles = false
    @Published private(set) var profileDeletionMessage: String?
    @Published private(set) var interestEditMessage: String?
    @Published private(set) var defaultProfile: UUID?
    @Published private(set) var chosen = false
    init(replayProfile: PricoveryProfile? = nil) {
        if let replayProfile {
            // Context playback is isolated from persisted startup/profile state and default feed.
            profiles = [replayProfile]
            profileID = replayProfile.id
            chosen = true
            replaying = true
            loadExclusions()
            readChoices()
            return
        }
        PricoverySessions.clearStaleTemporaryFiles()
        SitePrivacy.warmUp()
        let rawProfiles = UserDefaults.standard.object(forKey:Self.profileKey)
        let decoded = (rawProfiles as? Data).flatMap { try? JSONDecoder().decode([PricoveryProfile].self,from:$0) }
        let stored = decoded ?? []
        let loaded = stored.isEmpty ? [PricoveryProfile(id: UUID(), name: "Personal", sources: [])] : stored
        let saved = UserDefaults.standard.string(forKey: Self.defaultKey)
        let last = UserDefaults.standard.string(forKey:"pricovery.lastProfile")
        let legacy = loaded.count == 1 && !loaded[0].sources.isEmpty ? loaded[0] : nil
        let startup = loaded.first { $0.id.uuidString == saved } ?? loaded.first { $0.id.uuidString == last } ?? legacy
        profiles = loaded
        profileID = startup?.id ?? loaded[0].id
        if rawProfiles != nil && decoded == nil {
            profileRegistryReadable = false
            message = "Could not read the saved profiles. Their data has been preserved."
        }
        defaultProfile = loaded.first { $0.id.uuidString == saved }?.id
        chosen = startup != nil
        pendingProfileDeletions = (prefs.stringArray(forKey:Self.pendingDeletionKey) ?? []).compactMap(UUID.init(uuidString:))
            .filter { id in !loaded.contains(where:{ $0.id == id }) }
        loadExclusions()
        readChoices()
        if !stored.isEmpty && !prefs.bool(forKey:"pricovery.cleanTopics.v1") {
            var cleaned = profiles
            for index in cleaned.indices {
                cleaned[index].learnedTags = PricoveryProfilePolicy.cleanLegacy(profiles[index])
            }
            if let data = try? JSONEncoder().encode(cleaned) {
                profiles = cleaned
                prefs.set(data,forKey:Self.profileKey)
                prefs.set(true,forKey:"pricovery.cleanTopics.v1")
            }
        }
    }
    func setDefault(_ enabled: Bool) {
        defaultProfile = enabled ? profileID : nil
        if enabled { chosen = true }
        saveProfiles()
        prefs.set(defaultProfile?.uuidString, forKey: Self.defaultKey)
        Diagnostics.note("profile.default", enabled ? 1 : 0)
    }
    private func persistProfiles(_ value: [PricoveryProfile]) -> Bool {
        guard !replaying, profileRegistryReadable, let data = try? JSONEncoder().encode(value) else { return false }
        prefs.set(data,forKey:Self.profileKey)
        return prefs.data(forKey:Self.profileKey) == data
    }
    private func saveProfiles() {
        guard !replaying else { return }
        guard persistProfiles(profiles) else { message = "Could not save profiles."; return }
        if chosen && !replaying { prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile") }
        library?.sync(profiles,current:chosen ? profileID : nil)
    }
    private func resetFeed() {
        generation = UUID()
        for task in correctionTasks.values { task.cancel() }
        correctionTasks.removeAll()
        discoveryStarted.removeAll()
        lastExploreRefillAnchor = nil
        websiteLikeWork?.cancel()
        websiteLikeWork = nil
        websiteLikes.removeAll()
        directTapeProofs.removeAll()
        shadowRequiredTapes.removeAll()
        originalWebsiteWeb = nil
        interestWebsiteWeb = nil
        scanToastTask?.cancel(); scanToast = nil
        postponed.removeAll(); stableIDs.removeAll(); observed.removeAll()
        rejected.removeAll(); withheld = 0; viewerSiteCounts.removeAll(); orderOffset = 0
        sourcePositions.removeAll();validatedIDs.removeAll()
        dragLock = false; pendingReorder = false; selectedByUser = nil; resumePaused = nil
        pressureTask?.cancel()
        endCursors()
        clearScanToast()
        pinned.removeAll()
        artworkCache.removeAllObjects()
        for job in captureJobs.values { job.cancel() }
        captureJobs.removeAll(); firstFrames.removeAll(); frameOrder.removeAll()
        stopPreviewRefresh()
        refreshedPosters.removeAll()
        motionBytes.removeAllObjects()
        for job in posterWork.values { job.cancel() }
        posterWork.removeAll()
        playbackRoutes.removeAll()
        discoveryTask?.cancel()
        stop()
        pruneFiles(keeping: [])
        reviewSites.removeAll()
        learnedThisSession.removeAll()
        quickSkips.removeAll()
        engaged.removeAll()
        reactions.removeAll()
        ranking = PricoveryRanker()
        pending.removeAll(); pageOffsets.removeAll(); seenIDs.removeAll()
        clips.removeAll(); players.removeAll(); images.removeAll()
        correction = nil; pairingSeed = nil
        selected = nil; source = nil; browserURL = nil; loading = false; message = ""
        failedID = nil
    }
    func selectProfile(_ id: UUID) {
        guard profiles.contains(where:{ $0.id == id }) else { return }
        chosen = true
        if id != profileID { transitionProfile(id) }
        saveProfiles()
    }
    private func transitionProfile(_ id: UUID) {
        resetFeed()
        activity.removeAll()
        profileID = id
        showSeen = false
        exploreQuery = ""
        exploreSearchOpen = false
        exploreAnchor = nil
        lastExploreRefillAnchor = nil
        exploreFocusRequested = false
        interestEditMessage = nil
        readChoices()
        loadExclusions()
        Diagnostics.note("profile.switch")
    }
    private func savePendingProfileDeletions(_ ids: [UUID]) -> Bool {
        let strings = ids.map(\.uuidString)
        prefs.set(strings,forKey:Self.pendingDeletionKey)
        guard prefs.stringArray(forKey:Self.pendingDeletionKey) == strings else { return false }
        pendingProfileDeletions = ids
        return true
    }
    func deleteProfile(_ id: UUID) {
        guard !replaying, !cleaningProfiles else { return }
        guard profiles.contains(where:{ $0.id == id }) else { profileDeletionMessage = "Profile already removed."; return }
        guard let plan = PricoveryListPolicy.removeProfile(id,profiles:profiles,active:profileID,defaultProfile:defaultProfile) else {
            profileDeletionMessage = "Keep at least one profile. Create another first."; return
        }
        // Write the exact user-confirmed UUID receipt before removing the profile from the registry.
        // An interrupted receipt can never erase a profile that is still in the registry.
        let oldPending = pendingProfileDeletions
        guard savePendingProfileDeletions(oldPending + [id]) else { profileDeletionMessage = "Could not record deletion. Try again."; return }
        guard persistProfiles(plan.profiles) else {
            // Do not discard the write-ahead receipt if restoring the prior registry also fails.
            if persistProfiles(profiles) { _ = savePendingProfileDeletions(oldPending) }
            profileDeletionMessage = "Could not save profile deletion. Try again."; return
        }
        if profileID != plan.active { transitionProfile(plan.active); chosen = true }
        profiles = plan.profiles
        defaultProfile = plan.defaultProfile
        prefs.set(defaultProfile?.uuidString,forKey:Self.defaultKey)
        if chosen { prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile") }
        else if prefs.string(forKey:"pricovery.lastProfile") == id.uuidString { prefs.removeObject(forKey:"pricovery.lastProfile") }
        library?.sync(profiles,current:chosen ? profileID : nil)
        profileDeletionMessage = "Removing private profile data…"
        Task { await finishProfileDeletions() }
    }
    func finishProfileDeletions() async {
        guard !replaying, profileRegistryReadable, !cleaningProfiles, !pendingProfileDeletions.isEmpty else { return }
        cleaningProfiles = true
        defer { cleaningProfiles = false }
        let ids = pendingProfileDeletions
        for id in ids {
            // Fail closed on a stale/interrupted receipt while a live profile still exists.
            guard !profiles.contains(where:{ $0.id == id }) else { continue }
            let ledger = library ?? PricoveryBookmarks()
            let collectionsErased = ledger.eraseRemovedProfile(id)
            let postersErased = await PricoveryPosterDisk.shared.eraseProfile(id)
            for key in prefs.dictionaryRepresentation().keys where PricoveryListPolicy.profileKey(key,owner:id) { prefs.removeObject(forKey:key) }
            let prefsErased = !prefs.dictionaryRepresentation().keys.contains { PricoveryListPolicy.profileKey($0,owner:id) }
            var sessionErased = false
            do {
                if await WKWebsiteDataStore.allDataStoreIdentifiers.contains(id) { try await WKWebsiteDataStore.remove(forIdentifier:id) }
                sessionErased = !(await WKWebsiteDataStore.allDataStoreIdentifiers.contains(id))
            } catch { sessionErased = false }
            if collectionsErased && postersErased && prefsErased && sessionErased {
                _ = savePendingProfileDeletions(pendingProfileDeletions.filter { $0 != id })
            }
        }
        profileDeletionMessage = pendingProfileDeletions.isEmpty ? "Profile deleted." : "Profile removed. Some private data still needs removal. Retry when the website is closed."
    }
    @discardableResult
    func createProfile(_ name: String) -> Bool {
        let clean = name.trimmingCharacters(in:.whitespacesAndNewlines)
        guard !clean.isEmpty else { return false }
        let profile = PricoveryProfile(id:UUID(),name:String(clean.prefix(50)),sources:[])
        let updated = profiles + [profile]
        guard persistProfiles(updated) else { profileDeletionMessage = "Could not create the profile."; return false }
        profiles = updated
        selectProfile(profile.id)
        return true
    }
    func renameProfile(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let index = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[index].name = String(clean.prefix(50))
        saveProfiles()
    }
    @discardableResult
    func addInterest(_ raw: String, owner: UUID? = nil) -> Bool {
        let tag = PricoveryProfilePolicy.normalizeTag(raw)
        guard owner == nil || owner == profileID, !tag.isEmpty,
              let i = profiles.firstIndex(where:{ $0.id == profileID }) else { return false }
        guard !profiles[i].preferredTags.contains(tag), profiles[i].preferredTags.count < 50 else {
            interestEditMessage = "This tag already exists or the list is full."
            return false
        }
        var updated = profiles
        updated[i].preferredTags.append(tag)
        guard persistProfiles(updated) else { interestEditMessage = "Could not save the tag. Try again."; return false }
        profiles = updated
        interestEditMessage = nil
        rankPending()
        library?.sync(profiles,current:chosen ? profileID : nil)
        return true
    }
    func removeInterest(_ tag: String, learned: Bool = false, owner: UUID? = nil) {
        guard !replaying, owner == nil || owner == profileID,
              let i = profiles.firstIndex(where:{ $0.id == profileID }) else { return }
        var updated = profiles
        if learned {
            updated[i].learnedTags.removeValue(forKey:tag)
            updated[i].feedback = updated[i].feedback?.mapValues { receipt in
                .init(value:receipt.value,contribution:receipt.contribution.filter { $0.key != tag },exclusion:receipt.exclusion)
            }
        }
        else { updated[i].preferredTags.removeAll { $0 == tag } }
        guard updated != profiles else { return }
        guard persistProfiles(updated) else { interestEditMessage = "Could not remove the tag. Try again."; return }
        profiles = updated
        interestEditMessage = nil
        rankPending()
        library?.sync(profiles,current:chosen ? profileID : nil)
    }
    func clearLearnedInterests() {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        var updated = profiles
        updated[i].learnedTags = [:]
        updated[i].feedback = updated[i].feedback?.mapValues {
            .init(value:$0.value,contribution:[:],exclusion:$0.exclusion)
        }
        guard persistProfiles(updated) else { interestEditMessage = "Could not reset learned interests."; return }
        profiles = updated
        learnedThisSession.removeAll()
        quickSkips.removeAll()
        engaged.removeAll()
        reactions.removeAll()
        siteWeights = [:]
        prefs.removeObject(forKey:prefsPrefix + ".weights")
        rankPending()
        saveProfiles()
    }
    @Published private(set) var reactions: [String:Int] = [:]
    private var quickSkips = Set<String>()
    private var engaged = Set<String>()
    private var playedSeconds: Double = 0
    private var ranking = PricoveryRanker()

    private func learn(_ clip: PricoveryClip, points: Int, reason: String) {
        guard !replaying else { return }
        if reason != "feedback" && (prefs.object(forKey:"pricovery.learning") as? Bool) == false { return }
        guard points != 0, let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        registerSite(clip,delta:points)
        let tags = clip.interestTags
        guard !tags.isEmpty else { rankPending(); return }
        let old = profiles[i].learnedTags
        let updated = PricoveryProfilePolicy.applyFeedback(old, tags: tags, delta: points)
        guard old != updated else { rankPending(); return }
        profiles[i].learnedTags = updated
        Diagnostics.note(reason, points)
        saveProfiles()
        rankPending()
    }
    private static func removeContribution(_ receipt: PricoveryProfile.Feedback, from weights: inout [String:Int]) {
        for (tag,points) in receipt.contribution {
            weights = PricoveryProfilePolicy.applyFeedback(weights,tags:[tag],delta:-points)
        }
    }

    fileprivate func reconcileLikedFeedback() {
        guard let library, let liked = library.currentLikeKeys(profileID),
              let index = profiles.firstIndex(where:{ $0.id == profileID }) else { return }
        let stale = profiles[index].feedback?.filter { $0.value.value > 0 && !liked.contains($0.key) } ?? [:]
        guard !stale.isEmpty else { return }
        var updated = profiles
        for (key,receipt) in stale {
            Self.removeContribution(receipt,from:&updated[index].learnedTags)
            updated[index].feedback?[key] = nil
        }
        guard persistProfiles(updated) else { message = "Could not reconcile saved likes."; return }
        profiles = updated
        for clip in pages where stale[PricoveryBookmarks.fingerprint(clip.stableKey)] != nil {
            reactions[clip.id] = nil
        }
        rankPending()
    }
    @discardableResult
    func feedback(_ clip: PricoveryClip, delta: Int, toggle: Bool = true) -> Bool {
        guard selected == clip.id, clips.contains(where:{ $0.id == clip.id }),
              let index = profiles.firstIndex(where:{ $0.id == profileID }),
              let library, library.owner == profileID else { return false }
        let key = PricoveryBookmarks.fingerprint(clip.stableKey)
        let liked = library.isLiked(clip,profile:profileID)
        let original = profiles[index]
        let receipt = original.feedback?[key]
        let current = liked ? 3 : (receipt?.value == -3 ? -3 : 0)
        let value = current == delta && toggle ? 0 : delta
        guard current != value else { return false }
        var updated = profiles
        var weights = original.learnedTags
        if let receipt { Self.removeContribution(receipt,from:&weights) }
        let next = PricoveryProfilePolicy.applyFeedback(weights,tags:clip.interestTags,delta:value)
        let changes = Dictionary(uniqueKeysWithValues:Set(clip.interestTags).compactMap { tag -> (String,Int)? in
            let points = (next[tag] ?? 0) - (weights[tag] ?? 0)
            return points == 0 ? nil : (tag,points)
        })
        let exclusion = value < 0 ? itemExclusion(clip)?.id : nil
        var ledger = original.feedback ?? [:]
        ledger[key] = value == 0 ? nil : .init(value:value,contribution:changes,exclusion:exclusion)
        updated[index].feedback = ledger
        updated[index].learnedTags = next
        // Persist the rank change first. If Library rejects its write, restore
        // the exact prior profile instead of reporting a successful reaction.
        guard persistProfiles(updated) else { message = "Could not save your feedback."; return false }
        if (value > 0) != liked,
           !library.setLike(clip,profile:profileID,actual:downloadURL(clip),liked:value > 0) {
            if !persistProfiles(profiles) { message = "Could not restore the previous rank. Reload this profile." }
            else { message = "Could not save your feedback." }
            return false
        }
        profiles = updated
        if value > 0 { cachePoster(clip) }
        reactions[clip.id] = value == 0 ? nil : value
        rankPending()
        message = value == 0 ? "Feedback removed" : value > 0 ? "More like this" : "Less like this"
        return true
    }
    func movedForward(from clip: PricoveryClip) {
        guard enabled, activeID == clip.id, pausedID == nil, !clip.isImage,
              playedSeconds >= 0.35, playedSeconds < 1.4, reactions[clip.id] == nil,
              !learnedThisSession.contains(clip.id), players[clip.id]?.timeControlStatus == .playing,
              quickSkips.insert(clip.id).inserted else { return }
        learn(clip, points: -1, reason: "learn.skip")
    }
    func rememberInterestControl(_ selector: String, signature: String?, visit: PricoveryInterestVisit) -> Bool {
        guard !replaying, visit.profile == profileID,
              selector == PricoveryInterestVisit.unavailable || PricoveryInterestVisit.safeSelector(selector),
              let index = profiles.firstIndex(where:{ $0.id == visit.profile }),
              let slot = profiles[index].sources.firstIndex(where:{ $0.url == visit.source && $0.isEnabled }) else { return false }
        var updated = profiles
        var rules = updated[index].sources[slot].interestControls ?? [:]
        rules[visit.intent.rawValue] = selector
        updated[index].sources[slot].interestControls = rules
        var signatures = updated[index].sources[slot].interestControlSignatures ?? [:]
        signatures[visit.intent.rawValue] = signature.map(PricoveryBookmarks.fingerprint)
        updated[index].sources[slot].interestControlSignatures = signatures
        guard persistProfiles(updated) else { return false }
        profiles = updated
        return true
    }
    func resetInterestControls(_ source: PricoverySource, owner: UUID) -> Bool {
        guard owner == profileID, let i = profiles.firstIndex(where:{ $0.id == owner }),
              let j = profiles[i].sources.firstIndex(of:source) else { return false }
        var updated = profiles
        updated[i].sources[j].interestControls = nil
        updated[i].sources[j].interestControlSignatures = nil
        guard persistProfiles(updated) else { return false }
        profiles = updated
        return true
    }
    @discardableResult
    func addSource(_ url: URL) -> Bool {
        guard let index = profiles.firstIndex(where:{ $0.id == profileID }),
              let entry = Self.webURL(url.absoluteString) else { return false }
        if profiles[index].sources.contains(where:{ $0.url == entry.absoluteString }) { return true }
        var updated = profiles
        updated[index].sources.append(PricoverySource(url:entry.absoluteString))
        guard persistProfiles(updated) else { message = "Could not add this source. Try again."; return false }
        Diagnostics.note("source.add")
        chosen = true
        profiles = updated
        prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile")
        library?.sync(profiles,current:profileID)
        return true
    }
    @discardableResult
    func setSession(_ enabled: Bool, source: PricoverySource) -> Bool {
        guard let i = profiles.firstIndex(where:{ $0.id == profileID }),
              let slot = profiles[i].sources.firstIndex(of:source) else { return false }
        if source.useSession == enabled { return true }
        var updated = profiles
        updated[i].sources[slot].useSession = enabled
        guard persistProfiles(updated) else { message = "Could not change this source’s session permission."; return false }
        profiles = updated
        clearWarmCache(source.url)
        resetFeed()
        library?.sync(profiles,current:chosen ? profileID : nil)
        Diagnostics.note("source.session.changed")
        return true
    }
    func editSource(_ original: PricoverySource, owner: UUID, url: URL) -> Bool {
        guard !replaying, owner == profileID, let i = profiles.firstIndex(where:{ $0.id == owner }),
              let index = profiles[i].sources.firstIndex(of:original),
              !profiles[i].sources.contains(where:{ $0.url == url.absoluteString }),
              let replacement = PricoveryListPolicy.replacement(original,url:url) else { return false }
        var updated = profiles
        updated[i].sources[index] = replacement
        // Invalidate disposable cache first so an interrupted durable registry commit cannot restore a stale identity.
        clearWarmCache(original.url)
        clearWarmCache(replacement.url)
        guard persistProfiles(updated) else { return false }
        // B17 exact per-listing manual pair must never follow an edited source identity.
        for raw in Set([original.url,original.listing,replacement.url]) {
            if let page = Self.webURL(raw) { SitePrivacy.clearScopedPair(page,owner) }
        }
        resetFeed()
        activity[original.url] = nil
        activity[replacement.url] = nil
        profiles = updated
        library?.sync(profiles,current:chosen ? profileID : nil)
        Diagnostics.note("source.edited")
        return true
    }
    @discardableResult
    func removeSource(_ source: PricoverySource) -> Bool {
        guard let i = profiles.firstIndex(where:{ $0.id == profileID }) else { return false }
        var updated = profiles
        updated[i].sources.removeAll { $0.id == source.id }
        guard updated != profiles, persistProfiles(updated) else {
            message = "Could not remove this source. Try again."
            return false
        }
        if let page = Self.webURL(source.listing) { SitePrivacy.clearScopedPair(page,profileID) }
        clearWarmCache(source.url)
        resetFeed()
        profiles = updated
        activity[source.url] = nil
        library?.sync(profiles,current:chosen ? profileID : nil)
        return true
    }
    func isSessionEnabled(_ sourceURL: String) -> Bool {
        activeProfile.sources.first(where: { $0.url == sourceURL })?.useSession == true
    }
    var preferVertical = false { didSet { if oldValue != preferVertical { rankPending() } } }
    private var discoveryTask: Task<Void, Never>?
    private var playbackTask: Task<Void, Never>?
    private var generation = UUID()
    private var watchTask: Task<Void, Never>?
    private func trackWatch(_ id: String, player: AVPlayer) {
        watchTask?.cancel()
        let start = ProcessInfo.processInfo.systemUptime
        let initialStamp = seekStamp
        let first = player.currentTime().seconds
        watchTask = Task { [weak self, weak player] in
            var stamp = initialStamp
            var watched = 0.0
            var promoted = false
            var previous = start
            var position = first
            var oldRate = 1.0
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: promoted ? 300_000_000 : 100_000_000) } catch { return }
                guard let self, let player, self.enabled, self.activeID == id,
                      self.players[id] === player, let item = player.currentItem,
                      item.status != .failed else { return }
                let now = ProcessInfo.processInfo.systemUptime
                let current = player.currentTime().seconds
                let rate = Double(player.rate)
                let end = item.duration.seconds
                let finished = end.isFinite && end > 0 && current >= end - 0.03 && oldRate > 0
                let advancing = player.timeControlStatus == .playing || finished
                watched += PlaybackPolicy.watchCredit(elapsed: now - previous, mediaDelta: current - position,
                    rate: max(1.0, max(oldRate, rate)), playing: advancing && self.pausedID != id && self.scrubbingID == nil && stamp == self.seekStamp)
                stamp = self.seekStamp
                oldRate = rate
                position = current
                previous = now
                self.playedSeconds = watched
                if !promoted && PlaybackPolicy.shouldPromote(watched: watched) {
                    promoted = true
                    if let seen = self.clips.first(where:{ $0.id == id }) { self.markViewed(seen) }
                    Diagnostics.note("buffer.sustained", Int(watched * 1000))
                    item.preferredForwardBufferDuration = PlaybackPolicy.sustainedBufferSeconds
                    if let clip = self.clips.first(where: { $0.id == id }), self.reactions[id] == nil,
                       self.learnedThisSession.insert(id).inserted {
                        self.learn(clip, points: 1, reason: "learn.watch")
                    }
                }
                // A second signal requires actual play time, including on a looping short.
                let duration = item.duration.seconds
                let threshold = duration.isFinite && duration > 0 ? min(30, max(6, duration * 0.80)) : 30
                if promoted && watched >= threshold {
                    if let clip = self.clips.first(where: { $0.id == id }), self.reactions[id] == nil,
                       self.engaged.insert(id).inserted {
                        self.learn(clip, points: 1, reason: "learn.engaged")
                    }
                    return
                }
            }
        }
    }
    private var imageTasks: [String: Task<PricoveryImagePayload?, Never>] = [:]
    private var preloadTask: Task<Void, Never>?
    private var startupTask: Task<Void, Never>?
    @Published private var pending: [PricoveryClip] = []
    private var seenIDs = Set<String>()
    private var learnedThisSession = Set<String>()
    private func rankPending() {
        guard pending.count > 1 else { return }
        // Keep the candidate currently under validation in place.
        guard !dragLock, scrubbingID == nil else { pendingReorder = true; return }
        let head = pending[0]
        pending = [head] + mixed(order(Array(pending.dropFirst())), held:head)
    }
    private var pageOffsets: [URL: Int] = [:]
    private var extractorTurn = Set<URL>()
    private var probedListings = Set<URL>()
    private var playlistPages = [URL:[URL]]()
    private var activeCollection = [URL:URL]()
    private var visitedPlaylists = [URL:Set<URL>]()
    // Keep an independent owner for ranking, exclusions and private session
    // policy. A playlist behind a cover is a listing, never a playable file.
    private func enqueueCollection(_ page: URL, owner: URL) -> Bool {
        guard automatic, let clean = FeedContinuation.collectionLink(page,owner:owner),
              clean != entryURL(owner), !excluded(clean), enabledSource(owner.absoluteString) else { return false }
        if visitedPlaylists[owner]?.contains(clean) == true { return true }
        if (visitedPlaylists[owner]?.count ?? 0) >= 512 { visitedPlaylists[owner] = Set(playlistPages[owner] ?? []) }
        visitedPlaylists[owner,default:[]].insert(clean)
        playlistPages[owner,default:[]].append(clean)
        if pageOffsets[owner] == nil { pageOffsets[owner] = 0; extractorTurn.insert(owner) }
        return true
    }
    private func resetListings(_ owner: URL) {
        pageOffsets[owner] = nil
        playlistPages[owner] = nil
        activeCollection[owner] = nil
        probedListings.remove(owner)
        visitedPlaylists[owner] = nil
        lastPlaylist[owner] = nil
        extractorMisses[owner] = nil
        extractorTurn.remove(owner)
    }
    private var lastPlaylist = [URL:Set<String>]()
    private var extractorMisses = [URL:Int]()
    // Keep playlist pagination independent of the WebKit cursor. A page
    // of DOM results only proves that the page has media.
    private func armExtractor(_ owner: URL) {
        let page = entryURL(owner)
        guard automatic, pageOffsets[owner] == nil, !probedListings.contains(owner), !FeedContinuation.shortsRoot(page),
              page.scheme == "https", page.port == nil,
              !["mp4","m4v","mov","m3u8","jpg","jpeg","png","gif","webp"].contains(page.pathExtension.lowercased()) else { return }
        pageOffsets[owner] = 0
        extractorTurn.insert(owner)
        lastPlaylist[owner] = nil
        extractorMisses[owner] = nil
    }
    @Published private(set) var validating = false
    private var sampler: Task<Void, Never>?
    private var temporaryVideos: [String: URL] = [:]
    private func pruneFiles(keeping ids: Set<String>) {
        for key in Array(temporaryVideos.keys) where !ids.contains(key) {
            if let file = temporaryVideos.removeValue(forKey: key) { try? FileManager.default.removeItem(at: file) }
        }
    }
    private var skips = 0
    private func record(_ clip: PricoveryClip, _ route: String, _ success: Bool) {
        guard let url = Self.webURL(clip.sourceURL) else { return }
        reward(url, "play." + route, success ? 2 : -1)
        Diagnostics.note("play." + route, success ? 1 : 0)
        if success { skips = 0 }
    }
    private func score(_ clip: PricoveryClip, _ route: String) -> Int {
        guard let url = Self.webURL(clip.sourceURL) else { return 0 }
        return prefs.integer(forKey: key(url, "play." + route))
    }
    @Published private(set) var fastID: String?
    func hold(_ id: String, down: Bool) {
        guard activeID == id, let player = players[id] else { return }
        if down {
            guard fastID == nil, pausedID == nil, player.timeControlStatus == .playing else { return }
            fastID = id
            Diagnostics.note("rate", 2)
            player.rate = 2
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else if fastID == id {
            fastID = nil
            if player.rate > 0 { player.rate = 1 }
        }
    }
    func loop(_ id: String, player: AVPlayer) {
        guard enabled, activeID == id, pausedID != id, scrubbingID == nil, players[id] === player else { return }
        if autoplay, !replaying, prefs.bool(forKey:"pricovery.advance"), selected == id,
           let index = clips.firstIndex(where:{ $0.id == id }),
           let next = pages.dropFirst(index + 1).first(where:{ !rejected.contains($0.id) }) {
            jump(next.id)
            return
        }
        player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak player] done in
            Task { @MainActor in
                guard done, let self, let player, self.activeID == id, self.enabled,
                      self.pausedID != id, self.scrubbingID == nil, self.players[id] === player else { return }
                player.playImmediately(atRate: self.fastID == id ? 2 : 1)
            }
        }
    }
    // A URL is a candidate until AVFoundation or the image decoder accepts it.
    private func admitValidated(_ clip: PricoveryClip) {
        guard players[clip.id] != nil || images[clip.id] != nil else { return }
        validatedIDs.insert(clip.id)
        reportClip(clip,.validated)
        clips.append(clip)
        reportClip(clip,.playable)
        if let source = clip.accountSource, let count = activity[source]?.counts[.playable] {
            Diagnostics.note("discovery.validated.inventory",count)
            if let started = discoveryStarted[source], [1,10,15].contains(count) {
                Diagnostics.note("discovery.validated.\(count).ms",Int((ProcessInfo.processInfo.systemUptime - started) * 1000))
            }
        }
        let attempt = queuedRefillAttempt.removeValue(forKey:clip.id)
        if let owner = clip.accountSource, let attempt, freshRefillAttempt[owner] == attempt {
            freshRefillAttempt[owner] = nil
            reportClip(clip,.freshPlayable)
        }
        warmItem(clip)
        trimValidatedPlayers()
        if let source = clip.accountSource, let site = Self.webURL(source) {
            reviewSites.removeAll { $0 == site }
            if clip.taught == true || clip.mediaEvidence == true { reward(site, "play.dom", 1) }
        }
        Diagnostics.note("feed.admitted", clips.count)
        if !dragLock, let failed = failedID, selected == failed, failed != selectedByUser {
            clips.removeAll { $0.id == failed }
            selected = nil
        }
        if selected == nil {
            selected = clip.id
            // Keep the validating task alive across initial activation. Cancelling
            // it here can strand the rest of an image gallery after the first frame.
            activate(clip.id, preservingPump: true)
        }
    }
    private var adjacentPlaybackDepth: Int {
        ProcessInfo.processInfo.isLowPowerModeEnabled || playbackQuality == "saver" ? 2 : PlaybackPolicy.ahead
    }

    private func trimValidatedPlayers() {
        guard let selected, let index = clips.firstIndex(where:{ $0.id == selected }) else { return }
        let keep = Set(clips[index..<min(clips.count,index + adjacentPlaybackDepth + 1)].map(\.id))
        for id in Array(players.keys) where validatedIDs.contains(id) && !keep.contains(id) && id != activeID {
            players.removeValue(forKey:id)?.pause()
        }
        for id in Array(images.keys) where validatedIDs.contains(id) && !keep.contains(id) && id != activeID {
            images[id] = nil
        }
        Diagnostics.note("buffer.resident.players",players.count)
    }

    private func sampleBuffer(_ id: String) {
        sampler?.cancel()
        sampler = Task { [weak self] in
            var previous: [Int] = []
            var ticks = 0
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return }
                guard let self, self.activeID == id, let index = self.clips.firstIndex(where: { $0.id == id }) else { return }
                ticks += 1
                var depths: [Int] = []
                var ready = 0
                for slot in PlaybackPolicy.upcoming(index: index, count: self.clips.count, depth: self.adjacentPlaybackDepth) {
                    let key = self.clips[slot].id
                    if self.images[key] != nil { depths.append(-1); ready += 1; continue }
                    guard let item = self.players[key]?.currentItem else { depths.append(0); continue }
                    let position = item.currentTime().seconds
                    let ranges = item.loadedTimeRanges.map { $0.timeRangeValue }
                    let depth = PlaybackPolicy.depth(position: position, ranges: ranges.map { ($0.start.seconds, $0.end.seconds) })
                    depths.append(Int(min(depth, 3600) * 1000))
                    let remaining = item.duration.seconds - position
                    if PlaybackPolicy.buffered(depth, remaining: remaining) { ready += 1 }
                }
                if depths != previous || ticks == 1 {
                    for (slot, ms) in depths.enumerated() { Diagnostics.note("buffer.slot.\(slot + 1).ms", ms) }
                    Diagnostics.note("buffer.ready.count", ready)
                    previous = depths
                }
                if ticks >= 60 && !self.validating { return }
            }
        }
    }
    private func fillWindow(_ id: String) {
        guard enabled, activeID == id else { return }
        sampleBuffer(id)
        pump()
    }
    private func pump() {
        refillListings()
        guard enabled, preloadTask == nil, !clips.isEmpty || !pending.isEmpty else { return }
        validating = true
        preloadTask = Task(priority: .utility) { [weak self] in
            guard let self else { return }
            defer {
                if !Task.isCancelled {
                    self.preloadTask = nil
                    self.validating = false
                    if self.pages.isEmpty && !self.loading && self.refills.isEmpty {
                        if self.withheld > 0 { self.message = "No new posts. Recently viewed items are hidden." }
                        else if !self.reviewSites.isEmpty { self.message = "A source needs attention. Open Source diagnostics." }
                        else { self.message = "No playable media. Open Sources to teach a media location." }
                    }
                }
            }
            while !Task.isCancelled && self.enabled {
                let index = self.clips.firstIndex { $0.id == self.selected } ?? -1
                // Reverse navigation and memory pruning can leave an admitted item cold.
                if !self.exploreBrowsing, let missing = PlaybackPolicy.upcoming(index: index, count: self.clips.count, depth: self.adjacentPlaybackDepth).first(where: {
                    let key = self.clips[$0].id
                    return self.players[key] == nil && self.images[key] == nil && !self.rejected.contains(key)
                }) {
                    let clip = self.clips[missing]
                    if clip.isImage { await self.prepareImage(clip, active: false) }
                    else { _ = await self.prepare(clip, active: false) }
                    guard !Task.isCancelled else { return }
                    if self.players[clip.id] == nil && self.images[clip.id] == nil {
                        self.rejected.insert(clip.id)
                        Diagnostics.note("preload.expired")
                    }
                    continue
                }
                let playableAhead = self.automatic ? self.validatedReadyAhead() : self.clips.count - index - 1
                let windows=self.refillWindows()
                let sourceBudget=self.automatic && self.pending.contains { clip in clip.accountSource.flatMap { windows[$0] }?.needsRefill==true }
                // A mixed global buffer cannot prevent a low source from validating real additions.
                // Still bound resident AV/image resources and avoid advancing the selected item.
                let firstNew = self.pending.firstIndex { clip in
                    guard let owner = clip.accountSource, let attempt = self.queuedRefillAttempt[clip.id] else { return false }
                    return self.freshRefillAttempt[owner] == attempt
                }
                let ownerBudget = min(6,max(1,self.activeProfile.sources.filter(\.isEnabled).count))
                let mixedLimit = sourceBudget ?
                    (FeedRefillWindow.threshold + 1) * ownerBudget + PlaybackPolicy.ahead : PlaybackPolicy.ahead
                let limit = firstNew == nil ? mixedLimit : mixedLimit + ownerBudget
                guard !self.pending.isEmpty, self.exploreBrowsing || playableAhead < limit else { break }
                if !self.exploreBrowsing, playableAhead >= PlaybackPolicy.ahead,
                   let next = firstNew ?? self.pending.firstIndex(where:{ clip in
                       clip.accountSource.flatMap { windows[$0] }?.needsRefill == true
                   }), next > 0 {
                    let prioritized = self.pending.remove(at:next)
                    self.pending.insert(prioritized,at:0)
                }
                let candidate = self.pending[0]
                if !self.exploreBrowsing { self.yieldSlowCandidate(candidate.id) }
                let start = ProcessInfo.processInfo.systemUptime
                if candidate.isImage {
                    let free = self.exploreBrowsing ? 3 : limit - playableAhead
                    let limit = min(free, ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 3)
                    let next = self.pending.prefix(limit).prefix(while: { $0.isImage })
                    let wanted = Set(next.map(\.id))
                    for key in Array(self.imageTasks.keys) where !wanted.contains(key) {
                        self.imageTasks.removeValue(forKey: key)?.cancel()
                    }
                    for image in next where self.imageTasks[image.id] == nil {
                        self.imageTasks[image.id] = Task { await self.loadImage(image) }
                    }
                    Diagnostics.note("image.inflight", self.imageTasks.count)
                    await self.prepareImage(candidate, active: false)
                }
                else { _ = await self.prepare(candidate, active: false) }
                guard !Task.isCancelled else { return }
                self.cancelAlternate()
                self.pressureTask?.cancel()
                guard self.pending.first?.id == candidate.id else {
                    if !self.pages.contains(where:{ $0.id == candidate.id }) {
                        self.players.removeValue(forKey:candidate.id)?.pause()
                        self.images[candidate.id] = nil
                        self.pinned[candidate.id] = nil
                    }
                    continue
                }
                self.pending.removeFirst()
                Diagnostics.note("candidate.ms", Int((ProcessInfo.processInfo.systemUptime - start) * 1000))
                if self.isExcluded(candidate) {
                    self.players.removeValue(forKey:candidate.id)?.pause()
                    self.images[candidate.id] = nil
                    self.pinned[candidate.id] = nil
                    self.reportClip(candidate,.excluded)
                    self.refillListings()
                    continue
                }
                if self.players[candidate.id] != nil || self.images[candidate.id] != nil {
                    let starting = self.selected == nil
                    self.admitValidated(candidate)
                    // Give activation the first turn without tying the remaining queue to startup.
                    if starting && !candidate.isImage { await Task.yield() }
                } else {
                    self.reportClip(candidate,.rejected)
                    self.removeWarmItem(candidate)
                    Diagnostics.note("candidate.rejected")
                    if self.dragLock || self.selected == candidate.id {
                        self.rejected.insert(candidate.id)
                        self.clips.append(candidate)
                    } else {
                        self.stableIDs.remove(candidate.stableKey)
                        self.seenIDs.remove(candidate.id)
                    }
                    if let origin = candidate.accountSource, let site = Self.webURL(origin),
                       !self.pending.contains(where: { $0.accountSource == origin }),
                       !self.clips.contains(where: { $0.accountSource == origin }) { self.review(site) }
                }
                self.refillListings()
            }
        }
    }
    @Published var waitingID: String?
    @Published var failedID: String?
    @Published var pausedID: String?
    private var activeID: String?
    @Published private(set) var scrubbingID: String?
    private var resumeScrub = false
    private var seekStamp = 0
    private var scrubOrigin: Double?
    private var previewMoved = false
    func warmSeek(_ id: String, player: AVPlayer, seconds: Double) {
        guard enabled, selected == id, scrubbingID == id, players[id] === player, seconds.isFinite, seconds >= 0,
              let item = player.currentItem, item.status == .readyToPlay, !item.seekableTimeRanges.isEmpty else { return }
        let target = CMTime(seconds:seconds,preferredTimescale:600)
        guard !item.loadedTimeRanges.contains(where:{ CMTimeRangeContainsTime($0.timeRangeValue,time:target) }) else { return }
        previewMoved = true
        item.preferredForwardBufferDuration = max(item.preferredForwardBufferDuration,PlaybackPolicy.bufferSeconds)
        let tolerance = CMTime(seconds:0.35,preferredTimescale:600)
        player.seek(to:target,toleranceBefore:tolerance,toleranceAfter:tolerance)
        Diagnostics.note("player.scrub.warm")
    }
    func beginScrub(_ id: String, player: AVPlayer) {
        guard enabled, selected == id, activeID == id, players[id] === player, scrubbingID == nil else { return }
        hold(id,down:false)
        seekStamp &+= 1
        scrubOrigin = player.currentTime().seconds
        previewMoved = false
        scrubbingID = id
        resumeScrub = player.rate > 0 && pausedID != id
        startupTask?.cancel()
        waitingID = nil
        player.pause()
    }
    func finishScrub(_ id: String, player: AVPlayer, target: Double?) {
        guard scrubbingID == id, enabled, activeID == id, players[id] === player else { return }
        scrubbingID = nil
        if !dragLock && pendingReorder { setDrag(false) }
        let destination = target ?? (previewMoved ? scrubOrigin : nil)
        previewMoved = false
        scrubOrigin = nil
        let resume = resumeScrub && pausedID != id
        resumeScrub = false
        guard let destination, destination.isFinite, destination >= 0 else {
            if resume { player.play() }
            return
        }
        seekStamp &+= 1
        let stamp = seekStamp
        let seekStart = ProcessInfo.processInfo.systemUptime
        Diagnostics.note("player.seek")
        waitingID = id
        Task { @MainActor [weak self,weak player] in
            guard let player, let self, self.seekStamp == stamp, self.activeID == id else { return }
            let success = await player.seek(to:CMTime(seconds:destination,preferredTimescale:600),toleranceBefore:.zero,toleranceAfter:.zero)
            guard self.seekStamp == stamp, self.activeID == id, self.players[id] === player else { return }
            self.waitingID = nil
            if !success { self.message = "Seek interrupted. Try again." }
            else { Diagnostics.note("player.seek.ms", Int((ProcessInfo.processInfo.systemUptime - seekStart) * 1000)) }
            if resume && self.pausedID != id { player.play(); self.monitorStart(id) }
        }
    }
    func togglePlayback(_ clip: PricoveryClip) {
        guard enabled, selected == clip.id else { return }
        if let player = players[clip.id], player.status != .failed, player.currentItem?.status != .failed {
            setPlaybackPaused(pausedID != clip.id && player.timeControlStatus != .paused,clip:clip,player:player)
        } else {
            stop()
            players.removeValue(forKey: clip.id)
            activate(clip.id)
        }
    }

    private func setPlaybackPaused(_ pause: Bool, clip: PricoveryClip, player: AVPlayer) {
        guard enabled, selected == clip.id, players[clip.id] === player else { return }
        if pause {
            hold(clip.id,down:false)
            startupTask?.cancel()
            waitingID = nil
            pausedID = clip.id
            player.pause()
            Diagnostics.note("pause")
            Task { @MainActor [weak self] in
                await Task.yield()
                guard let self, self.selected == clip.id, self.pausedID == clip.id else { return }
                self.releaseAudio()
            }
        } else {
            if let item = player.currentItem, item.duration.isNumeric && player.currentTime() >= item.duration {
                player.seek(to:.zero)
            }
            pausedID = nil
            enableAudio(player)
            player.play()
            monitorStart(clip.id)
        }
    }

    private func monitorStart(_ id: String) {
        startupTask?.cancel()
        waitingID = id
        startupTask = Task { [weak self] in
            for _ in 0..<80 {
                do { try await Task.sleep(nanoseconds: 250_000_000) } catch { return }
                guard let self, self.activeID == id else { return }
                if let player = self.players[id] {
                    if player.status == .failed || player.currentItem?.status == .failed { break }
                    if player.timeControlStatus == .playing || self.pausedID == id {
                        self.waitingID = nil
                        return
                    }
                }
            }
            self?.failPlayback(id)
        }
    }
    func failPlayback(_ id: String) {
        guard activeID == id else { return }
        stop()
        players.removeValue(forKey: id)
        rejected.insert(id)
        if !replaying, !dragLock, selectedByUser != id, let index = clips.firstIndex(where: { $0.id == id }), index + 1 < clips.count, skips < 5 {
            skips += 1
            Diagnostics.note("skip", skips)
            clips.remove(at: index)
            selected = clips[index].id
            activate(selected)
        } else {
            skips = 0
            failedID = id
            pump()
            message = "Playback unavailable. Retry or swipe to another item."
        }
    }
    private var replaying = false
    private var contextualEntries: [String:PricoveryBookmarks.Entry] = [:]
    private var contextualRetry = Set<String>()
    func startContext(_ items: [PricoveryClip], selected id: String) -> Bool {
        guard replaying, items.contains(where:{ $0.id == id }),
              Set(items.map(\.id)).count == items.count else { return false }
        clips = items
        selected = id
        return true
    }
    func startLikedContext(_ entries: [PricoveryBookmarks.Entry], selected id: String) -> Bool {
        // Profile boundary is all-or-nothing. Preserve the exact visible order, not a ranked feed.
        guard replaying, !entries.isEmpty, entries.allSatisfy({ $0.owner == profileID && Self.webURL($0.target) != nil }),
              Set(entries.map(\.id)).count == entries.count else { return false }
        let items: [PricoveryClip] = entries.map { entry in
            let source = activeProfile.sources.first(where:{ PricoveryBookmarks.fingerprint($0.url) == entry.sourceKey })?.url
            return PricoveryClip(url:entry.target,title:entry.title,thumbnail:nil,kind:entry.kind,
                accountSource:source,linkedVideo:entry.linked,postLink:entry.post,child:entry.child,replayIdentity:entry.id,siteLabel:entry.siteLabel)
        }
        guard startContext(items, selected:id) else { return false }
        contextualEntries = Dictionary(uniqueKeysWithValues:entries.map { ($0.id,$0) })
        return true
    }
    func contextualEntry(_ clip: PricoveryClip) -> PricoveryBookmarks.Entry? { contextualEntries[clip.id] }
    func recoverContextEntry(_ id: String) async {
        guard replaying, enabled, selected == id, failedID == id,
              let entry = contextualEntries[id], entry.owner == profileID,
              let value = entry.post, value != entry.target, let post = Self.webURL(value),
              contextualRetry.insert(id).inserted else { return }
        let owner = activeProfile.sources.first { PricoveryBookmarks.fingerprint($0.url) == entry.sourceKey }
        let token = generation
        let recovered: PricoveryClip?
        if entry.kind == "image" || entry.child != nil {
            guard post.scheme == "https", post.port == nil else { return }
            let authorized = owner?.useSession == true && owner.flatMap { Self.webURL($0.url) }?.host == post.host
            let rows = await PortraitScanner.collect(post,profile:profileID,signedIn:authorized,singlePage:true)
            recovered = Self.refreshedResource(entry,in:rows)
        } else if entry.kind == "directVideo" {
            recovered = PricoveryClip(url:post.absoluteString,title:entry.title,thumbnail:nil,linkedVideo:entry.linked,siteLabel:entry.siteLabel)
        } else { return }
        guard !Task.isCancelled, generation == token, enabled, selected == id, failedID == id,
              let index = clips.firstIndex(where:{ $0.id == id }), var candidate = recovered,
              !isExcluded(candidate) else { return }
        candidate.accountSource = owner?.url
        candidate.postLink = value
        candidate.child = entry.child
        candidate.replayIdentity = id
        clips[index] = candidate
        activate(id)
    }
    static func refreshedResource(_ entry: PricoveryBookmarks.Entry, in rows: [PricoveryClip]) -> PricoveryClip? {
        let target = PricoveryClip(url:entry.target,title:"",thumbnail:nil).stableKey
        for row in rows {
            for child in row.gallery ?? [row] {
                guard child.isImage == (entry.kind == "image"), child.isImage || child.kind == "directVideo",
                      let url = webURL(child.url), url.scheme == "https", child.url != entry.target else { continue }
                if PricoveryClip(url:child.url,title:"",thumbnail:nil).stableKey == target { return child }
            }
        }
        return nil
    }
    func retrySavedResource(_ entry: PricoveryBookmarks.Entry) async -> Bool {
        guard enabled, replaying, entry.owner == profileID, failedID == entry.target,
              let value = entry.post, let post = Self.webURL(value), post.scheme == "https",
              post.port == nil, entry.target != value else { return false }
        let owner = activeProfile.sources.first { PricoveryBookmarks.fingerprint($0.url) == entry.sourceKey }
        let authorized = owner?.useSession == true && owner.flatMap { Self.webURL($0.url) }?.host == post.host
        let token = generation
        let rows = await PortraitScanner.collect(post,profile:profileID,signedIn:authorized,singlePage:true)
        guard !Task.isCancelled, token == generation, enabled, replaying, profileID == entry.owner,
              failedID == entry.target, var candidate = Self.refreshedResource(entry,in:rows),
              !isExcluded(candidate) else { return false }
        candidate.accountSource = owner?.url
        candidate.postLink = value
        candidate.child = entry.child
        resetFeed()
        clips = [candidate]
        selected = candidate.id
        activate(candidate.id)
        return true
    }
    func replay(_ entry: PricoveryBookmarks.Entry, usePost: Bool = false) -> Bool {
        guard let user = profiles.first(where:{ $0.id == entry.owner }),
              Self.webURL(entry.target) != nil else { return false }
        resetFeed()
        replaying = true
        selectProfile(user.id)
        let source = user.sources.first(where:{ PricoveryBookmarks.fingerprint($0.url) == entry.sourceKey })?.url
        let fallback = usePost ? entry.post.flatMap { Self.webURL($0) } : nil
        let clip = PricoveryClip(url:fallback?.absoluteString ?? entry.target,title:entry.title,thumbnail:nil,
                                 kind:fallback == nil ? entry.kind : nil,
                                 accountSource:source,linkedVideo:entry.linked,siteLabel:entry.siteLabel)
        clips = [clip]
        selected = clip.id
        setEnabled(true)
        Diagnostics.note("bookmark.replay")
        return true
    }
    private var enabled = false
    private var source: URL?
    private let prefs = UserDefaults.standard
    private static let performanceLog = Logger(subsystem: "Pricovery", category: "performance")
    private let mediaSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.httpCookieStorage = nil
        config.urlCache = nil
        return URLSession(configuration: config)
    }()
    private func key(_ url: URL, _ route: String) -> String {
        "pricovery.route." + profileID.uuidString + "." + (url.host?.lowercased() ?? "unknown") + "." + route
    }
    private func reward(_ url: URL, _ route: String, _ amount: Int) {
        guard !replaying else { return }
        let k = key(url, route)
        prefs.set(max(-8, min(8, prefs.integer(forKey: k) + amount)), forKey: k)
    }
    static func webURL(_ value: String) -> URL? {
        guard let u = URL(string: value.trimmingCharacters(in: .whitespacesAndNewlines)),
              ["https", "http"].contains(u.scheme?.lowercased() ?? ""),
              u.host != nil, u.user == nil, u.password == nil else { return nil }
        return u
    }
    // Only the user-entered address may omit its scheme. Extracted links remain strict HTTP(S).
    static func sourceInputURL(_ value: String) -> URL? {
        let input = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = webURL(input) { return url }
        guard !input.contains("://"), !input.contains(where: { $0.isWhitespace }),
              let candidate = webURL("https://" + input),
              let host = candidate.host, host.contains(".") else { return nil }
        return candidate
    }
    func imagesHidden(for source: URL) -> Bool {
        activeProfile.sources.first(where:{ $0.url == source.absoluteString })?.hideImages == true
    }

    private func withoutGalleryImages(_ clip: PricoveryClip) -> PricoveryClip? {
        guard let gallery = clip.gallery else { return clip.isImage ? nil : clip }
        let videos = gallery.filter { !$0.isImage }
        guard let first = videos.first else { return nil }
        var result = clip.isImage ? first : clip
        result.accountSource = clip.accountSource
        result.galleryID = clip.galleryID ?? clip.id
        result.gallery = videos
        result.postLink = clip.postLink ?? result.postLink
        result.child = videos.firstIndex(where:{ $0.url == result.url }) ?? 0
        return result
    }

    func setImagesHidden(_ hidden: Bool, for source: URL) {
        guard let profile = profiles.firstIndex(where:{ $0.id == profileID }),
              let slot = profiles[profile].sources.firstIndex(where:{ $0.url == source.absoluteString }) else { return }
        var updated = profiles
        updated[profile].sources[slot].hideImages = hidden
        guard persistProfiles(updated) else { message = "Could not save the image preference."; return }
        profiles = updated
        clearWarmCache(source.absoluteString)
        if hidden {
            let origin = source.absoluteString
            let replacements = pages.filter { $0.accountSource == origin && $0.isImage && $0.gallery != nil }
                .compactMap(withoutGalleryImages)
            reconcileCorrection(source,plan:SitePrivacy.rules(entryURL(source),profileID).continuation ?? FeedContinuation())
            for index in clips.indices where clips[index].accountSource == origin && clips[index].gallery != nil {
                if let clip = withoutGalleryImages(clips[index]) { clips[index] = clip }
            }
            for index in pending.indices where pending[index].accountSource == origin && pending[index].gallery != nil {
                if let clip = withoutGalleryImages(pending[index]) { pending[index] = clip }
            }
            if !replacements.isEmpty { append(replacements) }
        } else {
            cancelRefill(source)
            cursors.removeValue(forKey:source)?.close()
            retryListing(source)
        }
    }

    func sourceMovements(_ source: URL) -> [FeedDirection] {
        let plan = SitePrivacy.rules(entryURL(source),profileID).continuation ?? FeedContinuation()
        return plan.movements
    }

    func setSourceMovements(_ directions: [FeedDirection], for source: URL) -> Bool {
        guard activeProfile.sources.contains(where:{ $0.url == source.absoluteString }) else { return false }
        let page = entryURL(source)
        var rules = SitePrivacy.rules(page,profileID)
        var plan = rules.continuation ?? FeedContinuation.pattern(page)
        plan.setMovements(directions)
        rules.continuation = plan
        guard SitePrivacy.save(rules,page,profileID) else { return false }
        cursors[source]?.draftRules = nil
        return true
    }

    func shareDestination(_ clip: PricoveryClip) -> (URL, Bool)? {
        let owner = clip.accountSource.flatMap(Self.webURL)
        let listing = owner.flatMap { PricoveryProfilePolicy.listingURL(entryURL($0)) }
        let original = owner.flatMap(PricoveryProfilePolicy.listingURL)
        if let post = PricoveryProfilePolicy.youtubePlaybackPost(clip.url,attributedPost:clip.postLink) {
            return (post,true)
        }
        if let post = Self.webURL(clip.postLink ?? clip.url).flatMap(PricoveryProfilePolicy.threadsPost) {
            return (post,true)
        }
        for raw in [clip.postLink,clip.originalPage,clip.url] {
            guard let raw, let url = Self.webURL(raw), let clean = PricoveryProfilePolicy.listingURL(url),
                  clean != listing, clean != original, clean.path != "/" || clean.query != nil,
                  !["mp4","mov","m4v","m3u8","jpg","png","webp","jpeg"].contains(clean.pathExtension.lowercased()),
                  url.host?.lowercased() == owner?.host?.lowercased() else { continue }
            return (clean,true)
        }
        if let asset = downloadURL(clip), asset.scheme == "https", asset.user == nil, asset.password == nil,
           asset.port == nil, asset.query == nil, asset.fragment == nil, asset != owner,
           !PricoveryProfilePolicy.isYouTube(asset) {
            return (asset,true)
        }
        return (listing ?? original).map { ($0,false) }
    }

    func entryURL(_ source: URL) -> URL {
        guard let item = activeProfile.sources.first(where:{ $0.url == source.absoluteString }),
              let page = item.taughtPage.flatMap(Self.webURL),
              page.scheme == "https", page.port == nil,
              source.host?.lowercased() == page.host?.lowercased() else { return source }
        // Older lessons dropped list= while the original source sometimes
        // still has it. Recover only the user's original, sanitized entry.
        if PricoveryProfilePolicy.playlistID(source), !PricoveryProfilePolicy.playlistID(page),
           let original = PricoveryProfilePolicy.listingURL(source), PricoveryProfilePolicy.playlistID(original) {
            return original
        }
        return page
    }
    // A redirect to a different host must never inherit extraction permission.
    private func ownerURL(_ page: URL) -> URL? {
        guard let entry = PricoveryProfilePolicy.listingURL(page) else { return nil }
        if let same = activeProfile.sources.first(where:{ $0.url == entry.absoluteString || $0.listing == entry.absoluteString }) {
            return Self.webURL(same.url)
        }
        // Detail pages may inherit a source only when its configured listing
        // explicitly owns that path. An unrelated same-host page has no owner.
        if let source, let configured = activeProfile.sources.first(where:{ $0.url == source.absoluteString }),
           let listing = Self.webURL(configured.listing),
           PricoveryProfilePolicy.feedEntry(start:listing,current:entry) == listing { return source }
        return entry
    }
    func browserSessionAllowed(_ page: URL) -> Bool {
        guard let owner = ownerURL(page) else { return false }
        return isSessionEnabled(owner.absoluteString)
    }
    @discardableResult
    func rememberLesson(_ page: URL, session: Bool?, demonstration: Set<String>? = nil,
                        configuredOwner: URL? = nil) -> URL? {
        guard let entry = PricoveryProfilePolicy.listingURL(page),
              let i = profiles.firstIndex(where:{ $0.id == profileID }) else { return nil }
        let owner: URL
        if let configuredOwner {
            let address = configuredOwner.absoluteString
            let current = profiles[i].sources.first { $0.url == address }
            guard (current != nil || configuredOwner == entry),
                  current.map({ $0.listing == entry.absoluteString || $0.url == entry.absoluteString }) ?? true,
                  !profiles[i].sources.contains(where:{ $0.url != address && ($0.listing == entry.absoluteString || $0.url == entry.absoluteString) }) else {
                message = "This listing belongs to a different source."
                return nil
            }
            owner = configuredOwner
        } else if demonstration != nil {
            // Teach this exact listing, never reuse an unrelated same-host source.
            owner = profiles[i].sources.first(where:{ $0.url == entry.absoluteString || $0.listing == entry.absoluteString })
                .flatMap { Self.webURL($0.url) } ?? entry
        } else {
            guard let existing = ownerURL(page) else { return nil }
            owner = existing
        }
        var updated = profiles
        if !updated[i].sources.contains(where:{ $0.url == owner.absoluteString }) {
            updated[i].sources.append(PricoverySource(url:owner.absoluteString))
        }
        guard let j = updated[i].sources.firstIndex(where:{ $0.url == owner.absoluteString }) else { return nil }
        let old = updated[i].sources[j]
        updated[i].sources[j].taughtPage = entry.absoluteString
        if let session { updated[i].sources[j].useSession = session }
        if let demonstration {
            updated[i].sources[j].enabled = true
            updated[i].sources[j].demonstrationKeys = (old.demonstrationKeys ?? []).union(demonstration)
        }
        guard persistProfiles(updated) else { message = "Could not save this source. Try again."; return nil }
        chosen = true
        profiles = updated
        if old != updated[i].sources[j] {
            cancelRefill(owner)
            cursors.removeValue(forKey:owner)?.close()
            cursorOrder.removeAll { $0 == owner }
            restarts.removeAll { $0 == owner }
            resetListings(owner)
            refillMisses[owner] = nil
        }
        prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile")
        library?.sync(profiles,current:profileID)
        source = owner
        report(owner,.saved)
        return owner
    }

    func applyLessonEdit(_ old: SitePrivacy.SiteRecord, _ new: SitePrivacy.SiteRecord, profile: UUID) -> Bool {
        guard profile == profileID, let i = profiles.firstIndex(where:{ $0.id == profile }),
              SitePrivacy.records(profile,pages:old.pages,sources:profiles[i].sources).first(where:{ $0.host == old.host })?.starts == old.starts else { return false }
        let removed = Set(old.starts.map(\.url)).subtracting(new.starts.map(\.url))
        var updated = profiles
        for index in updated[i].sources.indices where removed.contains(updated[i].sources[index].url) {
            updated[i].sources[index].taughtPage = nil
            updated[i].sources[index].demonstrationKeys = nil
        }
        guard updated == profiles || persistProfiles(updated) else { return false }
        guard SitePrivacy.update(old,new,profile:profile) else {
            if updated != profiles { _ = persistProfiles(profiles) }
            return false
        }
        for item in profiles[i].sources {
            guard let owner = Self.webURL(item.url), owner.host?.lowercased() == old.host else { continue }
            if removed.contains(item.url), let page = Self.webURL(item.listing) { SitePrivacy.clearScopedPair(page,profile) }
            cancelRefill(owner)
            cursors.removeValue(forKey:owner)?.close()
            cursorOrder.removeAll { $0 == owner }
            restarts.removeAll { $0 == owner }
            resetListings(owner)
            refillMisses[owner] = nil
        }
        profiles = updated
        library?.sync(profiles,current:chosen ? profileID : nil)
        message = "Website lessons updated. Refresh Tapes to use the changes."
        return true
    }
    var browserOwner: URL? { source }
    func teach(_ clip: PricoveryClip, as issue: Correction) {
        guard let page = Self.webURL(clip.accountSource ?? clip.originalPage ?? clip.sourceURL) else { return }
        openBrowser(page,correction:issue)
    }
    func pairFromFeed(_ clip: PricoveryClip) -> PairSnapshot? {
        guard selected == clip.id,
              let owner = clip.accountSource, let entry = Self.webURL(owner), enabledSource(owner) else { return nil }
        var rows = pages.filter { $0.accountSource == owner }
        var seed:PricoveryClip?
        let imageAddress = ["jpg","jpeg","png","webp","gif","heic","avif"].contains(URL(string:clip.url)?.pathExtension.lowercased() ?? "")
        if clip.isImage || images[clip.id] != nil || imageAddress {
            var photo = clip; photo.kind = "image"; photo.gallery = nil; seed = photo
        }
        else if let cover = clip.thumbnail, Self.webURL(cover) != nil {
            seed = .init(url:cover,title:clip.title,thumbnail:nil,kind:"image",accountSource:owner,postLink:clip.postLink,siteLabel:clip.siteLabel,cardEvidence:clip.cardEvidence)
        }
        if let seed, let stream = seed.cardEvidence?.videoURL, !excluded(stream),
           !rows.contains(where:{ !$0.isImage && downloadURL($0) == stream }) {
            rows.insert(PricoveryClip(url:stream.absoluteString,title:clip.title,thumbnail:seed.url,kind:"directVideo",
                accountSource:owner,mediaEvidence:true,postLink:seed.postLink,siteLabel:clip.siteLabel,cardEvidence:seed.cardEvidence),at:0)
        }
        var snapshot = PairSnapshot.make(entry:entry,profile:profileID,rows:rows,actual:{ self.downloadURL($0) },
            seed:seed,correctionID:clip.id,allowWithoutPairs:false)
        snapshot.feedGeneration = generation
        return snapshot
    }
    func correctSnapshotPair(_ snapshot: PairSnapshot, _ pair: SnapshotPair) -> Bool {
        guard profileID == snapshot.profile, snapshot.feedGeneration == generation,
              let origin = snapshot.correctionID, selected == origin,
              let originClip = clips.first(where:{ $0.id == origin }),
              let source = originClip.accountSource, source == snapshot.entry.absoluteString,
              activeProfile.sources.contains(where:{ $0.url == source && $0.isEnabled }),
              pair.video.accountSource == source, snapshot.contains(pair.poster,.init(clip:pair.video,actual:pair.actual)),
              pair.video.allowsPlayback(pair.actual), !excluded(pair.actual) else {
            message = "Feed changed. Choose the current thumbnail again."; return false
        }
        // A current image/attached cover maps its own slot. If current video
        // has no cover, choose an actual loaded photo from this same snapshot.
        let targetID = snapshot.seed != nil ? origin : pair.poster.id
        guard let index = clips.firstIndex(where:{ $0.id == targetID && $0.accountSource == source }),
              snapshot.seed != nil || clips[index].isImage else {
            message = "Choose a photo already loaded in this source."; return false
        }
        let old = clips[index]
        var replacement = pair.video
        replacement.galleryID = old.galleryID ?? old.id
        replacement.replayIdentity = old.replayIdentity
        replacement.thumbnail = pair.poster.url
        replacement.siteLabel = replacement.siteLabel ?? old.siteLabel
        replacement.postLink = pair.post?.absoluteString ?? pair.video.postLink
        replacement.linkedVideo = true
        replacement.previewURLs = Array(Set((replacement.previewURLs ?? []) + [pair.poster.url]).prefix(16))
        replacement.evidencePath = "Explicit thumbnail → verified full video"
        if var children = old.gallery, children.indices.contains(old.child ?? 0) {
            var child = replacement; child.galleryID = nil; child.replayIdentity = nil; child.child = nil
            children[old.child ?? 0] = child
            replacement.gallery = children; replacement.child = old.child
        }
        let lessonEntry = entryURL(snapshot.entry)
        var rules = SitePrivacy.rules(lessonEntry,profileID)
        var plan = rules.continuation ?? FeedContinuation.learn(entry:lessonEntry,post:nil,motion:.auto)
        plan.recordManualPairs([pair],entry:snapshot.entry)
        let verified = FeedPairPolicy.match(poster:pair.poster,video:pair.video,actual:pair.actual,entry:snapshot.entry)
        if let (post,group) = verified {
            let shape = FeedContinuation.pattern(post)
            plan.route = shape.route; plan.idKey = shape.idKey
            plan.thumbnailGroup = group; plan.explicitThumbnailPair = true
        }
        rules.continuation = plan
        guard SitePrivacy.writeLesson([lessonEntry],profile:profileID,{
            SitePrivacy.save(rules,lessonEntry,profileID) ? true : nil
        }) == true else {
            message = "Could not save this pair. Try again."
            return false
        }
        let duplicate = pair.video.id
        if let other = clips.first(where:{ $0.accountSource == source && $0.id == duplicate && $0.id != targetID && $0.id != origin }) {
            players.removeValue(forKey:other.id)?.pause()
            images[other.id] = nil
        }
        replaceMedia(at:index,with:replacement,verifiedURL:pair.actual,verifiedPlayer:pair.verifiedPlayer)
        clips.removeAll { $0.accountSource == source && $0.id == duplicate && $0.id != targetID && $0.id != origin }
        pending.removeAll { $0.accountSource == source && $0.id == duplicate && $0.id != targetID && $0.id != origin }
        stableIDs.insert(replacement.stableKey); seenIDs.insert(replacement.url)
        reconcileCorrection(snapshot.entry,plan:plan,skip:replacement.id)
        if verified != nil { cursors[snapshot.entry]?.taughtReplay = true }
        message = verified != nil || plan.cardAction(pair.poster) == .pair ?
            "Thumbnail corrected. Matching cards in this source will be checked for their full videos." :
            "This pair is saved for this item only. Open Original, label title, thumbnail and full video, then Check current post to verify matching posts."
        return true
    }
    fileprivate func isTeachingExcluded(_ clip: PricoveryClip) -> Bool { isExcluded(clip) }
    fileprivate func teachingSourcePaused(_ owner: URL) -> Bool { !enabledSource(owner.absoluteString) }
    func openBrowser(_ url: URL, correction: Correction? = nil, pair: PricoveryClip? = nil,
                     openOriginal: Bool = false, post: URL? = nil, liveWeb: WKWebView? = nil) {
        originalWebsite = nil
        originalWebsiteWeb = liveWeb
        if openOriginal {
            let listing = entryURL(url)
            if let liveWeb { originalWebsite = liveWeb.url }
            else if let post, let safe = PricoveryProfilePolicy.listingURL(post),
               safe.host?.lowercased() == listing.host?.lowercased() { originalWebsite = safe }
            else { originalWebsite = listing }
        }
        self.correction = correction
        pairingSeed = pair
        Diagnostics.note("browser.explicit")
        source = url
        browserURL = entryURL(url)
    }
    private func followSelectedSource(_ clip: PricoveryClip, earlier: Bool) {
        shadowFollow?.cancel()
        shadowFollow = nil
        guard !replaying, automatic, let owner = clip.accountSource.flatMap(Self.webURL) else { return }
        if directTapeProofs[clip.id] != nil {
            if shadowSlot.isIdle { for other in Array(cursors.keys) { parkShadow(other) } }
            return
        }
        let profile = profileID, token = generation
        shadowFollow = Task { @MainActor [weak self] in
            let delay: UInt64 = self?.directIdentity(clip,owner:owner) == nil ? 250 : 850
            do { try await Task.sleep(nanoseconds:delay*1_000_000) } catch { return }
            guard let self, self.enabled, !self.exploreBrowsing, self.selected == clip.id,
                  self.directTapeProofs[clip.id] == nil else { return }
            _ = await self.alignShadow(clip,owner:owner,profile:profile,token:token,earlier:earlier)
        }
    }

    fileprivate func tapeSelection(_ clip: PricoveryClip) -> PricoveryTapeSelection {
        .init(profile:profileID,generation:generation,id:clip.id,resource:clip.url,revision:selectionRevision)
    }

    fileprivate func ownsTapeSelection(_ selection: PricoveryTapeSelection) -> Bool {
        selection.matches(profile:profileID,generation:generation,id:selected,
                          resource:pages.first(where:{ $0.id == selected })?.url,revision:selectionRevision)
    }

    fileprivate func alignSelectedShadow(_ clip: PricoveryClip, owner: URL) async -> WKWebView? {
        await alignShadow(clip,owner:owner,profile:profileID,token:generation,explicit:true)
    }

    private func alignShadow(_ clip: PricoveryClip, owner: URL, profile: UUID, token: UUID,
                             explicit: Bool = false, earlier: Bool = false) async -> WKWebView? {
        let selection = PricoveryTapeSelection(profile:profile,generation:token,id:clip.id,
                                                resource:clip.url,revision:selectionRevision)
        @MainActor func current() -> Bool {
            !Task.isCancelled && self.ownsTapeSelection(selection) &&
                self.enabled && !self.exploreBrowsing && (explicit || self.directTapeProofs[clip.id] == nil)
        }
        guard current(), let lease = await acquireShadow(owner,profile:profile,token:token,explicit:explicit,needed:current)
        else { return nil }
        defer { releaseShadow(lease) }
        guard current() else { return nil }
        let scanner: PortraitScanner
        if let existing = cursors[owner], existing.livePage(profile:profile) != nil { scanner = existing }
        else {
            parkShadow(owner)
            let fresh = newScanner(owner)
            fresh.onDirect = nil
            let entry = entryURL(owner)
            var gated = false
            _ = await fresh.begin(entry,profile:profile,signedIn:isSessionEnabled(owner.absoluteString) && entry.host == owner.host,
                                  onGate:{ gated = true },load:sourcePageLoader ?? { web,page in
                                      web.load(URLRequest(url:page,timeoutInterval:8))
                                  })
            guard current(), !gated, fresh.livePage(profile:profile) != nil else { fresh.close(); return nil }
            let focused = focusedCheckpoints[owner].flatMap { $0.id == clip.id ? $0.position : nil }
            if let saved = focused ?? shadowCheckpoints[owner] { await fresh.restore(saved,profile:profile) }
            guard current() else { fresh.close(); return nil }
            retainCursor(fresh,for:owner)
            scanner = fresh
        }
        let exact = FeedPairPolicy.post(clip,entry:entryURL(owner))
        guard current(), let web = await scanner.locateTape(clip,post:exact,profile:profile,earlier:earlier,current:current),
              current(), cursors[owner] === scanner else { return nil }
        if let position = await scanner.currentCheckpoint(profile:profile), current() {
            focusedCheckpoints[owner] = (clip.id,position)
        }
        await enrichFromShadow(clip,post:exact,on:web,current:current)
        return current() && cursors[owner] === scanner ? web : nil
    }

    private func enrichFromShadow(_ clip: PricoveryClip, post: URL?, on web: WKWebView,
                                  current: @MainActor () -> Bool) async {
        guard current(), let page = web.url, let snapshot = await PortraitScanner.read(web),
              current(), web.url == page else { return }
        let stillExact = await SitePrivacy.run(web,PortraitScanner.exactTape,arguments:[
            "expected":page.absoluteString,"resource":clip.url,"post":post?.absoluteString ?? "","focus":false
        ],as:Bool.self)
        guard stillExact == true, current(), web.url == page else { return }
        let exact = snapshot.items.filter { item in
            guard item.isImage == clip.isImage else { return false }
            if item.url == clip.url { return true }
            guard let post, let observed = item.postLink.flatMap(Self.webURL) else { return false }
            return PricoveryProfilePolicy.listingURL(observed) == post
        }
        guard exact.count == 1, let observation = exact.first,
              let index = clips.firstIndex(where:{ $0.id == clip.id && $0.url == clip.url }),
              !isExcluded(observation) else { return }
        let old = clips[index]
        var updated = old
        if observation.labelledTitle == true || old.displayTitle.isEmpty || old.title == old.url { updated.title = observation.title }
        if observation.labelledCaption == true || old.displayCaption == nil { updated.caption = observation.caption }
        if old.creator == nil { updated.creator = observation.creator }
        if old.tags?.isEmpty != false { updated.tags = observation.tags }
        if !old.isImage, observation.url == old.url, observation.mediaEvidence == true,
           ["video.currentSrc","Video source","Labelled full video","Taught video"].contains(observation.evidencePath ?? "") {
            // The scanner's active media node owns its poster. A separate photo
            // only contributes through the existing verified card pairing.
            updated.thumbnail = observation.thumbnail ?? old.thumbnail
        }
        if updated != old { clips[index] = updated }
    }

    fileprivate func retainedOriginal(_ owner: URL) -> WKWebView? {
        guard enabledSource(owner.absoluteString), refills[owner] == nil else { return nil }
        return cursors[owner]?.livePage(profile:profileID)
    }

    fileprivate func verifiedOriginal(_ clip: PricoveryClip, owner: URL, focus: Bool = false) async -> WKWebView? {
        guard let web = retainedOriginal(owner), let page = web.url,
              page.host == owner.host else { return nil }
        let script = PricoveryWebsiteControl.mediaIdentity + """
        if(!mediaTarget)return false;
        if(focus)mediaTarget.scrollIntoView({block:'center',inline:'center',behavior:'instant'});
        return mediaTarget.isConnected;
        """
        let match = await SitePrivacy.run(web,script,
            arguments:["expected":page.absoluteString,"resource":clip.url,"focus":focus],as:Bool.self)
        guard match == true, retainedOriginal(owner) === web, web.url == page else { return nil }
        return web
    }

    func openOriginal(_ clip: PricoveryClip, owner: URL) {
        let selection = tapeSelection(clip)
        Task { @MainActor in
            guard ownsTapeSelection(selection), enabledSource(owner.absoluteString) else { return }
            let destination = shareDestination(clip)
            let exact = PricoveryInterestVisit.post(destination?.0.absoluteString,source:owner.absoluteString)
                ?? directTapeProofs[clip.id]
            let live: WKWebView?
            if directTapeProofs[clip.id] != nil { live = nil }
            else {
                message = "Locating this tape on the website…"
                live = await alignShadow(clip,owner:owner,profile:selection.profile,token:selection.generation,explicit:true)
            }
            guard ownsTapeSelection(selection), enabledSource(owner.absoluteString) else { return }
            let matching = live.flatMap { retainedOriginal(owner) === $0 ? $0 : nil }
            message = matching == nil && exact == nil ? "Exact tape unavailable. Opening its source." : ""
            openBrowser(owner,openOriginal:true,post:exact,liveWeb:matching)
        }
    }

    fileprivate func sendWebsiteLike(_ clip: PricoveryClip, visit: PricoveryInterestVisit) {
        guard visit.signature != nil else {
            message = "Like saved. Hold the heart to identify this website’s Like button again."
            return
        }
        guard websiteLikes.count < 12 else { message = "Like saved. Website feedback queue is busy."; return }
        websiteLikes.append((clip,visit))
        guard websiteLikeWork == nil else { return }
        let token = generation
        websiteLikeWork = Task { @MainActor [weak self] in
            guard let self else { return }
            defer { if self.generation == token { self.websiteLikeWork = nil } }
            while !Task.isCancelled, self.generation == token, !self.websiteLikes.isEmpty {
                let (clip,visit) = self.websiteLikes.removeFirst()
                let signedIn = self.isSessionEnabled(visit.source)
                let valid: @MainActor () -> Bool = {
                    self.generation == token && self.profileID == visit.profile && self.enabled &&
                    self.enabledSource(visit.source) && self.isSessionEnabled(visit.source) == signedIn &&
                    self.library?.isLiked(clip,profile:visit.profile) == true &&
                    self.activeProfile.sources.contains { source in
                        source.url == visit.source && source.interestControls?[visit.intent.rawValue] == visit.taughtSelector &&
                        source.interestControlSignatures?[visit.intent.rawValue] == visit.signature
                    }
                }
                guard valid(), let owner = Self.webURL(visit.source) else { continue }
                if visit.mediaResource != nil, self.selected == clip.id, self.retainedOriginal(owner) == nil {
                    _ = await self.alignShadow(clip,owner:owner,profile:visit.profile,token:token,explicit:true)
                }
                guard valid(), let lease = await self.acquireShadow(owner,profile:visit.profile,token:token,needed:valid) else { continue }
                defer { self.releaseShadow(lease) }
                if self.selected == clip.id { self.message = "Like saved. Updating the website…" }
                let live: WKWebView?
                if visit.mediaResource == nil { live = self.retainedOriginal(owner) }
                else { live = await self.verifiedOriginal(clip,owner:owner) }
                let success: Bool
                if let web = live, let page = web.url, page == visit.post || visit.mediaResource != nil {
                    var anchored = visit
                    anchored.post = page
                    success = await PricoveryWebsiteControl.applyLike(anchored,on:web,valid:{
                        valid() && self.retainedOriginal(owner) === web
                    })
                } else if visit.mediaResource == nil {
                    self.parkShadow(owner)
                    success = await PricoveryWebsiteControl.loadAndLike(visit,signedIn:signedIn,valid:valid)
                } else { success = false }
                if self.generation == token, self.selected == clip.id,
                   self.library?.isLiked(clip,profile:visit.profile) == true {
                    self.message = success ? "Like saved. Website button shows liked." : "Like saved. Website Like couldn’t be confirmed."
                }
            }
        }
    }

    func releaseOriginal() {
        defer { originalWebsiteWeb = nil; if enabled { pump() } }
        guard let web = originalWebsiteWeb, web.url != originalWebsite, let owner = source,
              let scanner = cursors[owner], scanner.owns(web) else { return }
        cursors.removeValue(forKey:owner)?.close()
        cursorOrder.removeAll { $0 == owner }
        if !restarts.contains(owner) { restarts.append(owner) }
    }

    func discover(_ text: String, busy: Bool, focus: Bool = false) {
        guard !busy else { message = "Wait for the current download or package update."; return }
        guard let url = Self.sourceInputURL(text) else { message = "Enter a website or playlist URL."; return }
        chosen = true
        guard enabledSource(url.absoluteString) else { message = "Turn this source on in Sources first."; return }
        guard addSource(url) else { return }
        if focus { resetFeed() }
        source = url
        discoveryTask?.cancel()
        cancelRefills(resumeRounds:!focus && automatic)
        let token = UUID(), account = profileID
        generation = token
        loading = true
        message = ""
        discoveryTask = Task {
            let items = await fetch(url, profile: account, token: token)
            guard !Task.isCancelled, generation == token, profileID == account else { return }
            loading = false
            if !items.isEmpty { append(items) }
            else if automatic && (cursors[url]?.canAdvance == true || pageOffsets[url] != nil) {
                message = "Checking the next posts…"
            } else { message = "No playable media found. Teach the source or check Source diagnostics." }
            pump()
        }
    }
    func refresh(busy: Bool, manual: Bool = false) {
        guard chosen, !busy, !loading || manual else { return }
        let urls = activeProfile.sources.filter(\.isEnabled).compactMap { Self.webURL($0.url) }
        resetFeed() // New generation, top/selection reset; automatic append never calls this.
        for owner in urls {
            if let state=activity[owner.absoluteString] { activity[owner.absoluteString]=SourceActivity(number:state.number) }
        }
        guard !urls.isEmpty else {
            message = activeProfile.sources.isEmpty ? "Add a source to this profile first." : "All sources are off. Enable one in Sources."
            return
        }
        let token = generation, account = profileID
        let taught = Set(activeProfile.sources.filter { $0.isEnabled && $0.taughtFeed }.compactMap { Self.webURL($0.url) })
        loading = true
        if !manual { restoreWarmItems() } // warm start on open, not stale queue during explicit Refresh
        discoveryTask = Task { @MainActor in
            // Feed up to three independent WebKit scans. The interpreter still
            // has one owner. A slow site does not serialize the entire profile.
            var failed = 0
            await withTaskGroup(of: (Int,[PricoveryClip],Bool).self) { group in
                var cursor = 0
                while cursor < min(3,urls.count) {
                    let i = cursor
                    group.addTask { [weak self] in
                        if taught.contains(urls[i]) {
                            let received = await self?.startTaughtArrival(urls[i],profile:account,token:token) ?? false
                            return (i,[],received)
                        }
                        let items = await self?.fetch(urls[i],profile:account,token:token) ?? []
                        return (i,items,!items.isEmpty)
                    }
                    cursor += 1
                }
                while let (_,items,received) = await group.next() {
                    guard !Task.isCancelled, self.generation == token, self.profileID == account else {
                        group.cancelAll(); return
                    }
                    if !received { failed += 1 }
                    if !items.isEmpty { self.append(items) }
                    if cursor < urls.count {
                        let i = cursor
                        group.addTask { [weak self] in
                            if taught.contains(urls[i]) {
                                let received = await self?.startTaughtArrival(urls[i],profile:account,token:token) ?? false
                                return (i,[],received)
                            }
                            let items = await self?.fetch(urls[i],profile:account,token:token) ?? []
                            return (i,items,!items.isEmpty)
                        }
                        cursor += 1
                    }
                }
            }
            guard !Task.isCancelled, generation == token, profileID == account else { return }
            loading = false
            pump()
            if failed == urls.count && hasCandidates { message = "Checking the next posts…" }
            else if failed == urls.count { message = "No playable media. Check Source diagnostics or teach a source." }
            else if pages.isEmpty && withheld > 0 { message = "No new posts. Recently viewed items are hidden." }
            else if failed > 0 { message = "\(failed) source(s) need attention." }
        }
    }
    private static let feedIDKeys: Set<String> = ["id","v","vid","video_id","videoid","clip_id","reel_id"]
    static func emptyQueryFeed(_ url: URL) -> Bool {
        guard queryFeed(url), let args = URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems else { return false }
        return !args.contains { feedIDKeys.contains($0.name.lowercased()) && !($0.value ?? "").isEmpty }
    }
    static func queryFeed(_ url: URL) -> Bool {
        guard ["video","videos","watch","reel","reels","shorts","clip","clips","play","view","player"].contains(url.lastPathComponent.lowercased()),
              let items = URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems else { return false }
        return items.contains { feedIDKeys.contains($0.name.lowercased()) }
    }
    private func fetch(_ url: URL, profile: UUID, token: UUID, offset: Int = 0, playlistOnly: Bool = false, collection: URL? = nil) async -> [PricoveryClip] {
        guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
        guard enabledSource(url.absoluteString) else { return [] }
        let directSource = usesDirectSource(url)
        let threadsPost = PricoveryProfilePolicy.threadsPost(url)
        let learned = threadsPost == nil && !directSource && activeProfile.sources.contains { $0.url == url.absoluteString && $0.taughtPage != nil }
        let playlist = PricoveryProfilePolicy.playlist(entryURL(url)) || collection != nil
        if !playlistOnly, offset == 0, !playlist,
           let post = PricoveryProfilePolicy.youtubePlaybackPost(url.absoluteString) {
            let isShort = PricoveryProfilePolicy.shortWatchPage(post) != nil
            return [PricoveryClip(url:post.absoluteString,title:isShort ? "YouTube Short" : "YouTube video",
                thumbnail:nil,accountSource:url.absoluteString,portraitHint:isShort,mediaEvidence:true,
                linkedVideo:true,postLink:post.absoluteString,evidencePath:"YouTube post ID")]
        }
        if !playlistOnly && offset == 0 && learned && !playlist {
            var stopped = false
            let rows = await scanListing(url,profile:profile,signedIn:isSessionEnabled(url.absoluteString),
                                         token:token,onGate:{ stopped = true })
            guard !Task.isCancelled, generation == token, profileID == profile else { return [] }
            if stopped { report(url,.prompt); review(url); return [] }
            if !rows.isEmpty {
                return order(rows.map { row in var item = row; item.accountSource = url.absoluteString; return item })
            }
            // The teaching-only source replays its own learned path. Do not mix in
            // unrelated generic extractor results when the first DOM is all examples.
            if activeProfile.sources.first(where:{ $0.url == url.absoluteString })?.taughtFeed == true { return [] }
            Diagnostics.note("lesson.empty")
        }
        var direct = PricoveryClip(url: url.absoluteString, title: url.lastPathComponent, thumbnail: nil)
        direct.accountSource = url.absoluteString
        direct.evidencePath = "Source URL"
        if direct.isImage { return [direct] }
        if ["mp4", "m4v", "mov", "m3u8"].contains(url.pathExtension.lowercased()) {
            direct.kind = "directVideo"
            return [direct]
        }
        let extractScore = prefs.integer(forKey: key(url, "extractor"))
        let galleryScore = prefs.integer(forKey: key(url, "gallery"))
        // A prior browser success must not permanently suppress future extraction attempts.
        let authorized = isSessionEnabled(url.absoluteString)
        var gated = false
        var scanned: [PricoveryClip] = []
        let parts = url.pathComponents.filter { $0 != "/" }
        let listing = parts.isEmpty || parts.first?.hasPrefix("@") == true || ["videos", "shorts", "reels", "feed", "explore", "clips", "trending", "spotlight", "popular", "gallery", "discover", "home"].contains(url.lastPathComponent.lowercased()) || (parts.count == 2 && ["r", "channel", "user", "tag", "topics"].contains(parts.first?.lowercased() ?? ""))
        let shortSection = ["shorts", "reels", "reel", "spotlight", "foryou", "short-videos", "shortvideos", "vertical", "clips"].contains(url.lastPathComponent.lowercased())
        let pageLink = ["watch","reel","video","videos","shorts","clip","status"].contains(parts.first?.lowercased() ?? "") && (parts.count > 1 || url.query != nil)
        let scanFirst = !directSource && threadsPost == nil && url.scheme == "https" && url.port == nil &&
            (!pageLink || listing || shortSection || Self.queryFeed(url) || SitePrivacy.rules(url, profile).media != nil ||
             !SitePrivacy.fields(entryURL(url),profile).isEmpty || prefs.integer(forKey: key(url, "play.dom")) > 0)
        if !playlistOnly && offset == 0 && scanFirst && !learned && !playlist {
            let found = await scanListing(url, profile: profile, signedIn: authorized, token:token, onGate: { gated = true })
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            if gated { report(url,.prompt); review(url); return [] }
            scanned = found.map { item in var copy = item; copy.accountSource = url.absoluteString; return copy }
            Diagnostics.note("scan", scanned.count)
            if !scanned.isEmpty && SitePrivacy.rules(url,profile).previewMode == "linked" { return order(scanned) }
            if shortSection || Self.queryFeed(url) {
                // Posters and app artwork are not evidence of playable reels.
                scanned.removeAll { $0.isImage && $0.taught != true && $0.postLink == nil && $0.gallery == nil && $0.evidencePath != "Full image link" }
            }
            if scanned.contains(where: { $0.taught == true }) { return order(scanned) }
            if scanned.contains(where: { $0.mediaEvidence == true }) { return order(scanned) }
            if !shortSection && !scanned.isEmpty && scanned.contains(where: { $0.portraitRank == 0 || $0.kind == "directVideo" }) { return order(scanned) }
            if shortSection {
                let vertical = scanned.filter { $0.portraitRank == 0 && $0.url != url.absoluteString }
                if !vertical.isEmpty { return order(vertical + scanned.filter { $0.kind == "directVideo" && $0.portraitRank != 0 }) }
                scanned.removeAll { $0.url == url.absoluteString }
            }
            if scanned.contains(where: { $0.portraitRank == 0 }) { return order(scanned) }
        }
        let entry = collection ?? threadsPost ?? entryURL(url)
        if FeedContinuation.shortsRoot(entry) {
            if scanned.isEmpty && cursors[url]?.canAdvance != true { review(url) }
            return order(scanned)
        }
        let cookieFile = await PricoverySessions.temporaryCookieFile(profileID: profile, url: entry,
            authorized: authorized && entry.host?.lowercased() == url.host?.lowercased())
        defer { PricoverySessions.remove(cookieFile) }
        guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
        let routes = playlistOnly || offset > 0 || PricoveryProfilePolicy.playlist(entry) ? ["extractor"] : galleryScore > extractScore ? ["gallery", "extractor"] : ["extractor", "gallery"]
        for route in routes {
            // Release the interpreter before other routes or WebKit fallback.
            guard await Self.acquirePython() else { return [] }
            defer { Self.pythonBusy = false }
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            var items: [PricoveryClip] = []
            if route == "extractor" {
                let raw = await PythonFlowRunner.pricoveryDiscover(url: entry.absoluteString, resolve: false, cookieFilePath: cookieFile?.path, pageOffset: offset)
                guard !Task.isCancelled, token == generation, profile == profileID else { return [] }
                let response = try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8))
                items = response?.items ?? []
                if collection == nil && response?.items != nil { probedListings.insert(url) }
                if offset > 0 { Diagnostics.note("refill.page", offset / 30) }
                pageOffsets[url] = automatic && response?.more == true ? offset + 30 : nil
                report(url,.extractorPage)
                if response == nil || response?.error != nil && response?.items == nil { report(url,.extractorError) }
                else if response?.more == false { report(url,.extractorEnd) }
                if items.isEmpty && response?.error != nil { Diagnostics.note("extractor.empty") }
            } else {
                let gallery = await PythonFlowRunner.resolveGallery(url: url.absoluteString, cookieFilePath: cookieFile?.path, packageSourceJSON: "{}", liveLogFD: nil)
                items = gallery.items.filter { $0.mediaType == .image || $0.mediaType == .video }.prefix(40).map {
                    PricoveryClip(url: $0.url, title: $0.title, thumbnail: $0.thumbnailURL, kind: $0.mediaType == .image ? "image" : "directVideo", originalPage: url.absoluteString)
                }
            }
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            let skipDirectory = shortSection || Self.emptyQueryFeed(url) || playlistOnly || playlist
            let valid = items.filter {
                Self.webURL($0.url) != nil && (!skipDirectory || ($0.url != url.absoluteString && $0.url != entry.absoluteString))
            }.map { item in
                var item = item
                item.accountSource = url.absoluteString
                item.evidencePath = route == "gallery" ? "Gallery extraction" : "yt-dlp listing"
                if route == "extractor", playlist, !item.isImage {
                    item.linkedVideo = true
                    if let cover = item.thumbnail { item.previewURLs = [cover] }
                }
                return item
            }
            Diagnostics.note("discovery." + route, valid.count)
            reward(url, route, valid.isEmpty ? -1 : 1)
            if !valid.isEmpty {
                // A single resolved watch page can still expose more posts in its player.
                if automatic, !playlistOnly, (playlist || (!scanFirst && !learned)), url.scheme == "https",
                   url.port == nil, pageOffsets[url] == nil, !restarts.contains(url) {
                    restarts.append(url)
                }
                return order(valid + scanned)
            }
        }
        if playlistOnly { return [] }
        if !directSource && offset == 0 && scanned.isEmpty && (playlist || (!scanFirst && !learned)) {
            let other = await scanListing(url, profile: profile, signedIn: authorized, token:token, onGate: { gated = true })
            guard !Task.isCancelled, generation == token, profileID == profile else { return [] }
            if gated { report(url,.prompt); review(url); return [] }
            scanned = other.map { item in var copy = item; copy.accountSource = url.absoluteString; return copy }
        }
        if scanned.isEmpty {
            Diagnostics.note("source.empty")
            if offset == 0 && cursors[url]?.canAdvance != true && pageOffsets[url] == nil { review(url) }
        }
        return order(scanned)
    }
    private func order(_ clips: [PricoveryClip]) -> [PricoveryClip] {
        let current = activeProfile
        let vertical = preferVertical
        return ranking.ordered(clips, profile: current, vertical: vertical)
    }
    func append(_ items: [PricoveryClip], refillAttempt: UUID? = nil) {
        let pendingIDs = Set(pending.map(\.id))
        queuedRefillAttempt = queuedRefillAttempt.filter { pendingIDs.contains($0.key) }
        var accepted: [PricoveryClip] = []
        // Publish totals per source and reason, not a view invalidation for each candidate.
        var counters: [String:[FeedEvent:Int]] = [:]
        var hiddenCount = 0
        func count(_ clip: PricoveryClip, _ event: FeedEvent) {
            guard let source = clip.accountSource else { return }
            counters[source,default:[:]][event,default:0] += 1
        }
        let capacity = max(180,40 * min(6,activeProfile.sources.filter(\.isEnabled).count))
        let hideSeen = !showSeen && (prefs.object(forKey:"pricovery.hideSeen") as? Bool ?? true)
        let disabled = Set(activeProfile.sources.filter { !$0.isEnabled }.map { $0.url })
        var learnedMedia=[String:FeedContinuation]()
        let demonstration = activeProfile.sources.reduce(into:[String:Set<String>]()) { values, source in
            if let keys = source.demonstrationKeys { values[source.url,default:[]].formUnion(keys) }
        }
        for owner in Set(items.compactMap(\.accountSource)) {
            if let source = Self.webURL(owner), let plan = SitePrivacy.rules(entryURL(source),profileID).continuation {
                learnedMedia[owner]=plan

            }
        }
        func videoKey(_ clip: PricoveryClip) -> String? {
            guard !clip.isImage, let source = clip.accountSource,
                  learnedMedia[source]?.cardRules?.contains(where:{ $0.action == .pair }) == true,
                  let media = LearnedMediaIdentity.digest(clip.url) else { return nil }
            return source + "|" + media
        }
        let existingVideos = (clips + pending)
        var videoPosts = [String:Set<String>]()
        var taughtVideos = Set<String>()
        func rememberVideo(_ clip: PricoveryClip) {
            guard let key = videoKey(clip) else { return }
            videoPosts[key,default:[]].insert(clip.postLink ?? "")
            if clip.evidencePath == "Learned thumbnail → Observed card video" { taughtVideos.insert(key) }
        }
        for item in existingVideos { rememberVideo(item) }
        for candidate in order(items) where pending.count + accepted.count < capacity {
            var clip = candidate
            let plan=candidate.accountSource.flatMap { learnedMedia[$0] }
            if plan?.excludedAd(candidate) == true { count(candidate,.excluded); continue }
            if plan?.suppressedPoster(candidate)==true {
                count(candidate,.pairedPosterSkipped);continue // no stableID is reserved for its paired video
            }
            if plan?.explicitPhoto(candidate)==true {
                if !candidate.isImage,let cover=candidate.thumbnail {
                    clip=PricoveryClip(url:cover,title:candidate.title,thumbnail:nil,kind:"image",originalPage:candidate.originalPage,accountSource:candidate.accountSource,tags:candidate.tags,mediaEvidence:true,postLink:candidate.postLink,creator:candidate.creator,caption:candidate.caption,evidencePath:"Marked as photo",siteLabel:candidate.siteLabel)
                } else { clip.evidencePath="Marked as photo";clip.linkedVideo=false;clip.mediaEvidence=true }
            } else if plan?.exactMediaPairs?.contains(where:{ $0.matchesVideo(candidate) })==true {
                // The resource is freshly observed by the current source, not a stored CDN URL.
                clip.evidencePath="Learned exact pair → fresh video"
            } else if let raw = candidate.accountSource, let plan, let owner = Self.webURL(raw),
               let upgraded = learnedCard(candidate,owner:owner,plan:plan) { clip = upgraded }
            guard Self.webURL(clip.url) != nil else { continue }
            if clip.isImage, clip.gallery == nil, clip.cardEvidence?.role == .thumbnail,
               plan?.explicitPhoto(clip) != true {
                count(clip,.excluded)
                continue
            }
            if let source = clip.accountSource.flatMap(Self.webURL), imagesHidden(for:source) {
                guard let filtered = withoutGalleryImages(clip) else { continue }
                clip = filtered
            }
            if let owner = clip.accountSource, disabled.contains(owner) { continue }
            if let owner = clip.accountSource, let keys = demonstration[owner],
               (PricoveryTeachingIdentity.excludes(candidate,keys) || PricoveryTeachingIdentity.excludes(clip,keys)) { count(clip,.demonstrationSkipped); continue }
            if isExcluded(clip) || (skipLive && clip.live == true) { count(clip,.excluded); continue }
            if clip.gallery == nil, clip.kind != "directVideo", clip.evidencePath != "yt-dlp listing",
               let raw = clip.accountSource, let owner = Self.webURL(raw),
               let listing = Self.webURL(clip.postLink ?? clip.url), enqueueCollection(listing,owner:owner) {
                continue
            }
            if let asset = videoKey(clip),
               taughtVideos.contains(asset) || clip.evidencePath == "Learned thumbnail → Observed card video",
               let seen = videoPosts[asset],
               clip.postLink == nil || seen.contains("") || seen.contains(clip.postLink ?? "") {
                count(clip,.pairedPosterSkipped)
                continue
            }
            let key = clip.stableKey
            if hideSeen, library?.recent(key:key,profile:profileID) == true { hiddenCount += 1; continue }
            if stableIDs.contains(key) { count(clip,.seenBefore); continue }
            guard seenIDs.insert(clip.id).inserted else { count(clip,.seenBefore); continue }
            stableIDs.insert(key)
            accepted.append(clip)
            rememberVideo(clip)
            if let owner = clip.accountSource, let refillAttempt, freshRefillAttempt[owner] == refillAttempt {
                queuedRefillAttempt[clip.id] = refillAttempt
            } else {
                queuedRefillAttempt[clip.id] = nil
            }
            count(clip,.queued)
        }
        if hiddenCount > 0 { withheld += hiddenCount }
        for (site,summary) in counters {
            guard let url = Self.webURL(site) else { continue }
            for event in [FeedEvent.seenBefore, .demonstrationSkipped, .pairedPosterSkipped, .excluded, .queued] {
                if let total = summary[event] { report(url,event,total) }
            }
        }
        if !accepted.isEmpty { pending.append(contentsOf:accepted) }
        if !accepted.isEmpty && pending.count > 1 {
            let appendOnly = accepted.contains { clip in
                clip.accountSource.flatMap(Self.webURL).flatMap { refills[$0]?.request?.appendOnly } == true
            }
            if !appendOnly { rankPending() }
            startAlternate()
        }
        if stableIDs.count > 1200 { stableIDs = Set(pages.map(\.stableKey)) }
        if seenIDs.count > 1200 {
            seenIDs = Set((clips + pending).map(\.id))
            learnedThisSession.formIntersection(seenIDs)
            quickSkips.formIntersection(seenIDs)
            engaged.formIntersection(seenIDs)
            reactions = reactions.filter { seenIDs.contains($0.key) }
        }
        pump()
    }
    // The verified player only crosses the sheet boundary in memory. A
    // refresh re-runs the saved listing method, never a saved CDN request.
    func canInstallReviewed(_ batch: ReviewedFeed, owner: URL) -> Bool {
        let origin = owner.absoluteString
        let item = batch.focus
        guard enabledSource(origin), let resource = Self.webURL(item.url),
              resource.scheme == "https", resource.port == nil,
              !isExcluded(item), !(skipLive && item.live == true) else { return false }
        if item.isImage {
            guard !imagesHidden(for:owner), batch.image != nil else { return false }
        } else {
            guard let actual = batch.actual, actual.scheme == "https", actual.port == nil,
                  actual.user == nil, actual.password == nil, !excluded(actual), item.allowsPlayback(actual),
                  let player = batch.player, player.status != .failed, player.currentItem?.status == .readyToPlay,
                  (player.currentItem?.asset as? AVURLAsset)?.url == actual else { return false }
        }
        return !pages.contains { $0.accountSource != origin && ($0.id == item.id || $0.stableKey == item.stableKey) }
    }
    @discardableResult
    func installReviewed(_ batch: ReviewedFeed, owner: URL, select: Bool = true) -> Bool {
        guard canInstallReviewed(batch,owner:owner) else { return false }
        let origin = owner.absoluteString
        var item = batch.focus
        let current = clips.first { $0.id == selected && $0.accountSource == origin }
        let matched = current.map { Self.matchesPreview($0,with:item) } ?? false
        let replacing = batch.replace && !matched
        item.accountSource = origin
        if let current, matched {
            item.galleryID = current.id
            item.postLink = item.postLink ?? item.url
            item.creator = item.creator ?? current.creator
            item.caption = item.caption ?? current.caption
            if item.tags?.isEmpty != false { item.tags = current.tags }
        }
        item.evidencePath = matched ? "Confirmed thumbnail → Previewed video" : "Verified feed preview"
        let all = pages
        guard !all.contains(where:{ $0.accountSource != origin && ($0.id == item.id || $0.stableKey == item.stableKey) }) else {
            return false
        }
        if !select, let player = batch.player {
            guard !all.contains(where:{ $0.id == item.id || $0.stableKey == item.stableKey }) else { return false }
            if let currentItem = player.currentItem { decodedItems.add(currentItem) }
            players[item.id] = player
            pinned[item.id] = batch.actual
            playbackRoutes[item.id] = "Verified feed preview"
            seenIDs.insert(item.id)
            stableIDs.insert(item.stableKey)
            admitValidated(item)
            return true
        }
        let anchor = current?.id ?? clips.first(where:{ $0.accountSource == origin })?.id
        let oldIndex = clips.firstIndex { $0.id == anchor } ?? clips.endIndex
        let stale = all.filter { clip in
            clip.accountSource == origin && (replacing || clip.id == item.id || clip.stableKey == item.stableKey)
        }
        let removed = Set(stale.map(\.id))
        let index = clips.prefix(oldIndex).filter { !removed.contains($0.id) }.count
        stop()
        for clip in stale {
            let id = clip.id
            players.removeValue(forKey:id)?.pause()
            captureJobs.removeValue(forKey:id)?.cancel()
            if let file = temporaryVideos.removeValue(forKey:id) { try? FileManager.default.removeItem(at:file) }
            firstFrames[id] = nil
            images[id] = nil
            pinned[id] = nil
            playbackRoutes[id] = nil
            rejected.remove(id)
            observed.remove(id)
            seenIDs.remove(id)
            stableIDs.remove(clip.stableKey)
        }
        frameOrder.removeAll { removed.contains($0) }
        pending.removeAll { removed.contains($0.id) }
        var visible = clips.filter { !removed.contains($0.id) }
        visible.insert(item,at:min(index,visible.count))
        if let player = batch.player {
            player.currentItem?.preferredForwardBufferDuration = PlaybackPolicy.bufferSeconds
            player.currentItem?.preferredPeakBitRate = playbackQuality == "saver" ? 1_200_000 : 0
            player.isMuted = mute
            if let current = player.currentItem, current.duration.seconds.isFinite,
               current.currentTime().seconds >= current.duration.seconds - 0.1 { player.seek(to:.zero) }
            players[item.id] = player
            playbackRoutes[item.id] = "Verified feed preview"
        }
        if let image = batch.image { images[item.id] = image }
        seenIDs.insert(item.id)
        stableIDs.insert(item.stableKey)
        clips = visible
        resumePaused = nil
        jump(item.id)
        for ignored in batch.ignored where ignored.stableKey != item.stableKey { block(ignored,domain:false) }
        report(owner,.queued)
        Diagnostics.note(matched ? "review.correct" : "review.activate",stale.count)
        return true
    }
    static func matchesPreview(_ current: PricoveryClip, with item: PricoveryClip) -> Bool {
        guard current.gallery == nil, !item.isImage, current.url != item.url else { return false }
        guard let post = current.postLink.flatMap(Self.webURL),
              let target = Self.webURL(item.postLink ?? item.url),
              let first = PricoveryProfilePolicy.listingURL(post),
              let second = PricoveryProfilePolicy.listingURL(target) else { return false }
        return first == second
    }
    func startBrowserFeed(_ request: BrowserFeed) {
        if request.itemOnly {
            guard profileID == request.profile, installReviewed(request.reviewed,owner:request.savedOwner ?? request.page) else {
                message = "Could not add that post. Check the preview again."
                return
            }
            return
        }
        var cursorHandedOff = false
        defer { if !cursorHandedOff { request.verifiedCursor?.close() } }
        guard profileID == request.profile,
              let owner = request.savedOwner ?? rememberLesson(request.page,session:request.useSession,demonstration:request.demonstrationKeys),
              activeProfile.sources.contains(where:{ $0.url == owner.absoluteString }) else { return }
        let origin = owner.absoluteString
        browserURL = nil
        guard enabledSource(origin) else { message = "Feed saved. Turn it on in Sources to load posts."; return }
        cancelRefill(owner)
        if loading {
            cancelRefills(resumeRounds:automatic)
            generation = UUID()
            discoveryTask?.cancel()
            loading = false
            for other in activeProfile.sources where other.url != origin && other.isEnabled {
                if let u = Self.webURL(other.url), cursors[u] == nil,
                   !clips.contains(where:{ $0.accountSource == other.url }),
                   !pending.contains(where:{ $0.accountSource == other.url }),
                   u.scheme == "https", !restarts.contains(u) { restarts.append(u) }
            }
        }
        reviewSites.removeAll { $0 == owner }
        cursors.removeValue(forKey:owner)?.close()
        cursorOrder.removeAll { $0 == owner }
        restarts.removeAll { $0 == owner }
        queuedRestores.remove(owner)
        resetListings(owner)
        refillMisses[owner] = 0
        message = request.demonstrationKeys != nil ? "Website taught. Looking for unseen posts…" : "Feed saved. Looking for posts…"
        let stamp = UUID()
        let token = generation
        if let demonstrations = request.demonstrationKeys {
            let lesson = SitePrivacy.rules(entryURL(owner),profileID).continuation
            let discard = pages.filter {
                $0.accountSource == origin &&
                    (PricoveryTeachingIdentity.excludes($0,demonstrations) || lesson?.suppressedPoster($0) == true || lesson?.excludedAd($0) == true)
            }
            let ids = Set(discard.map(\.id))
            if !ids.isEmpty {
                let priorSelection = selected
                if let priorSelection, ids.contains(priorSelection) { stop() }
                else { preloadTask?.cancel(); preloadTask = nil; validating = false }
                clips.removeAll { ids.contains($0.id) }
                pending.removeAll { ids.contains($0.id) }
                for clip in discard {
                    players.removeValue(forKey:clip.id)?.pause()
                    images[clip.id] = nil
                    pinned[clip.id] = nil
                    validatedIDs.remove(clip.id)
                }
                if let priorSelection, ids.contains(priorSelection) {
                    selected = clips.first?.id
                    activate(selected)
                }
            }
        }
        let installed = (request.demonstrationKeys == nil || request.reviewed.testedRules != nil) &&
            installReviewed(request.reviewed,owner:owner,select:request.reviewed.testedRules == nil || selected == nil)
        if request.demonstrationKeys == nil, let group = SitePrivacy.rules(entryURL(owner),profileID).continuation?.thumbnailGroup {
            upgradeCards(owner,group:group,skip:selected)
        }
        if let plan = SitePrivacy.rules(entryURL(owner),profileID).continuation,
           request.demonstrationKeys != nil {
            reconcileCorrection(owner,plan:plan,skip:selected)
        }
        let fixThumbnail = request.demonstrationKeys == nil && !installed && correction == .thumbnail ? selected : nil
        correction = nil
        let task = Task { @MainActor [weak self] in
            guard let self, self.refills[owner]?.id == stamp, !Task.isCancelled else {
                request.verifiedCursor?.close()
                return
            }
            defer {
                if self.refills[owner]?.id == stamp {
                    self.refills[owner] = nil
                    self.refillListings()
                }
            }
            await self.scanSavedFeed(request, owner:owner, stamp:stamp, token:token, fixThumbnail:fixThumbnail, installed:installed)
        }
        cursorHandedOff = true
        refills[owner] = (stamp,task,nil)
    }

    private func scanSavedFeed(_ request: BrowserFeed, owner: URL, stamp: UUID, token: UUID,
                               fixThumbnail: String?, installed: Bool) async {
        let origin = owner.absoluteString, profile = request.profile
        let page = entryURL(owner)
        let authorized = request.useSession && isSessionEnabled(origin) &&
            page.host?.lowercased() == owner.host?.lowercased()
        func valid() -> Bool {
            !Task.isCancelled && generation == token && profileID == profile &&
                refills[owner]?.id == stamp && enabledSource(origin) && entryURL(owner) == page
        }
        guard valid(), let lease = await acquireShadow(owner,profile:profile,token:token) else { request.verifiedCursor?.close(); return }
        defer { releaseShadow(lease) }
        guard valid() else { request.verifiedCursor?.close(); return }
        parkShadow(owner)
        let cursor = request.verifiedCursor.flatMap { $0.canHandOff(page,profile:profile,signedIn:authorized) ? $0 : nil }
        if cursor == nil { request.verifiedCursor?.close() }
        let scanner = newScanner(owner,reusing:cursor)
        scanner.draftRules = nil
        var gated = false
        var hits = Set<String>()
        if installed { hits.insert(request.reviewed.focus.id+"|"+request.reviewed.focus.stableKey) }
        var firstCorrection = fixThumbnail
        let initial = activity[origin]?.counts[.queued] ?? 0
        func publish(_ rows: [PricoveryClip]) {
            guard valid() else { return }
            let excluded = activeProfile.sources.first(where:{ $0.url == origin })?.demonstrationKeys ?? []
            let fresh = rows.filter { !PricoveryTeachingIdentity.excludes($0,excluded) && hits.insert($0.id+"|"+$0.stableKey).inserted }
            if !fresh.isEmpty {
                acceptFeedResults(fresh,owner:owner,fixThumbnail:firstCorrection)
                if firstCorrection != nil && fresh.contains(where:{ $0.taught == true }) { firstCorrection = nil }
            }
            let queued = max(0,(activity[origin]?.counts[.queued] ?? 0) - initial)
            message = "\(hits.count) candidates found · \(queued) newly queued"
        }
        // Keep observed siblings even if a fresh load no longer shows them.
        // Admission, deduplication and per-profile exclusions still apply.
        if installed { publish(request.reviewed.rows) }
        else if request.reviewed.testedRules != nil { publish([request.reviewed.focus] + request.reviewed.rows) }
        let previewCount = hits.count
        report(owner,.previewed,previewCount)
        let beforeRescan = activity[origin]?.counts[.queued] ?? 0
        func newAdmissions() -> Int { max(0,(activity[origin]?.counts[.queued] ?? 0) - beforeRescan) }
        scanner.seed(request.reviewed.ignored)
        if installed { scanner.seed([request.reviewed.focus] + request.reviewed.rows) }
        // Keep the scanner's early-direct path. It must not own the scanner
        // through a callback after cancellation or cursor handoff.
        let previous = scanner.onDirect
        scanner.onDirect = { [weak self] rows in
            guard self?.refills[owner]?.id == stamp else { return }
            publish(rows)
        }
        defer {
            scanner.onDirect = previous
            if cursors[owner] !== scanner { scanner.close() }
        }
        if cursor != nil {
            report(owner,.resumed)
        } else if authorized, let web = request.live,
           scanner.takeOver(web,page:page,profile:profile) {
            _ = await SitePrivacy.run(web,"document.querySelectorAll('video,audio').forEach(v=>{v.pause();v.muted=true});true",as:Bool.self)
            report(owner,.resumed)
        } else {
            report(owner,authorized ? .sessionScan : .publicScan)
            let first = await scanner.begin(page,profile:profile,signedIn:authorized,onGate:{ gated = true })
            guard valid() else { return }
            publish(first)
        }
        var scannedPlaylist = false
        if !gated, valid(), PricoveryProfilePolicy.playlist(page), pageOffsets[owner] == nil {
            scannedPlaylist = true
            let extracted = await fetch(owner,profile:profile,token:token,playlistOnly:true)
            guard valid() else { return }
            publish(extracted)
        }
        // This is an explicit scan. Run it even when the mixed queue is full
        // or the user has turned off continuous background refills.
        // Initial teach scan seeks an unseen window. Empty-but-moving passes are
        // retained for the scheduler; bounded stalled/exhausted scans report honestly.
        for _ in 0..<(request.demonstrationKeys == nil ? 2 : 3) {
            guard valid(), !gated, scanner.canAdvance, newAdmissions() < FeedRefillWindow.initialGoal else { break }
            let goal = min(FeedRefillWindow.refillBatch,FeedRefillWindow.initialGoal - newAdmissions())
            let next = await scanner.more(profile:profile,goal:goal,onGate:{ gated = true })
            guard valid() else { return }
            publish(next)
            if next.isEmpty && request.demonstrationKeys == nil { break }
        }
        guard valid() else { return }
        Diagnostics.note("feed.scan.unique",hits.count)
        if newAdmissions() > 0 { report(owner,.continued,newAdmissions()) }
        if !gated && !scannedPlaylist && request.demonstrationKeys == nil { armExtractor(owner) }
        if gated {
            resetListings(owner)
            review(owner)
            report(owner,.prompt)
            message = "This source requires access that is unavailable to Pricovery."
        } else {
            if hits.isEmpty {
                if request.demonstrationKeys != nil && automatic && scanner.canAdvance {
                    message = "Website taught. Checking further positions for unseen posts…"
                } else {
                    review(owner)
                    message = "Lesson saved. No new posts yet. Review this source or retry from Sources."
                }
            } else {
                reward(owner,"browser",1)
                if previewCount > 0 && hits.count == previewCount {
                    message = automatic && (scanner.canAdvance || pageOffsets[owner] != nil)
                        ? "Preview ready. Looking for more posts…"
                        : "Preview ready. No new posts yet. Check Source diagnostics."
                } else if hits.count == 1 { message = "One candidate found. No other posts yet. Check the feed in Sources." }
            }
            if automatic, scanner.canAdvance { retainCursor(scanner,for:owner) }
        }
    }
    func acceptFeedResults(_ rows: [PricoveryClip], owner: URL, fixThumbnail: String?, refillAttempt: UUID? = nil) {
        let origin = owner.absoluteString
        guard !rows.isEmpty, enabledSource(origin) else { return }
        if refills[owner]?.request?.appendOnly != true {
            let corrected = Set(rows.filter { !$0.isImage && $0.taught == true }.map(\.stableKey))
            let plan=SitePrivacy.rules(entryURL(owner),profileID).continuation
            let replaced = pending.filter {
                $0.accountSource == origin && plan?.explicitPhoto($0) != true &&
                    (($0.taught != true && corrected.contains($0.stableKey)) || plan?.suppressedPoster($0) == true)
            }
            let ids = Set(replaced.map { $0.id })
            if !ids.isEmpty { pending.removeAll { ids.contains($0.id) } }
            for clip in replaced { seenIDs.remove(clip.id); stableIDs.remove(clip.stableKey) }
            if let fixThumbnail, fixThumbnail == selected {
                applyConfirmedLink(rows,owner:origin)
            }
        }
        append(rows.map { item in
            var item = item
            item.accountSource = origin
            item.evidencePath = item.evidencePath ?? "Feed scan"
            return item
        },refillAttempt:refillAttempt)
    }

    func setExploreBrowsing(_ value: Bool, resumeTapes: Bool) {
        if value == exploreBrowsing {
            if value, pages.isEmpty, !loading, !validating, !refilling, !activeProfile.sources.isEmpty {
                refresh(busy:false)
            }
            return
        }
        exploreBrowsing = value
        if value {
            shadowFollow?.cancel()
            shadowFollow = nil
            resumePaused = pausedID ?? resumePaused
            stop()
            releaseAudio()
            setEnabled(true)
            if pages.isEmpty, !loading, !activeProfile.sources.isEmpty { refresh(busy:false) }
        } else {
            let pausedBeforeExplore = resumePaused
            setEnabled(resumeTapes)
            if !resumeTapes { resumePaused = pausedBeforeExplore }
        }
    }

    func requestExploreRefill(for tailID: String, remaining: Int, atTail: Bool) {
        // The anchor is at the top of a two-column viewport. Begin fetching with
        // several screens remaining, while preserving the mixed-source round.
        guard exploreBrowsing, enabled, automatic, !loading, pending.count < 150,
              pages.last?.id == tailID, atTail || remaining <= FeedRefillWindow.exploreThreshold else { return }
        let owners = activeProfile.sources.filter(\.isEnabled).compactMap { Self.webURL($0.url) }
        let queued = Dictionary(grouping:pending.compactMap(\.accountSource),by:{ $0 })
        let eligible = owners.filter { queued[$0.absoluteString,default:[]].count < FeedRefillWindow.backlogLimit }
        if !refilling, remaining <= FeedRefillWindow.exploreThreshold, lastExploreRefillAnchor != tailID,
           let first = eligible.first, autoRefresh.offer(first,anchor:"explore:" + tailID,owners:eligible) {
            lastExploreRefillAnchor = tailID
            Diagnostics.note("refill.explore.round",eligible.count)
            pump()
        } else if atTail, queueTailRefill(tailID,owners:owners) {
            lastExploreRefillAnchor = tailID
            pump()
        }
    }

    func setEnabled(_ value: Bool) {
        if exploreBrowsing && !value { return }
        if !value && enabled {
            resumePaused = pausedID
            dragLock = false
            shadowFollow?.cancel()
            shadowFollow = nil
        }
        enabled = value
        if value {
            reconcileLikedFeedback()
            mute = prefs.object(forKey:"pricovery.muted") as? Bool ?? true
            if !automatic { endCursors() }
            activate(selected)
            pump()
        } else {
            if automatic {
                for (owner, job) in refills where job.request == nil && cursors[owner] == nil &&
                    pageOffsets[owner] == nil && !restarts.contains(owner) {
                    restarts.append(owner)
                }
            }
            cancelRefills(resumeRounds:automatic)
            stop()
            releaseAudio()
        }
    }
    func stop(preservingPump: Bool = false) {
        photoAdvanceTask?.cancel()
        photoAdvanceTask = nil
        photoAdvanceToken = UUID()
        photoAdvanceHeld = false
        sampler?.cancel()
        if previewMoved, let id = scrubbingID, let start = scrubOrigin, start.isFinite {
            players[id]?.seek(to:CMTime(seconds:start,preferredTimescale:600))
        }
        seekStamp &+= 1
        scrubOrigin = nil
        previewMoved = false
        scrubbingID = nil
        resumeScrub = false
        if !preservingPump {
            cancelAlternate()
            pressureTask?.cancel()
            validating = false
            preloadTask?.cancel()
            preloadTask = nil
            for task in imageTasks.values { task.cancel() }
            imageTasks.removeAll()
        }
        if !enabled {
            for id in temporaryVideos.keys { players.removeValue(forKey: id)?.pause() }
            pruneFiles(keeping: [])
        }
        watchTask?.cancel()
        watchTask = nil
        if let id = activeID { players[id]?.currentItem?.preferredForwardBufferDuration = PlaybackPolicy.bufferSeconds }
        fastID = nil
        startupTask?.cancel()
        waitingID = nil
        pausedID = nil
        playbackTask?.cancel()
        playbackTask = nil
        for (key, player) in players {
            if key == activeID || !enabled { player.pause(); player.cancelPendingPrerolls() }
        }
        activeID = nil
    }
    private var evictionTask: Task<Void,Never>?
    func activate(_ id: String?, preservingPump: Bool = false) {
        guard enabled, !exploreBrowsing, let id else { return }
        if let position = pending.firstIndex(where:{ $0.id == id }) {
            clips.append(pending.remove(at:position))
            selectedByUser = id
        }
        guard let index = clips.firstIndex(where:{ $0.id == id }) else { return }
        if activeID == id { refillListings(); if photoAdvanceTask == nil { armPhotoAdvance() }; return }
        if selectedByUser != id { selectedByUser = nil }
        rejected.remove(id)
        let alreadyPrepared = players[id] != nil || images[id] != nil
        stop(preservingPump: preservingPump || alreadyPrepared)
        activeID = id
        playedSeconds = 0
        failedID = nil
        message = ""
        if !replaying && index > 48 {
            for clip in clips.prefix(index - 24) { pinned[clip.id] = nil; playbackRoutes[clip.id] = nil }
            clips.removeFirst(index - 24)
            validatedIDs.formIntersection(Set(pages.map(\.id)))
        }
        let currentIndex = clips.firstIndex { $0.id == id } ?? 0
        // Pause the old player synchronously in stop(); no audio plays under a photo.
        // Defer decoder/file eviction and audio session changes until scrolling settles.
        let current = clips[currentIndex]
        let previous = current.accountSource.flatMap { sourcePositions[$0] }
        let earlier = previous.flatMap { prior in pages.firstIndex(where:{ $0.id == prior }) }
            .map { $0 > currentIndex } ?? false
        if let owner = current.accountSource { sourcePositions[owner] = id }
        followSelectedSource(current,earlier:earlier)
        waitingID = id
        evictionTask?.cancel()
        let account = profileID, stamp = generation
        evictionTask = Task { @MainActor [weak self] in
            do { try await Task.sleep(nanoseconds:500_000_000) } catch { return }
            guard let self, !Task.isCancelled, self.activeID == id, self.profileID == account, self.generation == stamp else { return }
            guard let index = self.clips.firstIndex(where:{ $0.id == id }) else { return }
            let prior = index > 0 ? [self.clips[index - 1].id] : []
            let ahead = PlaybackPolicy.upcoming(index:index,count:self.clips.count,depth:self.adjacentPlaybackDepth).map { self.clips[$0].id }
            let retain = Set([id] + prior + ahead)
            self.pruneFiles(keeping:retain)
            self.players = self.players.filter { retain.contains($0.key) }
            self.images = self.images.filter { retain.contains($0.key) }
            if current.isImage { self.releaseAudio() }
        }
        Diagnostics.note("activate", index)
        let started = Date()
        let wasWarm = players[id] != nil || images[id] != nil
        playbackTask = Task {
            if current.isImage {
                await prepareImage(current, active: true)
                guard !Task.isCancelled, activeID == id else { return }
                if images[id] == nil { failPlayback(id); return }
                skips = 0
            } else {
                guard await prepare(current, active: true) != nil else {
                    if !Task.isCancelled && activeID == id { failPlayback(id) }
                    return
                }
                guard !Task.isCancelled, activeID == id else { return }
                waitingID = nil
            }
            guard !Task.isCancelled, activeID == id else { return }
            waitingID = nil
            validatedIDs.insert(id)
            if resumePaused == id {
                players[id]?.pause()
                pausedID = id
            }
            resumePaused = nil
            let ms = Int(Date().timeIntervalSince(started) * 1000)
            Diagnostics.note("media.ready.ms", ms)
            Diagnostics.note("media.warm", wasWarm ? 1 : 0)
            Self.performanceLog.info("media preparation ms: \(ms, privacy: .public); warm: \(wasWarm, privacy: .public)")
            fillWindow(id)
            if current.isImage {
                armPhotoAdvance()
                do { try await Task.sleep(nanoseconds:750_000_000) } catch { return }
                if !Task.isCancelled { markViewed(current) }
            }
        }
        if !preservingPump { pump() }
    }
    private func prepareImage(_ clip: PricoveryClip, active: Bool) async {
        guard images[clip.id] == nil, !Task.isCancelled else { return }
        let profile = profileID
        let image: PricoveryImagePayload?
        if let waiting = imageTasks[clip.id] { image = await waiting.value }
        else { image = await loadImage(clip) }
        guard !Task.isCancelled, profile == profileID else { return }
        imageTasks[clip.id] = nil
        if let image {
            images[clip.id] = image
            recordDirectProof(clip,verified:true)
        }
        else if active { message = "Image unavailable or exceeds the preview limit." }
    }
    private let artworkCache: NSCache<NSString,UIImage> = {
        let cache = NSCache<NSString,UIImage>()
        cache.countLimit = 48
        cache.totalCostLimit = 24 * 1024 * 1024
        return cache
    }()
    // Reuse thumbnail bytes already received by Explore. No extra request or player per tile.
    private let motionBytes: NSCache<NSString,NSData> = {
        let cache = NSCache<NSString,NSData>()
        cache.countLimit = 12
        cache.totalCostLimit = 4 * 1024 * 1024
        return cache
    }()
    func motionSample(_ clip: PricoveryClip) async -> [UIImage] {
        let owner = profileID, stamp = generation
        guard !ProcessInfo.processInfo.isLowPowerModeEnabled,
              prefs.object(forKey:"pricovery.motion") as? Bool != false,
              let bytes = motionBytes.object(forKey:artworkKey(clip) as NSString),
              !Task.isCancelled else { return [] }
        let data = bytes as Data
        let frames = await Task.detached(priority:.utility) { () -> [UIImage] in
            guard let src = CGImageSourceCreateWithData(data as CFData,nil) else { return [] }
            let count = CGImageSourceGetCount(src)
            guard (2...100).contains(count) else { return [] }
            let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
                           kCGImageSourceThumbnailMaxPixelSize:192,
                           kCGImageSourceCreateThumbnailWithTransform:true]
            let samples = min(6,count)
            return (0..<samples).compactMap { index in
                guard let frame = CGImageSourceCreateThumbnailAtIndex(src,index * count / samples,options as CFDictionary) else { return nil }
                return UIImage(cgImage:frame)
            }
        }.value
        return !Task.isCancelled && owner == profileID && stamp == generation ? frames : []
    }
    @Published private var firstFrames = [String:(identity:String, image:UIImage)]()
    fileprivate func artworkKey(_ clip: PricoveryClip) -> String {
        [profileID.uuidString,clip.stableKey,clip.url,String(clip.child ?? 0),clip.thumbnail ?? ""]
            .joined(separator:"\u{1f}")
    }
    fileprivate func earlyFrame(_ clip: PricoveryClip) -> UIImage? {
        guard let frame = firstFrames[clip.id], frame.identity == artworkKey(clip) else { return nil }
        return frame.image
    }
    // Reject blank startup frames and solid placeholders, including white and
    // grey ones. A small luma sample avoids copying the full decoder buffer.
    private static func usableLuma(_ values: [UInt8]) -> Bool {
        guard let dark = values.min(), let light = values.max() else { return false }
        return light > 12 && light - dark >= 6
    }
    private static func usableStill(_ image: CGImage) -> Bool {
        let edge = 16
        guard image.width >= edge && image.height >= edge else { return false }
        var luma = [UInt8](repeating:0,count:edge * edge)
        let rendered = luma.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data:bytes.baseAddress,width:edge,height:edge,bitsPerComponent:8,
                bytesPerRow:edge,space:CGColorSpaceCreateDeviceGray(),bitmapInfo:CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .low
            context.draw(image,in:CGRect(x:0,y:0,width:edge,height:edge))
            return true
        }
        return rendered && usableLuma(luma)
    }
    @Published private(set) var refreshedPosters = [String:Int]()
    @Published private(set) var previewProgress = ""
    @Published private(set) var repairingPreviews = false
    func stopPreviewRefresh() {
        refreshKey = UUID()
        libraryWork?.cancel()
        libraryWork = nil
        repairingPreviews = false
        previewProgress = ""
    }
    private let frameContext = CIContext(options:[.cacheIntermediates:false])
    private var captureJobs = [String:Task<Void,Never>]()
    private var frameOrder = [String]()
    private var libraryWork: Task<Void,Never>?
    private var refreshKey = UUID()
    private var savesStills: Bool { prefs.object(forKey:"pricovery.savePreviews") as? Bool != false }

    // Read the first available decoded frame from the existing player. This also
    // works for HLS assets without server-supplied thumbnail tracks.
    private func captureFirstFrame(_ clip: PricoveryClip, player: AVPlayer, item: AVPlayerItem) {
        let id = clip.id, profile = profileID, stamp = generation
        let identity = artworkKey(clip)
        guard earlyFrame(clip) == nil, captureJobs[id] == nil,
              clip.thumbnail == nil, !clip.isImage, clip.live != true else { return }
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes:nil)
        item.add(output)
        captureJobs[id] = Task(priority:.utility) { @MainActor [weak self,weak player] in
            defer {
                item.remove(output)
                if self?.generation == stamp { self?.captureJobs[id] = nil }
            }
            guard let self, let player else { return }
            let epoch = await PricoveryPosterDisk.shared.epoch(profile)
            for _ in 0..<18 {
                guard !Task.isCancelled, self.generation == stamp, self.profileID == profile,
                      player.currentItem === item, item.status != .failed,
                      self.clips.contains(where:{ $0.id == id && self.artworkKey($0) == identity }) else { return }
                let time = item.currentTime()
                if time.isValid, output.hasNewPixelBuffer(forItemTime:time),
                   let pixel = output.copyPixelBuffer(forItemTime:time,itemTimeForDisplay:nil) {
                    let source = CIImage(cvPixelBuffer:pixel)
                    let scale = min(1.0,400 / max(source.extent.width,source.extent.height,1))
                    let reduced = source.transformed(by:CGAffineTransform(scaleX:scale,y:scale))
                    if let image = self.frameContext.createCGImage(reduced,from:reduced.extent), Self.usableStill(image) {
                        let still = UIImage(cgImage:image)
                        self.firstFrames[id] = (identity,still)
                        self.frameOrder.removeAll { $0 == id }
                        self.frameOrder.append(id)
                        if self.frameOrder.count > 24 { self.firstFrames[self.frameOrder.removeFirst()] = nil }

                        if self.savesStills {
                            let key = PricoveryBookmarks.fingerprint(clip.stableKey)
                            await self.storePreview(still,profile:profile,id:key,child:clip.child,epoch:epoch,stamp:stamp)
                        }
                        return
                    }
                }
                do { try await Task.sleep(nanoseconds:90_000_000) } catch { return }
            }
            // Paused prerolls may never emit a pixel buffer.
            if self.generation == stamp && self.profileID == profile { self.cachePoster(clip) }
        }
    }
    private func storePreview(_ image: UIImage, profile: UUID, id: String, child: Int?, epoch: UUID, stamp: UUID) async {
        guard let scaled = await image.byPreparingThumbnail(ofSize:CGSize(width:300,height:400)),
              generation == stamp, profile == profileID, !Task.isCancelled, savesStills,
              let data = scaled.jpegData(compressionQuality:0.68) else { return }
        let disk = PricoveryPosterDisk.shared
        await disk.save(data,owner:profile,id:id,child:child,epoch:epoch)
        guard generation == stamp, profile == profileID, !Task.isCancelled,
              await disk.epoch(profile) == epoch else { return }
        refreshedPosters[id,default:0] += 1
    }
    // Explicit refresh only. Opening Library is still a local read.
    func refreshPreviews(first: [PricoveryBookmarks.Entry] = []) {
        guard let library, library.owner == profileID, savesStills else {
            previewProgress = "Enable cached stills in Settings to refresh previews."
            return
        }
        let profile = profileID, stamp = generation
        let key = UUID()
        refreshKey = key
        libraryWork?.cancel()
        let lists = library.collections.playlists.flatMap { $0.entries }
        let all = first + library.items + library.collections.likes + lists + library.collections.history
        var seen = Set<String>()
        let entries = all.filter { $0.owner == profile && seen.insert($0.id + "-" + String($0.child ?? 0)).inserted }
        previewProgress = entries.isEmpty ? "" : "Checking saved previews…"
        repairingPreviews = !entries.isEmpty
        libraryWork = Task(priority:.utility) { @MainActor [weak self] in
            guard let self else { return }
            defer {
                if self.refreshKey == key {
                    self.libraryWork = nil
                    self.repairingPreviews = false
                    if self.previewProgress.hasPrefix("Checking") { self.previewProgress = "" }
                }
            }
            let disk = PricoveryPosterDisk.shared
            let epoch = await disk.epoch(profile)
            var found = 0
            for (index,entry) in entries.enumerated() {
                guard !Task.isCancelled, self.refreshKey == key, self.generation == stamp, self.savesStills,
                      self.profileID == profile, await disk.epoch(profile) == epoch else { return }
                if index % 8 == 0 { self.previewProgress = "Checking previews \(index + 1) of \(entries.count)…" }
                if await disk.read(profile,entry.id,entry.child) != nil { found += 1; continue }
                if let image = await self.savedPreview(entry) {
                    await self.storePreview(image,profile:profile,id:entry.id,child:entry.child,epoch:epoch,stamp:stamp)
                    if await disk.read(profile,entry.id,entry.child) != nil { found += 1 }
                }
                await Task.yield()
            }
            if self.refreshKey == key && !Task.isCancelled {
                self.previewProgress = entries.isEmpty ? "" : "\(found) of \(entries.count) saved previews available"
            }
        }
    }
    private func savedPreview(_ entry: PricoveryBookmarks.Entry) async -> UIImage? {
        guard entry.owner == profileID, !Task.isCancelled, let target = Self.webURL(entry.target),
              target.scheme == "https", !excluded(target) else { return nil }
        let owner = activeProfile.sources.first { PricoveryBookmarks.fingerprint($0.url) == entry.sourceKey }
        guard owner?.isEnabled != false else { return nil }
        let candidate = PricoveryClip(url:entry.target,title:"",thumbnail:nil,kind:entry.kind,
                                      accountSource:owner?.url,linkedVideo:entry.linked,postLink:entry.post,child:entry.child)
        guard !isExcluded(candidate) else { return nil }
        if let still = await thumbnail(candidate,allowVideoFrame:true) { return still }
        guard entry.owner == profileID, !Task.isCancelled, !candidate.isImage || entry.post != nil else { return nil }
        if candidate.kind == "directVideo" || candidate.isImage {
            guard let value = entry.post, value != entry.target, let page = Self.webURL(value),
                  page.scheme == "https", !excluded(page), owner.flatMap({ Self.webURL($0.url) })?.host == page.host else { return nil }
            let rows = await PortraitScanner.collect(page,profile:entry.owner,signedIn:owner?.useSession == true,singlePage:true)
            guard !Task.isCancelled, profileID == entry.owner, let exact = Self.refreshedResource(entry,in:rows),
                  !isExcluded(exact) else { return nil }
            return await thumbnail(exact,allowVideoFrame:true)
        }
        guard let response = await resolve(candidate), !Task.isCancelled, profileID == entry.owner else { return nil }
        for raw in response.preferred(playbackQuality).prefix(2) {
            guard let stream = Self.webURL(raw), stream.scheme == "https", !excluded(stream),
                  candidate.allowsPlayback(stream), !Task.isCancelled, profileID == entry.owner else { continue }
            let video = PricoveryClip(url:raw,title:"",thumbnail:nil,kind:"directVideo",accountSource:owner?.url)
            if let image = await thumbnail(video,allowVideoFrame:true) { return image }
        }
        return nil
    }
    private var posterWork: [String:Task<Void,Never>] = [:]
    fileprivate func cachePoster(_ clip: PricoveryClip) {
        guard !replaying, posterWork.count < 3, prefs.object(forKey:"pricovery.savePreviews") as? Bool != false else { return }
        let owner = profileID, stamp = generation, id = PricoveryBookmarks.fingerprint(clip.stableKey)
        let child = clip.child
        let key = owner.uuidString + stamp.uuidString + id + "-" + String(child ?? 0)
        guard posterWork[key] == nil else { return }
        posterWork[key] = Task(priority:.utility) { [weak self] in
            guard let self else { return }
            defer { self.posterWork[key] = nil }
            let disk = PricoveryPosterDisk.shared
            let epoch = await disk.epoch(owner)
            guard await disk.read(owner,id,child) == nil,
                  self.generation == stamp, self.profileID == owner, !Task.isCancelled,
                  let bitmap = await self.thumbnail(clip,allowVideoFrame:true) else { return }
            await self.storePreview(self.earlyFrame(clip) ?? bitmap,profile:owner,id:id,child:child,epoch:epoch,stamp:stamp)
        }
    }
    private var frameRequests = 0
    // Use existing artwork first. No additional feed discovery, player, audio
    // session or browser is started just to draw a tile.
    func thumbnail(_ clip: PricoveryClip, allowVideoFrame: Bool, snapshotURL: URL? = nil) async -> UIImage? {
        let owner = profileID, stamp = generation
        let key = artworkKey(clip) as NSString
        let size = CGSize(width:480,height:640)
        if clip.thumbnail == nil, let still = earlyFrame(clip) { return still }
        if let frame = images[clip.id]?.preview, clips.first(where:{ $0.id == clip.id })?.url == clip.url { return frame }
        if let cached = artworkCache.object(forKey:key) { return cached }
        if clip.thumbnail == nil, prefs.object(forKey:"pricovery.savePreviews") as? Bool != false,
           let data = await PricoveryPosterDisk.shared.read(owner,PricoveryBookmarks.fingerprint(clip.stableKey),clip.child),
           owner == profileID, stamp == generation, !Task.isCancelled,
           let still = UIImage(data:data), let pixels = still.cgImage, clip.isImage || Self.usableStill(pixels) {
            artworkCache.setObject(still,forKey:key,cost:300 * 400 * 4)
            return still
        }
        guard !Task.isCancelled, owner == profileID, stamp == generation else { return nil }
        var result: UIImage?
        if let link = clip.thumbnail ?? (clip.isImage ? clip.url : nil),
           let url = Self.webURL(link), !excluded(url), !Task.isCancelled {
            let photo = PricoveryClip(url:url.absoluteString,title:"",thumbnail:nil,kind:"image")
            if let tile = await loadImage(photo), let pixels = tile.preview.cgImage, clip.isImage || Self.usableStill(pixels),
               !Task.isCancelled, stamp == generation, owner == profileID {
                if ["image/gif","image/webp"].contains(tile.mime), tile.data.count <= 768 * 1024 {
                    motionBytes.setObject(tile.data as NSData,forKey:key,cost:tile.data.count)
                }
                result = await tile.preview.byPreparingThumbnail(ofSize:size)
            }
        }
        let existing = players[clip.id]?.currentItem?.asset as? AVURLAsset
        let direct = snapshotURL ?? downloadURL(clip)
        let asset: AVAsset? = {
            guard result == nil, allowVideoFrame, !clip.isImage, clip.live != true else { return nil }
            if let existing, existing.url.isFileURL || existing.url == direct { return existing }
            guard let url = direct, Self.webURL(url.absoluteString) != nil,
                  clip.allowsPlayback(url), !excluded(url) else { return nil }
            return AVURLAsset(url:url)
        }()
        if result == nil, allowVideoFrame, !clip.isImage, clip.live != true, let asset,
           !Task.isCancelled, owner == profileID, stamp == generation {
            // Cap frame extraction separately from the six playback slots.
            let limit = ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 2
            while frameRequests >= limit {
                do { try await Task.sleep(nanoseconds:60_000_000) } catch { return nil }
                guard owner == profileID, stamp == generation else { return nil }
            }
            guard !Task.isCancelled else { return nil }
            frameRequests += 1
            defer { frameRequests -= 1 }
            let generator = AVAssetImageGenerator(asset:asset)
            generator.maximumSize = size
            generator.appliesPreferredTrackTransform = true
            for seconds in [0.0,0.12,0.3,0.55] {
                guard !Task.isCancelled, owner == profileID, stamp == generation else { return nil }
                if let frame = try? await generator.image(at:CMTime(seconds:seconds,preferredTimescale:600)),
                   Self.usableStill(frame.image) {
                    result = UIImage(cgImage:frame.image)
                    break
                }
            }
        }
        guard let result, owner == profileID, stamp == generation, !Task.isCancelled else { return nil }
        if let pixels = result.cgImage {
            artworkCache.setObject(result,forKey:key,cost:pixels.bytesPerRow * pixels.height)
        }
        return result
    }
    fileprivate func loadImage(_ clip: PricoveryClip) async -> PricoveryImagePayload? {
        guard let url = Self.webURL(clip.url), !Task.isCancelled else { return nil }
        let start = ProcessInfo.processInfo.systemUptime
        let stamp = generation, account = profileID
        do {
            let (file, response) = try await mediaSession.download(for: URLRequest(url: url, timeoutInterval: 15))
            defer { try? FileManager.default.removeItem(at: file) }
            guard !Task.isCancelled, stamp == generation, account == profileID else { return nil }
            guard let http = response as? HTTPURLResponse else { return nil }
            guard (200..<300).contains(http.statusCode) else {
                if http.statusCode == 401 || http.statusCode == 403 { reportClip(clip,.imageAuth) }
                Diagnostics.note("image.http",http.statusCode)
                return nil
            }
            guard let mime = response.mimeType?.lowercased(),
                  ["image/jpeg", "image/png", "image/gif", "image/webp", "image/heic", "image/avif"].contains(mime) else {
                reportClip(clip,.imageType)
                return nil
            }
            guard let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0, size <= 12 * 1024 * 1024 else {
                reportClip(clip,.imageSize)
                return nil
            }
            let data = try Data(contentsOf: file)
            guard !Task.isCancelled else { return nil }
            guard let preview = UIImage(data: data), preview.size.width * preview.size.height <= 48000000 else {
                reportClip(clip,.imageDecode)
                Diagnostics.note("image.invalid")
                return nil
            }
            Diagnostics.note("image.ready.ms", Int((ProcessInfo.processInfo.systemUptime - start) * 1000))
            return PricoveryImagePayload(preview: preview, data: data, mime: mime)
        } catch {
            if !Task.isCancelled { Diagnostics.note("image.failure", (error as NSError).code) }
            return nil
        }
    }
    private func resolve(_ clip: PricoveryClip, file: URL? = nil, session: Bool? = nil) async -> PricoveryResponse? {
        let account = profileID
        let source = clip.accountSource ?? clip.sourceURL
        guard let page = Self.webURL(clip.url), !Task.isCancelled else { return nil }
        let cookies = await PricoverySessions.temporaryCookieFile(profileID: account, url: page,
            authorized: (session ?? isSessionEnabled(source)) && Self.webURL(source)?.host == page.host)
        defer { PricoverySessions.remove(cookies) }
        guard !Task.isCancelled, account == profileID else { return nil }
        guard await Self.acquirePython() else { return nil }
        defer { Self.pythonBusy = false }
        guard !Task.isCancelled, profileID == account else { return nil }
        let raw = await PythonFlowRunner.pricoveryDiscover(url: clip.url, resolve: true, cookieFilePath: cookies?.path, cachePath: file?.path ?? "")
        guard !Task.isCancelled, account == profileID else { return nil }
        return try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8))
    }
    // Inspector and Tapes share the interpreter lock, quality preferences,
    // exclusions and profile-bound cookie handling. The input is a post,
    // never a blob URL or an expiring media segment.
    func browserStreams(_ page: URL, profile: UUID, session: Bool? = nil, entry: URL? = nil) async -> [URL] {
        let owner = entry.flatMap(ownerURL) ?? ownerURL(page)
        guard profileID == profile, page.scheme == "https", let owner,
              owner.host?.lowercased() == page.host?.lowercased(),
              !Task.isCancelled else { return [] }
        let clip = PricoveryClip(url:page.absoluteString,title:"",thumbnail:nil,
                                 accountSource:owner.absoluteString,linkedVideo:true,postLink:page.absoluteString)
        guard !excluded(page), let result = await resolve(clip,session:session),
              !Task.isCancelled, profile == profileID else { return [] }
        return nativeStreamURLs(result,clip:clip,excluding:page)
    }

    private func nativeStreamURLs(_ result: PricoveryResponse, clip: PricoveryClip, excluding page: URL) -> [URL] {
        var seen = Set<URL>()
        let streams = result.preferred(playbackQuality) + (result.streams ?? []) + [result.stream].compactMap { $0 }
        var eligible = streams.compactMap { Self.webURL($0) }.filter { url in
            url.scheme == "https" && url.port == nil && url != page &&
            clip.allowsPlayback(url) && !excluded(url) && seen.insert(url).inserted
        }
        // Try both available transports before using the budget on a second bitrate.
        if let first = eligible.first, let i = eligible.firstIndex(where:{
            ($0.pathExtension.lowercased() == "m3u8") != (first.pathExtension.lowercased() == "m3u8")
        }), i > 1 { eligible.swapAt(1,i) }
        return eligible
    }

    // Shared by Tapes and Preview. An exact Short can try its same-host watch
    // URL if the first extraction provided formats or reported no compatible format.
    // Other extractor errors end the attempt.
    func playYouTube(_ post: URL, owner: URL?, profile: UUID, session: Bool? = nil,
                     isCurrent: @MainActor () -> Bool, tryStream: @MainActor (URL) async -> Bool) async -> Bool {
        guard profileID == profile, !Task.isCancelled, isCurrent(), !excluded(post) else { return false }
        let source = owner ?? post
        var attempted = Set<URL>()
        var videoOnly = [URL]()
        let watch = PricoveryProfilePolicy.shortWatchPage(post)
        var pages = [post] + [watch].compactMap { $0 }
        if let desktop = PricoveryProfilePolicy.publicDesktopWatch(from:post) { pages.append(desktop) }
        for page in pages {
            guard isCurrent(), !Task.isCancelled, profileID == profile, !excluded(page) else { return false }
            let request = PricoveryClip(url:page.absoluteString,title:"",thumbnail:nil,
                accountSource:source.absoluteString,linkedVideo:true,postLink:post.absoluteString)
            let authorized = page.host?.lowercased() == post.host?.lowercased() ? session : false
            guard let result = await resolve(request,session:authorized),
                  isCurrent(), !Task.isCancelled, profileID == profile,
                  result.error == nil || result.error == "No compatible stream." else { return false }
            let eligible = nativeStreamURLs(result,clip:request,excluding:page)
            videoOnly += (result.videoOnlyStreams ?? []).compactMap(Self.webURL).filter {
                $0.scheme == "https" && $0.port == nil && $0 != page &&
                    request.allowsPlayback($0) && !excluded($0)
            }
            Diagnostics.note("youtube.native.variants",eligible.count)
            if let count = result.formatCount { Diagnostics.note("youtube.extractor.formats",count) }
            for url in eligible.filter({ !attempted.contains($0) }).prefix(2) {
                guard isCurrent(), !Task.isCancelled else { return false }
                attempted.insert(url)
                if await tryStream(url) { return isCurrent() && !Task.isCancelled && profileID == profile }
            }
        }
        for url in videoOnly.prefix(4) {
            guard isCurrent(), !Task.isCancelled, profileID == profile else { return false }
            guard attempted.insert(url).inserted else { continue }
            if await tryStream(url) { return isCurrent() && !Task.isCancelled && profileID == profile }
        }
        return false
    }
    func previewPost(_ post: URL, entry: URL, profile: UUID, useSession: Bool,
                     requireExactPost: Bool = false, passive: Bool = false) async -> [URL] {
        guard profileID == profile, entry.host?.lowercased() == post.host?.lowercased(),
              post.scheme == "https", post.port == nil, !PricoveryProfilePolicy.isYouTube(post),
              !excluded(post), !Task.isCancelled else { return [] }
        let rows = await PortraitScanner.collect(post,profile:profile,signedIn:useSession,singlePage:true,passive:passive)
        guard !Task.isCancelled, profileID == profile else { return [] }
        let video = rows.filter { $0.kind == "directVideo" && !$0.isImage && !isExcluded($0) }
        let matches = video.filter {
            let attributed = $0.postLink.flatMap(Self.webURL).flatMap { PricoveryProfilePolicy.listingURL($0) }
            return attributed == PricoveryProfilePolicy.listingURL(post) || (!requireExactPost && $0.taught == true)
        }
        return matches.compactMap { Self.webURL($0.url) }.filter { $0.scheme == "https" && $0.port == nil }
    }
    private func shadowStreams(_ post: URL, owner: URL) async -> [URL] {
        guard let web = cursors[owner]?.livePage(profile:profileID), let page = web.url,
              let snapshot = await PortraitScanner.read(web),
              !Task.isCancelled, cursors[owner]?.owns(web) == true, web.url == page else { return [] }
        return snapshot.items.compactMap { clip in
            guard !clip.isImage, clip.kind == "directVideo", !isExcluded(clip),
                  FeedPairPolicy.post(clip,entry:entryURL(owner)) == post else { return nil }
            return Self.webURL(clip.url)
        }
    }

    private let decodedItems = NSHashTable<AVPlayerItem>.weakObjects()

    private func validate(_ player: AVPlayer, clip: PricoveryClip, active: Bool) async -> Bool {
        let id = clip.id, stamp = generation, account = profileID
        guard let item = player.currentItem else { return false }
        func valid() -> Bool {
            !Task.isCancelled && enabled && generation == stamp && profileID == account &&
                player.currentItem === item && (!active || activeID == id)
        }
        let alreadyDecoded = decodedItems.contains(item)
        if !alreadyDecoded {
            let started = ProcessInfo.processInfo.systemUptime
            let deadline = ContinuousClock.now.advanced(by:.seconds(7))
            let output = AVPlayerItemVideoOutput(pixelBufferAttributes:nil)
            item.add(output)
            defer { item.remove(output); player.pause() }
            var evidence = PricoveryFrameEvidence()
            var decoded = false
            player.isMuted = true
            player.playImmediately(atRate:1)
            for _ in 0..<85 {
                guard valid(), item.status != .failed, player.status != .failed else { return false }
                if evidence.observe(output,item:item) { decoded = true; break }
                do { try await Task.sleep(nanoseconds:70_000_000) } catch { return false }
            }
            guard valid(), decoded else { Diagnostics.note("player.no.frames"); return false }
            Diagnostics.note("player.decoded.ms",Int((ProcessInfo.processInfo.systemUptime - started) * 1000))
            if let bytes = item.accessLog()?.events.last?.numberOfBytesTransferred, bytes > 0 {
                Diagnostics.note("player.decoded.bytes",Int(clamping:bytes))
            }
            player.pause()
            if item.duration.isNumeric, clip.live != true {
                let (result, signal) = AsyncStream<Bool>.makeStream(bufferingPolicy:.bufferingNewest(1))
                let timeout = Task {
                    do { try await ContinuousClock().sleep(until:deadline) }
                    catch { return }
                    signal.finish()
                }
                defer { timeout.cancel(); signal.finish() }
                player.seek(to:.zero,toleranceBefore:.zero,toleranceAfter:.zero) { completed in
                    signal.yield(completed)
                    signal.finish()
                }
                var iterator = result.makeAsyncIterator()
                guard await iterator.next() == true, valid() else {
                    item.cancelPendingSeeks()
                    return false
                }
            }
            decodedItems.add(item)
        }
        guard valid(), item.status == .readyToPlay, player.status != .failed else { return false }
        players[id] = player
        if active {
            captureFirstFrame(clip,player:player,item:item)
            player.cancelPendingPrerolls()
            trackWatch(id, player: player)
            if resumePaused == id || (!autoplay && !replaying) {
                player.pause()
                pausedID = id
            } else {
                enableAudio(player)
                player.playImmediately(atRate:1)
            }
        }
        return true
    }
    private func prepareYouTube(_ clip: PricoveryClip, post: URL, active: Bool) async -> AVPlayer? {
        let id = clip.id, profile = profileID, stamp = generation
        let route = "yt-dlp YouTube"
        @MainActor func current() -> Bool {
            !Task.isCancelled && self.enabled && self.profileID == profile && self.generation == stamp &&
                (!active || self.activeID == id)
        }
        guard current(), !isExcluded(clip) else { return nil }
        if let warm = players[id] {
            if playbackRoutes[id] == route, await validate(warm,clip:clip,active:active) { return warm }
            guard current() else { return nil }
            if players[id] === warm { players.removeValue(forKey:id)?.pause() }
        }
        var ready: AVPlayer?
        _ = await playYouTube(post,owner:clip.accountSource.flatMap(Self.webURL),profile:profile,isCurrent:current) { url in
            guard clip.allowsPlayback(url), current() else { return false }
            let item = AVPlayerItem(url:url)
            item.preferredForwardBufferDuration = PlaybackPolicy.bufferSeconds
            if self.playbackQuality == "saver" { item.preferredPeakBitRate = 1_200_000 }
            let player = AVPlayer(playerItem:item)
            guard await self.validate(player,clip:clip,active:active), current() else {
                player.pause()
                return false
            }
            self.pinned[id] = url
            self.playbackRoutes[id] = route
            self.recordDirectProof(clip,verified:true)
            ready = player
            return true
        }
        if active, current() {
            record(clip,"native",ready != nil)
            if ready == nil { recordDirectProof(clip,verified:false) }
        }
        return current() ? ready : nil
    }

    private func prepare(_ clip: PricoveryClip, active: Bool, directOnly: Bool = false) async -> AVPlayer? {
        let id = clip.id
        guard !Task.isCancelled else { return nil }
        let youtube = PricoveryProfilePolicy.youtubePlaybackPost(clip.url,attributedPost:clip.postLink)
        if let youtube {
            guard !directOnly else { return nil }
            return await prepareYouTube(clip,post:youtube,active:active)
        }
        let isYouTubePage = [clip.url,clip.postLink].compactMap { $0 }.compactMap(Self.webURL)
            .contains(where:PricoveryProfilePolicy.isYouTube)
        guard !isYouTubePage else { return nil }
        var tried = Set<URL>()
        if let warm = players[id] {
            if let asset = warm.currentItem?.asset as? AVURLAsset { tried.insert(asset.url) }
            if await validate(warm, clip: clip, active: active) {
                if active { record(clip, "native", true) }
                return warm
            }
            guard !Task.isCancelled else { return nil }
            warm.pause()
            players.removeValue(forKey: id)
        }
        var provenance = playbackRoutes[id] ?? (pinned[id] == nil ? "Direct stream" : "Saved stream")
        var urls: [URL]
        let profile = profileID, stamp = generation
        let post = Self.webURL(clip.url)
        let origin = Self.webURL(clip.accountSource ?? clip.sourceURL)
        // A temporary media request can expire while its canonical post
        // still works. Only use an explicit same-site post for this retry.
        let retryPost: URL? = {
            guard !directOnly, clip.live != true, clip.kind == "directVideo" || pinned[id] != nil,
                  let origin, let target = FeedPairPolicy.post(clip,entry:entryURL(origin)),
                  target != pinned[id], !excluded(target) else { return nil }
            return target
        }()
        let canReadPost = !directOnly && pinned[id] == nil && clip.kind != "directVideo" &&
            post.map({ !PricoveryProfilePolicy.isYouTube($0) }) == true &&
            PortraitScanner.sameSite(post?.host ?? "",origin?.host ?? "")
        let savedMethod = post.flatMap { SitePrivacy.rules($0,profile).media }
        let taughtFirst = canReadPost && clip.linkedVideo != true && savedMethod?.hasPrefix("resource:") == true &&
            savedMethod?.hasPrefix("resource:post:resolve:") != true
        if let saved = pinned[id] { urls = [saved] }
        else if clip.kind == "directVideo" { urls = [post].compactMap { $0 } }
        else if taughtFirst { urls = [] }
        else {
            guard !directOnly else { return nil }
            let result = await resolve(clip)
            provenance = "yt-dlp"
            urls = (result?.preferred(playbackQuality) ?? []).compactMap { Self.webURL($0) }.filter { clip.allowsPlayback($0) }
            if clip.linkedVideo == true { Diagnostics.note("preview.link.resolve",urls.count) }
        }
        guard !Task.isCancelled else { return nil }
        Diagnostics.note(active ? "variants" : "preload.variants", urls.count)
        let preferFile = score(clip, "mp4") > score(clip, "hls")
        for pass in 0...((canReadPost || retryPost != nil) ? 1 : 0) {
            var variants = urls
            if pass == 1, let retryPost {
                guard !Task.isCancelled, profileID == profile, generation == stamp,
                      enabled, !active || activeID == id else { return nil }
                let request = PricoveryClip(url:retryPost.absoluteString,title:clip.title,thumbnail:clip.thumbnail,
                    accountSource:clip.accountSource,linkedVideo:true,previewURLs:clip.previewURLs,postLink:retryPost.absoluteString)
                if PricoveryProfilePolicy.isYouTube(retryPost) {
                    let resolved = await resolve(request)
                    variants = (resolved?.preferred(playbackQuality) ?? []).compactMap { Self.webURL($0) }.filter { request.allowsPlayback($0) }
                    provenance = "yt-dlp post retry"
                } else if let origin, let lease = await acquireShadow(origin,profile:profile,token:stamp) {
                    variants = await shadowStreams(retryPost,owner:origin)
                    if variants.isEmpty {
                        parkShadow(origin)
                        variants = await previewPost(retryPost,entry:entryURL(origin),profile:profile,
                                                     useSession:isSessionEnabled(origin.absoluteString),requireExactPost:true,passive:true)
                    }
                    releaseShadow(lease)
                    provenance = "Same post stream refreshed"
                } else { return nil }
                guard !Task.isCancelled, profileID == profile, generation == stamp,
                      enabled, !active || activeID == id else { return nil }
                urls += variants
                Diagnostics.note("resolution.post.retry",variants.count)
            } else if pass == 1 && taughtFirst {
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                let fallback = await resolve(clip)
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                variants = (fallback?.preferred(playbackQuality) ?? []).compactMap { Self.webURL($0) }.filter { clip.allowsPlayback($0) }
                urls += variants
                provenance = "yt-dlp"
            } else if pass == 1 || taughtFirst {
                guard !Task.isCancelled, profileID == profile, !active || activeID == id,
                      let page = post, let origin,
                      let a = page.host?.lowercased(), let b = origin.host?.lowercased(),
                      PortraitScanner.sameSite(a,b), let lease = await acquireShadow(origin,profile:profile,token:stamp) else { break }
                parkShadow(origin)
                let direct = await PortraitScanner.collect(page, profile:profile,
                    signedIn:a == b && isSessionEnabled(origin.absoluteString), singlePage:true,passive:true)
                releaseShadow(lease)
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                let attributed = direct.filter {
                    $0.kind == "directVideo" && !self.isExcluded($0) &&
                        ($0.taught == true || (!taughtFirst && $0.postLink == page.absoluteString))
                }
                variants = attributed.compactMap { Self.webURL($0.url) }.filter { clip.allowsPlayback($0) }
                urls += variants
                provenance = "Video on detail page"
                Diagnostics.note("resolution.dom",variants.count)
            }
            let sorted = variants.sorted { a,b in
                let aHLS = a.pathExtension.lowercased() == "m3u8"
                let bHLS = b.pathExtension.lowercased() == "m3u8"
                return aHLS != bHLS && (preferFile ? !aHLS : aHLS)
            }
            for url in sorted where clip.allowsPlayback(url) && !excluded(url) && !tried.contains(url) {
                guard tried.count < (pass == 0 ? 4 : 5) else { break }
                tried.insert(url)
                guard !Task.isCancelled else { return nil }
                let item = AVPlayerItem(url: url)
                item.preferredForwardBufferDuration = PlaybackPolicy.bufferSeconds
                if playbackQuality == "saver" { item.preferredPeakBitRate = 1_200_000 }
                let player = AVPlayer(playerItem: item)
                player.isMuted = mute
                let route = url.pathExtension.lowercased() == "m3u8" ? "hls" : "mp4"
                let ok = await validate(player, clip: clip, active: active)
                guard !Task.isCancelled else { return nil }
                if active { record(clip, route, ok) }
                if ok {
                    pinned[id] = url
                    playbackRoutes[id] = provenance
                    recordDirectProof(clip,verified:["Direct stream","yt-dlp","yt-dlp post retry"].contains(provenance))
                    if active { record(clip, "native", true) }
                    return player
                }
                player.pause()
                players.removeValue(forKey: id)
            }
        }
        guard !Task.isCancelled, !active || activeID == id else { return nil }
        if active {
            record(clip, "native", false)
            recordDirectProof(clip,verified:false)
        }
        // Never re-resolve a recycled page when revisiting an admitted stream.
        guard !directOnly, pinned[id] == nil, urls.contains(where: { !excluded($0) && $0.pathExtension.lowercased() != "m3u8" }) else { return nil }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("Pricovery-\(UUID().uuidString).mp4")
        let result = await resolve(clip, file: file)
        if !Task.isCancelled, (!active || activeID == id), result?.cached == true,
           let remote = result?.stream.flatMap(Self.webURL), clip.allowsPlayback(remote), !excluded(remote) {
            let player = AVPlayer(url: file)
            if await validate(player, clip: clip, active: active), !Task.isCancelled {
                pinned[id] = remote
                playbackRoutes[id] = "Temporary video cache"
                if let old = temporaryVideos.updateValue(file, forKey: id) { try? FileManager.default.removeItem(at: old) }
                record(clip, "cache", true)
                return player
            }
            player.pause()
            if !Task.isCancelled { players.removeValue(forKey: id) }
        }
        try? FileManager.default.removeItem(at: file)
        if !Task.isCancelled { record(clip, "cache", false) }
        return nil
    }
}

// Library rows use local stills only. Files are replaceable, protected and capped per profile.
// The directory and filename contain neither a browsing address nor a title.
private actor PricoveryPosterDisk {
    static let shared = PricoveryPosterDisk()
    private var epochs: [UUID:UUID] = [:]
    private var erasedOwners = Set<UUID>()
    private var writes: [UUID:Int] = [:]
    private func folder(_ owner: UUID) -> URL {
        URL.cachesDirectory.appendingPathComponent("PricoveryFrames",isDirectory:true)
            .appendingPathComponent(owner.uuidString,isDirectory:true)
    }
    private func path(_ owner: UUID, _ id: String, _ child: Int?) -> URL {
        let key = Data(SHA256.hash(data:Data(id.utf8))).map { String(format:"%02x",$0) }.joined()
        return folder(owner).appendingPathComponent(key + "-" + String(child ?? 0) + ".jpg")
    }
    func read(_ owner: UUID, _ id: String, _ child: Int?) -> Data? {
        guard !Task.isCancelled, !erasedOwners.contains(owner) else { return nil }
        let url = path(owner,id,child)
        guard let size = try? url.resourceValues(forKeys:[.fileSizeKey]).fileSize,
              size > 0, size <= 150_000 else { return nil }
        return try? Data(contentsOf:url)
    }
    func save(_ data: Data, owner: UUID, id: String, child: Int?, epoch: UUID) {
        guard !Task.isCancelled, !erasedOwners.contains(owner), data.count <= 150_000, epochs[owner] == epoch else { return }
        let dir = folder(owner)
        let fm = FileManager.default
        do {
            try fm.createDirectory(at:dir,withIntermediateDirectories:true)
            try data.write(to:path(owner,id,child),options:[.atomic,.completeFileProtection])
            // Amortize pruning during a whole-library repair. Bound retained pixels
            // by bytes as well as file count, including a full history.
            writes[owner,default:0] += 1
            if writes[owner] != 1 && (writes[owner] ?? 0) % 32 != 0 { return }
            let keys: Set<URLResourceKey> = [.contentModificationDateKey,.fileSizeKey]
            let urls = try fm.contentsOfDirectory(at:dir,includingPropertiesForKeys:Array(keys),options:.skipsHiddenFiles)
            let dated: [(URL,Date,Int)] = urls.map { url in
                let value = try? url.resourceValues(forKeys:keys)
                return (url,value?.contentModificationDate ?? Date.distantPast,value?.fileSize ?? 0)
            }
            var size = 0
            for (index,file) in dated.sorted(by:{ $0.1 > $1.1 }).enumerated() {
                size += file.2
                if index >= 2048 || size > 96 * 1024 * 1024 { try? fm.removeItem(at:file.0) }
            }
        } catch { return }
    }
    func epoch(_ owner: UUID) -> UUID {
        if let value = epochs[owner] { return value }
        let value = UUID()
        epochs[owner] = value
        return value
    }
    func remove(_ owner: UUID, id: String, child: Int?) -> Bool {
        let url = path(owner,id,child)
        // A stale preview task for the removed history entry may not resurrect its still.
        epochs[owner] = UUID()
        do { try FileManager.default.removeItem(at:url); return true }
        catch let error as CocoaError where error.code == .fileNoSuchFile || error.code == .fileReadNoSuchFile { return true }
        catch { return false }
    }
    func eraseProfile(_ owner: UUID) -> Bool {
        erasedOwners.insert(owner)
        return clear(owner)
    }
    func clear(_ owner: UUID, preserving saved: [String:[Int]] = [:]) -> Bool {
        epochs[owner] = UUID()
        writes[owner] = nil
        let dir = folder(owner)
        do {
            if saved.isEmpty { try FileManager.default.removeItem(at:dir) }
            else {
                let keep = Set(saved.flatMap { key,children in children.map { path(owner,key,$0).lastPathComponent } })
                for url in try FileManager.default.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)
                    where !keep.contains(url.lastPathComponent) {
                    try FileManager.default.removeItem(at:url)
                }
            }
            return true
        } catch let error as CocoaError where error.code == .fileNoSuchFile || error.code == .fileReadNoSuchFile { return true }
        catch { return false }
    }
}

@MainActor
private struct PricoveryStoredPoster: View {
    @EnvironmentObject private var feed: PricoveryFeedModel
    @AppStorage("pricovery.savePreviews") private var showStills = true
    let entry: PricoveryBookmarks.Entry
    var grid = false
    @State private var still: UIImage?
    var body: some View {
        Color(.tertiarySystemFill)
            .overlay {
                if let still { Image(uiImage:still).resizable().scaledToFill() }
                else { Image(systemName:entry.kind == "image" ? "photo" : "play.circle.fill").font(.title2) }
            }
            .frame(width:grid ? nil : 68,height:grid ? nil : 84)
            .clipShape(RoundedRectangle(cornerRadius:grid ? 0 : 9)).accessibilityHidden(true)
        .task(id:entry.owner.uuidString + entry.id + String(entry.child ?? 0) + "-" + String(feed.refreshedPosters[entry.id] ?? 0) + String(showStills)) {
            still = nil
            guard showStills, entry.owner == feed.profileID else { return }
            let data = await PricoveryPosterDisk.shared.read(entry.owner,entry.id,entry.child)
            guard !Task.isCancelled, let data, entry.owner == feed.profileID, showStills else { return }
            still = UIImage(data:data)
        }
    }
}

@MainActor
private struct PricoveryArtwork: View {
    let model: PricoveryFeedModel
    let clip: PricoveryClip
    var allowVideoFrame = false
    @State private var bitmap: UIImage?
    @State private var motion: [UIImage] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            Color(.secondarySystemBackground)
            if !reduceMotion && motion.count > 1 {
                let samples = motion
                TimelineView(.periodic(from:.now,by:0.25)) { clock in
                    let i = Int(clock.date.timeIntervalSince1970 * 4) % samples.count
                    Image(uiImage:samples[i]).resizable().scaledToFill()
                }
            } else if let picture = bitmap ?? model.earlyFrame(clip) ?? model.images[clip.id]?.preview {
                Image(uiImage:picture).resizable().scaledToFill()
            } else {
                Image(systemName:clip.isImage ? "photo" : "play.rectangle").font(.title2).foregroundStyle(.secondary)
            }
        }
        .task(id:model.artworkKey(clip) + (model.players[clip.id] == nil ? "" : "-ready")) {
            bitmap = nil
            motion = []
            let result = await model.thumbnail(clip,allowVideoFrame:allowVideoFrame)
            guard !Task.isCancelled else { return }
            bitmap = result
            if allowVideoFrame && !reduceMotion {
                let frames = await model.motionSample(clip)
                if !Task.isCancelled { motion = frames }
            }
        }
        .onDisappear { bitmap = nil; motion = [] }
    }
}

@MainActor
private struct PricoveryExplore: View {
    @ObservedObject var model: PricoveryFeedModel
    let play: (String?) -> Void
    private var results: [PricoveryClip] {
        let query = PricoveryLoadedSearch.Query(model.exploreQuery)
        guard !query.terms.isEmpty else { return model.pages }
        return model.pages.filter { $0.matchesLoadedSearch(query) }
    }
    @FocusState private var searchFocused: Bool
    @State private var mountedTiles = Set<String>()
    private let columns = [GridItem(.flexible(),spacing:2),GridItem(.flexible(),spacing:2)]
    private func tile(_ clip: PricoveryClip) -> some View {
        Button {
            searchFocused = false
            play(clip.id)
        } label: {
            Rectangle().fill(.clear).aspectRatio(0.78,contentMode:.fit)
                .overlay { PricoveryArtwork(model:model,clip:clip,allowVideoFrame:true) }
                .overlay(alignment:.bottomTrailing) {
                    if !model.isPlayableInFeed(clip) {
                        Image(systemName:"clock").padding(6).background(.thinMaterial,in:Circle()).padding(5)
                            .accessibilityHidden(true)
                    }
                }
                .clipped().contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(clip.displayTitle.isEmpty ? clip.formatName : clip.displayTitle)
        .accessibilityValue((model.isPlayableInFeed(clip) ? clip.formatName : "Playback unverified") + " · " + clip.displaySiteName)
        .accessibilityHint("Open in Tapes")
    }
    private var searchField: some View {
        HStack(spacing:10) {
            Image(systemName:"magnifyingglass").foregroundStyle(.secondary)
            TextField("Search loaded posts",text:$model.exploreQuery)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .submitLabel(.search).focused($searchFocused)
                .onSubmit { searchFocused = false }
                .onAppear { if model.consumeExploreFocusRequest() { searchFocused = true } }
            Button {
                searchFocused = false
                model.exploreQuery = ""
                model.exploreSearchOpen = false
            } label: {
                Image(systemName:"xmark.circle.fill").frame(width:44,height:44)
            }.accessibilityLabel("Close search and clear filter")
        }
        .padding(.leading,16)
        .modifier(PricoveryGlassChrome(shape:Capsule()))
        .padding(.horizontal,10)
        .padding(.vertical,4)
    }
    private func requestMore(_ items: [PricoveryClip]) {
        guard PricoveryLoadedSearch.Query(model.exploreQuery).terms.isEmpty, let tail = items.last else { return }
        let start = items.firstIndex(where:{ $0.id == model.exploreAnchor }) ?? 0
        let remaining = items.count - start - 1
        let atTail = remaining < FeedRefillWindow.exploreTailCount ||
            items.suffix(FeedRefillWindow.exploreTailCount).contains { mountedTiles.contains($0.id) }
        model.requestExploreRefill(for:tail.id,remaining:remaining,atTail:atTail)
    }
    var body: some View {
        let items = results
        ScrollView {
            if items.isEmpty {
                ContentUnavailableView {
                    Label(model.exploreQuery.isEmpty ? "No posts yet" : "No matching loaded posts",systemImage:"magnifyingglass")
                } description: { if !model.exploreQuery.isEmpty { Text("Search checks only posts already loaded in this profile.") } } actions: {
                    if !model.exploreQuery.isEmpty { Button("Clear search") { model.exploreQuery = "" } }
                    Button("Open Tapes") { play(nil) }
                }.padding(.top,40)
            } else {
                LazyVGrid(columns:columns,spacing:2) {
                    ForEach(items) { clip in
                        tile(clip).id(clip.id)
                            .onAppear {
                                mountedTiles.insert(clip.id)
                                if items.suffix(FeedRefillWindow.exploreTailCount).contains(where:{ $0.id == clip.id }) {
                                    requestMore(items)
                                }
                            }
                            .onDisappear { mountedTiles.remove(clip.id) }
                    }
                }.scrollTargetLayout()
                if model.refilling && PricoveryLoadedSearch.Query(model.exploreQuery).terms.isEmpty {
                    ProgressView("Fetching more posts")
                        .frame(maxWidth:.infinity)
                        .padding(.vertical,16)
                }
            }
        }
        .scrollPosition(id:$model.exploreAnchor,anchor:.top)
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge:.top,spacing:0) {
            if model.exploreSearchOpen { searchField }
        }
        .overlay(alignment:.topTrailing) {
            if !model.exploreSearchOpen {
                Button { model.requestExploreSearch(); searchFocused = true } label: {
                    Image(systemName:"magnifyingglass").font(.body.weight(.semibold))
                        .foregroundStyle(.primary).frame(width:44,height:44)
                        .modifier(PricoveryGlassChrome(shape:Circle(),interactive:true))
                        .contentShape(Circle())
                }.buttonStyle(.plain).accessibilityLabel("Search loaded posts").padding(10)
            }
        }
        .onChange(of:model.exploreAnchor) { _,_ in requestMore(items) }
        .onChange(of:items.last?.id) { _,_ in requestMore(items) }
        .onChange(of:model.refilling) { _, active in if !active { requestMore(items) } }
        .onChange(of:model.validating) { _, active in if !active { requestMore(items) } }
        .onChange(of:model.loading) { _, loading in if !loading { requestMore(items) } }
        .onChange(of:model.exploreBrowsing) { _, active in if active { requestMore(items) } }
        .onChange(of:model.exploreQuery) { _,_ in model.exploreAnchor = results.first?.id }
        .onChange(of:model.exploreSearchOpen) { _,open in if !open { searchFocused = false } }
        .onAppear {
            if model.consumeExploreFocusRequest() { searchFocused = true }
            requestMore(items)
        }
        .onDisappear { searchFocused = false }
    }
}


// Local feedback is independent of website actions. A teaching visit never claims a site update.
private struct PricoveryElementCandidate: Decodable, Identifiable {
    let selector: String
    let text: String
    let tag: String
    var id: String { selector }
}

private struct PricoveryElementSlider: View {
    let candidates: [PricoveryElementCandidate]
    @Binding var position: Double
    let label: String
    private var index: Int { min(max(0,Int(position.rounded())),max(0,candidates.count - 1)) }
    var body: some View {
        if let item = candidates.indices.contains(index) ? candidates[index] : nil {
            VStack(alignment:.leading,spacing:4) {
                Slider(value:$position,in:0...Double(max(1,candidates.count - 1)),step:1)
                    .disabled(candidates.count < 2)
                    .accessibilityLabel(label)
                    .accessibilityValue("\(index + 1) of \(candidates.count), \(item.text)")
                    .frame(minHeight:44)
                Text(item.text).font(.subheadline).lineLimit(3)
                    .frame(maxWidth:.infinity,alignment:.leading)
            }
        }
    }
}

private struct PricoveryInterestVisit: Identifiable {
    enum Intent: String { case interested = "Interested", notInterested = "Not interested" }
    let id = UUID()
    let profile: UUID
    var post: URL
    let source: String
    let intent: Intent
    let taughtSelector: String?
    var signature: String? = nil
    var mediaResource: String? = nil
    var sourceFallback = false
    static let unavailable = "unavailable"
    static func safeSelector(_ value: String) -> Bool {
        value.count <= 800 && value.range(of:#"^[a-z][a-z0-9-]*:nth-of-type\([1-9][0-9]*\)(?: > [a-z][a-z0-9-]*:nth-of-type\([1-9][0-9]*\))*$"#,options:.regularExpression) != nil
    }
    static func controlPath(_ scanned: String) -> String? {
        guard scanned.hasPrefix("body>") else { return nil }
        let path = "body:nth-of-type(1) > " + String(scanned.dropFirst(5)).replacingOccurrences(of:">",with:" > ")
        return safeSelector(path) ? path : nil
    }
    static func post(_ candidate: String?, source: String) -> URL? {
        guard let candidate, let page = URL(string:candidate), let owner = URL(string:source),
              page.scheme?.lowercased() == "https", owner.scheme?.lowercased() == "https",
              let host = owner.host?.lowercased(), page.host?.lowercased() == host,
              (page.port ?? 443) == (owner.port ?? 443),
              page.user == nil, page.password == nil, owner.user == nil, owner.password == nil,
              !["mp4","m4v","mov","m3u8","webm","jpeg","jpg","png","gif","webp"].contains(page.pathExtension.lowercased()),
              page.path != "", page.path != "/" || page.query != nil,
              (page.path != owner.path || page.query != owner.query) else { return nil }
        return page
    }
}

@MainActor
private enum PricoveryWebsiteControl {
    static let mediaIdentity = #"""
    if(location.href!==expected)return null;
    const mediaNodes=Array.from(document.querySelectorAll('video,img')).slice(0,700);
    const matching=resource ? mediaNodes.filter(n=>(n.currentSrc||n.src)===resource) : [];
    const mediaTarget=matching.length===1 ? matching[0] : null;
    """#
    static let controlIdentity = #"""
    const stateOf=n=>n.getAttribute('aria-pressed')??n.getAttribute('aria-checked');
    const cardOf=n=>n.closest('article,[role="article"],[data-post-id],[data-video-id]:not(video):not(img)');
    function controlMatches(n){
      if(!n||!n.matches('button,[role="button"]')||
         n.closest('form,dialog,[aria-modal="true"],[inert],[hidden]')||
         n.matches(':disabled,[aria-disabled="true"]'))return false;
      if(resource){
        if(!mediaTarget)return false;
        const card=cardOf(mediaTarget);
        if(!card||card!==cardOf(n)||!card.contains(n))return false;
      }
      const r=n.getBoundingClientRect(),s=getComputedStyle(n);
      return r.width>0&&r.height>0&&s.visibility==='visible'&&s.display!=='none'&&Number(s.opacity)>0&&
        n.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2));
    }
    function keyOf(n){
      const label=(n.getAttribute('aria-label')||n.getAttribute('title')||'').trim().replace(/\s+/g,' ').slice(0,120);
      return label ? [n.localName,n.getAttribute('role')||'',label].join('|') : '';
    }
    """#

    static func applyLike(_ visit: PricoveryInterestVisit, on web: WKWebView, valid: @MainActor () -> Bool) async -> Bool {
        guard visit.intent == .interested, let path = visit.taughtSelector, PricoveryInterestVisit.safeSelector(path),
              let signature = visit.signature else { return false }
        let script = mediaIdentity + controlIdentity + #"""
        const nodes=document.querySelectorAll(path);
        if(nodes.length!==1||!controlMatches(nodes[0]))return '';
        const node=nodes[0],state=stateOf(node),key=keyOf(node);
        if(!key||(state!=='true'&&state!=='false'))return '';
        if(!activate)return key;
        if(key!==expectedKey)return '';
        if(state==='false')node.click();
        return 'sent';
        """#
        var args: [String:Any] = ["expected":visit.post.absoluteString,"resource":visit.mediaResource ?? "",
                                  "path":path,"activate":false,"expectedKey":""]
        // A newly loaded page can hydrate its control after the navigation completes.
        for delay in [0,150,300,600] {
            if delay > 0 {
                do { try await Task.sleep(nanoseconds:UInt64(delay)*1_000_000) } catch { return false }
            }
            guard valid(), !Task.isCancelled, web.url == visit.post, !web.isLoading else { return false }
            guard let key = await SitePrivacy.run(web,script,arguments:args,as:String.self), !key.isEmpty else { continue }
            guard PricoveryBookmarks.fingerprint(key) == signature, valid(), !Task.isCancelled, web.url == visit.post else { return false }
            args["activate"] = true
            args["expectedKey"] = key
            guard await SitePrivacy.run(web,script,arguments:args,as:String.self) == "sent" else { return false }
            // Never activate a second time after dispatch, even if the site gives no acknowledgement.
            for delay in [100,250,450,800] {
                do { try await Task.sleep(nanoseconds:UInt64(delay)*1_000_000) } catch { return false }
                guard valid(), !Task.isCancelled, web.url == visit.post else { return false }
                let selected = await SitePrivacy.run(web,mediaIdentity + controlIdentity + #"""
                const nodes=document.querySelectorAll(path);
                return nodes.length===1&&controlMatches(nodes[0])&&stateOf(nodes[0])==='true';
                """#,arguments:args,as:Bool.self)
                if selected == true { return true }
            }
            return false
        }
        return false
    }

    static func loadAndLike(_ visit: PricoveryInterestVisit, signedIn: Bool, valid: @MainActor () -> Bool) async -> Bool {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = signedIn ? PricoverySessions.store(profileID:visit.profile) : .nonPersistent()
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        config.mediaTypesRequiringUserActionForPlayback = .all
        let web = WKWebView(frame:CGRect(x:0,y:0,width:390,height:844),configuration:config)
        web.setAllMediaPlaybackSuspended(true,completionHandler:nil)
        let delegate = PricoveryInterestWebSurface.Coordinator(origin:visit.post,exactNavigation:true)
        web.navigationDelegate = delegate
        let backing = PortraitScanner.renderListing(web)
        defer {
            web.stopLoading()
            web.navigationDelegate = nil
            if let backing { web.removeFromSuperview(); backing.removeFromSuperview() }
            withExtendedLifetime(delegate) {}
        }
        web.load(URLRequest(url:visit.post,timeoutInterval:8))
        for _ in 0..<32 {
            do { try await Task.sleep(nanoseconds:250_000_000) } catch { return false }
            guard valid(), !Task.isCancelled else { return false }
            if web.url == visit.post && !web.isLoading { return await applyLike(visit,on:web,valid:valid) }
        }
        return false
    }
}

@MainActor
private struct PricoveryInterestBrowser: View {
    let visit: PricoveryInterestVisit
    let validOwner: () -> Bool
    let finish: (String) -> Void
    let save: (String,String?) -> Bool
    @Environment(\.dismiss) private var dismiss
    @State private var web: WKWebView
    let retained: Bool
    @State private var choosing = false
    @State private var busy = false
    private struct Target: Decodable, Equatable {
        let selector: String
        let x: Double, y: Double, width: Double, height: Double
        let toggled: Bool?
        let signature: String?
    }
    @State private var candidates: [PricoveryElementCandidate] = []
    @State private var elementIndex = 0.0
    @State private var browsingControls = false
    @State private var controlQuery = ""
    @State private var manualSourceControl = false
    private var effectiveResource: String { manualSourceControl ? "" : (visit.mediaResource ?? "") }
    @FocusState private var controlQueryFocused: Bool
    private var currentPage: URL? {
        guard let page = web.url, page.scheme?.lowercased() == "https",
              page.host?.lowercased() == visit.post.host?.lowercased(),
              (page.port ?? 443) == (visit.post.port ?? 443), page.user == nil, page.password == nil else { return nil }
        return visit.sourceFallback || page == visit.post ? page : nil
    }
    private var inspectedControl: PricoveryElementCandidate? {
        let index = Int(elementIndex.rounded())
        return choosing && browsingControls && candidates.indices.contains(index) ? candidates[index] : nil
    }
    private func scanControls() {
        guard validOwner(), let page = currentPage, !web.isLoading else {
            status = "Wait for the original website to finish loading."
            return
        }
        choosing = true
        browsingControls = true
        selected = nil
        candidates = []
        elementIndex = 0
        let stamp = UUID()
        generation = stamp
        busy = true
        Task { @MainActor in
            let raw = await SitePrivacy.run(web,SitePrivacy.textLabelCandidates,
                arguments:["origin":"https://" + (visit.post.host ?? ""),
                           "scanMode":"controls","searchText":controlQuery],as:String.self)
            guard stamp == generation else { return }
            busy = false
            guard validOwner(), currentPage == page, choosing else { return }
            candidates = raw.flatMap { try? JSONDecoder().decode([PricoveryElementCandidate].self,from:Data($0.utf8)) } ?? []
            status = candidates.isEmpty ? "No controls found here." : "Choose the website button."
        }
    }

    private func outlineControl(_ item: PricoveryElementCandidate) async {
        guard validOwner(), let page = currentPage, !busy, let host = page.host,
              let path = PricoveryInterestVisit.controlPath(item.selector) else {
            status = "This button cannot be identified. Try another or select visually."
            return
        }
        let stamp = generation
        selected = nil
        let args = ["origin":"https://" + host,"expectedPage":page.absoluteString,
                    "selector":item.selector,"expectedText":""]
        let result = await SitePrivacy.run(web,SitePrivacy.outlineInspectionCandidate,arguments:args,as:String.self)
        guard generation == stamp, currentPage == page, inspectedControl?.id == item.id, !Task.isCancelled else { return }
        guard result?.isEmpty == false else { status = "The button moved. Search again."; return }
        identify(selector:path)
    }

    @State private var selected: Target?
    @State private var confirmedControl: Target?
    @State private var status = "Find the matching website control for this post."
    @State private var generation = UUID()
    init(visit: PricoveryInterestVisit, retainedWeb: WKWebView?, validOwner: @escaping () -> Bool,
         save: @escaping (String,String?) -> Bool, finish: @escaping (String) -> Void) {
        self.visit = visit; self.validOwner = validOwner; self.save = save; self.finish = finish
        retained = retainedWeb != nil
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = PricoverySessions.store(profileID:visit.profile)
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.mediaTypesRequiringUserActionForPlayback = .all
        _web = State(initialValue:retainedWeb ?? WKWebView(frame:.zero,configuration:configuration))
    }
    private func identify(_ point: CGPoint = .zero, size: CGSize = .zero, selector: String? = nil, confirm: Bool = false) {
        guard choosing, !busy, validOwner(), let page = currentPage, !web.isLoading,
              selector.map(PricoveryInterestVisit.safeSelector) ?? (size.width > 0 && size.height > 0) else {
            selected = nil; status = "Return to the exact original post and try again."; return
        }
        busy = true
        let previous = selected
        let token = UUID(); generation = token
        let script = PricoveryWebsiteControl.mediaIdentity + PricoveryWebsiteControl.controlIdentity + """
        if(resource&&!mediaTarget)return '';
        let x=px*innerWidth,y=py*innerHeight, control;
        if(path){const matches=document.querySelectorAll(path);if(matches.length!==1)return ''; control=matches[0];}
        else{control=document.elementFromPoint(x,y)?.closest('button,[role="button"]');}
        if(!controlMatches(control))return '';
        const r=control.getBoundingClientRect(),s=getComputedStyle(control);
        if(!r.width||!r.height||s.visibility!=='visible'||s.display==='none'||Number(s.opacity)<=0)return '';
        x=r.left+r.width/2;y=r.top+r.height/2;
        if(x<0||y<0||x>=innerWidth||y>=innerHeight||!control.contains(document.elementFromPoint(x,y)))return '';
        const parts=[];
        for(let n=control;n&&n!==document.documentElement;n=n.parentElement){
            const tag=n.localName;if(!/^[a-z][a-z0-9-]*$/.test(tag))return '';
            let index=1;for(let p=n.previousElementSibling;p;p=p.previousElementSibling)if(p.localName===tag)index++;
            parts.unshift(tag+':nth-of-type('+index+')');if(parts.length>30)return '';
        }
        const selector=parts.join(' > ');
        if(!selector||selector.length>800||document.querySelectorAll(selector).length!==1)return '';
        const value=control.getAttribute('aria-pressed')??control.getAttribute('aria-checked');
        const toggled=value==='true'?true:value==='false'?false:null;
        const signature=toggled===null ? null : (keyOf(control)||null);
        return JSON.stringify({selector,x:r.left/innerWidth,y:r.top/innerHeight,width:r.width/innerWidth,height:r.height/innerHeight,toggled,signature});
        """
        Task { @MainActor in
            let result = await SitePrivacy.run(web,script,arguments:["expected":page.absoluteString,"resource":effectiveResource,"px":Double(point.x/max(1,size.width)),"py":Double(point.y/max(1,size.height)),"path":selector ?? ""],as:String.self)
            guard generation == token else { return }
            busy = false
            guard validOwner(), currentPage == page, !web.isLoading, let result,
                  let target = try? JSONDecoder().decode(Target.self,from:Data(result.utf8)),
                  PricoveryInterestVisit.safeSelector(target.selector) else {
                selected = nil; status = "No visible button confirmed. Try another control or choose No such button."; return
            }
            if confirm {
                guard let previous, previous.selector == target.selector,
                      abs(previous.x-target.x)<0.02,abs(previous.y-target.y)<0.02 else {
                    selected = nil; status = "The control moved or changed. Select again."; return
                }
                guard previous.signature == target.signature, save(target.selector,manualSourceControl ? nil : target.signature) else { status = "Could not save this control. Retry or keep local feedback only."; return }
                choosing = false
                selected = nil
                confirmedControl = target
                if target.toggled == true { status = "This website control is already selected." }
                else if visit.intent == .interested, target.signature != nil, !manualSourceControl {
                    status = "Control saved. Tap it for this post. Future Likes can also update the website."
                } else { status = "Control saved. Tap the website button to send feedback." }
            } else {
                selected = target
                status = "Is the highlighted button correct? Confirm only if it matches the intended action."
            }
        }
    }
    private func finishVisit() {
        guard !busy, validOwner(), let page = currentPage, !web.isLoading,
              let control = confirmedControl, control.toggled != nil else {
            exit("Local feedback kept. Website action unverified.")
            return
        }
        let stamp = generation
        busy = true
        Task { @MainActor in
            let active = await SitePrivacy.run(web,PricoveryWebsiteControl.mediaIdentity + PricoveryWebsiteControl.controlIdentity + """
            const matches=document.querySelectorAll(path);
            if(matches.length!==1)return false;
            const node=matches[0];
            const rect=node.getBoundingClientRect();
            const style=getComputedStyle(node);
            return controlMatches(node) && rect.width>0 && rect.height>0 && style.visibility==='visible' && style.display!=='none' &&
                Math.abs(rect.left/innerWidth-x)<0.02 && Math.abs(rect.top/innerHeight-y)<0.02 &&
                (node.getAttribute('aria-pressed')??node.getAttribute('aria-checked'))==='true';
            """,arguments:["expected":page.absoluteString,"resource":effectiveResource,
                           "path":control.selector,"x":control.x,"y":control.y],as:Bool.self)
            guard stamp == generation, validOwner(), currentPage == page else { busy = false; return }
            busy = false
            exit(active == true ? "Local feedback kept. Website control shows selected." :
                "Local feedback kept. Website action unverified.")
        }
    }
    private func exit(_ message: String) { generation = UUID(); finish(message); dismiss() }
    var body: some View {
        NavigationStack {
            VStack(spacing:8) {
                Text(visit.intent == .interested ? "Find Like or Interested" : "Find Not interested or Don’t recommend")
                    .font(.subheadline.weight(.semibold)).padding(.horizontal)
                Text(status).font(.footnote).foregroundStyle(.secondary).padding(.horizontal)
                if visit.sourceFallback {
                    Text(manualSourceControl ? "Manual source lesson: no automatic website action will be enabled." :
                        "The exact tape was not retained. Find it on this website, or identify a source control for manual use.")
                        .font(.caption).foregroundStyle(.secondary).padding(.horizontal)
                    if !manualSourceControl {
                        Button("Identify source control manually") {
                            generation = UUID(); busy = false; selected = nil; confirmedControl = nil
                            manualSourceControl = true; choosing = false; browsingControls = false
                            status = "Find a real Interested or Not interested button. Confirming it will not activate it."
                        }.disabled(busy).frame(minHeight:44)
                    }
                }
                GeometryReader { proxy in
                    PricoveryInterestWebSurface(web:web,page:visit.post,retained:retained)
                        .overlay {
                            if choosing {
                                Color.black.opacity(0.06).contentShape(Rectangle())
                                    .gesture(SpatialTapGesture().onEnded {
                                        browsingControls = false
                                        identify($0.location,size:proxy.size)
                                    })
                                    .accessibilityLabel("Select a visible website button")
                                if let selected {
                                    Rectangle().stroke(.yellow,lineWidth:3)
                                        .frame(width:CGFloat(selected.width)*proxy.size.width,height:CGFloat(selected.height)*proxy.size.height)
                                        .position(x:CGFloat(selected.x+selected.width/2)*proxy.size.width,y:CGFloat(selected.y+selected.height/2)*proxy.size.height)
                                        .allowsHitTesting(false).accessibilityHidden(true)
                                }
                            }
                        }
                }
                HStack {
                    TextField("Search button text",text:$controlQuery)
                        .focused($controlQueryFocused).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.search).onSubmit { controlQueryFocused = false; scanControls() }
                        .onChange(of:controlQuery) { _,_ in
                            generation = UUID(); selected = nil; candidates = []; busy = false
                        }
                        .disabled(busy).accessibilityIdentifier("feedback.control.query")
                    Button("Search") { controlQueryFocused = false; scanControls() }
                        .disabled(busy).accessibilityIdentifier("feedback.control.search")
                }.padding(.horizontal).frame(minHeight:44)
                if choosing {
                    if browsingControls {
                        PricoveryElementSlider(candidates:candidates,position:$elementIndex,label:"Website buttons")
                            .padding(.horizontal)
                            .disabled(busy)
                    }
                    HStack {
                        Button("Cancel selection") { browsingControls = false; generation = UUID(); busy = false; selected = nil; choosing = false; status = "Find the matching website control for this post." }
                        Spacer()
                        Button("Save control") {
                            if let selected { identify(selector:selected.selector,confirm:true) }
                        }.disabled(selected == nil || busy).buttonStyle(.borderedProminent)
                    }.padding(.horizontal).frame(minHeight:44)
                    Button("Browse buttons",systemImage:"slider.horizontal.3") { scanControls() }
                        .disabled(busy).frame(minHeight:44)
                } else {
                    HStack {
                        Button("Identify control") { choosing = true; status = "Tap the website control to identify it. This will not activate it." }
                        Spacer()
                        Button("Done") { finishVisit() }.disabled(busy)
                    }.padding(.horizontal).frame(minHeight:44)
                    Button("Browse buttons",systemImage:"slider.horizontal.3") { scanControls() }
                        .disabled(busy).frame(minHeight:44)
                    if let selector = visit.taughtSelector {
                        Button("Locate taught control") { choosing = true; identify(selector:selector) }.frame(minHeight:44)
                    }
                }
                HStack {
                    if !retained {
                        Button("Return to post") { generation = UUID(); busy = false; selected = nil; confirmedControl = nil; choosing = false; web.load(URLRequest(url:visit.post)); status = "Find the matching website control for this post." }
                    }
                    Spacer()
                    Button("No such button") {
                    guard !busy, validOwner() else { return }
                    if save(PricoveryInterestVisit.unavailable,nil) {
                        exit("Local feedback kept. This source is marked as having no matching website control.")
                    } else { status = "Could not save this source’s control setting." }
                }
                }.padding(.horizontal).frame(minHeight:44)
            }.navigationTitle(visit.post.host ?? "Website").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement:.cancellationAction) { Button("Close") { exit("Local feedback kept. No website action verified.") } } }
                .task(id:inspectedControl?.id) {
                    if let item = inspectedControl { await outlineControl(item) }
                }
                .onDisappear { generation = UUID() }
        }
    }
}

// A manual visit does not run discovery/automatic prompt or media teaching actions.
private struct PricoveryInterestWebSurface: UIViewRepresentable {
    let web: WKWebView
    let page: URL
    let retained: Bool
    final class Coordinator: NSObject, WKNavigationDelegate {
        let origin: URL
        let exactNavigation: Bool
        weak var previousDelegate: (any WKNavigationDelegate)?
        init(origin: URL, exactNavigation: Bool = false) { self.origin = origin; self.exactNavigation = exactNavigation }
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy)->Void) {
            guard let url = action.request.url, let target = action.targetFrame else { decisionHandler(.cancel); return }
            if exactNavigation && target.isMainFrame && (url != origin || action.request.httpMethod != "GET") {
                decisionHandler(.cancel); return
            }
            guard !target.isMainFrame || (url.scheme?.lowercased() == "https" && url.user == nil && url.password == nil &&
                  url.host?.lowercased() == origin.host?.lowercased() && (url.port ?? 443) == (origin.port ?? 443)) else { decisionHandler(.cancel); return }
            decisionHandler(.allow)
        }
    }
    func makeCoordinator() -> Coordinator { Coordinator(origin:page,exactNavigation:retained) }
    func makeUIView(context: Context) -> WKWebView {
        context.coordinator.previousDelegate = retained ? web.navigationDelegate : nil
        web.navigationDelegate = context.coordinator
        if retained { web.setAllMediaPlaybackSuspended(false,completionHandler:nil) }
        else { web.load(URLRequest(url:page)) }
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.stopLoading()
        if coordinator.previousDelegate != nil { uiView.setAllMediaPlaybackSuspended(true,completionHandler:nil) }
        uiView.navigationDelegate = coordinator.previousDelegate
    }
}

@MainActor
private struct PricoveryFeedView: View {
    let engineBusy: Bool
    let onDownload: (String, Bool) -> Void
    @ObservedObject var model: PricoveryFeedModel
    let onSearch: () -> Void
    var contextOrigin: PricoveryTapeOrigin? = nil
    let onBack: () -> Void
    var backSnapshot: UIImage? = nil
    private enum EdgeIntent { case undecided, back, other }
    @State private var edgeIntent: EdgeIntent = .undecided
    @State private var edgeOffset: CGFloat = 0
    @State private var edgeFinishing = false
    private var contextual: Bool { contextOrigin != nil }
    @Environment(\.verticalSizeClass) private var verticalSize
    private var landscape: Bool { verticalSize == .compact }
    @EnvironmentObject private var bookmarks: PricoveryBookmarks
    @State private var fillOverride: Bool?
    @State private var peeking = false
    @State private var address = ""
    @State private var fullScreen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("pricovery.fullScreenTimeline") private var keepTimeline = true
    @AppStorage(PricoveryDebugToastPreference.defaultsKey) private var debugToastEnabled = PricoveryDebugToastPreference.defaultValue
    private var clean: Bool { (fullScreen || peeking) && !model.pages.isEmpty }
    private func showFullScreen(_ value: Bool) {
        withAnimation(reduceMotion ? .easeOut(duration:0.12) : .easeInOut(duration:0.27)) {
            fullScreen = value
            showAddress = false
            tip = nil
        }
        Diagnostics.note("player.fullScreen",value ? 1 : 0)
    }
    private func peek(_ down: Bool, clip: PricoveryClip) {
        guard model.selected == clip.id, !fullScreen, !landscape else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.16)) { peeking = down }
    }
    private func tapPlayer(_ clip: PricoveryClip) {
        if clean { showFullScreen(false) } else { model.togglePlayback(clip) }
    }
    private var chromeTransition: AnyTransition {
        reduceMotion ? .opacity : .move(edge:.bottom).combined(with:.opacity)
    }
    @GestureState private var draggingFeed = false
    @State private var showBrowser = false
    @State private var interestVisit: PricoveryInterestVisit?
    @State private var showProfiles = false
    @State private var tip: String?
    @State private var panel: DiscoverPanel?
    @State private var reload = false
    @AppStorage("pricovery.muted") private var muted = true
    @State private var noAudioItemID: ObjectIdentifier?
    private var selectedAudioItem: AVPlayerItem? {
        model.selected.flatMap { model.players[$0]?.currentItem }
    }
    private func hasConfirmedNoAudio(_ clip: PricoveryClip) -> Bool {
        guard !clip.isImage, model.selected == clip.id, model.failedID != clip.id,
              let item = selectedAudioItem, item.status == .readyToPlay else { return false }
        return noAudioItemID == ObjectIdentifier(item)
    }
    // Read only metadata already loaded by the current AVPlayerItem. Do not start
    // another asset/request or infer absence from mute, stalls, HLS or unknown tracks.
    private func inspectAudio(_ item: AVPlayerItem?) async {
        noAudioItemID = nil
        guard let item, let asset = item.asset as? AVURLAsset,
              ["mp4","m4v","mov"].contains(asset.url.pathExtension.lowercased()) else { return }
        let identity = ObjectIdentifier(item)
        for _ in 0..<20 {
            guard !Task.isCancelled, selectedAudioItem === item, item.status != .failed else { return }
            if item.status == .readyToPlay, item.duration.isNumeric, item.duration.seconds > 0,
               case .loaded(let tracks) = asset.status(of: .tracks),
               case .loaded(let choices) = asset.status(of: .availableMediaCharacteristicsWithMediaSelectionOptions) {
                guard !choices.contains(.audible), tracks.contains(where:{ $0.mediaType == .video }),
                      !tracks.contains(where:{ $0.mediaType == .audio }) else { return }
                // A stream's access log may reveal an HLS playlist behind a file-like URL.
                if let kind = item.accessLog()?.events.last?.playbackType, kind.uppercased() != "FILE" { return }
                noAudioItemID = identity
                return
            }
            do { try await Task.sleep(nanoseconds:100_000_000) } catch { return }
        }
    }
    @AppStorage("pricovery.continuous") private var continuous = true
    @State private var pendingShort: URL?
    @State private var pendingBrowse: URL?
    @State private var browserBatch: BrowserFeed?
    @State private var pairingSnapshot: PairSnapshot?
    @State private var sourceWorkspace: URL?
    @State private var resumePairID: String?
    @Environment(\.scenePhase) private var phase
    @State private var showAddress = false
    @State private var suggestion: ShortDestination?
    @State private var visible = false
    private func offerFeed(_ url: URL) {
        address = url.absoluteString
        suggestion = ShortDestination.match(url)
    }
    private func submitSource() {
        if let url = PricoveryFeedModel.sourceInputURL(address), !engineBusy {
            showAddress = false
            if ShortDestination.match(url) != nil { offerFeed(url); return }
        }
        model.discover(address, busy: engineBusy)
    }
    private func playbackGlass<Content: View>(_ content: Content) -> some View {
        content.modifier(PricoveryGlassChrome(shape:Circle(),interactive:true,fallback:.black))
    }

    @ViewBuilder private func media(_ clip: PricoveryClip) -> some View {
        ZStack {
            if let image = model.images[clip.id] {
                Group {
                    if model.selected == clip.id && ["image/gif", "image/webp"].contains(image.mime) {
                        PricoveryImageSurface(image:image,fill:fillOverride == true).allowsHitTesting(false)
                    } else {
                        Image(uiImage:image.preview).resizable().aspectRatio(contentMode:fillOverride == true ? .fill : .fit).allowsHitTesting(false)
                    }
                }
                .contentShape(Rectangle())
                .gesture(TapGesture(count:2).exclusively(before:TapGesture()).onEnded { tap in
                    switch tap {
                    case .first: like(clip,toggle:false)
                    case .second: if clean { showFullScreen(false) } else { model.togglePhotoAdvance(clip) }
                    }
                })
                .onLongPressGesture(minimumDuration:0.32,maximumDistance:12,perform:{ peek(true,clip:clip) },onPressingChanged:{ down in
                    if model.selected == clip.id { model.holdPhotoAdvance(down) }
                    if !down { peek(false,clip:clip) }
                })
                .accessibilityAction(named:Text("Pause or resume photo advance")) { model.togglePhotoAdvance(clip) }
                .accessibilityAction(named:Text("Like")) { like(clip,toggle:false) }
                if model.selected == clip.id && model.pausedID == clip.id && !clean {
                    Button { model.togglePhotoAdvance(clip) } label: {
                        playbackGlass(Image(systemName:"play.fill").font(.system(size:25,weight:.semibold))
                            .foregroundStyle(.white).frame(width:60,height:60))
                    }.buttonStyle(.plain).accessibilityLabel("Resume photo advance")
                }
            } else if let player = model.players[clip.id] {
                PricoveryPlayerSurface(player:player,tap:{ tapPlayer(clip) },
                    hold:{ down in model.hold(clip.id,down:down) },
                    like:{ like(clip,toggle:false) },peek:{ down in peek(down,clip:clip) },fill:fillOverride)
                    .accessibilityElement(children:.ignore)
                    .accessibilityLabel(clean ? "Show feed controls" : model.pausedID == clip.id ? "Play video" : "Pause video")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { tapPlayer(clip) }
                    .accessibilityAction(named:Text("Like")) { like(clip,toggle:false) }
                .onReceive(NotificationCenter.default.publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: player.currentItem)) { _ in
                    model.loop(clip.id, player: player)
                }
                .onDisappear { model.hold(clip.id, down: false) }
                if !clean && model.fastID == clip.id {
                    VStack {
                        Label("2×", systemImage: "forward.fill").font(.headline)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                        Spacer()
                    }.padding(.top, 76).allowsHitTesting(false)
                }
            } else {
                Color.black
                if let entry = model.contextualEntry(clip) {
                    PricoveryStoredPoster(entry:entry,grid:true).scaledToFit().allowsHitTesting(false)
                } else if clip.thumbnail != nil {
                    PricoveryArtwork(model:model,clip:clip).scaledToFit().allowsHitTesting(false)
                }
                if clip.isImage && model.failedID != clip.id { ProgressView().tint(.white) }
            }
            if fullScreen && (clip.isImage || model.players[clip.id] == nil) {
                Button { showFullScreen(false) } label: { Color.clear.contentShape(Rectangle()) }
                    .buttonStyle(.plain).accessibilityLabel("Show feed controls")
            }
            if !clean && model.selected == clip.id && (!clip.isImage || model.failedID == clip.id) {
                VStack(spacing: 8) {
                    if !clip.isImage, model.pausedID == clip.id, model.waitingID != clip.id, model.failedID != clip.id, !hasConfirmedNoAudio(clip) {
                        Button { muted.toggle() } label: {
                            playbackGlass(Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                .font(.system(size:23,weight:.semibold)).foregroundStyle(.white)
                                .frame(width:48,height:48)).contentShape(Circle())
                        }.buttonStyle(.plain)
                            .accessibilityLabel(muted ? "Unmute video" : "Mute video")
                            .accessibilityValue(muted ? "Muted" : "Audio enabled")
                    }
                    if model.failedID == clip.id {
                        Button("Retry") { model.togglePlayback(clip) }.buttonStyle(.borderedProminent)
                    } else if model.waitingID == clip.id {
                        ProgressView().tint(.white).allowsHitTesting(false).frame(height: 60)
                    } else if model.players[clip.id] == nil {
                        Button { model.togglePlayback(clip) } label: {
                            playbackGlass(Image(systemName:"play.fill").font(.system(size:25,weight:.semibold))
                                .foregroundStyle(.white).frame(width:60,height:60))
                        }.buttonStyle(.plain).accessibilityLabel("Play video")
                    } else if !landscape && model.pausedID == clip.id {
                        playbackGlass(Image(systemName:"play.fill").font(.system(size:25,weight:.semibold))
                            .foregroundStyle(.white).frame(width:60,height:60))
                            .allowsHitTesting(false).accessibilityHidden(true)
                    } else { Color.clear.frame(width: 60, height: 60).allowsHitTesting(false) }
                }
            }
        }
    }
    private var feedHeader: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Menu {
                    Button("Profiles", systemImage: "person.2") { showProfiles = true }
                    Divider()
                    ForEach(model.profiles) { profile in
                        let current = model.chosen && model.profileID == profile.id
                        Button { model.selectProfile(profile.id); model.refresh(busy: engineBusy) } label: {
                            Label(profile.name, systemImage: current ? "person.crop.circle.badge.checkmark" : "person.crop.circle")
                        }
                        .accessibilityAddTraits(current ? .isSelected : [])
                    }
                    Divider()
                    Button("Refresh feed",systemImage:"arrow.clockwise") { model.refresh(busy:engineBusy,manual:true); model.refreshPreviews() }.disabled(engineBusy)
                    Button("Sources",systemImage:"slider.horizontal.3") { panel = .order }
                    Button("Add source",systemImage:"plus.circle") { panel = .add }
                    Button("Search tags",systemImage:"magnifyingglass",action:onSearch)
                    Button("Queue",systemImage:"list.bullet") { panel = .media }
                    Button("Source diagnostics",systemImage:"waveform.path.ecg") { panel = .diagnostics }
                    if model.withheld > 0 { Button("Show seen posts") { model.includeSeen() } }
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(model.pages.isEmpty ? "Pricovery" : "For You").font(.headline.bold()).lineLimit(1).minimumScaleFactor(0.7)
                        HStack(spacing: 4) {
                            Text(model.chosen ? model.activeProfile.name : "Choose profile").lineLimit(1)
                            Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold))
                        }.font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal,10).frame(minHeight:44).contentShape(Capsule())
                }.tint(.primary).accessibilityLabel("Feed profile").accessibilityValue(model.activeProfile.name)
                Spacer(minLength:8)
                if let clip = model.pages.first(where:{ $0.id == model.selected }),
                   let owner = PricoveryFeedModel.webURL(clip.accountSource ?? clip.sourceURL) {
                    DiscoverTool(help:"Open original site",tip:$tip,perform:{ model.openOriginal(clip,owner:owner) }) {
                        Image(systemName:"globe").font(.system(size:22,weight:.medium))
                            .foregroundStyle(.primary)
                    }.modifier(PricoveryGlassChrome(shape:Circle(),interactive:true))
                }
            }.padding(.horizontal, 12).padding(.vertical, 8)
            if let site = model.reviewSites.first, model.pages.isEmpty || showAddress {
                Button { model.openBrowser(site) } label: {
                    Label("Teach " + (site.host ?? "website"), systemImage: "scope")
                        .font(.subheadline).padding(.horizontal,12).frame(minHeight:44)
                }.buttonStyle(.plain)
                    .modifier(PricoveryGlassChrome(shape:RoundedRectangle(cornerRadius:18),interactive:true))
            }
            if showAddress {
            HStack {
                Button {
                    if let url = PricoveryFeedModel.sourceInputURL(address), model.addSource(url) {
                        model.openBrowser(url)
                        showBrowser = true
                    }
                }
                label: { Image(systemName: "globe").font(.title2).frame(width:44,height:44) }
                .accessibilityLabel("Review source media")
                .disabled(PricoveryFeedModel.sourceInputURL(address) == nil)
                TextField("Website or playlist URL", text: $address)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    .submitLabel(.go).onSubmit { submitSource() }
                Button { submitSource() } label: {
                    Group {
                        if model.loading { ProgressView() }
                        else { Image(systemName:"arrow.right.circle.fill").font(.title2) }
                    }.frame(width:44,height:44)
                }.accessibilityLabel("Discover media").disabled(model.loading || engineBusy)
            }.padding(.horizontal,8).padding(.vertical,4)
                .modifier(PricoveryGlassChrome(shape:RoundedRectangle(cornerRadius:18)))
                .padding(.horizontal,12).padding(.bottom,8)

            }
        }
        .background(LinearGradient(colors: [.black.opacity(0.82), .clear], startPoint: .top, endPoint: .bottom).ignoresSafeArea(edges: .top))
    }
    private func action(_ symbol: String, _ label: String, accent: Color = .white, trigger: @escaping () -> Void) -> some View {
        DiscoverTool(help:label,tip:$tip,perform:trigger) {
            Image(systemName: symbol).font(.system(size: 26, weight: .semibold))
                .foregroundStyle(accent).frame(width: 44, height: 44)
                .shadow(color: .black.opacity(0.55), radius: 4, y: 1)
                .contentShape(Rectangle())
        }
    }
    @ViewBuilder private func feedbackAction(_ clip: PricoveryClip, positive: Bool, liked: Bool) -> some View {
        let title = positive ? (liked ? "Liked · Undo local like" : "Interested") : "Not interested"
        let teach = positive ? "Identify Interested control" : "Identify Not interested control"
        let visit = contextual ? nil : feedbackLesson(clip,intent:positive ? .interested : .notInterested,forceTeaching:true)
        let button = Button {
            if positive { like(clip) } else { interest(clip,positive:false) }
        } label: {
            Image(systemName:positive ? (liked ? "heart.fill" : "heart") : "hand.thumbsdown")
                .font(.system(size:26,weight:.semibold)).foregroundStyle(liked ? Color.pink : Color.white)
                .frame(width:44,height:44).shadow(color:.black.opacity(0.55),radius:4,y:1)
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(title)
        if let visit {
            button.contextMenu {
                Button(teach,systemImage:"hand.tap") { showFeedbackLesson(visit,clip:clip) }
            }.accessibilityAction(named:Text(teach)) { showFeedbackLesson(visit,clip:clip) }
        } else { button }
    }
    private func syncLibrary() {
        guard !contextual else { return }
        model.library = bookmarks
        bookmarks.sync(model.profiles,current:model.chosen ? model.profileID : nil)
        model.reconcileLikedFeedback()
    }
    private func isLiked(_ clip: PricoveryClip) -> Bool {
        if let entry = model.contextualEntry(clip) { return bookmarks.containsSavedLike(entry) }
        return bookmarks.isLiked(clip,profile:model.profileID)
    }
    private func like(_ clip: PricoveryClip, toggle: Bool = true) {
        guard contextual else { interest(clip,positive:true,toggle:toggle); return }
        guard model.selected == clip.id, bookmarks.owner == model.profileID else { return }
        let liked = isLiked(clip)
        if liked && !toggle { return }
        if let entry = model.contextualEntry(clip) { _ = bookmarks.setSavedLike(entry,liked:!liked) }
        else { _ = bookmarks.setLike(clip,profile:model.profileID,actual:model.downloadURL(clip),liked:!liked) }
    }
    private func interest(_ clip: PricoveryClip, positive: Bool, toggle: Bool = true) {
        guard model.selected == clip.id, !contextual else { return }
        let adding = !positive || !isLiked(clip)
        let lesson = adding ? feedbackLesson(clip,intent:positive ? .interested : .notInterested) : nil
        guard model.feedback(clip,delta:positive ? 3 : -3,toggle:positive && toggle) else { return }
        if let lesson, (!positive || lesson.taughtSelector == nil || lesson.signature == nil), validInterestOwner(lesson) {
            showFeedbackLesson(lesson,clip:clip,excludeClip:!positive)
            return
        }
        if !positive { model.block(clip,domain:false) }
        else if let lesson, validInterestOwner(lesson) { model.sendWebsiteLike(clip,visit:lesson) }
    }
    private func feedbackLesson(_ clip: PricoveryClip, intent: PricoveryInterestVisit.Intent, forceTeaching: Bool = false) -> PricoveryInterestVisit? {
        guard let owner = clip.accountSource,
              let source = model.activeProfile.sources.first(where:{ $0.url == owner && $0.isEnabled }) else { return nil }
        let share = model.shareDestination(clip)
        let candidates = [clip.postLink,clip.originalPage,share?.1 == true ? share?.0.absoluteString : nil]
        let exact = candidates.lazy.compactMap { PricoveryInterestVisit.post($0,source:owner) }.first
        let live = exact == nil ? PricoveryFeedModel.webURL(owner).map { model.retainedOriginal($0)?.url ?? model.entryURL($0) } : nil
        guard let post = exact ?? live, post.host == PricoveryFeedModel.webURL(owner)?.host else { return nil }
        let selector = source.interestControls?[intent.rawValue]
        guard forceTeaching || selector != PricoveryInterestVisit.unavailable else { return nil }
        return PricoveryInterestVisit(profile:model.profileID,post:post,source:owner,intent:intent,
            taughtSelector:forceTeaching && selector == PricoveryInterestVisit.unavailable ? nil : selector,
            signature:source.interestControlSignatures?[intent.rawValue],mediaResource:live == nil ? nil : clip.url)
    }
    @State private var feedbackVisitRequest: UUID?
    private func showFeedbackLesson(_ visit: PricoveryInterestVisit, clip: PricoveryClip, excludeClip: Bool = false) {
        guard validInterestOwner(visit), model.selected == clip.id, feedbackVisitRequest == nil,
              interestVisit == nil else { return }
        let selection = model.tapeSelection(clip)
        func present(_ item: PricoveryInterestVisit, web: WKWebView? = nil) {
            guard validInterestOwner(item), model.ownsTapeSelection(selection) else { return }
            model.interestWebsiteWeb = web
            model.setEnabled(false)
            interestVisit = item
            if excludeClip { model.block(clip,domain:false) }
        }
        if visit.mediaResource == nil {
            let web = PricoveryFeedModel.webURL(visit.source).flatMap { model.retainedOriginal($0) }
            present(visit,web:web?.url == visit.post ? web : nil)
        } else if let owner = PricoveryFeedModel.webURL(visit.source) {
            let request = UUID()
            feedbackVisitRequest = request
            model.message = "Opening the original website…"
            model.holdPhotoAdvance(true)
            model.players[clip.id]?.pause()
            Task { @MainActor in
                defer {
                    if feedbackVisitRequest == request { feedbackVisitRequest = nil }
                    if interestVisit == nil { model.holdPhotoAdvance(false) }
                }
                guard model.ownsTapeSelection(selection), validInterestOwner(visit) else { return }
                // A direct tape may not keep a shadow alive. Open the source
                // immediately if no matching live page can be verified.
                let web = await model.verifiedOriginal(clip,owner:owner,focus:true)
                guard feedbackVisitRequest == request, model.ownsTapeSelection(selection), validInterestOwner(visit) else { return }
                if let web, let page = web.url {
                    var anchored = visit
                    anchored.post = page
                    present(anchored,web:web)
                } else {
                    var fallback = visit
                    fallback.post = model.entryURL(owner)
                    fallback.sourceFallback = true
                    present(fallback)
                }
            }
        }
    }

    private func validInterestOwner(_ visit: PricoveryInterestVisit) -> Bool {
        model.profileID == visit.profile && model.activeProfile.sources.contains { $0.url == visit.source && $0.isEnabled }
    }
    private func contextHeader(_ origin: PricoveryTapeOrigin) -> some View {
        HStack {
            Button(action:onBack) {
                Label(origin.title,systemImage:"chevron.left").font(.headline)
                    .frame(minHeight:44).contentShape(Rectangle())
            }.accessibilityLabel("Back to " + origin.title)
            Spacer()
        }.foregroundStyle(.white).padding(.horizontal,16)
            .shadow(color:.black.opacity(0.8),radius:3,y:1)
    }
    @State private var downloadingClipID: String?
    @State private var downloadCheckID = UUID()
    private func downloadMedia(_ clip: PricoveryClip) {
        guard downloadingClipID == nil else { return }
        let request = UUID()
        downloadCheckID = request
        downloadingClipID = clip.id
        model.message = "Checking media…"
        Task { @MainActor in
            let url = await model.authorizedDownloadURL(clip)
            guard request == downloadCheckID else { return }
            downloadingClipID = nil
            guard let url, model.selected == clip.id else {
                if model.selected == clip.id { model.message = "Media unavailable for download. Retry after playback loads." }
                return
            }
            model.message = ""
            onDownload(url.absoluteString, clip.isImage)
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            guard request == downloadCheckID, downloadingClipID == clip.id else { return }
            downloadCheckID = UUID(); downloadingClipID = nil
            if model.selected == clip.id { model.message = "Media check timed out. Retry." }
        }
    }
    private func contextMore(_ clip: PricoveryClip) -> some View {
        Menu {
            Button("Download media",systemImage:"arrow.down.circle") { downloadMedia(clip) }
                .disabled(downloadingClipID != nil)
        } label: {
            Image(systemName:"ellipsis").font(.system(size:25,weight:.semibold)).frame(width:44,height:44)
                .foregroundStyle(.white).shadow(radius:4).contentShape(Rectangle())
        }.accessibilityLabel("More tools")
    }
    private func canPreview(_ frame: CGRect) -> Bool {
        guard let snapshot = backSnapshot, frame.width > 0 else { return false }
        return abs(snapshot.size.width - frame.width) < 70 &&
            (snapshot.size.width > snapshot.size.height) == (frame.width > frame.height)
    }
    private func trackEdge(_ value: DragGesture.Value, frame: CGRect) {
        guard !edgeFinishing else { return }
        let dx = Double(value.translation.width), dy = Double(value.translation.height)
        if edgeIntent == .undecided {
            edgeIntent = PricoveryTapeNavigation.interactiveStart(x:Double(value.startLocation.x - frame.minX),
                y:Double(value.startLocation.y - frame.minY), dx:dx, dy:dy, height:Double(frame.height),
                scrubbing:model.scrubbingID != nil) ? .back : .other
        }
        guard edgeIntent == .back else { return }
        if model.scrubbingID != nil { cancelEdge(); edgeIntent = .other; return }
        // Without an actual origin image (e.g. first launch never opened Library), never synthesize one.
        edgeOffset = !canPreview(frame) ? 0 : CGFloat(PricoveryTapeNavigation.progress(dx:dx,width:Double(frame.width))) * frame.width
    }
    private func cancelEdge() {
        edgeIntent = .undecided
        edgeFinishing = false
        withAnimation(.easeOut(duration:reduceMotion ? 0.08 : 0.2)) { edgeOffset = 0 }
    }
    private func endEdge(_ value: DragGesture.Value, frame: CGRect) -> Bool {
        guard !edgeFinishing else { return true }
        guard edgeIntent == .back else { edgeIntent = .undecided; return false }
        let commit = PricoveryTapeNavigation.shouldFinish(dx:Double(value.translation.width),
            predicted:Double(value.predictedEndTranslation.width),width:Double(frame.width),scrubbing:model.scrubbingID != nil)
        guard commit else { cancelEdge(); return true }
        edgeIntent = .undecided
        edgeFinishing = true
        if !canPreview(frame) { onBack(); edgeFinishing = false; return true }
        // Navigation happens only at completed transition; cancellation never changes the active tab/model/selection.
        withAnimation(.easeOut(duration:reduceMotion ? 0.08 : 0.18),completionCriteria:.logicallyComplete) {
            edgeOffset = frame.width
        } completion: {
            guard edgeFinishing else { return }
            onBack()
            edgeFinishing = false
            edgeOffset = 0
        }
        return true
    }
    private func navigationDrag(frame: CGRect, gallery: Bool) -> some Gesture {
        DragGesture(minimumDistance:12,coordinateSpace:.global)
            .updating($draggingFeed) { _, value, _ in value = true }
            .onChanged { trackEdge($0,frame:frame) }
            .onEnded { value in
                if endEdge(value,frame:frame) { return }
                if gallery, abs(value.translation.width) > max(45,abs(value.translation.height)*1.5),
                   model.scrubbingID == nil, let clip = model.pages.first(where:{ $0.id == model.selected }) {
                    model.selectChild(value.translation.width < 0 ? 1 : -1,of:clip)
                }
                Diagnostics.note("drag.vertical", Int(value.translation.height))
            }
    }
    private var interactiveContent: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in:.global)
            ZStack(alignment:.topLeading) {
                if let snapshot = backSnapshot, canPreview(frame), edgeOffset > 0 || edgeFinishing {
                    // The original window-size screenshot is aligned using global coordinates.
                    // Subtle parallax follows the finger; reduced motion uses direct translation only.
                    let progress = min(1,max(0,edgeOffset/max(1,frame.width)))
                    Image(uiImage:snapshot).resizable().frame(width:snapshot.size.width,height:snapshot.size.height)
                        .position(x:snapshot.size.width/2-frame.minX-(reduceMotion ? 0 : 20*(1-progress)),
                                  y:snapshot.size.height/2-frame.minY)
                        .overlay { Color.black.opacity(reduceMotion ? 0 : 0.12*(1-Double(progress))) }
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
                feedContent.offset(x:edgeOffset)
                if edgeOffset > 0 {
                    LinearGradient(colors:[.clear,.black.opacity(0.28)],startPoint:.leading,endPoint:.trailing)
                        .frame(width:12).offset(x:edgeOffset-12).allowsHitTesting(false).accessibilityHidden(true)
                }
            }
        }
        .onChange(of:draggingFeed) { _,value in
            model.setDrag(value)
            if !value {
                // GestureState also resets on interruption, where SwiftUI does not call onEnded.
                DispatchQueue.main.async {
                    if edgeIntent == .back && !edgeFinishing { cancelEdge() }
                    else if edgeIntent == .other { edgeIntent = .undecided }
                }
            }
        }
    }
    private func bookmarkAction(_ clip: PricoveryClip) -> some View {
        let entry = model.contextualEntry(clip)
        let key = entry.flatMap { bookmarks.containsSavedBookmark($0) ? $0.id : nil }
            ?? (entry == nil ? bookmarks.storedKey(clip,profile:model.profileID) : nil)
        return action(key == nil ? "bookmark" : "bookmark.fill",key == nil ? "Bookmark in Library" : "Remove bookmark") {
            if let key {
                model.message = bookmarks.remove(key) ? "Bookmark removed" : "Could not remove bookmark."
            } else {
                syncLibrary()
                let ok = entry.map { bookmarks.addSavedBookmark($0) }
                    ?? bookmarks.add(clip,profile:model.profileID,actual:model.downloadURL(clip))
                if ok { model.cachePoster(clip) }
                model.message = ok ? "Bookmarked in Library" : "Could not save this link. Try again."
            }
        }
    }
    private func more(_ clip: PricoveryClip) -> some View {
        Menu {
            Button("Queue",systemImage:"list.bullet") { panel = .media }
            Menu("Correct this media",systemImage:"scope") {
                Section {
                    Button("This is an ad",systemImage:"minus.circle") { model.correctAd(clip) }
                    Button("This is a thumbnail",systemImage:"play.rectangle.on.rectangle") {
                        if let snapshot = model.pairFromFeed(clip) {
                            if let player = model.players[clip.id], player.rate > 0 {
                                resumePairID = clip.id
                                player.pause()
                            }
                            pairingSnapshot = snapshot
                        } else { model.teach(clip,as:.thumbnail) }
                    }
                    if clip.isImage {
                        Button("Hide this thumbnail",systemImage:"eye.slash") { model.hideThumbnail(clip) }
                    }
                    if clip.isImage || model.canCorrect(clip,photo:true) {
                        Button("This is a photo",systemImage:"photo") { model.changeInterpretation(clip,photo:true) }
                    }
                }
                Divider()
                Section {
                    Button("Teach full links",systemImage:"link") { model.teach(clip,as:.thumbnail) }
                    Button("Teach an ad layer",systemImage:"eye.slash") { model.teach(clip,as:.ad) }
                }
            }
            Button("Download media",systemImage:"arrow.down.circle") { downloadMedia(clip) }
                .disabled(downloadingClipID != nil)
            Divider()
            Button("Suggest less",systemImage:"hand.thumbsdown") { interest(clip,positive:false) }
            Button("Topic preferences",systemImage:"tag") { panel = .less }
            if let url = PricoveryFeedModel.webURL(clip.accountSource ?? clip.sourceURL) {
                if clip.isImage {
                    Toggle(isOn:Binding(
                        get:{ model.imagesHidden(for:url) },set:{ model.setImagesHidden($0,for:url) })) {
                        Label("Hide images for this source",systemImage:"eye.slash")
                    }
                }
                Button("Source controls",systemImage:"slider.horizontal.3") { sourceWorkspace = url }
            }
        } label: {
            Image(systemName:"ellipsis").font(.system(size:25,weight:.semibold)).frame(width:44,height:44)
                .foregroundStyle(.white).shadow(radius:4).contentShape(Rectangle())
        }.accessibilityLabel("More tools")
    }

    @State private var expandedDescriptionID: String?
    private func overlay(_ clip: PricoveryClip, bottom: CGFloat, height: CGFloat) -> some View {
        let liked = isLiked(clip)
        let host = clip.displaySiteName
        let expanded = expandedDescriptionID == clip.id && model.selected == clip.id
        return ZStack(alignment: .bottomLeading) {
            if !clean {
            LinearGradient(stops: [.init(color: .clear, location: expanded ? 0.12 : 0.47), .init(color: .black.opacity(expanded ? 0.96 : 0.78), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing:6) {
                        Text(host)
                            .font(.subheadline.bold()).lineLimit(1)
                        if clip.isImage || hasConfirmedNoAudio(clip) {
                            Text(clip.isImage ? clip.formatName : "No audio").font(.caption2.weight(.bold)).padding(.horizontal,5).padding(.vertical,2)
                                .background(.white.opacity(0.22),in:RoundedRectangle(cornerRadius:4))
                        }
                        if let gallery = clip.gallery {
                            Text("\((clip.child ?? 0) + 1)/\(gallery.count)").font(.caption.monospacedDigit())
                        }
                    }
                    let title = clip.displayTitle == "/" ? "" : clip.displayTitle
                    let caption = clip.displayCaption ?? ""
                    let firstLine = title.isEmpty ? caption : title
                    if !firstLine.isEmpty {
                        Button {
                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                                expandedDescriptionID = expanded ? nil : clip.id
                            }
                        } label: {
                            HStack(alignment: .top, spacing: 6) {
                                Text(expanded ? "Collapse description" : firstLine).font(.body.weight(.medium)).lineLimit(expanded ? 1 : 3)
                                Image(systemName: expanded ? "chevron.down" : "chevron.up")
                                    .font(.caption.weight(.semibold))
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                            .accessibilityLabel(expanded ? "Collapse description" : "Expand description")
                            .accessibilityValue(firstLine)
                    }
                    if expanded {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 7) {
                                if !title.isEmpty { Text(title).font(.body.weight(.medium)) }
                                if !caption.isEmpty && caption != title { Text(caption).font(.body) }
                                if let creator = clip.creator { Text("Creator: " + creator).font(.footnote) }
                                if !clip.displayTopics.isEmpty { Text(clip.displayTopics.map { "#" + $0 }.joined(separator: "  ")).font(.footnote) }
                                Text(model.routeSummary(clip)).font(.caption).foregroundStyle(.white.opacity(0.8))
                            }.frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
                        }.frame(maxHeight: min(230, max(90, height * 0.38)))
                    }
                    let tags = clip.displayTopics
                    if !expanded && !tags.isEmpty {
                        Text(tags.prefix(3).map { "#" + String($0.prefix(32)) }.joined(separator: "  "))
                            .font(.footnote.weight(.semibold)).lineLimit(1).foregroundStyle(.white.opacity(0.85))
                    }
                    if model.selected == clip.id && !model.message.isEmpty {
                        Text(model.message).font(.footnote.weight(.medium)).lineLimit(2)
                    }
                }
                .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(spacing: 7) {
                    feedbackAction(clip,positive:true,liked:liked)
                    if !contextual { feedbackAction(clip,positive:false,liked:false) }
                    bookmarkAction(clip)
                    if let destination = model.shareDestination(clip) {
                        ShareLink(item:destination.0) {
                            Image(systemName:"square.and.arrow.up").font(.system(size:23,weight:.semibold))
                                .frame(width:44,height:44)
                        }.accessibilityLabel(destination.1 ? "Share media" : "Share source")
                    }
                    action("arrow.up.left.and.arrow.down.right","Full screen · Tap the media to return") { showFullScreen(true) }
                    if contextual { contextMore(clip) } else { more(clip) }
                }
            }.foregroundStyle(.white).padding(.leading, 18).padding(.trailing, 8).padding(.bottom, bottom + 36)
            .transition(chromeTransition)
            }
            if (!clean || keepTimeline), let player = model.players[clip.id], model.selected == clip.id {
                PricoveryProgress(player:player, begin:{ model.beginScrub(clip.id,player:player) },
                                   finish:{ model.finishScrub(clip.id,player:player,target:$0) },
                                   warm:{ model.warmSeek(clip.id,player:player,seconds:$0) })
                    .id(ObjectIdentifier(player))
                    .padding(.horizontal,16).padding(.bottom,max(clean ? 14 : 0,bottom - 10))
                    .transition(chromeTransition)
            }
        }
    }
    private var pager: some View {
        GeometryReader { safe in
            GeometryReader { proxy in
            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(model.pages) { clip in
                        ZStack(alignment: .bottomLeading) {
                            Rectangle().fill(.black)
                            media(clip)
                                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
                                .clipped()
                                .simultaneousGesture(MagnificationGesture().onEnded { value in
                                    if value > 1.05 { fillOverride = true }
                                    else if value < 0.95 { fillOverride = false }
                                })
                            if !landscape || clean { overlay(clip, bottom: safe.safeAreaInsets.bottom, height: proxy.size.height) }
                        }.frame(width: proxy.size.width, height: proxy.size.height).clipped()
                            .accessibilityHidden(model.selected != clip.id).id(clip.id)
                    }
                }.scrollTargetLayout()
            }.scrollIndicators(.hidden).scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollBounceBehavior(.always,axes:.vertical)
            .refreshable { if !contextual { await model.refreshFromTop(busy:engineBusy) } }
            .accessibilityScrollAction { direction in
                guard let index = model.pages.firstIndex(where: { $0.id == model.selected }) else { return }
                let next = index + (direction == .bottom ? 1 : direction == .top ? -1 : 0)
                if model.pages.indices.contains(next) { model.selected = model.pages[next].id }
            }
            .scrollDisabled(model.scrubbingID != nil || edgeIntent == .back || edgeFinishing)
            .scrollPosition(id: $model.selected)
            .simultaneousGesture(navigationDrag(frame:proxy.frame(in:.global),gallery:true))
            }.ignoresSafeArea(.container, edges: .vertical)
        }
    }
    private var feedContent: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            if model.pages.isEmpty {
                VStack(spacing: 16) {
                    if model.loading || model.refilling || model.validating || (model.chosen && engineBusy) {
                        ProgressView().tint(.white)
                        Text(engineBusy ? "Preparing media engine…" : "Finding media…")
                    } else {
                        Image("pricovery_mark").resizable().frame(width: 76, height: 76)
                        Text(model.message.isEmpty ? "Choose a profile or add a source" : model.message)
                            .multilineTextAlignment(.center)
                        if !showAddress {
                            Button { showAddress = true } label: {
                                Label("Paste a website link", systemImage: "link").font(.headline).padding(.horizontal, 16).padding(.vertical, 7)
                            }.buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
                        }
                        Button("Manage sources") { panel = .order }
                        if model.withheld > 0 { Button("Show seen posts") { model.includeSeen() } }
                        if !model.activity.isEmpty { Button("Source diagnostics") { panel = .diagnostics } }
                        if model.chosen, let first = model.activeProfile.sources.first(where:{ $0.isEnabled }), let url = PricoveryFeedModel.webURL(first.url) {
                            Button("Review \(url.host ?? "source")") { model.openBrowser(url) }
                        }
                    }
                }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay { GeometryReader { proxy in
                        // An edge-only empty-screen target does not intercept the central buttons.
                        Color.clear.frame(width:24).frame(maxHeight:.infinity).contentShape(Rectangle())
                            .gesture(navigationDrag(frame:proxy.frame(in:.global),gallery:false))
                            .frame(maxWidth:.infinity,alignment:.leading)
                    } }
            } else {
                pager
            }

            if ((!landscape || contextual) && !clean) || model.pages.isEmpty {
                if let contextOrigin { contextHeader(contextOrigin) }
                else { feedHeader.transition(reduceMotion ? .opacity : .move(edge:.top).combined(with:.opacity)) }
            }
        }
        .overlay {
            if let tip, !clean {
                Text(tip).font(.subheadline.weight(.semibold)).multilineTextAlignment(.center)
                    .padding(.horizontal,16).padding(.vertical,10)
                    .foregroundStyle(.white).background(.black.opacity(0.85),in:Capsule())
                    .padding(32).allowsHitTesting(false)
            }
        }
        .overlay(alignment:.top) {
            if debugToastEnabled, let diagnostic = model.scanToast, !clean {
                Text(diagnostic).font(.footnote.weight(.medium)).multilineTextAlignment(.leading)
                    .foregroundStyle(.white).padding(10)
                    .background(.black.opacity(0.90),in:RoundedRectangle(cornerRadius:12))
                    .padding(.horizontal,16).padding(.top,58).allowsHitTesting(false)
                    .accessibilityLabel(diagnostic)
            }
        }
        .onChange(of:debugToastEnabled) { _,enabled in if !enabled { model.clearScanToast() } }
        .onChange(of:muted) { _,value in model.setMuted(value) }
        .onChange(of:continuous) { _,value in model.continuousChanged(value) }
        .toolbar((landscape || clean) && !model.pages.isEmpty ? .hidden : .automatic, for: .tabBar)
        .statusBarHidden((landscape || clean) && !model.pages.isEmpty)
        .onChange(of:model.pages.isEmpty) { _,empty in if empty { fullScreen = false } }
        .onChange(of:model.failedID) { _,failed in if clean && failed != nil { showFullScreen(false) } }
        .accessibilityAction(.escape) { if clean { showFullScreen(false) } else { onBack() } }
        .task(id:model.failedID) { if contextual, let id = model.failedID { await model.recoverContextEntry(id) } }
        .ignoresSafeArea(.container, edges: landscape && !model.pages.isEmpty ? .all : [])
        .environment(\.colorScheme, .dark)
    }
    private var observedContent: some View {
        interactiveContent
        .task(id:selectedAudioItem.map(ObjectIdentifier.init)) {
            await inspectAudio(selectedAudioItem)
        }
        .onChange(of: model.loading) { _, busy in if busy { showAddress = false } }
        .onChange(of: model.profileID) { _,_ in address = ""; feedbackVisitRequest = nil; interestVisit = nil; syncLibrary() }
        .onChange(of: model.chosen) { _,_ in syncLibrary() }
        .onChange(of: showProfiles) { _,open in if !open { syncLibrary() } }
        .onChange(of: landscape) { _, value in Diagnostics.note("landscape", value ? 1 : 0) }
        .onChange(of: model.selected) { old, id in
            expandedDescriptionID = nil
            downloadCheckID = UUID(); downloadingClipID = nil
            peeking = false
            fillOverride = nil
            if let old, let id, let a = model.pages.firstIndex(where: { $0.id == old }),
               let b = model.pages.firstIndex(where: { $0.id == id }) {
                Diagnostics.note("selection.delta", b - a)
                if b == a + 1 { model.movedForward(from: model.pages[a]) }
            }
            if !engineBusy, let id { model.activate(id) }
        }
        .onChange(of: model.browserURL) { _, url in if url != nil { showBrowser = true } }
    }
    private var lifecycleContent: some View {
        observedContent
        .onChange(of: engineBusy) { _, busy in
            model.setEnabled(panel == nil && visible && !busy && phase == .active && interestVisit == nil && !showBrowser && !showProfiles)
            if !contextual && panel == nil && visible && !busy && suggestion == nil && model.clips.isEmpty && !model.activeProfile.sources.isEmpty && interestVisit == nil && !showBrowser && !showProfiles { model.refresh(busy: false) }
        }
        .onChange(of: phase) { _, value in
            model.setEnabled(panel == nil && visible && value == .active && !engineBusy && interestVisit == nil && !showBrowser && !showProfiles)
            if value != .active { model.suspendShadow() }
        }
        .onChange(of: showBrowser) { _, open in model.setEnabled(browserBatch == nil && panel == nil && visible && !open && !engineBusy && phase == .active && interestVisit == nil && !showProfiles) }
        .onChange(of: showProfiles) { _, open in model.setEnabled(panel == nil && visible && !open && !engineBusy && phase == .active && interestVisit == nil && !showBrowser) }
        .onDisappear {
            self.visible = false; self.model.setEnabled(false)
            expandedDescriptionID = nil
            downloadCheckID = UUID(); downloadingClipID = nil
            edgeFinishing = false; edgeIntent = .undecided; edgeOffset = 0
        }
        .onAppear {
            visible = true
            syncLibrary()
            model.setEnabled(browserBatch == nil && panel == nil && visible && !engineBusy && phase == .active && interestVisit == nil && !showBrowser && !showProfiles)
            if !contextual && browserBatch == nil && interestVisit == nil && !showBrowser && !model.hasCandidates && model.clips.isEmpty &&
               !model.validating && !model.activeProfile.sources.isEmpty { model.refresh(busy: engineBusy) }
        }
    }
    var body: some View {
        lifecycleContent
        .alert(item: $suggestion) { choice in
            Alert(title: Text("Open \(choice.name)?"),
                  message: Text("Watch the site's feed in Pricovery or keep using the mixed feed. The site may require sign-in."),
                  primaryButton: .default(Text("Open \(choice.name)")) {
                      model.discover(choice.address, busy: engineBusy, focus: true)
                  },
                  secondaryButton: .cancel(Text("Use mixed feed")) {
                      model.discover(address, busy: engineBusy)
                  })
        }
        .onChange(of:panel) { _,value in
            model.setEnabled(value == nil && visible && phase == .active && !engineBusy && interestVisit == nil && !showBrowser && !showProfiles)
        }
        .sheet(item:$panel,onDismiss:{
            syncLibrary()
            let refresh = reload
            reload = false
            if let url = pendingShort { pendingShort = nil; model.discover(url.absoluteString,busy:engineBusy,focus:true) }
            else if let url = pendingBrowse { pendingBrowse = nil; model.openBrowser(url,openOriginal:true); showBrowser = true }
            else if refresh { model.refresh(busy:engineBusy) }
        }) { value in
            DiscoverOptions(model:model,panel:value,reload:$reload,browse:$pendingBrowse,shortURL:$pendingShort)
        }
        .sheet(isPresented:Binding(get:{ sourceWorkspace != nil },set:{ if !$0 { sourceWorkspace = nil } }),
               onDismiss:{
                   model.setEnabled(visible && !engineBusy && phase == .active && !showBrowser && !showProfiles && panel == nil)
               }) {
            if let sourceWorkspace { PricoverySourceWorkspace(model:model,source:sourceWorkspace) }
        }
        .onChange(of:sourceWorkspace) { _,source in
            if source != nil { model.setEnabled(false) }
        }
        .sheet(item:$pairingSnapshot,onDismiss:{
            if let id = resumePairID, model.selected == id,
               let player = model.players[id], model.pausedID != id { player.play() }
            resumePairID = nil
        }) { snapshot in
            SnapshotPairPicker(snapshot:snapshot,findMore:{
                model.openBrowser(snapshot.entry,correction:.thumbnail,pair:snapshot.seed)
            }) { pairs in
                guard let pair = pairs.first else { return false }
                return model.correctSnapshotPair(snapshot,pair)
            }
        }
        .sheet(isPresented: $showProfiles, onDismiss: {
            if model.pages.isEmpty && !model.activeProfile.sources.isEmpty { model.refresh(busy: engineBusy) }
        }) {
            PricoveryProfileSheet(model:model)
        }
        .fullScreenCover(item:$interestVisit,onDismiss:{
            model.interestWebsiteWeb = nil
            model.setEnabled(visible && !engineBusy && phase == .active && !showBrowser && !showProfiles && panel == nil)
        }) { visit in
            PricoveryInterestBrowser(visit:visit,retainedWeb:model.interestWebsiteWeb,validOwner:{ validInterestOwner(visit) },
                save:{ model.rememberInterestControl($0,signature:$1,visit:visit) }) { result in
                if validInterestOwner(visit) { model.message = result }
            }
        }
        .fullScreenCover(isPresented: $showBrowser, onDismiss: {
            model.releaseOriginal()
            model.browserURL = nil
            if let batch = browserBatch {
                browserBatch = nil
                model.setEnabled(visible && !engineBusy && phase == .active && !showProfiles && panel == nil)
                model.startBrowserFeed(batch)
            }
        }) {
            if let url = model.browserURL {
                if let original = model.originalWebsite {
                    PricoveryBrowserView(url:url,profileID:model.profileID,autoTeach:false,
                        startingPost:original,retainedWeb:model.originalWebsiteWeb,onRetry:{
                            let owner = model.browserOwner ?? url
                            if let source = model.activeProfile.sources.first(where:{ $0.url == owner.absoluteString }),
                               model.setSession(true,source:source) { model.message = "Session allowed. Retry discovery from the website." }
                        },sessionAllowed:{ model.browserSessionAllowed($0) },onCollect:{ batch in
                            browserBatch = batch
                            showBrowser = false
                        }).environmentObject(model)
                } else {
                PricoveryNativeTeaching(entry:url,owner:model.browserOwner ?? url,pairSeed:model.pairingSeed,
                    correction:model.correction,originalWebsite:nil) { batch in
                    browserBatch = batch
                    showBrowser = false
                }
                .environmentObject(model)
                }
            }
        }
    }
}

@MainActor
private struct PricoveryProgress: View {
    let player: AVPlayer
    let begin: () -> Void
    let finish: (Double?) -> Void
    var warm: ((Double) -> Void)? = nil
    @AppStorage("pricovery.thumbnails") private var thumbnails = true
    @State private var fraction: Double?
    @GestureState private var dragging = false
    @State private var images: [Int:UIImage] = [:]
    @State private var generator: AVAssetImageGenerator?
    @State private var noFrames = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var duration: Double {
        let value = player.currentItem?.duration.seconds ?? 0
        return value.isFinite && value > 0 ? value : 0
    }
    private func time(_ seconds: Double) -> String {
        let s = Int(max(0,min(seconds, 864000)))
        return s >= 3600 ? String(format:"%d:%02d:%02d",s/3600,(s/60)%60,s%60) : String(format:"%d:%02d",s/60,s%60)
    }
    private func preview(_ seconds: Double) -> UIImage? {
        guard let nearest = images.keys.min(by:{abs(Double($0)-seconds) < abs(Double($1)-seconds)}) else { return nil }
        return images[nearest]
    }
    private func thumbnail(_ at: Int, using source: AVAssetImageGenerator) async {
        guard !Task.isCancelled, images[at] == nil else { return }
        let seek = CMTime(seconds:Double(at),preferredTimescale:600)
        guard let frame = try? await source.image(at:seek), !Task.isCancelled else { return }
        if images.count >= 16, let far = images.keys.max(by: { abs($0-at) < abs($1-at) }) { images[far] = nil }
        images[at] = UIImage(cgImage:frame.image)
    }
    private func preload() async {
        guard thumbnails, let item = player.currentItem else { return }
        for _ in 0..<20 {
            if duration > 0 && player.timeControlStatus == .playing { break }
            do { try await Task.sleep(nanoseconds:200_000_000) } catch { return }
        }
        guard !Task.isCancelled, duration > 0, player.currentItem === item else { return }
        let source = AVAssetImageGenerator(asset:item.asset)
        source.maximumSize = CGSize(width:160,height:128)
        source.appliesPreferredTrackTransform = true
        source.requestedTimeToleranceBefore = CMTime(seconds:1,preferredTimescale:600)
        source.requestedTimeToleranceAfter = CMTime(seconds:1,preferredTimescale:600)
        generator = source
        let count = ProcessInfo.processInfo.isLowPowerModeEnabled ? 3 : 7
        do { try await Task.sleep(nanoseconds:900_000_000) } catch { return }
        for i in 0..<count {
            guard !Task.isCancelled, player.currentItem === item, fraction == nil else { return }
            await thumbnail(Int(duration * (Double(i)+0.4) / Double(count)),using:source)
            if i >= 1 && images.isEmpty { noFrames = true; break }
            do { try await Task.sleep(nanoseconds:200_000_000) } catch { return }
        }
    }
    @ViewBuilder private func buffered(width: CGFloat, duration: Double) -> some View {
        let segments = player.currentItem?.loadedTimeRanges ?? []
        ForEach(segments.indices,id:\.self) { i in
            let segment = segments[i].timeRangeValue
            let start = segment.start.seconds
            let end = CMTimeRangeGetEnd(segment).seconds
            if start.isFinite && end.isFinite && end > start && duration > 0 {
                let left = max(0,min(1,start/duration))
                let right = max(left,min(1,end/duration))
                Capsule().fill(.gray.opacity(0.76)).frame(width:width * CGFloat(right-left)).offset(x:width * CGFloat(left))
            }
        }
    }
    @ViewBuilder private func bubble(_ target: Double) -> some View {
        VStack(spacing:4) {
            if thumbnails && !noFrames && images.isEmpty { ProgressView().tint(.white) }
            if thumbnails, let image = preview(target) {
                Image(uiImage:image).resizable().scaledToFit().frame(width:120,height:88)
                    .clipShape(RoundedRectangle(cornerRadius:7))
            }
            Text(time(target) + " / " + time(duration)).font(.caption.monospacedDigit().weight(.semibold))
        }.foregroundStyle(.white).padding(7).background(.black.opacity(0.82),in:RoundedRectangle(cornerRadius:12))
            .fixedSize().allowsHitTesting(false)
    }
    var body: some View {
        TimelineView(.periodic(from:.now, by:0.25)) { _ in
            let length = duration
            let position = player.currentTime().seconds
            if length > 0 && position.isFinite && player.currentItem?.seekableTimeRanges.isEmpty == false {
                let progress = fraction ?? min(1,max(0,position/length))
                GeometryReader { geo in
                    let width = max(1,geo.size.width)
                    let x = width * CGFloat(progress)
                    ZStack(alignment:.leading) {
                        Capsule().fill(.white.opacity(0.17))
                        buffered(width:width,duration:length)
                        Capsule().fill(.white).frame(width:x)
                        Circle().fill(.white).frame(width:fraction == nil ? 7 : 18,height:fraction == nil ? 7 : 18)
                            .offset(x:x - (fraction == nil ? 3.5 : 9))
                    }
                    .frame(height:fraction == nil ? 3 : 9)
                    .animation(reduceMotion ? nil : .easeOut(duration:0.12),value:fraction != nil)
                    .overlay(alignment:.bottomLeading) {
                        if fraction != nil {
                            bubble(PlaybackPolicy.scrubTime(x:Double(x),width:Double(width),duration:length) ?? progress * length)
                                .frame(width:148)
                                .offset(x:max(0,min(width-148,x-74)),y:-22)
                        }
                    }
                    .frame(height:44).contentShape(Rectangle())
                    .highPriorityGesture(DragGesture(minimumDistance:0,coordinateSpace:.local)
                        .updating($dragging) { _, flag, _ in flag = true }
                        .onChanged { gesture in
                            if fraction == nil { begin() }
                            fraction = min(1,max(0,Double(gesture.location.x/width)))
                        }
                        .onEnded { gesture in
                            let target = PlaybackPolicy.scrubTime(x:Double(gesture.location.x),width:Double(width),duration:length)
                            fraction = nil
                            finish(target)
                        })
                    .accessibilityElement(children:.ignore).accessibilityLabel("Playback position")
                    .accessibilityValue(time(progress*length) + " of " + time(length))
                    .accessibilityAdjustableAction { direction in
                        begin()
                        finish(min(length,max(0,position + (direction == .increment ? 1 : -1))))
                    }
                }
            }
        }
        .frame(height:44)
        .task(id:thumbnails) {
            if thumbnails { noFrames = false; await preload() }
            else { generator?.cancelAllCGImageGeneration(); generator = nil; images.removeAll() }
        }
        .task(id:fraction.map { Int($0 * duration) }) {
            guard let fraction, duration.isFinite, duration > 0 else { return }
            do { try await Task.sleep(nanoseconds:160_000_000) } catch { return }
            guard !Task.isCancelled else { return }
            let aim = fraction * duration
            warm?(aim)
            if thumbnails, let generator, !noFrames { await thumbnail(Int(aim),using:generator) }
        }
        .onChange(of:dragging) { _, active in
            if !active && fraction != nil { fraction = nil; finish(nil) }
        }
        .onDisappear {
            if fraction != nil { finish(nil) }
            generator?.cancelAllCGImageGeneration()
            generator = nil
            images.removeAll()
        }
    }
}

@MainActor

private struct PricoveryPlayerSurface: UIViewRepresentable {
    let player: AVPlayer
    let tap: () -> Void
    let hold: (Bool) -> Void
    var like: (() -> Void)? = nil
    var peek: ((Bool) -> Void)? = nil
    var fill: Bool? = nil
    final class Surface: UIView, UIGestureRecognizerDelegate {
        var likeAction: (() -> Void)?
        var tapAction: (() -> Void)?
        var holdAction: ((Bool) -> Void)?
        var peekAction: ((Bool) -> Void)?
        var userFill: Bool?
        private var edgePress = false
        func install() {
            let press = UILongPressGestureRecognizer(target: self, action: #selector(pressed(_:)))
            press.minimumPressDuration = 0.32
            press.allowableMovement = 12
            press.delegate = self
            let tap = UITapGestureRecognizer(target:self,action:#selector(tapped(_:)))
            let doubleTap = UITapGestureRecognizer(target:self,action:#selector(doubleTapped(_:)))
            doubleTap.numberOfTapsRequired = 2
            tap.require(toFail:press)
            tap.require(toFail:doubleTap)
            doubleTap.require(toFail:press)
            addGestureRecognizer(press)
            addGestureRecognizer(doubleTap)
            addGestureRecognizer(tap)
        }
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            edgePress = PlaybackPolicy.edge(x:touch.location(in:self).x,width:bounds.width)
            return edgePress || peekAction != nil
        }
        @objc private func tapped(_ gesture: UITapGestureRecognizer) {
            tapAction?()
        }
        @objc private func doubleTapped(_ gesture: UITapGestureRecognizer) {
            likeAction?()
        }
        override func layoutSubviews() {
            super.layoutSubviews()
            updateGravity()
        }
        func updateGravity() {
            guard let video = layer as? AVPlayerLayer else { return }
            let size = video.player?.currentItem?.presentationSize ?? .zero
            guard size.width > 0, size.height > 0, bounds.width > 0, bounds.height > 0 else {
                video.videoGravity = .resizeAspect
                return
            }
            let ratio = (size.width / size.height) / (bounds.width / bounds.height)
            // Preserve wide footage. Only fill the viewport for a near-match portrait.
            let fill = size.height > size.width && bounds.height > bounds.width && ratio > 0.77 && ratio < 1.30
            let gravity: AVLayerVideoGravity = (userFill ?? fill) ? .resizeAspectFill : .resizeAspect
            if video.videoGravity != gravity { video.videoGravity = gravity }
        }
        @objc private func pressed(_ gesture: UILongPressGestureRecognizer) {
            switch gesture.state {
            case .began: (edgePress ? holdAction : peekAction)?(true)
            case .ended, .cancelled, .failed: (edgePress ? holdAction : peekAction)?(false)
            default: break
            }
        }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil { holdAction?(false); peekAction?(false) }
        }
        override class var layerClass: AnyClass { AVPlayerLayer.self }
    }
    func makeUIView(context: Context) -> Surface {
        let v = Surface()
        v.clipsToBounds = true
        v.likeAction = like
        v.tapAction = tap
        v.holdAction = hold
        v.peekAction = peek
        v.userFill = fill
        v.install()
        let layer = v.layer as! AVPlayerLayer
        layer.videoGravity = .resizeAspect
        layer.player = player
        return v
    }
    func updateUIView(_ uiView: Surface, context: Context) {
        uiView.likeAction = like
        uiView.tapAction = tap
        uiView.holdAction = hold
        uiView.peekAction = peek
        uiView.userFill = fill
        let layer = uiView.layer as! AVPlayerLayer
        if layer.player !== player { layer.player = player }
        uiView.updateGravity()
    }
}

@MainActor
private enum SitePrivacy {
    // Swift's WebKit overloads with a default nil completion handler return Void
    // even when awaited. Explicitly receive, type-check and resume each result.
    static func run<T: Sendable>(_ web: WKWebView, _ script: String,
                                 arguments: [String: Any]? = nil, as: T.Type) async -> T? {
        guard !Task.isCancelled else { return nil }
        return await withCheckedContinuation { continuation in
            let done: @MainActor @Sendable (Swift.Result<Any, Error>) -> Void = { result in
                switch result {
                case .success(let value):
                    let typed = value as? T
                    if typed == nil { Diagnostics.note("webkit.type") }
                    continuation.resume(returning: typed)
                case .failure(let error):
                    Diagnostics.note("webkit.error", (error as NSError).code)
                    continuation.resume(returning: nil)
                }
            }
            if let arguments {
                web.callAsyncJavaScript(script, arguments: arguments, in: nil, in: .defaultClient, completionHandler: done)
            } else {
                web.evaluateJavaScript(script, in: nil, in: .defaultClient, completionHandler: done)
            }
        }
    }
    // Read only exposed signals. A row carries no URL. Resolve the exact target
    // inside the isolated world on an explicit action, after a fresh identity check.
    // Structural page labels are independent of session permissions, hidden layers
    // and playback methods. Never persist examples, text, media or navigation URLs.
    enum Role: String, CaseIterable {
        case post, video, photo, thumbnail, preview, permalink, creator, avatar, title, caption, tag, binding, controls, ad, related, play
        var isText: Bool { [.title,.caption,.tag,.creator,.binding].contains(self) }
        var title: String {
            switch self {
            case .post: return "Repeating post"
            case .video: return "Full video"
            case .photo: return "Original photo"
            case .thumbnail: return "Thumbnail"
            case .preview: return "Clip preview"
            case .permalink: return "Original post link"
            case .creator: return "Username"
            case .avatar: return "Profile picture"
            case .title: return "Video title"
            case .caption: return "Description"
            case .tag: return "Tags"
            case .binding: return "Post match text"
            case .controls: return "Controls"
            case .ad: return "Ad"
            case .related: return "Related posts row"
            case .play: return "Play button"
            }
        }
    }
    static func fields(_ page: URL, _ profile: UUID) -> [String:String] {
        guard let id = scopedPairMethodKey(page,profile:profile),
              let legacy = methodKey(page,profile:profile),
              let data = UserDefaults.standard.data(forKey:id + ".fields.v1") ??
                         UserDefaults.standard.data(forKey:legacy + ".fields.v1"), data.count <= 24576,
              let map = try? JSONDecoder().decode([String:String].self,from:data),
              validFields(map) else { return [:] }
        return map
    }
    private static func validFields(_ map: [String:String]) -> Bool {
        map.count <= 24 && map.allSatisfy { path,role in
            Role(rawValue:role) != nil && path.hasPrefix("body>") &&
            safeMethod(Method(media:path,previewMode:nil))
        }
    }
    static func storeFields(_ map: [String:String], page: URL, profile: UUID) -> Bool {
        guard validFields(map), let id = scopedPairMethodKey(page,profile:profile),
              let data = try? JSONEncoder().encode(map), data.count <= 24576 else { return false }
        let key = id + ".fields.v1"
        UserDefaults.standard.set(data,forKey:key)
        guard UserDefaults.standard.data(forKey:key) == data else { return false }
        rememberRoute(id,page)
        return true
    }
    static let textLabelCandidates = #"""
if(location.origin!==origin)return '[]';
const unsafe='input,textarea,select,form,[contenteditable="true"],[data-age-gate],[id*="captcha" i],[aria-hidden="true"],[hidden],dialog';
const kind=typeof scanMode==='string'?scanMode:'text';
const q=typeof searchText==='string'?searchText.trim().replace(/\s+/g,' ').toLocaleLowerCase().slice(0,240):'';
const nodes=document.querySelectorAll(kind==='controls'?'button,[role="button"]':kind==='elements'?
  'video,img,a,button,[role="button"],article,figure,section,aside,div,p,span,h1,h2,h3,[data-ad]':
  'h1,h2,h3,h4,p,figcaption,a,li,span,div,[data-title],[data-description],[data-caption],[itemprop]');
const rows=[], seen=new Set();
for(const node of Array.from(nodes).slice(0,q?8000:1600)){
  if(node.closest(unsafe)||node.matches('script,style,iframe,object'))continue;
  const semantic=node.matches('h1,h2,h3,h4,p,figcaption,a,li,[data-title],[data-caption],[data-description],[itemprop]');
  if(kind==='text'&&!semantic&&node.children.length>0&&![...node.childNodes].some(n=>n.nodeType===3&&n.textContent.trim()))continue;
  const text=(node.textContent||'').trim().replace(/\s+/g,' ').slice(0,240);
  if(kind==='text'&&(!text||(q&&!text.toLocaleLowerCase().includes(q))))continue;
  const label=kind==='text'?text:(node.getAttribute('aria-label')||node.getAttribute('title')||text||node.localName).slice(0,150);
  if(q&&kind!=='text'&&!label.toLocaleLowerCase().includes(q)&&!text.toLocaleLowerCase().includes(q))continue;
  const box=node.getBoundingClientRect(), style=getComputedStyle(node);
  if(!box.width||!box.height||style.display==='none'||style.visibility!=='visible'||style.opacity==='0')continue;
  let element=node, parts=[];
  while(element&&element!==document.body&&parts.length<30){
    const tag=element.localName;
    if(!/^[a-z][a-z0-9-]*$/.test(tag))break;
    let index=1;
    for(let sibling=element.previousElementSibling;sibling;sibling=sibling.previousElementSibling)
      if(sibling.localName===tag)index++;
    parts.unshift(tag+':nth-of-type('+index+')');
    element=element.parentElement;
  }
  if(element!==document.body||!parts.length)continue;
  const selector='body>'+parts.join('>');
  if(seen.has(selector))continue;
  seen.add(selector);
  const position=box.bottom>=0&&box.top<=innerHeight?0:1;
  rows.push({selector,text:label,tag:node.localName,priority:(q&&text.toLocaleLowerCase()===q?0:4)+position*2+(semantic?0:1)});
  if(rows.length>=150)break;
}
rows.sort((a,b)=>a.priority-b.priority);
return JSON.stringify(rows.slice(0,45));
"""#
    static let outlineInspectionCandidate = #"""
if(location.origin!==origin||location.href!==expectedPage||
   !/^body(?:>[a-z][a-z0-9-]*:nth-of-type\([1-9][0-9]*\)){1,30}$/.test(selector))return '';
const nodes=document.querySelectorAll(selector),node=nodes.length===1?nodes[0]:null;
const unsafe='input,textarea,select,form,[contenteditable="true"],[data-age-gate],[id*="captcha" i],[aria-hidden="true"],[hidden],dialog';
if(!node?.isConnected||node.closest(unsafe)||node.matches('iframe,script,style,object'))return '';
const text=(node.textContent||'').trim().replace(/\s+/g,' ').slice(0,240);
if(expectedText&&text!==expectedText)return '';
const style=getComputedStyle(node),before=node.getBoundingClientRect();
if(!before.width||!before.height||style.visibility!=='visible'||style.display==='none')return '';
if(before.top<0||before.bottom>innerHeight)node.scrollIntoView({block:'center',inline:'nearest',behavior:'instant'});
const r=node.getBoundingClientRect();
globalThis.__pricoveryTarget=node;
globalThis.__pricoveryTargetValue=node.currentSrc||node.src||node.href||'';
return JSON.stringify({selector,tag:node.localName,x:r.left/innerWidth,y:r.top/innerHeight,width:r.width/innerWidth,height:r.height/innerHeight});
"""#
    static let labelSelection = #"""
if(location.origin!==origin || (typeof expectedPage==='string' && location.href!==expectedPage))return '';
const hit=globalThis.__pricoveryTarget;
const selected=document.querySelector(selector);
if(!selected?.isConnected||!selector.startsWith('body>'))return '';
const fromText=typeof expectedText==='string'&&expectedText.length>0;
if(fromText){
  if((selected.textContent||'').trim().replace(/\s+/g,' ').slice(0,240)!==expectedText)return '';
  const box=selected.getBoundingClientRect();
  if(!box.width||!box.height||selected.closest('[aria-hidden="true"],[hidden],dialog'))return '';
  if(typeof getComputedStyle==='function'){const style=getComputedStyle(selected);if(style.display==='none'||style.visibility!=='visible'||style.opacity==='0')return '';}
}else{
  if(!hit?.isConnected||!selected.contains(hit))return '';
  if(globalThis.__pricoveryTargetValue!=null && globalThis.__pricoveryTargetValue!==(hit.currentSrc||hit.src||hit.href||''))return '';
}
const guard='input,textarea,select,form,[contenteditable="true"],[data-age-gate],[id*="captcha" i]';
if(selected.closest(guard)||selected.matches('script,style,iframe,object'))return '';
if(role==='video' && selected.localName!=='video')return '';
if(role==='play' && (selected.localName!=='button'||selected.form||selected.closest('a[href]')))return '';
if(role==='photo' && selected.localName!=='img')return '';
if(role==='permalink' && !selected.matches('a[href],[data-permalink],[data-href],[data-full-url]'))return '';
if(role==='post' && selected.matches('img,video,a,button,span,p'))return '';
if(['title','caption','tag','creator','binding'].includes(role) && !selected.textContent?.trim())return '';
// Only the post boundary may vary. Never turn img:nth-of-type(1) into all images.
let root=role==='post'?selected:null;
if(!root)for(const [path,r] of Object.entries(fields)){
  if(r!=='post')continue;
  const n=selected.closest(path);
  if(n && (!root || root.contains(n)))root=n;
}
root??=selected.closest('article,[data-post-id],[data-video-id],[role="article"]');
const parts=selector.split('>');
if(root && root!==document.body && (role==='post'||root!==selected)){
  let i=parts.length-1;
  for(let n=selected;n && n!==root;n=n.parentElement)i--;
  if(i>=1 && (i>=2 || root.matches('article,[data-post-id],[data-video-id],[role="article"]'))){
    parts[i]=parts[i].split(':')[0];
    const trial=parts.join('>');
    const peers=document.querySelectorAll(trial);
    if(peers.length>0&&peers.length<=60&&Array.from(peers).every(n=>!n.closest(guard)))return trial;
  }
}
return selector;
"""#
    static let loadLayout = #"""
if(location.origin!==origin)return false;
globalThis.__pricoveryFields=null;
const defs=Object.entries(fields);
if(!defs.length)return true;
const page=location.href;
globalThis.__pricoveryFields=()=>{
  if(location.href!==page||location.origin!==origin)return null;
  const marked=new Map(),posts=new Set(),rails=[],ignore=new Set(),byPost=new Map();
  const guard='input,textarea,select,form,[contenteditable="true"],[data-age-gate],[id*="captcha" i]';
  for(const [path,role] of defs){
    if(!/^body(?:>[a-z][a-z0-9-]*(?::nth-of-type\([1-9][0-9]*\))?){1,30}$/.test(path))continue;
    const nodes=document.querySelectorAll(path);
    if(!nodes.length||nodes.length>60)continue;
    for(const n of nodes){
      if(n.closest?.(guard))continue;
      if(role==='post')posts.add(n);
      if(role==='related')rails.push(n);
      if(['avatar','ad','controls'].includes(role))ignore.add(n);
      marked.set(n,role);
    }
  }
  function ancestor(n,set){
    for(let i=0;n && i<32;n=n.parentElement,i++)if(set.has(n))return n;
    return null;
  }
  const scope=n=>ancestor(n,posts)||n?.closest?.('article,[data-post-id],[data-video-id],[role="article"]');
  const singlePlayer=document.querySelectorAll('video').length===1;
  for(const [node,role] of marked){
    if(!['creator','title','caption','tag','binding','thumbnail','permalink'].includes(role))continue;
    const root=scope(node)||(singlePlayer?document.body:null);
    if(!root)continue;
    if(!byPost.has(root))byPost.set(root,new Map());
    const row=byPost.get(root);
    if(role==='tag')row.set(role,[...(row.get(role)||[]),node]);
    else {
      const existing=row.get(role);
      // Multiple alternative selectors for the same node are fine; different DOM values are ambiguous.
      if(!row.has(role))row.set(role,node);
      else if(existing!==node)row.set(role,null);
    }
  }
  const role=n=>marked.get(ancestor(n,ignore))||marked.get(ancestor(n,marked))||'';
  const excluded=n=>!!ancestor(n,ignore)||['creator','title','caption','tag','binding'].includes(role(n));
  const rowFor=n=>{const root=scope(n);return root?byPost.get(root):(singlePlayer?byPost.get(document.body):undefined)};
  const field=(n,key)=>rowFor(n)?.get(key);
  const ambiguous=(n,key)=>rowFor(n)?.has(key)&&rowFor(n)?.get(key)===null;
  return {role,excluded,field,ambiguous,rails,marked,scope};
};
return true;
"""#
    static func labelScope(_ page: URL, entry: URL?) -> URL {
        guard let entry, entry.host == page.host, routeName(entry) == routeName(page) else { return page }
        return entry
    }
    static func appliedFields(_ page: URL, lesson: URL?, profile: UUID) -> [String:String] {
        let exact = fields(page,profile)
        guard let lesson, lesson != page, key(lesson,profile) == key(page,profile),
              routeName(lesson) == routeName(page) else { return exact }
        // Only inherit selectors for the same structural route. Current-page rules win.
        return fields(lesson,profile).merging(exact) { _, current in current }
    }
    static func applyFields(_ web: WKWebView, page: URL, profile: UUID, lesson: URL? = nil) async {
        guard web.url == page, let host = page.host?.lowercased(), key(page,profile) != nil else { return }
        let map = appliedFields(page,lesson:lesson,profile:profile)
        _ = await run(web,loadLayout,arguments:["origin":"https://" + host,"fields":map],as:Bool.self)
    }
    // Never replay arbitrary taps, follow anchors or click guessed page controls.
    // The muted automatic path cannot press a button, even if it is labelled.
    static let tryPlay = #"""
if(location.origin!==origin)return 'moved';
if(document.querySelector('dialog[open],[role="dialog"],[aria-modal="true"],[data-age-gate],iframe[src*="captcha" i],input[autocomplete="bday"],input[type="password"]'))return 'prompt';
const fields=globalThis.__pricoveryFields?.();
const skip='form,a[href][download],[data-ad],[data-ad-unit],[data-ad-slot],[data-sponsored],[class*="advert" i],[aria-label="sponsored" i],[aria-label="advertisement" i],[data-pricovery-hidden],[contenteditable="true"]';
function area(n){
  if(!n?.isConnected||n.closest(skip)||fields?.excluded(n)||['ad','avatar','preview','thumbnail'].includes(fields?.role(n)))return 0;
  const r=n.getBoundingClientRect(),s=getComputedStyle(n);
  if(s.display==='none'||s.visibility==='hidden'||s.opacity==='0')return 0;
  const w=Math.min(r.right,innerWidth)-Math.max(0,r.left),h=Math.min(r.bottom,innerHeight)-Math.max(0,r.top);
  return w>=32&&h>=24?w*h:0;
}
const visible=Array.from(document.querySelectorAll('video')).slice(0,40).map(v=>({v,area:area(v)}))
  .filter(x=>x.area>=12000).sort((a,b)=>b.area-a.area);
const v=visible[0]?.v;
if(v?.mediaKeys)return 'protected';
if(v&&!v.paused&&!v.ended)return 'playing';
if(manual && fields?.marked){
  const buttons=[];
  for(const [b,r] of fields.marked){
    if(r!=='play'||b.localName!=='button'||b.form||b.disabled||b.closest('a[href],form')||!area(b))continue;
    const text=(b.getAttribute('aria-label')||b.getAttribute('title')||b.textContent||'').trim();
    if(!/^(?:play(?: video)?|wiedergabe|abspielen|video abspielen|播放(?:影片|視頻|视频)?)$/i.test(text))continue;
    const bounds=b.getBoundingClientRect(),top=document.elementFromPoint((bounds.left+bounds.right)/2,(bounds.top+bounds.bottom)/2);
    if(top===b||b.contains(top))buttons.push(b);
  }
  if(buttons.length===1){buttons[0].click();return 'button'}
}
// Generic foreground play is constrained to one exposed, explicitly labelled
// control inside a media player. Never replay taps by coordinates.
if(manual){
  const youtube=/^https:\/\/(?:m\.|www\.)?youtube\.com$/.test(origin);
  const known='button.ytp-large-play-button,button.ytp-play-button,ytm-reel-item-renderer button[aria-label],ytm-player button[aria-label]';
  const selectors='button[aria-label],button[title],button[data-play],[role="button"][aria-label],[data-player] button,figure button,[class*="player" i] button'+(youtube?','+known:'');
  const controls=Array.from(document.querySelectorAll(selectors)).slice(0,100);
  const hits=controls.filter(b=>{
    if((b.localName!=='button'&&b.getAttribute?.('role')!=='button')||b.form||b.disabled||
       b.getAttribute('aria-disabled')==='true'||b.getAttribute('href')||b.getAttribute('formaction')||
       /^(?:submit|reset)$/i.test(b.getAttribute('type')||'')||b.closest('a,form,[role="dialog"],[inert],[hidden]')||!area(b))return false;
    const labels=[b.getAttribute('aria-label'),b.getAttribute('title'),b.innerText||b.textContent].filter(s=>s?.trim());
    if(!labels.length||!labels.every(s=>/^(?:play(?: (?:the )?video)?|start (?:the )?video|replay|wiedergabe|(?:video )?abspielen|播放(?:影片|視頻|视频)?|再生|reproducir|lecture)(?: \(k\))?$/i.test(s.trim())))return false;
    const wrapper=b.closest('[data-player],[data-video-id],video-player,[class*="player" i],figure,[data-video-player]');
    const containsMedia=wrapper?.querySelector?.('video,source,[poster],[data-video-src],img');
    if(!containsMedia && !(youtube && (b.matches?.(known)??true)))return false;
    const r=b.getBoundingClientRect(),top=document.elementFromPoint((r.left+r.right)/2,(r.top+r.bottom)/2);
    return top===b||b.contains?.(top);
  });
  if(hits.length===1){hits[0].click();return 'button'}
}
if(!v||v.srcObject)return 'tap';
const attempts=globalThis.__pricoveryPlayAttempts??=new WeakMap();
const identity=location.href+'|'+(v.currentSrc||v.src||v.poster||'');
if(!manual&&attempts.get(v)===identity)return 'tried';
attempts.set(v,identity);
const muted=v.muted,inline=v.playsInline;
function restore(){if(v.isConnected&&v.paused){v.muted=muted;v.playsInline=inline}}
try{
  v.playsInline=true;v.muted=true;
  const pending=v.play();
  pending?.catch?.(restore);
  if(!manual)setTimeout(()=>{if(v.isConnected&&v.muted){v.pause();restore()}},1100);
  return 'attempt';
}catch{restore();return 'tap'}
"""#
    // Isolated-world, passive observation. Remember a swipe direction and at
    // most one recent poster, never typed text, coordinates or a replayable tap.
    static let demonstrationScript = #"""
if(location.origin!==origin)return '';
const prior=globalThis.__pricoveryDemo;
if(stop){
  if(prior?.token===token){prior.controller.abort();delete globalThis.__pricoveryDemo}
  return '';
}
if(prior?.token!==token){
  prior?.controller.abort();
  const controller=new AbortController(), options={capture:true,passive:true,signal:controller.signal};
  const demo={controller,token};
  globalThis.__pricoveryDemo=demo;
  const ignore='form,input,textarea,select,[contenteditable],[role="dialog"],[aria-modal="true"],[data-ad],[data-ad-slot],[data-sponsored],[data-pricovery-hidden],.ad-slot,.sponsored';
  const allowed=n=>n?.closest&&!n.closest(ignore)&&!globalThis.__pricoveryFields?.()?.excluded?.(n);
  let start=null;
  document.addEventListener('touchstart',e=>{
    start=null;
    if(!e.isTrusted||e.touches.length!==1||!allowed(e.target))return;
    const t=e.touches[0];start=[t.clientX,t.clientY];
  },options);
  document.addEventListener('touchcancel',()=>{start=null},options);
  document.addEventListener('touchend',e=>{
    if(!start||!e.isTrusted||!e.changedTouches.length)return;
    const t=e.changedTouches[0],x=start[0]-t.clientX,y=start[1]-t.clientY;
    start=null;
    if(Math.max(Math.abs(x),Math.abs(y))<55)return;
    demo.swipe=Math.abs(x)>Math.abs(y)?(x>0?'right':'left'):(y>0?'down':'up');
    demo.tap=null;
  },options);
  document.addEventListener('click',e=>{
    demo.tap=null;
    const target=e.target;
    if(!e.isTrusted||!allowed(target))return;
    const card=target.closest('article,[data-post-id],[data-video-id],figure,[role="article"]');
    const images=card?.querySelectorAll('img');
    const image=target.closest('img')||(images?.length===1?images[0]:null);
    if(!allowed(image)||image.naturalWidth<100||image.naturalHeight<80)return;
    const src=image.currentSrc||image.src;
    if(!src||!src.startsWith('https://')||src.length>4096)return;
    demo.tap={src,card,time:performance.now()};
  },options);
  document.addEventListener('playing',e=>{
    const v=e.target,tap=demo.tap;
    if(!tap||!e.isTrusted||!allowed(v)||v.localName!=='video'||v.mediaKeys||performance.now()-tap.time>5000)return;
    if(tap.card ? !tap.card.contains(v) : v.poster!==tap.src)return;
    const r=v.getBoundingClientRect();
    if(r.bottom<=0||r.right<=0||r.top>=innerHeight||r.left>=innerWidth)return;
    demo.pair={cover:tap.src,source:v.currentSrc||v.src};
    demo.tap=null;
  },options);
  addEventListener('pagehide',()=>{controller.abort();delete globalThis.__pricoveryDemo},{once:true,signal:controller.signal});
}
const state=globalThis.__pricoveryDemo;
const result=JSON.stringify({move:state.swipe,cover:state.pair?.cover,source:state.pair?.source});
state.swipe=null;state.pair=null;
return result;
"""#
    struct Demonstration: Decodable {
        let move: FeedDirection?
        let cover, source: String?
    }
    static func gestures(_ web: WKWebView, page: URL, token: UUID, stop: Bool = false) async -> Demonstration? {
        guard let host = page.host, page.scheme == "https", page.port == nil,
              let json = await run(web,demonstrationScript,arguments:["origin":"https://" + host.lowercased(),
                "token":token.uuidString,"stop":stop],as:String.self), !json.isEmpty else { return nil }
        return try? JSONDecoder().decode(Demonstration.self,from:Data(json.utf8))
    }
    static let inventory = #"""
if (location.origin !== origin) return '';
const list=[], targets=[], byKey=new Map(), history=globalThis.__pricoveryEvidence || new Map();
const choosing=typeof actionIndex==='number', matching=typeof matchRule==='string' && matchRule.startsWith('resource:');
const ad='[data-ad],[data-ad-unit],[data-ad-slot],[data-sponsored],ins.adsbygoogle,[class*="advert" i],[aria-label="sponsored" i],[aria-label="advertisement" i],[data-pricovery-hidden]';
const pick=(q,n)=>Array.from(document.querySelectorAll(q)).slice(0,n);
const layout=globalThis.__pricoveryFields?.();
const players=pick('video',40);
const focused=typeof focusPath==='string' && /^body(?:>[a-z][a-z0-9-]*(?::nth-of-type\([1-9][0-9]*\))?){1,30}$/.test(focusPath)?
  document.querySelector?.(focusPath):null;
const postPlayers=new WeakSet();
const protectedPage=players.some(v=>v.mediaKeys);
const matches=[],blocked=new Set();
function asURL(raw){
  if(typeof raw!=='string'||!raw.trim())return null;
  try {
    const u=new URL(raw,location.href);
    if(u.username||u.password||!['https:','http:','blob:'].includes(u.protocol))return null;
    return u;
  }catch{return null}
}
function safe(u){
  return u && u.protocol==='https:' && !u.port &&
    !/(^|\.)(doubleclick\.net|googlesyndication\.com|exoclick\.com|trafficjunky\.net)$/i.test(u.hostname) &&
    !/\/(?:logout|signin|signout|login|delete|remove|report|subscribe|unsubscribe|register|account|buy|checkout|ads?|redirect|sponsored|preroll|midroll|vast)(?:\/|$|[._-])/i.test(u.pathname) &&
    !/[?&](?:action|logout|remove|delete|redirect|redirect_uri|return_to|unsubscribe)=/i.test(u.search);
}
// This groups CDN hosts. It never grants access or shares a URL with another profile.
function bucket(host){
  let h=2166136261;
  for(let i=0;i<host.length;i++)h=Math.imul(h^host.charCodeAt(i),16777619);
  return (h>>>0).toString(16);
}
const videoFile=u=>u?.pathname.match(/\.(mp4|mov|m4v|m3u8)$/i)?.[1]?.toLowerCase();
// A blob handle, MediaSource, partial fragment or empty player is not a
// portable stream. Resolve a specific post through the existing extractor.
// Never use a whole feed URL, carry tracking parameters or invent post IDs.
const youtube=h=>/^(?:m\.|www\.)?youtube\.com$/i.test(h);
const current=asURL(location.href);
function postURL(n){
  if(!current||protectedPage||n?.mediaKeys||(n&&layout?.excluded(n))||n?.closest?.(ad))return null;
  const yt=youtube(current.hostname);
  function cleanPost(raw,marked=false){
    const u=asURL(raw);
    if(!safe(u)||videoFile(u)||/\.(?:m4s|mpd|ts|jpeg|png|gif|webp|jpg)$/i.test(u.pathname))return null;
    if(yt && youtube(u.hostname)){
      const id=u.pathname.match(/^\/shorts\/([\w-]{11})\/?$/)?.[1] ||
        (u.pathname==='/watch'?u.searchParams.get('v'):'');
      if(!/^[\w-]{11}$/.test(id||''))return null;
      return new URL(u.pathname==='/watch'?'/watch?v='+id:'/shorts/'+id,origin);
    }
    if(u.origin!==origin)return null;
    const dest=new URL(u.origin+u.pathname);
    if(/\/(?:shorts?|reels?|videos?|watch|posts?|clips?|status|detail|p|spotlight)\/[\w.-]{1,140}\/?$/i.test(u.pathname))return dest;
    if(marked||/\/(?:watch|video|videos|play|view|player|shorts|post|reels?|clips?|detail|view_video\.php)\/?$/i.test(u.pathname)){
      for(const [k,v] of u.searchParams){
        if(/^(?:id|v|video_id|videoid|clip_id|vid|reel_id)$/i.test(k)&&/^[\w.-]{1,140}$/.test(v)){
          dest.searchParams.set(k,v);
          return dest;
        }
      }
    }
    if(marked && /^\/[^/]+\/[^/]+/.test(dest.pathname) && dest.pathname!==current.pathname)return dest;
    return null;
  }
  const card=layout?.scope?.(n)||n?.closest?.('article,[data-post-id],[data-video-id],[video-id],[role="article"]');
  // The playing reel owns its ID. A recycled player's neighbouring permalink
  // or lingering poster can be one swipe behind the selected renderer.
  if(yt && n && /^\/shorts(?:\/|$)/.test(current.pathname)){
    const reel=n.closest?.('ytm-reel-item-renderer,ytd-reel-video-renderer,[is-shorts]')||card;
    const id=n.getAttribute?.('data-video-id')||reel?.getAttribute?.('video-id')||reel?.getAttribute?.('data-video-id');
    if(/^[\w-]{11}$/.test(id||''))return new URL('/shorts/'+id,origin);
    if(!n.paused&&n.readyState>=2){
      const onScreen=players.filter(p=>{
        const r=p.getBoundingClientRect?.();
        return !p.paused&&p.readyState>=2&&r&&r.top<innerHeight&&r.bottom>0&&r.left<innerWidth&&r.right>0;
      });
      const addr=cleanPost(current.href);
      if(onScreen.length===1 && onScreen[0]===n && addr)return addr;
    }
  }
  const label=layout?.field?.(n,'permalink');
  const explicit=cleanPost(label?.href||label?.getAttribute?.('data-permalink')||label?.getAttribute?.('data-href')||
     n?.getAttribute?.('data-permalink')||card?.getAttribute?.('data-permalink')||card?.querySelector?.('a[rel="bookmark"]')?.href,true);
  if(explicit)return explicit;
  const own=cleanPost(n?.closest?.('a[href]')?.href);
  if(own)return own;
  if(card){
    // Only the same post can supply an implicit link. A menu of recommended
    // videos elsewhere in the document is not a match for the active player.
    const options=new Set();
    for(const a of Array.from(card.querySelectorAll?.('a[href]')||[]).slice(0,20)){
      if(a.closest?.(ad)||layout?.excluded(a))continue;
      const link=cleanPost(a.href);
      if(link)options.add(link.href);
      if(options.size>1)break;
    }
    if(options.size===1)return asURL([...options][0]);
  }
  if(yt&&n){
    const poster=asURL(n.poster);
    const id=n.getAttribute?.('data-video-id')||card?.getAttribute?.('data-video-id')||card?.getAttribute?.('video-id')||
      (poster && /^(?:i|i\d+)\.ytimg\.com$/i.test(poster.hostname)?poster.pathname.match(/^\/vi(?:_webp)?\/([\w-]{11})\//)?.[1]:'');
    if(/^[\w-]{11}$/.test(id||''))return new URL(/^\/shorts(?:\/|$)/.test(current.pathname)?'/shorts/'+id:'/watch?v='+id,origin);
  }
  if(players.length>1){
    const playing=players.filter(p=>!p.paused&&p.readyState>=2);
    if(playing.length!==1||n!==playing[0])return null;
  }
  const pageLink=cleanPost(current.href)||cleanPost(document.querySelector?.('link[rel="canonical"]')?.href)||
    cleanPost(document.querySelector?.('meta[property="og:url"]')?.content);
  if(pageLink)return pageLink;
  if(yt && /^\/(?:shorts|watch)\/?$/.test(current.pathname)){
    const id=document.querySelector?.('meta[itemprop="videoId"]')?.content;
    if(/^[\w-]{11}$/.test(id||''))return new URL(current.pathname.startsWith('/shorts')?'/shorts/'+id:'/watch?v='+id,origin);
  }
  return null;
}
function add(node,via,raw,kind,channel='',destination=null,detected=''){
  if(list.length>=140 || matches.length>=40)return;
  const u=asURL(raw);
  if(raw&&!u)return;
  const host=u?.hostname?.slice(0,100)||'';
  const ext=u?.pathname.match(/\.(mp4|mov|m4v|webm|m3u8|mpd|gif|webp|avif|jpeg|jpg|png)$/i)?.[1]?.toLowerCase()||'';
  const role=layout?.role(node)||'';
  const skip=!!layout?.excluded(node)||role==='thumbnail'||role==='preview';
  const adMark=role==='ad'||!!node?.closest?.(ad)||/(^|\.)(doubleclick\.net|googlesyndication\.com|exoclick\.com)$/i.test(host);
  const protect=!!node?.mediaKeys||(protectedPage && !node);
  if(u && (adMark||protect||skip))blocked.add(u.href);
  const label=adMark?'Marked ad':protect?'Protected':u?.protocol==='blob:'?'Browser object':kind;
  const dest=asURL(destination);
  const openHost=!adMark && !protect && !layout?.excluded(node) && safe(dest) && dest.href!==location.href && !videoFile(dest)?dest.hostname:'';
  const partial=u&&(/\.(?:m4s|cmfv|cmfa|ts|aac|mpd)$/i.test(u.pathname)||/\/videoplayback$/i.test(u.pathname)||u.searchParams.has('range'));
  const fmt=channel==='post'?'resolve':partial?'':detected || videoFile(u) || (channel==='player' && !ext ? 'stream' : '');
  const method=channel && fmt && safe(u) && !/(?:^|[/_.-])(?:previews?|hover|thumbs?|teaser)(?:[/_.-]|$)/i.test(u.pathname) && !adMark && !protect && !blocked.has(u.href) ?
    'resource:'+channel+':'+fmt+':'+bucket(u.hostname):'';
  if(matching){
    if(method===matchRule && !globalThis.__pricoveryExclude?.has(u.href) &&
       !matches.includes(u.href))matches.push(u.href);
    return;
  }
  const id=list.length;
  const item=node?.getBoundingClientRect?.();
  const inView=!!item && item.height>0 && item.width>0 && item.bottom>0 && item.right>0 && item.top<innerHeight && item.left<innerWidth;
  const x=inView?Math.max(0,(Math.max(item.left,0)+Math.min(item.right,innerWidth))/2):0;
  const y=inView?Math.max(0,(Math.max(item.top,0)+Math.min(item.bottom,innerHeight))/2):0;
  const top=inView?document.elementFromPoint(x,y):null;
  const covered=!!top&&top!==node&&!node?.contains?.(top);
  let tags=[],parent=node;
  while(parent && tags.length<4){
    const t=parent.localName||'';
    tags.unshift(/^(article|main|body|section|figure|div|nav|aside|button|a|li|picture|img|video|source|span|iframe)$/.test(t)?t:'element');
    parent=parent.parentElement;
  }
  const ancestry=tags.join(' › ');
  const ids=u?.search?Array.from(u.searchParams).filter(([k])=>/^(id|v|video_id|clip_id|vid|reel_id)$/i.test(k)).slice(0,4):[];
  const key=via+' '+(u?u.origin+u.pathname:'')+' '+ancestry+' '+JSON.stringify(ids);
  targets[id]={node:node?new WeakRef(node):null,source:node?.currentSrc||node?.src||'',value:u?.href||'',
    link:openHost?dest.href:'',method,via,role,protect,adMark};
  byKey.set(key,true);
  const playing=inView&&(channel==='player'||channel==='post')&&node?.paused===false&&node.readyState>=2&&via!=='Alternate source';
  const canPreview=!adMark&&!protect&&!!(method||node?.localName==='img'||(node?.localName==='video'&&via!=='video.poster'&&!postPlayers.has(node)));
  const picked=!!(focused&&node&&(focused===node||focused.contains?.(node)||node.contains?.(focused)||
    (layout?.scope?.(node)&&layout.scope(node)===layout.scope(focused))));
  const connected=layout&&node?['creator','caption','thumbnail','permalink'].filter(k=>!!layout.field(node,k)):[];
  list.push({id,via,host,kind:label,format:detected||ext,ancestry,covered,inView,openHost,role,playing,canPreview,connected,picked,
    canUse:!!method,changed:history.size>0&&!history.has(key)});
}
// A Shorts preview can precede the player. Keep only the public post ID.
function posterPosts(){
  const out=new Map();
  if(protectedPage||!current||!youtube(current.hostname))return out;
  if(current.pathname==='/watch' && !players.length){
    const post=postURL(null);
    if(post)out.set(post.href,null);
    return out;
  }
  if(!/^\/shorts(?:\/|$)/.test(current.pathname))return out;
  if(!players.length){
    const p=postURL(null);
    if(p&&p.pathname.startsWith('/shorts/'))out.set(p.href,null);
  }
  for(const n of pick('ytm-reel-item-renderer img,ytm-shorts-lockup-view-model img,ytd-reel-video-renderer img,[is-shorts] img,a[href*="/shorts/"],ytm-reel-item-renderer[data-video-id],ytd-reel-video-renderer[video-id]',120)){
    if(n.closest?.(ad)||layout?.excluded(n)||['avatar','ad','preview','controls'].includes(layout?.role(n)))continue;
    const link=asURL(n.href||n.closest?.('a[href]')?.href);
    const art=asURL(n.currentSrc||n.src||n.getAttribute?.('data-src'));
    const direct=link && safe(link) && youtube(link.hostname) && link.pathname.match(/^\/shorts\/([\w-]{11})\/?$/)?.[1];
    const poster=art && safe(art) && /^i\d*\.ytimg\.com$/i.test(art.hostname) && art.pathname.match(/^\/vi(?:_webp)?\/([\w-]{11})\//)?.[1];
    const id=direct||n.getAttribute?.('data-video-id')||n.getAttribute?.('video-id')||poster;
    if(/^[\w-]{11}$/.test(id||''))out.set(origin+'/shorts/'+id,n);
  }
  return out;
}
if(typeof autoPosts!=='undefined'&&autoPosts===true){
  const found=new Set(posterPosts().keys());
  for(const n of players){
    if(n.mediaKeys||n.closest?.(ad)||layout?.excluded(n)||['preview','thumbnail'].includes(layout?.role(n)))continue;
    const raw=asURL(n.currentSrc||n.src||n.querySelector?.('source')?.src);
    if(raw&&raw.protocol!=='blob:'&&!/\/videoplayback$|\.(?:m4s|ts|mpd|cmfv|cmfa)$/i.test(raw.pathname)&&!raw.searchParams.has('range'))continue;
    const p=postURL(n);
    if(p)found.add(p.href);
  }
  globalThis.__pricoveryAutoPosts={page:location.href,urls:[...found]};
  return '';
}
for(const n of players){
  if(n.poster && !matching)add(n,'video.poster',n.poster,'Poster','',n.closest('a[href]')?.href);
  const raw=n.currentSrc||n.src||n.querySelector('source')?.src||n.getAttribute('data-video-src')||n.getAttribute('data-src');
  const u=asURL(raw);
  if(!u||u.protocol==='blob:'||/\/videoplayback$|\.(?:m4s|ts|mpd|cmfv|cmfa)$/i.test(u.pathname)||u.searchParams.has('range')||
      (matching&&matchRule.startsWith('resource:post:'))){
    const p=postURL(n);
    if(p){postPlayers.add(n);add(n,'Resolve post',p.href,'Find video stream','post')}
  }
  add(n,n.currentSrc?'video.currentSrc':n.src?'video.src':raw?'Video source':'No resource yet',raw,raw?'Video':'Waiting for player','player');
  for(const src of Array.from(n.querySelectorAll?.('source')||[]).slice(0,8)){
    const alt=src.src||src.getAttribute('data-src');
    if(alt && alt!==raw)add(n,'Alternate source',alt,'Video','player');
  }
}
if(!players.length){
  const p=postURL(null);
  if(p)add(null,'Resolve post',p.href,'Find video stream','post');
}
if(!matching)for(const n of pick(ad,12))add(n,'Ad marker','','Ad slot');
for(const n of pick('meta[property="og:video"],meta[property="og:video:secure_url"],meta[property="og:video:url"],meta[property="og:image"]',6)){
  const poster=n.getAttribute('property').includes('image');
  add(null,'Page metadata',n.content,poster?'Poster':'Video link',poster?'':'metadata');
}
for(const n of pick('img',matching?300:46)){
  const hint=n.getAttribute('data-video-src')||n.getAttribute('data-mp4')||n.getAttribute('data-video-url')||n.getAttribute('data-hls');
  const raw=hint||n.getAttribute('data-src')||n.currentSrc||n.src;
  const field=n.closest('a[href]')||n.closest('[data-href],[data-permalink],[data-full-url]');
  let link=field?.href||field?.getAttribute?.('data-href')||field?.getAttribute?.('data-permalink')||field?.getAttribute?.('data-full-url');
  if(!link)for(let box=n.parentElement,i=0;box&&i<3;box=box.parentElement,i++){
    if(/^(?:html|body|nav|main|form|section|footer)$/i.test(box.localName))break;
    const anchors=box.querySelectorAll?.('a[href]')||[];
    if(anchors.length>1)break;
    if(anchors.length===1){link=anchors[0].href;break;}
  }
  const directLink=videoFile(asURL(link));
  if(directLink && !hint){add(n,'Image linked to video',link,'Video link','link');continue;}
  if(raw||link)add(n,hint?'Video attribute':link?'Image inside link':'Image source',raw,
    hint?'Video hint':link?'Possible thumbnail':'Image',hint?'attribute':'',link);
}
for(const n of pick('a[href]',800)){
  if(/\.(mp4|mov|m4v|m3u8)(?:[?#]|$)/i.test(n.href))add(n,'Direct media link',n.href,'Video link','link');
  if(!matching && list.length>=105)break;
}
if(!matching||matchRule.startsWith('resource:post:resolve:')){
  const resolved=new Set(targets.filter(t=>t.via==='Resolve post').map(t=>t.value));
  for(const [href,node] of posterPosts()){
    if(!resolved.has(href))add(node,'Resolve post',href,'Find video stream','post');
  }
}
for(const entry of (document.defaultView?.performance?.getEntriesByType?.('resource')||[]).slice(-180).reverse()){
  const hls=/^application\/(?:vnd\.apple\.mpegurl|x-mpegurl)(?:\s*;|$)/i.test(entry.contentType||'');
  if(hls||/\.(mp4|mov|m4v|m3u8|webm|mpd)(?:[?#]|$)/i.test(entry.name))add(null,'Already requested',entry.name,'Media request','request',null,hls?'m3u8':'');
  if(!matching && list.length>=140)break;
}
if(matching){
  globalThis.__pricoveryStreams={rule:matchRule,page:location.href,urls:matches.filter(u=>!blocked.has(u))};
  return '';
}
if(typeof adaptiveRoutes!=='undefined' && Array.isArray(adaptiveRoutes)){
  const choices=[],seen=new Set();
  if(!protectedPage)for(const item of list){
    const t=targets[item.id],method=t.method.split(':')[1];
    if(!item.canUse||!adaptiveRoutes.includes(method)||blocked.has(t.value)||seen.has(t.value)||t.value.length>8192)continue;
    const u=asURL(t.value);
    if(!safe(u)||!u.hostname.includes('.')||/(?:^|\.)(?:localhost|local|internal|home|lan|arpa|onion)$|^\d+(?:\.\d+){3}$|:|\.$/i.test(u.hostname))continue;
    if(method==='post'&&u.origin!==origin)continue;
    if(method==='request'&&!players.some(v=>!v.mediaKeys&&!v.paused&&(v.currentSrc||v.src||'').startsWith('blob:')))continue;
    if(method==='player'&&t.via==='Alternate source')continue;
    choices.push({url:u.href,method,playing:item.playing,rank:adaptiveRoutes.indexOf(method)});
    seen.add(u.href);
  }
  globalThis.__pricoveryAdaptive={page:location.href,choices:choices.sort((a,b)=>Number(b.playing)-Number(a.playing)||a.rank-b.rank).slice(0,40)};
  return '';
}
if(typeof trialBatch!=='undefined' && trialBatch===true){
  // Read only. Preserve the normal inspector's target identities, ordering and history.
  // Never confuse a CDN rendition, rotating token or player slot with a second post.
  const posts=new Map(),rows=[];
  function postOf(n){
    if(!n)return '';
    const card=layout?.scope?.(n)||n.closest?.('article,[data-post-id],[data-video-id],[role="article"]');
    const attr=card?.getAttribute?.('data-video-id')||card?.getAttribute?.('data-post-id');
    if(attr&&/^[\w.-]{1,140}$/.test(attr))return 'id:'+attr;
    const link=layout?.field?.(n,'permalink')||card?.querySelector?.('a[rel="bookmark"]')||n.closest?.('a[href]');
    let p=asURL(link?.href||link?.getAttribute?.('data-permalink'));
    if(!p||p.origin!==origin||!safe(p)||videoFile(p)){
      if(n.localName!=='video'||players.length!==1)return '';
      p=asURL(location.href);
    }
    if(!p||p.origin!==origin)return '';
    for(const [k,v] of p.searchParams)if(/^(?:id|v|video_id|clip_id|vid|reel_id)$/i.test(k)&&/^[\w.-]{1,140}$/.test(v))return 'id:'+v;
    const m=p.pathname.match(/\/(?:shorts?|reels?|video|watch|posts?|clip|status|detail|p)\/([\w.-]{1,140})\/?$/i);
    return m?'id:'+m[1]:'';
  }
  for(const item of list){
    const t=targets[item.id];
    if(!item.canUse||blocked.has(t.value)||globalThis.__pricoveryExclude?.has(t.value)||t.value.length>8192)continue;
    const u=asURL(t.value);
    if(!safe(u)||!u.hostname.includes('.')||u.hostname!==item.host||
       /(?:^|\.)(?:localhost|local|internal|home|lan|arpa|onion)$|^\d+(?:\.\d+){3}$|:|\.$/i.test(u.hostname))continue;
    const post=t.method.startsWith('resource:post:')?'post:'+u.pathname+u.search:postOf(t.node?.deref());
    if(post)posts.set(t.value,posts.has(t.value)&&posts.get(t.value)!==post?'':post);
    const was=globalThis.__pricoveryEvidencePage===location.href?globalThis.__pricoveryEvidenceTargets?.[item.id]:null;
    const same=was && was.value===t.value && was.method===t.method && was.via===t.via &&
      was.role===t.role && was.source===t.source && (!was.node || (was.node.deref()?.isConnected&&was.node.deref()===t.node?.deref()));
    rows.push({url:t.value,method:t.method,host:item.host,post:'',id:same?item.id:-1,playing:item.playing});
  }
  for(const row of rows)row.post=posts.get(row.url)||'';
  return JSON.stringify({rows,opaque:players.some(v=>(v.currentSrc||v.src||'').startsWith('blob:')),playing:players.some(v=>!v.paused&&v.readyState>=2&&!v.mediaKeys)});
}
if(choosing){
  const old=globalThis.__pricoveryEvidenceTargets?.[actionIndex];
  const index=old?.via==='Already requested' ?
    targets.findIndex(t=>t.via===old.via && t.value===old.value && t.method===old.method):actionIndex;
  const now=targets[index];
  if(!now||!old||globalThis.__pricoveryEvidencePage!==location.href||old.value!==now.value||
     old.source!==now.source||old.method!==now.method||old.link!==now.link||old.via!==now.via||
     (old.node && (!old.node.deref()?.isConnected||old.node.deref()!==now.node?.deref())))return '';
  if(old.role!==now.role||old.protect!==now.protect||old.adMark!==now.adMark)return '';
  if(action==='preview'){
    if(now.protect||now.adMark||!list[index].canPreview)return '';
    // A readable poster is useful only when no playable URL is available.
    if(now.method&&!blocked.has(now.value))return JSON.stringify({url:now.value});
    const n=now.node?.deref();
    if(n && (n.localName==='img'||n.localName==='video') &&
       !['Alternate source','video.poster','Image linked to video','Video attribute'].includes(now.via)){
      try{
        const w=n.videoWidth||n.naturalWidth,h=n.videoHeight||n.naturalHeight;
        if(w&&h&&(!n.videoWidth||n.readyState>=2)){
          const c=document.createElement('canvas'),s=Math.min(1,480/Math.max(w,h));
          c.width=Math.max(1,Math.round(w*s));c.height=Math.max(1,Math.round(h*s));
          c.getContext('2d').drawImage(n,0,0,c.width,c.height);
          return JSON.stringify({frame:c.toDataURL('image/jpeg',.72)});
        }
      }catch{} // Cross-origin pixels stay inside WebKit.
    }
    return '';
  }
  if(action==='open')return now.link;
  if(action==='use' && now.method && !blocked.has(now.value))return JSON.stringify({url:now.value,method:now.method});
  return '';
}
for(const row of list){
  if(blocked.has(targets[row.id].value))row.canUse=false;
}
globalThis.__pricoveryEvidence=byKey;
globalThis.__pricoveryEvidenceTargets=targets;
globalThis.__pricoveryEvidencePage=location.href;
return JSON.stringify(list);
"""#
    struct Evidence: Decodable, Identifiable {
        let id: Int
        let via, host, kind, format, ancestry: String
        let covered, inView, changed, canUse: Bool
        let openHost: String
        let playing, canPreview, picked: Bool
        let role: String
        let connected: [String]
        var resolvesPost: Bool { via == "Resolve post" }
    }
    struct Sample: Decodable {
        let frame: String?
        let url: URL?
    }
    struct StreamChoice: Decodable {
        let url: URL
        let method: String
    }
    static func inspect(_ web: WKWebView, page: URL, profile: UUID, focus: String = "") async -> [Evidence]? {
        await applyFields(web,page:page,profile:profile)
        guard web.url == page, key(page,profile) != nil, let host = page.host?.lowercased(),
              let json = await run(web, inventory, arguments:["origin":"https://" + host,"focusPath":focus],as:String.self),
              web.url == page, !Task.isCancelled,
              let rows = try? JSONDecoder().decode([Evidence].self,from:Data(json.utf8)) else { return nil }
        Diagnostics.note("inspect.rows",rows.count)
        Diagnostics.note("inspect.ads",rows.filter { $0.kind == "Marked ad" }.count)
        Diagnostics.note("inspect.covered",rows.filter(\.covered).count)
        return rows
    }
    static func setInspect(_ enabled: Bool, page: URL, profile: UUID) {
        guard let id = key(page,profile) else { return }
        UserDefaults.standard.set(enabled,forKey:id + ".inspectPrompts")
        Diagnostics.note("inspect.enabled",enabled ? 1 : 0)
    }
    static func inspecting(_ page: URL, _ profile: UUID) -> Bool {
        guard let id = key(page,profile) else { return false }
        return UserDefaults.standard.bool(forKey:id + ".inspectPrompts")
    }

    struct Rules: Codable, Equatable {
        var hidden: [String] = []
        var media: String?
        var enabled = true
        var previewMode: String? = nil
        var continuation: FeedContinuation? = nil
    }
    static func key(_ url: URL, _ profile: UUID) -> String? {
        guard url.scheme == "https", let host = url.host?.lowercased(), url.port == nil,
              url.user == nil, url.password == nil else { return nil }
        return "pricovery.privacy.v1." + profile.uuidString + "." + host
    }
    private struct Method: Codable {
        let media: String?
        let previewMode: String?
        var continuation: FeedContinuation? = nil
    }
    // Structural selectors only. Do not copy private URLs, account attributes
    // or browser state between profiles. Different listing layouts can coexist.
    private static func methodKey(_ page: URL, profile: UUID) -> String? {
        guard key(page,profile) != nil, let host = page.host?.lowercased() else { return nil }
        let path = routeName(page)
        return "pricovery.method.v2." + host + "." + PricoveryBookmarks.fingerprint(path)
    }
    // Explicit manual pairs are private to the exact taught listing and
    // profile, not the legacy shared host/layout method. Persist only a digest.
    private static func scopedPairMethodKey(_ page:URL, profile:UUID) -> String? {
        guard key(page,profile) != nil, let entry = PricoveryProfilePolicy.listingURL(page) else { return nil }
        return "pricovery.pair.method.v1." + profile.uuidString + "." + PricoveryBookmarks.fingerprint(entry.absoluteString)
    }
    private static func scopedKeys(_ page: URL, profile: UUID) -> [String] {
        guard let id = scopedPairMethodKey(page,profile:profile) else { return [] }
        return [id,id + ".fields.v1",id + ".route",playKey(id,profile)]
    }
    static func lessonSnapshot(_ page: URL, profile: UUID) -> [String:Any] {
        let prefs = UserDefaults.standard
        return Dictionary(uniqueKeysWithValues:scopedKeys(page,profile:profile).compactMap { key in
            prefs.object(forKey:key).map { (key,$0) }
        })
    }
    static func restoreLesson(_ snapshot: [String:Any], page: URL, profile: UUID) {
        let prefs = UserDefaults.standard
        for key in scopedKeys(page,profile:profile) where prefs.object(forKey:key) == nil {
            if let value = snapshot[key] { prefs.set(value,forKey:key) }
        }
    }
    static func clearScopedPair(_ page:URL, _ profile:UUID) {
        for key in scopedKeys(page,profile:profile) { UserDefaults.standard.removeObject(forKey:key) }
    }
    private static func routeName(_ page: URL) -> String {
        let segments = page.pathComponents.filter { $0 != "/" }
        let route = segments.map { value in
            let segment = value.lowercased()
            return ["feed","user","users","posts","video","videos","watch","gallery","galleries","shorts","reels","photos","playlist","playlists","sets","browse","tag","search","explore","popular","trending","channel"].contains(segment) ? segment : "*"
        }
        return route.isEmpty ? "root" : route.prefix(5).joined(separator:"/")
    }
    private static func rememberRoute(_ id: String, _ page: URL) {
        // Only fixed route vocabulary and wildcard segments. Never a URL, query or account name.
        UserDefaults.standard.set(routeName(page),forKey:id + ".route")
    }
    static func layoutID(_ page: URL, profile: UUID) -> String? {
        methodKey(page,profile:profile)
    }
    private static func safeMethod(_ method: Method) -> Bool {
        guard method.continuation?.safe != false, ["auto","linked","inline"].contains(method.previewMode ?? "auto") else { return false }
        guard let path = method.media else { return true }
        if path.hasPrefix("resource:") {
            return path.range(of:#"^resource:(?:post:resolve|(?:player|request|attribute|metadata|link):(?:mp4|mov|m4v|m3u8|stream)):[0-9a-f]{1,8}$"#, options:.regularExpression) != nil
        }
        return path.utf8.count <= 800 && path.range(of:#"^body(?:>[a-z][a-z0-9-]*(?::nth-of-type\([1-9][0-9]*\))?){1,30}$"#,options:.regularExpression) != nil
    }
    static func rules(_ url: URL, _ profile: UUID) -> Rules {
        let prefs = UserDefaults.standard
        var result = Rules(enabled:prefs.object(forKey:"pricovery.adRules") as? Bool ?? true)
        guard let id = key(url,profile), let scoped = methodKey(url,profile:profile) else { return result }
        if let data = prefs.data(forKey:id), let old = try? JSONDecoder().decode(Rules.self,from:data) {
            result = old
        }
        if let data = prefs.data(forKey:scoped), let method = try? JSONDecoder().decode(Method.self,from:data), safeMethod(method) {
            result.media = method.media
            result.previewMode = method.previewMode
            result.continuation = method.continuation
        }
        // Never allow manual evidence from a legacy shared method to leak.
        result.continuation?.clearPrivateMediaEvidence()
        if let pairKey = scopedPairMethodKey(url,profile:profile), let data = prefs.data(forKey:pairKey),
           let method = try? JSONDecoder().decode(Method.self,from:data), safeMethod(method) {
            result.media = method.media; result.previewMode = method.previewMode
            result.continuation = method.continuation
        }
        return result
    }
    static func save(_ value: Rules, _ url: URL, _ profile: UUID, publishMethod: Bool = true) -> Bool {
        guard let id = key(url,profile), let sourceKey = scopedPairMethodKey(url,profile:profile) else { return false }
        let prefs = UserDefaults.standard
        var site = prefs.data(forKey:id).flatMap { try? JSONDecoder().decode(Rules.self,from:$0) } ?? Rules()
        site.hidden = value.hidden
        site.enabled = value.enabled
        if publishMethod {
            let method = Method(media:value.media,previewMode:value.previewMode,continuation:value.continuation)
            guard safeMethod(method), let bytes = try? JSONEncoder().encode(method) else { return false }
            // New teaching belongs to the exact listing and profile. The old
            // layout key is read only here for compatibility with prior installs.
            prefs.set(bytes,forKey:sourceKey)
            guard prefs.data(forKey:sourceKey) == bytes else { return false }
        }
        guard let data = try? JSONEncoder().encode(site) else { return false }
        prefs.set(data,forKey:id)
        return prefs.data(forKey:id) == data
    }
    static func writeLesson<T>(_ pages: [URL], profile: UUID, _ commit: () -> T?) -> T? {
        let prefs = UserDefaults.standard
        var keys = Set<String>()
        for page in pages {
            if let local = key(page,profile) { keys.insert(local) }
            if let scoped = scopedPairMethodKey(page,profile:profile) {
                keys.formUnion([scoped,scoped + ".route",playKey(scoped,profile)])
            }
        }
        let previous = keys.map { ($0,prefs.object(forKey:$0)) }
        if let receipt = commit() { return receipt }
        for (key,value) in previous {
            if let value { prefs.set(value,forKey:key) }
            else { prefs.removeObject(forKey:key) }
        }
        return nil
    }
    // The automatic muted-play option belongs to this profile. A structural
    // lesson shared with another profile must never opt that profile into a test.
    private static func playKey(_ id: String, _ profile: UUID) -> String {
        "pricovery.tryPlay." + profile.uuidString + "." + id
    }
    static func shouldTryPlay(_ page: URL, _ profile: UUID) -> Bool {
        guard let id = scopedPairMethodKey(page,profile:profile),
              let legacy = methodKey(page,profile:profile) else { return false }
        let prefs = UserDefaults.standard
        return (prefs.object(forKey:playKey(id,profile)) as? Bool) ?? prefs.bool(forKey:playKey(legacy,profile))
    }
    @discardableResult static func setTryPlay(_ enabled: Bool, page: URL, profile: UUID) -> Bool {
        guard let id = scopedPairMethodKey(page,profile:profile) else { return false }
        rememberRoute(id,page)
        UserDefaults.standard.set(enabled,forKey:playKey(id,profile))
        return shouldTryPlay(page,profile) == enabled
    }
    struct Lesson: Identifiable, Equatable {
        let id, host, route: String
        var method: String?
        var preview: String
        var labels: [String:String]
        var tryPlay: Bool
        var continuation: FeedContinuation? = nil
        var title: String {
            if route.isEmpty { return "Layout " + String(id.split(separator:".").last?.prefix(6) ?? "") }
            return route == "root" ? "Home" : "/" + route
        }
        var summary: String {
            let parts = method?.split(separator:":").map(String.init) ?? []
            if method?.hasPrefix("resource:post:resolve:") == true { return "Resolve each post with yt-dlp" }
            if parts.count == 4 { return parts[1].capitalized + " · " + parts[2].uppercased() + " · " + parts[3] }
            return method == nil ? "Automatic detection" : "Selected element"
        }
    }
    struct SiteRecord: Identifiable, Equatable {
        var id: String { host }
        let host: String
        var layouts: [Lesson]
        var local: Rules?
        var inspect: Bool
        var starts: [PricoverySource]
        var pages: [URL] = []
    }
    static func records(_ profile: UUID, pages: [URL] = [], sources: [PricoverySource] = []) -> [SiteRecord] {
        let prefs = UserDefaults.standard, prefix = "pricovery.method.v2."
        let personal = "pricovery.privacy.v1." + profile.uuidString + "."
        let opt = playKey("",profile)
        var ids = Set<String>(), hosts = Set<String>(), names = [String:String]()
        var starts = [String:[PricoverySource]]()
        var sourcePages = [String:URL]()
        for page in pages + sources.compactMap({ URL(string:$0.listing) }) {
            if let id = scopedPairMethodKey(page,profile:profile),
               prefs.data(forKey:id) != nil || prefs.data(forKey:id + ".fields.v1") != nil ||
                 prefs.object(forKey:playKey(id,profile)) != nil {
                sourcePages[id] = page
            }
        }
        for source in sources {
            guard let page = URL(string:source.listing),
                  let host = page.host?.lowercased(), let id = methodKey(page,profile:profile),
                  source.taughtPage != nil || scopedPairMethodKey(page,profile:profile).flatMap({ prefs.data(forKey:$0) }) != nil else { continue }
            hosts.insert(host)
            starts[host,default:[]].append(source)
            names[id] = routeName(page)
        }
        for page in pages {
            if let id = methodKey(page,profile:profile) { names[id] = routeName(page) }
        }
        // Enumerate only on opening the editor or after an edit, never while scanning.
        for key in prefs.dictionaryRepresentation().keys {
            if key.hasPrefix(personal) {
                var host = String(key.dropFirst(personal.count))
                if host.hasSuffix(".inspectPrompts") { host.removeLast(".inspectPrompts".count) }
                hosts.insert(host)
            } else if key.hasPrefix(prefix) || key.hasPrefix(opt + prefix) {
                var id = key.hasPrefix(prefix) ? key : String(key.dropFirst(opt.count))
                if id.hasSuffix(".fields.v1") { id.removeLast(".fields.v1".count) }
                if !id.hasSuffix(".route") { ids.insert(id) }
            }
        }
        var byHost = [String:[Lesson]]()
        for (id,page) in sourcePages.sorted(by:{ $0.key < $1.key }) {
            guard let host = page.host?.lowercased() else { continue }
            let value = rules(page,profile)
            byHost[host,default:[]].append(Lesson(id:id,host:host,route:routeName(page),
                method:value.media,preview:value.previewMode ?? "auto",labels:fields(page,profile),
                tryPlay:shouldTryPlay(page,profile),continuation:value.continuation))
            hosts.insert(host)
        }
        for id in ids.sorted() {
            let rest = id.dropFirst(prefix.count)
            guard let dot = rest.lastIndex(of:".") else { continue }
            let host = String(rest[..<dot]), hash = String(rest[rest.index(after:dot)...])
            guard Data(base64Encoded:hash)?.count == 32 else { continue }
            let route = names[id] ?? prefs.string(forKey:id + ".route") ?? ""
            let fields = prefs.data(forKey:id + ".fields.v1").flatMap { try? JSONDecoder().decode([String:String].self,from:$0) } ?? [:]
            let method = prefs.data(forKey:id).flatMap { try? JSONDecoder().decode(Method.self,from:$0) }
            let enabled = prefs.bool(forKey:playKey(id,profile))
            guard validFields(fields), method.map({ safeMethod($0) }) ?? true else { continue }
            let mode = method?.previewMode ?? "auto"
            guard method?.media != nil || method?.continuation != nil || mode != "auto" || !fields.isEmpty || enabled else { continue }
            let item = Lesson(id:id,host:host,route:PricoveryBookmarks.fingerprint(route) == hash ? route : "",
                              method:method?.media,preview:mode,labels:fields,tryPlay:enabled,continuation:method?.continuation)
            byHost[host,default:[]].append(item)
            hosts.insert(host)
        }
        return hosts.sorted().compactMap { host -> SiteRecord? in
            let id = personal + host
            let local = prefs.data(forKey:id).flatMap { try? JSONDecoder().decode(Rules.self,from:$0) }
            let inspect = prefs.bool(forKey:id + ".inspectPrompts")
            let items = byHost[host] ?? []
            guard !items.isEmpty || inspect || local != nil || starts[host] != nil else { return nil }
            return SiteRecord(host:host,layouts:items,local:local,inspect:inspect,
                              starts:starts[host] ?? [],pages:pages.filter { $0.host?.lowercased() == host })
        }
    }
    // Avoid overwriting changes from another window. Only accept keys read back
    // for the active profile. An editor never writes sessions or feed entries.
    static func update(_ old: SiteRecord, _ new: SiteRecord, profile: UUID) -> Bool {
        guard old.host == new.host,
              let current = records(profile,pages:old.pages,sources:old.starts).first(where:{ $0.id == old.id }),
              current.local == old.local, current.inspect == old.inspect,
              current.layouts.map(\.id) == old.layouts.map(\.id),
              zip(current.layouts,old.layouts).allSatisfy({ a,b in
                  a.method == b.method && a.preview == b.preview && a.labels == b.labels && a.tryPlay == b.tryPlay && a.continuation == b.continuation
              }),
              new.layouts.allSatisfy({ item in
                  old.layouts.contains { $0.id == item.id && $0.host == item.host } &&
                  validFields(item.labels) && safeMethod(Method(media:item.method,previewMode:item.preview,continuation:item.continuation))
              }) else { return false }
        let prefs = UserDefaults.standard
        for item in old.layouts where !item.id.hasPrefix("pricovery.method.v2.") {
            let replacement = new.layouts.first { $0.id == item.id }
            if replacement == item { continue }
            if let v = replacement {
                guard let fields = try? JSONEncoder().encode(v.labels), fields.count <= 24576,
                      let method = try? JSONEncoder().encode(Method(media:v.method,previewMode:v.preview,continuation:v.continuation)) else { return false }
                if v.labels != item.labels { prefs.set(fields,forKey:item.id + ".fields.v1") }
                if v.method != item.method || v.preview != item.preview || v.continuation != item.continuation { prefs.set(method,forKey:item.id) }
                if v.tryPlay != item.tryPlay { prefs.set(v.tryPlay,forKey:playKey(item.id,profile)) }
            } else {
                for key in [item.id,item.id + ".fields.v1",item.id + ".route",playKey(item.id,profile)] {
                    prefs.removeObject(forKey:key)
                }
            }
        }
        let id = "pricovery.privacy.v1." + profile.uuidString + "." + old.host
        if new.local != old.local {
            if let v = new.local {
                guard let data = try? JSONEncoder().encode(v) else { return false }
                prefs.set(data,forKey:id)
            } else { prefs.removeObject(forKey:id) }
        }
        if new.inspect { prefs.set(true,forKey:id + ".inspectPrompts") }
        else { prefs.removeObject(forKey:id + ".inspectPrompts") }
        return true
    }
    static let overlayPolicy = #"""
(() => {
  const host=location.hostname.toLowerCase();
  const sites=[
    ['youtube.com','ytm-mealbar-renderer,ytm-promoted-sparkles-web-renderer,ytd-promoted-sparkles-web-renderer'],
    ['tiktok.com','[data-e2e="app-download"],[data-e2e="open-in-app"]'],
    ['reddit.com','shreddit-experience-tree [slot="xpromo"],xpromo-app-selector,shreddit-ad-post'],
    ['instagram.com','[data-testid="app-banner"]'],
    ['facebook.com','[data-testid="app-banner"]']
  ];
  const specific=sites.find(([domain])=>host===domain || host.endsWith('.'+domain))?.[1];
  const base='dialog[open],[role="dialog"],[aria-modal="true"],#onetrust-banner-sdk,#CybotCookiebotDialog,#didomi-host,[id*="cookie-banner" i],[class*="cookie-consent" i],[class*="newsletter-popup" i],[data-testid="cookie-policy-manage-dialog"]';
  const visible=e=>e.getClientRects().length && getComputedStyle(e).visibility!=='hidden' && getComputedStyle(e).opacity!=='0';
  const loginDialogs='[data-e2e="login-modal"],[data-testid="login-modal"],[class*="login-modal" i],[id="login-modal" i]';
  const boxes=[...document.querySelectorAll(base+','+loginDialogs+(specific?','+specific:''))].filter(visible).slice(0,24);
  const gates=/verify (?:your )?(?:age|identity)|age (?:gate|check|verification|restricted)|\b(?:18|21)\s*(?:\+|or (?:over|older)|years)|date of birth|captcha|prove you|human verification|sign in|log ?in|paywall|payment|subscribe to (?:read|watch|continue)|alters(?:prüfung|nachweis|verifikation)|volljährig|geburtsdatum|anmelden|年齡|年龄|成年|驗證|验证|登入|登录/i;
  const content=e=>(e.innerText||'').trim().slice(0,6000);
  // Only an active scan can dismiss a plain invitation. Leave forms, permission
  // requests, verification and ambiguous controls for the person using the site.
  const login=/\b(?:sign\s*in|log\s*in|anmelden|einloggen)\b|登入|登录/i;
  const required=/\b(?:must|required|mandatory|continue watching|unlock|verification|verify|paywall|payment|subscribe|password|captcha|cookie|consent)\b|(?:log\s*in|sign\s*in)\s+to\s+(?:continue|access|watch|view|see|read|proceed)|(?:anmelden|einloggen),?\s+(?:um|zum)|(?:須|需|请|請).{0,6}(?:登入|登录)|(?:登入|登录).{0,5}(?:繼續|继续|觀看|观看)/i;
  const hard=e=>gates.test(content(e).replace(/sign\s*in|log\s*in|anmelden|登入|登录/gi,''))||
    required.test(content(e))||e.querySelector('form,input,textarea,select,iframe,video,[contenteditable="true"]');
  const sensitive=e=>gates.test(content(e))||login.test(content(e))||e.querySelector('input:not([type="hidden"]):not([type="checkbox"]):not([type="radio"]),iframe,video,[contenteditable="true"]');
  const prompts=boxes.filter(e=>login.test(content(e)));
  if(prompts.length && typeof scanPrompts!=='undefined' && scanPrompts && typeof filterEnabled!=='undefined' && filterEnabled){
    if(boxes.some(hard)||document.querySelector('iframe[src*="captcha" i],input[autocomplete="bday"],input[type="password"],[data-age-gate]'))return 3;
    const labelOK=/^(?:x|×|✕|✖|close(?: (?:dialog|popup|modal|window|login (?:dialog|modal)))?|dismiss|not now|maybe later|continue as guest|skip for now|schließen|jetzt nicht|關閉|关闭|暫時不要|稍後再說)$/i;
    for(const box of prompts){
      const buttons=[...box.querySelectorAll('button,[role="button"],[data-e2e="modal-close-inner-button"]')].filter(b=>{
        if(!visible(b)||b.disabled||b.form||b.closest?.('a,form,[inert],[aria-disabled="true"]')||
           b.getAttribute('href')||b.getAttribute('formaction')||b.getAttribute('aria-disabled')==='true'||
           /^(?:submit|reset)$/i.test(b.getAttribute('type')||''))return false;
        const labels=[content(b),b.getAttribute('aria-label'),b.getAttribute('title')].filter(Boolean).map(s=>s.trim().replace(/\s+/g,' '));
        return labels.length ? labels.every(s=>labelOK.test(s)) :
          (host==='tiktok.com'||host.endsWith('.tiktok.com'))&&b.getAttribute('data-e2e')==='modal-close-inner-button';
      });
      const b=buttons[0];
      if(!b)continue;
      const now=Date.now(),state=globalThis.__pricoveryDismissals??={byButton:new WeakMap(),times:[]};
      state.times=state.times.filter(t=>now-t<30000);
      if(now-(state.byButton.get(b)||0)<2000||state.times.length>=4)return 3;
      state.byButton.set(b,now);state.times.push(now);
      b.click();
      return 5;
    }
  }
  if (boxes.some(e=>sensitive(e) && !(e.matches('[data-ad-slot],[data-ad-unit],[aria-label="Advertisement" i],.ad-container') && !gates.test(content(e)) && !e.querySelector('form,input,[contenteditable="true"]'))) || document.querySelector('iframe[src*="captcha" i],input[autocomplete="bday"],input[type="password"],[data-age-gate]')) return 3;
  if(typeof filterEnabled!=="undefined" && !filterEnabled)return 0;
  let status=0;
  for (const box of boxes) {
    const text=content(box);
    if (/cookie|tracking|consent|datenschutz|einwilligung|追蹤|追踪/i.test(text)) {
      const reject=/^(reject all(?: cookies)?|reject optional cookies|decline all|only (?:necessary|essential) cookies|allow essential cookies only|alle ablehnen|alle cookies ablehnen|nur (?:notwendige|erforderliche) cookies|nur notwendige akzeptieren|拒絕全部|全部拒絕|拒绝全部|全部拒绝|僅允許必要的 cookie|refuser tout|tout refuser|rechazar todo|すべて拒否|모두 거부)$/i;
      const btn=[...box.querySelectorAll('button,[role="button"]')].find(e=>{
        const label=(content(e)||e.getAttribute('aria-label')||'').replace(/\s+/g,' ').trim();
        return visible(e)&&!e.disabled&&!e.form&&!e.getAttribute('href')&&!e.getAttribute('aria-disabled')&&reject.test(label);
      });
      if(btn && !globalThis.__pricoveryRejected?.has(btn)) {
        (globalThis.__pricoveryRejected??=new WeakSet()).add(btn);
        btn.click();
        return 1;
      }
      status=2;
    } else if ((specific && box.matches(specific)) || /newsletter|download (?:the|our) app|open in (?:the )?app|get the full app experience|in der app öffnen|app herunterladen|在應用程式中開啟/i.test(text)) {
      if(box.matches('dialog[open]')) continue;
      box.style.setProperty('display','none','important');
      if(!status) status=4;
    }
  }
  return status;
})()
"""#
    static let visualPicker = #"""
// Visual selection is a document-local operation. Nothing here saves a site
// rule or needs a recognized element, a media URL or a serializable CSS path.
if(location.origin!==origin)return '';
const state=globalThis.__pricoveryVisual??={stack:[],active:new Map(),seq:0};
const vv=window.visualViewport;
const w=vv?.width||innerWidth,h=vv?.height||innerHeight;
const dx=vv?.offsetLeft||0,dy=vv?.offsetTop||0;
const x=px*w+dx,y=py*h+dy;
function rect(node){
  const r=node.getBoundingClientRect();
  const x1=Math.max(0,r.left-dx),y1=Math.max(0,r.top-dy);
  const x2=Math.min(w,r.left-dx+r.width),y2=Math.min(h,r.top-dy+r.height);
  if(x2<=x1||y2<=y1)return null;
  return {x:x1/w,y:y1/h,width:(x2-x1)/w,height:(y2-y1)/h};
}
function atPoint(){
  // Check paint order with pointer-transparent covers included. Leave
  // all original pointer behavior intact before returning control.
  let temp,hit;
  try{
    if(document.head && document.createElement){
      temp=document.createElement('style');
      temp.textContent='body *{pointer-events:auto!important}';
      document.head.appendChild(temp);
    }
    hit=document.elementFromPoint(x,y);
    const visited=new Set();
    while(hit?.shadowRoot?.elementFromPoint && !visited.has(hit)){
      visited.add(hit);
      const deep=hit.shadowRoot.elementFromPoint(x,y);
      if(!deep || deep===hit)break;
      hit=deep;
    }
  }finally{temp?.remove();}
  return hit;
}
function ancestors(){
  const nodes=[];
  for(let n=atPoint(); n && n!==document.body && n!==document.documentElement; n=n.parentElement||n.getRootNode?.().host){
    if(n.style && n.getBoundingClientRect)nodes.push(n);
  }
  return nodes;
}
const old=state.active.get(selection);
state.active.clear();
let changed=false;
if(command==='hide'){
  const node=old?.node.deref();
  if(node?.isConnected && old.page===location.href && ancestors().includes(node)){
    const r=rect(node);
    if(r && ['x','y','width','height'].every(k=>Math.abs(r[k]-old.frame[k])<.015)){
      const style=node.style;
      const saved={node:old.node,value:style.getPropertyValue('display'),priority:style.getPropertyPriority('display')};
      style.setProperty('display','none','important');
      if(style.getPropertyValue('display')==='none'){state.stack.push(saved);changed=true;}
    }
  }
}else if(command==='undo'||command==='restore'){
  while(state.stack.length){
    const previous=state.stack.pop(),style=previous.node.deref()?.style;
    if(!style || style.getPropertyValue('display')!=='none'||style.getPropertyPriority('display')!=='important')continue;
    if(previous.value)style.setProperty('display',previous.value,previous.priority);
    else style.removeProperty('display');
    changed=true;
    if(command==='undo')break;
  }
}
const boxes=[];
if(command==='pick'||command==='hide'){
  for(const node of ancestors()){
    const frame=rect(node);
    if(!frame)continue;
    const selector=String(++state.seq);
    state.active.set(selector,{node:new WeakRef(node),frame,page:location.href,source:node.currentSrc||node.src||node.href||''});
    boxes.push({selector,tag:String(node.localName).slice(0,32),...frame});
  }
}
return JSON.stringify({boxes,count:state.stack.length,changed});
"""#
    static let picker = #"""
const vv=window.visualViewport;
const x=px*(vv?.width||innerWidth)+(vv?.offsetLeft||0),y=py*(vv?.height||innerHeight)+(vv?.offsetTop||0);
const layers=Array.from(document.elementsFromPoint?.(x,y)||[]).filter(n=>n!==document.body&&n!==document.documentElement);
// elementsFromPoint omits pointer-events:none. Recover overlapping media
// and their wrappers only on a user tap. Include offscreen rows via Inspector.
if((typeof visualID!=='string'||!visualID) && (typeof evidenceIndex!=='number'||evidenceIndex<0)){
  if(document.head && document.createElement){
    const style=document.createElement('style');
    try{
      style.textContent='body *{pointer-events:auto!important}';
      document.head.appendChild(style);
      for(const n of document.elementsFromPoint(x,y)){
        if(n!==document.body && n!==document.documentElement && !layers.includes(n))layers.push(n);
      }
    }finally{style.remove();}
  }
  const found=new Set(layers);
  for(const name of ['video','img','a[href]','[data-href],[data-permalink],[data-video-src],[data-mp4]']){
    if(!media || layers.some(n=>n.matches?.('video,img')))break;
    for(const n of Array.from(document.querySelectorAll(name)).slice(0,800)){
      if(found.has(n))continue;
      const r=n.getBoundingClientRect?.();
      if(!r||r.width<=0||r.height<=0||x<r.left||x>r.right||y<r.top||y>r.bottom)continue;
      layers.push(n);found.add(n);
    }
  }
}
globalThis.__pricoveryLayerCount=layers.length;
const depth=typeof targetDepth==="number"?targetDepth:0;
const direct=typeof evidenceIndex==='number' && evidenceIndex>=0;
const record=direct?globalThis.__pricoveryEvidenceTargets?.[evidenceIndex]:null;
const chosen=typeof visualID==='string' && visualID!=='';
const box=chosen?globalThis.__pricoveryVisual?.active.get(visualID):null;
const hit=chosen?box?.node.deref():direct?record?.node?.deref():(layers[depth]||(depth===0?document.elementFromPoint(x,y):null));
if(chosen && (!hit?.isConnected || box.page!==location.href || box.source!==(hit.currentSrc||hit.src||hit.href||'')))return '';
if(direct && (!hit?.isConnected || globalThis.__pricoveryEvidencePage!==location.href ||
  record.source!==(hit.currentSrc||hit.src||'') || (record.link && hit.closest?.('a[href]')?.href && record.link!==hit.closest('a[href]').href)))return '';
if(!hit || origin!==location.origin) return '';
const guard='input[type="password"],input[autocomplete="one-time-code"],input[autocomplete="cc-number"],[data-age-gate],[id*="captcha" i],form:has(input[type="password"]),[role="dialog"]:has(input[type="password"]),dialog:has(input[type="password"]),[aria-modal="true"]:has(input[autocomplete="one-time-code"])';
if(hit.closest(guard) && (!media || direct || depth)) return '';
const behind=media && !chosen && !direct && !depth ? layers.find(n=>n.matches?.('video,img') && !n.closest(guard)) : null;
if(hit.closest(guard) && !behind)return '';
const labelling=typeof fieldRole==='string' && fieldRole!=='';
if(labelling && hit.closest(guard))return '';
const candidate=hit.closest('video,img,a[href]');
const e=chosen || labelling ? hit : media ? (candidate && !candidate.closest?.(guard) ? candidate :
  behind||hit.querySelector?.('a[href],video,img')||hit.closest?.('[data-href],[data-permalink],[data-video-src],[data-mp4]')||hit) : hit;
if(!e || e===document.body || e===document.documentElement || e.closest(guard) ||
   (!media && e.querySelector(guard))) return '';
globalThis.__pricoveryTarget=e;
globalThis.__pricoveryTargetValue=labelling?(e.currentSrc||e.src||e.href||''):null;
let node=e, parts=[];
while(node && node!==document.body && parts.length<30){
  if(!/^[a-z][a-z0-9-]*$/.test(node.localName)) return '';
  let index=1;
  for(let prev=node.previousElementSibling;prev;prev=prev.previousElementSibling) if(prev.localName===node.localName) index++;
  parts.unshift(node.localName+':nth-of-type('+index+')');
  node=node.parentElement;
}
if(node!==document.body) return '';
if(media && !labelling){
  // Generalize one sibling level at most. Keep hides exact.
  for(let i=parts.length-1;i>=1;i--){
    const trial=parts.slice();
    trial[i]=trial[i].split(':')[0];
    const selector='body>'+trial.join('>');
    const nodes=document.querySelectorAll(selector);
    if(nodes.length>=2 && nodes.length<=40 && Array.from(nodes).every(n=>!n.closest(guard))) return selector;
  }
}
return 'body>'+parts.join('>');
"""#
    static let targetBox = #"""
if(location.origin!==origin) return '';
const start=globalThis.__pricoveryTarget;
if(!start?.isConnected || !selector.startsWith('body>'))return '';
const guard='input[type="password"],input[autocomplete="one-time-code"],input[autocomplete="cc-number"],[data-age-gate],[id*="captcha" i],form:has(input[type="password"]),[role="dialog"]:has(input[type="password"]),dialog:has(input[type="password"]),[aria-modal="true"]:has(input[autocomplete="one-time-code"])';
const vv=window.visualViewport;
const w=vv?.width||innerWidth,h=vv?.height||innerHeight;
const boxes=[],parts=selector.split('>');
let n=start;
while(n && n!==document.body && n!==document.documentElement && parts.length>1){
  if(n.closest(guard) || (!media && n.querySelector(guard)))break;
  const path=parts.join('>');
  if(!n.matches(path))return '';
  const r=n.getBoundingClientRect();
  const x=r.left-(vv?.offsetLeft||0),y=r.top-(vv?.offsetTop||0);
  const x1=Math.max(0,x),y1=Math.max(0,y),x2=Math.min(w,x+r.width),y2=Math.min(h,y+r.height);
  if(x2>x1 && y2>y1){
    const tag=String(n.localName).slice(0,30);
    boxes.push({selector:path,tag,x:x1/w,y:y1/h,width:(x2-x1)/w,height:(y2-y1)/h});
  }
  if(media && typeof includeParents==="undefined")break;
  n=n.parentElement;
  parts.pop();
}
return JSON.stringify(boxes);
"""#

    static let applyRules = #"""
if(location.origin!==origin) return false;
globalThis.__pricoveryObserver?.disconnect();
const applyHidden=()=>{
for(const selector of hidden){
  const node=document.querySelector(selector);
  const guard='input[type="password"],input[autocomplete="one-time-code"],input[autocomplete="cc-number"],[data-age-gate],[id*="captcha" i],form:has(input[type="password"]),[role="dialog"]:has(input[type="password"]),dialog:has(input[type="password"]),[aria-modal="true"]:has(input[autocomplete="one-time-code"])';
  if(!node || node.closest(guard) || node.querySelector(guard))continue;
  node.setAttribute('data-pricovery-hidden','');
  node.style.setProperty('display','none','important');
}
};
applyHidden();
if(hidden.length){
  let pending=false;
  globalThis.__pricoveryObserver=new MutationObserver(()=>{
    if(!pending){
      pending=true;
      setTimeout(()=>{pending=false;if(location.origin===origin) applyHidden();},150);
    }
  });
  globalThis.__pricoveryObserver.observe(document.documentElement,{childList:true,subtree:true});
}
globalThis.__pricoveryStreams=null;
globalThis.__pricoveryAutoPosts=null;
globalThis.__pricoveryAdaptive=null;
globalThis.__pricoveryFields=null;
globalThis.__pricoveryMedia=media;
globalThis.__pricoveryMode=typeof previewMode==="string"?previewMode:"auto";
globalThis.__pricoveryPair=typeof pairRoute==="string"&&pairRoute?{route:pairRoute,idKey:typeof pairIDKey==="string"?pairIDKey:""}:null;
globalThis.__pricoveryDetail=typeof detail!=="undefined"&&detail===true;
if(typeof detectPosts!=='undefined'&&detectPosts&&/^https:\/\/(?:m\.|www\.)?youtube\.com\/(?:shorts|watch)(?:[/?#]|$)/i.test(location.href||''))return true;
if(typeof detectPosts!=='undefined')return detectPosts && Array.from(document.querySelectorAll('video')).slice(0,40).some(v=>{
  const src=v.currentSrc||v.src;
  return !v.mediaKeys&&(!src||src.startsWith('blob:')||/\/videoplayback(?:[?#]|$)|\.(?:m4s|ts|mpd|cmfv|cmfa)(?:[?#]|$)|[?&]range=/i.test(src));
});
return true;
"""#
    private static let blocker = Task<WKContentRuleList?, Never> { @MainActor in
        let hosts = ["doubleclick.net","googlesyndication.com","googleadservices.com","adnxs.com",
                     "exoclick.com","exosrv.com","trafficjunky.net","juicyads.com","popads.net",
                     "popcash.net","adsterra.com","adskeeper.com","clickadu.com"]
        let entries = hosts.map { host -> [String: Any] in
            let pattern = "^https?://([a-z0-9-]+\\.)*" + host.replacingOccurrences(of: ".", with: "\\.") + "[:/]"
            return ["trigger":["url-filter": pattern, "load-type":["third-party"]] as [String:Any],
                    "action":["type":"block"]]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: entries),
              let json = String(data: data, encoding: .utf8) else { return nil }
        return try? await WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "pricovery.ads.v1", encodedContentRuleList: json)
    }
    private struct Manifest: Decodable {
        let steven: Int
        let easy: Int
        let parts: [String]
    }
    private static let manifest: Manifest? = {
        guard let file = Bundle.main.url(forResource: "index", withExtension: "json", subdirectory: "PricoveryFilters"),
              let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(Manifest.self, from: data)
    }()
    static var filterLabel: String {
        guard let manifest else { return "Built-in protection only" }
        return "Steven Black + EasyList · " + String(manifest.steven + manifest.easy) + " rules"
    }
    private static func cachedList(_ name: String) async -> WKContentRuleList? {
        await withCheckedContinuation { result in
            WKContentRuleListStore.default().lookUpContentRuleList(forIdentifier: name) { list, _ in
                result.resume(returning: list)
            }
        }
    }
    // One compilation per content hash, shared by every non-exempt web view.
    // The snapshots ship in the app. No user address is sent to list providers.
    private static let filters = Task<[WKContentRuleList], Never>(priority: .utility) { @MainActor in
        var lists = [WKContentRuleList]()
        guard let manifest else { return lists }
        for name in manifest.parts {
            if let cached = await cachedList(name) {
                lists.append(cached)
                continue
            }
            guard let file = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "PricoveryFilters"),
                  let json = try? String(contentsOf: file, encoding: .utf8),
                  let list = try? await WKContentRuleListStore.default().compileContentRuleList(
                      forIdentifier: name, encodedContentRuleList: json) else {
                Diagnostics.note("privacy.blocker.failed")
                continue
            }
            lists.append(list)
            await Task.yield()
        }
        Diagnostics.note("privacy.filters.loaded", lists.count)
        return lists
    }
    static func warmUp() { _ = filters }
    static func install(_ web: WKWebView, url: URL, profile: UUID) async -> Bool {
        let controller = web.configuration.userContentController
        controller.removeAllContentRuleLists()
        guard rules(url, profile).enabled else { return true }
        let base = await blocker.value
        let extra = await filters.value
        guard !Task.isCancelled else { return false }
        if let base { controller.add(base) }
        for list in extra { controller.add(list) }
        guard base != nil, let manifest, !extra.isEmpty, extra.count == manifest.parts.count else {
            Diagnostics.note("privacy.blocker.failed")
            return false
        }
        return true
    }
    static func requestPlay(_ web: WKWebView, page: URL, profile: UUID, manual: Bool) async -> String {
        guard web.url == page, let host = page.host?.lowercased(), key(page,profile) != nil else { return "moved" }
        return await run(web,tryPlay,arguments:["origin":"https://" + host,"manual":manual],as:String.self) ?? "tap"
    }
    static func checkPrompts(_ web: WKWebView, page: URL, enabled: Bool, scanning: Bool) async -> Int {
        let policy = "return " + overlayPolicy.trimmingCharacters(in:.whitespacesAndNewlines)
        func check(_ close: Bool) async -> Int {
            guard !Task.isCancelled, web.url == page else { return 3 }
            return await run(web,policy,arguments:["filterEnabled":enabled,"scanPrompts":close],as:Int.self) ?? 3
        }
        let status = await check(scanning)
        guard status == 5 else { return status }
        Diagnostics.note("scan.invitation.closed")
        // Inspect the same slot again. A close animation must not skip the next post.
        for delay: UInt64 in [120,220,350] {
            do { try await Task.sleep(nanoseconds:delay * 1_000_000) } catch { return 3 }
            let again = await check(false)
            if again != 3 { return again }
        }
        return 3
    }
    static func apply(_ web: WKWebView, url: URL, profile: UUID, detail: Bool = false,
                      lesson: URL? = nil, probe: Bool = false, draft: Rules? = nil, passive: Bool = false, pairedReplay: Bool = false) async -> Int {
        var saved = rules(url, profile)
        if let lesson, key(lesson,profile) == key(url,profile) {
            let original = rules(lesson,profile)
            saved.media = original.media
            saved.previewMode = original.previewMode
            saved.continuation = original.continuation
        }
        if let draft { saved.media = draft.media; saved.previewMode = draft.previewMode }
        if detail && saved.media?.hasPrefix("resource:") != true {
            saved.media = nil
            saved.previewMode = nil
        }
        guard let host = url.host?.lowercased(), key(url, profile) != nil,
              let current = web.url, key(current, profile) == key(url, profile) else { return 0 }
        let status = await checkPrompts(web,page:current,enabled:saved.enabled,scanning:!passive && (probe || lesson != nil))
        if status != 0 { Diagnostics.note("privacy.overlay", status) }
        // An ambiguous cookie banner need not stop observation of the
        // existing public page. Never auto-accept it or override a real gate.
        let observe = status == 2 && inspecting(url,profile)
        guard status != 3 && (status != 2 || observe) else { return status }
        let findPosts = await run(web, applyRules,
            arguments: ["origin":"https://" + host, "hidden":saved.enabled ? saved.hidden : [], "media":saved.media ?? "",
                        "previewMode":saved.previewMode ?? "auto","detail":detail,
                        "pairRoute":pairedReplay && !detail && saved.continuation?.explicitThumbnailPair == true ? saved.continuation?.route ?? "" : "",
                        "pairIDKey":saved.continuation?.idKey ?? "",
                        "detectPosts":status == 0 && !detail && saved.media?.hasPrefix("resource:") != true],
            as: Bool.self)
        await applyFields(web,page:current,profile:profile,lesson:lesson)
        let playbackPage = lesson.flatMap { key($0,profile) == key(current,profile) ? $0 : nil } ?? current
        if probe, status == 0, shouldTryPlay(playbackPage,profile), web.url == current {
            let action = await requestPlay(web,page:current,profile:profile,manual:false)
            if action == "attempt" {
                try? await Task.sleep(nanoseconds:320_000_000)
                guard web.url == current, !Task.isCancelled else { return 0 }
            }
        }
        if let method = saved.media, method.hasPrefix("resource:"), web.url == current {
            _ = await run(web, inventory, arguments:["origin":"https://" + host,"matchRule":method],as:String.self)
        } else if findPosts == true, web.url == current {
            _ = await run(web, inventory, arguments:["origin":"https://" + host,"autoPosts":true],as:String.self)
        }
        if !detail, status == 0, web.url == current, !PricoveryProfilePolicy.isYouTube(current) {
            let memory = DiscoveryMemory.load(profile)
            let ranked = memory.ranked.filter { memory.scores[$0,default:0] > 0 }.map(\.rawValue)
            if !ranked.isEmpty {
                _ = await run(web,inventory,arguments:["origin":"https://" + host,"adaptiveRoutes":ranked],as:String.self)
            }
        }
        if !detail && (status == 0 || status == 4), web.url == current {
            var plan = saved.continuation ?? FeedContinuation.pattern(lesson ?? current)
            if let lesson, FeedContinuation.shortsRoot(lesson) { plan.route = "shorts/*"; plan.idKey = "" }
            if !plan.route.isEmpty || PricoveryProfilePolicy.isYouTube(current) {
                _ = await PortraitScanner.position(web,action:"read",plan:plan)
            } else {
                _ = await run(web,"delete globalThis.__pricoveryFollow;true",as:Bool.self)
            }
        }
        return observe ? 0 : status
    }
}

@MainActor
private final class PortraitScanner: NSObject, WKNavigationDelegate {
    struct SectionLink: Decodable, Identifiable {
        let name: String
        let url: String
        var id: String { url }
    }
    struct Result: Decodable {
        var items: [PricoveryClip]
        let matcherCards: [PricoveryClip]?
        let directories: [SectionLink]
        let matched: Int?
        let adCount: Int?
        let duplicates: Int?
        let pendingVisual: Bool?
        let needsVisualCheck: Bool?
        var recheck: Bool { needsVisualCheck ?? (pendingVisual == true || items.contains(where: { $0.isImage })) }
    }
    static let script = #"""
(() => {
  const page = new URL(location.href === "about:blank" ? document.baseURI : location.href);
  const links = new Map(), directories = new Map();
  const adSelector='[data-ad-slot],[data-ad-unit],[data-sponsored="true"],[aria-label="Sponsored" i],[aria-label="Advertisement" i],.ad-container,.ad-slot,.sponsored,ins.adsbygoogle,[data-pricovery-hidden]';
  // These caches belong to one synchronous read. Virtualized slots may change on the next read.
  const layout=globalThis.__pricoveryFields?.();
  const adNodes=new Set(),repeated=new Set(),checked=new Set();
  const suppressed=e=>{
    if(!e)return false;
    if(checked.has(e))return adNodes.has(e);
    checked.add(e);
    if(!e.closest?.(adSelector)&&!layout?.excluded(e))return false;
    adNodes.add(e);
    return true;
  };
  const observed=new Set();
  for(const e of Array.from(document.querySelectorAll("video,img,source,a[href]")).slice(0,1000)){
    if(!suppressed(e))continue;
    for(const src of [e.currentSrc,e.src,e.href])if(src) observed.add(src);
  }
  const siteLabel = [document.querySelector('meta[property="og:site_name"]')?.content,
    document.querySelector('meta[name="application-name"]')?.content,
    document.querySelector('meta[name="publisher"]')?.content]
    .find(v=>typeof v==="string"&&v.trim())?.trim().slice(0,160) || null;
  const tags = (document.querySelector('meta[property="article:tag"]')?.content || '').split(',').map(t=>t.trim()).filter(t=>t && !/^(?:default )?site keywords$/i.test(t)).slice(0,20);
  const short = /(?:^|\/)(?:shorts?|reels?|spotlight|short[-_]?videos?|vertical|moments|stori(?:es|y)|clips?)(?:\/|$)/i;
  const category = /^(?:shorts?|reels?|spotlight|short videos?|vertical videos?|clips?|短片|短視頻|短视频|短影音|ショート|릴스|Kurzvideos)$/i;
  const urls=new Map();
  if(/^https?:$/.test(page.protocol)&&!page.username&&!page.password&&!page.href.includes('#'))urls.set(page.href,page);
  const clean = raw => {
    if(typeof raw!=="string"||!raw)return null;
    const cached=urls.get(raw);
    if(cached!==undefined)return cached;
    if(!raw.trim())return null;
    try{
      const u=/^https?:\/\//i.test(raw)?new URL(raw):new URL(raw,page.href);
      if(!/^https?:$/.test(u.protocol)||u.username||u.password)return null;
      if(u.href.includes('#'))u.hash='';
      urls.set(raw,u);
      if(raw!==u.href)urls.set(u.href,u);
      return u;
    } catch {return null;}
  };
  function add(raw, title, thumbnail, kind, w, h, score, hint=false, evidence=false, taught=false) {
    const u = clean(raw);
    if (!u || links.get(u.href)?.score >= score || observed.has(u.href)) return;
    if(globalThis.__pricoveryExclude?.has(u.href)){repeated.add(u.href);return;}
    if(/(^|\.)(doubleclick\.net|googlesyndication\.com|trafficjunky\.net|exoclick\.com)$/i.test(u.hostname) ||
       /\/(?:ads?|advertisements?|preroll|midroll|vast|sponsored)(?:\/|$)/i.test(u.pathname))return;
    const prior=links.get(u.href);
    const confirmedCover=prior?.kind==='directVideo'&&kind==='directVideo'&&prior.evidencePath==='Labelled thumbnail → observed video'&&prior.previewURLs?.includes(prior.thumbnail);
    links.set(u.href, {url:u.href,title:String(title || document.title || u.hostname).slice(0,250),
      thumbnail:confirmedCover?prior.thumbnail:(clean(thumbnail)?.href || null),
      ...(confirmedCover?{previewURLs:prior.previewURLs,linkedVideo:true}:{}),kind,originalPage:kind ? page.href : u.href,
      width:Number.isSafeInteger(w)?w:null,height:Number.isSafeInteger(h)?h:null,portraitHint:hint,mediaEvidence:evidence,taught,tags,siteLabel,score});
  }
  // A listing tile can advertise a different resource on hover. Resolve the
  // link from the same card, never click site controls or guess from duration.
  const mode=globalThis.__pricoveryMode||'auto', detail=globalThis.__pricoveryDetail===true;
  const playlist=/\/(?:playlists?|sets)(?:\/|$)/i.test(page.pathname)||/[?&](?:playlist|playlist_id|list)=[^&]+/i.test(page.search);
  const preferLinks=(mode==='linked'||(playlist&&mode!=='inline'))&&!detail;
  const matcherCards=new Map();
  const liveCheck=globalThis.__pricoveryLiveCheck===true;
  const liveNodes=liveCheck?new Map():null;
  const isMovie=u=>/\.(mp4|mov|m4v|m3u8)$/i.test(u.pathname);
  const isWatch=u=>/\/(?:watch|videos?|reels?|play|v|view|player|shorts|clips?|movies?|view_video\.php)(?:\/|$|[-_]\w)/i.test(u.pathname);
  const urlOf=x=>x?.href||x?.getAttribute?.('data-permalink')||x?.getAttribute?.('data-href')||x?.getAttribute?.('data-full-url');
  const queryPost=u=>!!u.search && /\/(?:watch|videos?|reels?|play|view|player|shorts|clips?)\/?$/i.test(u.pathname) &&
    /(?:^|[?&])(?:id|v|vid|video_id|videoid|clip_id|reel_id)=[^&]+/i.test(u.search);
  // Mobile Shorts can publish desktop canonical links. Keep only the public ID
  // on the current origin. Never forward a query, cookies or arbitrary redirects.
  const yt=h=>/^(?:www\.|m\.)?youtube\.com$/i.test(h);
  const shortsHost=yt(page.hostname);
  function postURL(raw){
    const u=clean(raw);
    if(shortsHost && u && u.protocol==='https:' && !u.port && yt(u.hostname) &&
       /^\/shorts\/[\w-]{11}\/?$/.test(u.pathname))return clean(u.pathname.replace(/\/$/,''));
    return u;
  }
  function safeLink(raw){
    const u=postURL(raw);
    if(!u||u.href===page.href||u.origin!==page.origin||u.pathname==='/'&&!u.search||
       /\/(?:logout|signin|signout|login|delete|remove|report|subscribe|unsubscribe|register|account|buy|checkout|ads?|redirect|sponsored)(?:\/|$|[._-])/i.test(u.pathname)||
       /(?:^|[?&])(?:action|logout|remove|delete|redirect|redirect_uri|return_to|unsubscribe)=/i.test(u.search)||
       /\.(?:jpe?g|gif|webp|png|avif|svg)$/i.test(u.pathname)||
       /\/(?:explore|popular|trending)\/?$/i.test(u.pathname)||
       (/\/(?:shorts|clips?|reels?|videos?)\/?$/i.test(u.pathname)&&!queryPost(u)))return null;
    return u;
  }
  const hasPlayerCue=n=>!!n?.querySelector?.('[data-duration],[itemprop="duration"],[data-play],video,[aria-label*="play video" i],.play-button');
  const opaquePost=u=>/\/(?:posts?|detail|item|entry|permalink|media|p)\/[^/]+\/?$/i.test(u.pathname) ||
    /\/(?:posts?|detail|item|entry|media)\/?$/i.test(u.pathname) && /[?&](?:id|v)=[^&]+/i.test(u.search);
  const cardParents=new WeakMap();
  function cardLink(node){
    const wrapped=node.closest?.('a[href]');
    const link=safeLink(urlOf(wrapped))||safeLink(urlOf(node));
    if(link)return link;
    if(wrapped || node.localName==='a')return null;
    const parent=node.parentElement;
    if(!parent)return null;
    if(cardParents.has(parent))return cardParents.get(parent);
    const target=fromParent(parent);
    cardParents.set(parent,target);
    return target;
  }
  function fromParent(parent){
    for(let n=parent,i=0;n && i<4;i++,n=n.parentElement){
      if(/^(?:html|body|nav|main|form|section|footer)$/i.test(n.localName)||suppressed(n))break;
      const specific=safeLink(urlOf(n));
      if(specific)return specific;
      const possible=n.querySelectorAll?.('a[href]')||[];
      if(possible.length>12||(n.querySelectorAll?.('video')||[]).length>1||
         (n.querySelectorAll?.('img')||[]).length>2)break;
      const choices=new Map();
      for(const a of possible){
        if(suppressed(a)||a.hasAttribute?.('download'))continue;
        const u=safeLink(a.href);
        if(u)choices.set(u.href,u);
      }
      const media=[...choices.values()].filter(u=>isWatch(u)||isMovie(u));
      if(media.length===1)return media[0];
      if(choices.size===1 && (preferLinks || hasPlayerCue(n) || opaquePost(choices.values().next().value)))return choices.values().next().value;
      if(choices.size>1)break;
    }
    return null;
  }
  const opaqueTiles=new Map();
  function repeatedTile(img,u){
    if(!u || !img || !/[0-9]/.test(u.pathname) || !/\/[\w-]*\d[\w-]{2,}\/?$/i.test(u.pathname) ||
       /\/(?:photos?|images?|album|gallery|users?|profiles?|channel|tags?|category|topics?|search|authors?)\//i.test(u.pathname) ||
       img.closest?.('picture,figure,[aria-roledescription="carousel"],[data-carousel]'))return false;
    const prefix=u.pathname.replace(/[^/]+\/?$/,'');
    const seen=opaqueTiles.get(prefix);
    if(!seen){opaqueTiles.set(prefix,{img,url:u.href});return false;}
    if(seen.url===u.href)return false;
    if(!followed.has(seen.img))card(seen.img,taughtNodes.has(seen.img),true);
    return true;
  }
  const lesson=globalThis.__pricoveryMedia;
  const taughtNodes=new Set();
  const learnedStreams=globalThis.__pricoveryStreams;
  const streamRule=lesson?.startsWith('resource:');
  const taughtURLs=streamRule && learnedStreams?.rule===lesson && learnedStreams.page===location.href ? learnedStreams.urls : [];
  const explicitSources=taughtURLs.length ? new Set(taughtURLs) : null;
  if(lesson && !streamRule)try{for(const n of Array.from(document.querySelectorAll(lesson)).slice(0,800))taughtNodes.add(n);}catch{}
  if(layout)for(const [el,role] of layout.marked){
    if(['video','photo'].includes(role)&&!suppressed(el))taughtNodes.add(el);
  }
  const followed=new Set();
  const videos=Array.from(document.querySelectorAll('video')).slice(0,800);
  const allPhotos=Array.from(document.querySelectorAll('img')).slice(0,300);
  const videoSet=new Set(videos),confirmedPhotos=new Set();
  const posters=new Set(videos.map(n=>clean(n.poster)?.href).filter(Boolean));
  const galleries=new Map();
  let pendingVisual=videos.some(n=>!n.mediaKeys && !n.currentSrc && !n.src);
  function movieHint(n){
    for(const k of ['data-video-src','data-mp4','data-video-url','data-hls']){
      const candidate=clean(n.getAttribute?.(k));
      if(candidate)return candidate;
    }
    return null;
  }
  const mediaCard=node=>layout?.scope?.(node)||node.closest?.('article,[data-post-id],[data-video-id],[role="article"]');
  function mediaText(node){
    const root=mediaCard(node)||(detail?document.querySelector('main'):null);
    const title=layout?.ambiguous?.(node,'title')?null:(layout?.field?.(node,'title')||root?.querySelector?.('[itemprop="headline"],[itemprop="name"],[data-title],h1,h2,h3'));
    const caption=layout?.ambiguous?.(node,'caption')?null:(layout?.field?.(node,'caption')||
      root?.querySelector?.('figcaption,[itemprop="description"],[data-caption],[data-description],.description'));
    const value=(el,attr)=>String(el?.textContent?.trim()||el?.getAttribute?.(attr)||'');
    return {
      title:(value(title,'data-title')||root?.getAttribute?.('data-title')||'').trim().slice(0,250),
      caption:(value(caption,'data-caption')||caption?.getAttribute?.('data-description')||
        root?.getAttribute?.('data-caption')||root?.getAttribute?.('data-description')||'').trim().slice(0,3000)
    };
  }
  const normalizedText=value=>String(value||'').normalize('NFKC').toLowerCase().replace(/[^\p{L}\p{N}]+/gu,' ').trim();
  function textKeys(node){
    if(layout?.ambiguous?.(node,'title')||layout?.ambiguous?.(node,'binding'))return new Set();
    const {title,caption}=mediaText(node);
    const localTitle=node.getAttribute?.('title')||node.getAttribute?.('alt')||node.getAttribute?.('aria-label');
    const localDescription=node.getAttribute?.('data-description')||node.getAttribute?.('data-caption');
    const keys=[];
    const binding=normalizedText(layout?.field?.(node,'binding')?.textContent);
    if(binding.length>=2)keys.push('label|'+binding);
    // Explicit, unique title evidence is not limited to Latin words or long titles.
    const taughtTitle=normalizedText(layout?.field?.(node,'title')?.textContent);
    if(taughtTitle.length>=2&&(node.localName==='video'||layout?.role?.(node)==='thumbnail'))keys.push('title|'+taughtTitle);
    for(const [text,min,words] of [[localTitle||title,14,3],[localDescription||caption,26,5]]){
      const key=normalizedText(text);
      if(key.length>=min&&key.split(' ').length>=words)keys.push(key);
    }
    return new Set(keys);
  }
  const originalPhoto=node=>{
    const original=clean(node.closest?.('a[href]')?.href);
    const role=layout?.role?.(node);
    return role==='photo'||(role!=='thumbnail'&&!!(original&&/\.(?:jpg|jpeg|png|gif|webp|avif|heic)$/i.test(original.pathname)));
  };
  const fullVideoURL=url=>!!url&&url.protocol==='https:'&&!url.port&&isMovie(url)&&
    !/(?:^|[\/_.-])(?:previews?|hover|thumbs?|teaser|trailer)(?:[\/_.-]|$)/i.test(url.pathname);
  let textMatches;
  function textVideo(node){
    if(node.localName!=='img'||!mediaCard(node)||originalPhoto(node)||
       node.closest?.('[data-carousel],[aria-roledescription="carousel"],picture'))return;
    if(!textMatches){
      const photosByText=new Map(),videosByText=new Map();
      const addText=(map,key,value)=>map.set(key,map.has(key)?null:value);
      for(const img of allPhotos){
        if(!mediaCard(img)||originalPhoto(img)||suppressed(img)||
           img.closest?.('[data-carousel],[aria-roledescription="carousel"],picture'))continue;
        for(const key of textKeys(img))addText(photosByText,key,img);
      }
      for(const player of videos){
        if(!mediaCard(player)||player.mediaKeys||suppressed(player)||['preview','thumbnail','ad'].includes(layout?.role?.(player)))continue;
        const url=clean(player.currentSrc||player.src)||movieHint(player)||clean(player.querySelector?.('source')?.src);
        if(!fullVideoURL(url))continue;
        for(const key of textKeys(player))addText(videosByText,key,url.href);
      }
      textMatches=new WeakMap();
      for(const [key,img] of photosByText){
        const stream=videosByText.get(key);
        if(!img||!stream)continue;
        const earlier=textMatches.get(img);
        textMatches.set(img,earlier===undefined||earlier===stream?stream:null);
      }
    }
    return textMatches.get(node);
  }
  function cardEvidence(node){
    const root=mediaCard(node);
    if(!root || !['img','video','a'].includes(node.localName) ||
       node.closest?.('[data-carousel],[aria-roledescription="carousel"],picture')?.querySelector?.('video'))return;
    const type=root.getAttribute?.('data-post-id')?'post':root.getAttribute?.('data-video-id')?'video':
      root.localName==='article'?'article':layout?.scope?.(node)===root?'label':null;
    if(!type)return;
    const path=[];
    let current=node;
    for(;current&&current!==root&&path.length<5;current=current.parentElement)path.push(current.localName);
    if(current!==root||path.length>5||path.some(tag=>!/^[a-z0-9-]{1,14}$/.test(tag)))return;
    const position=path.join('>')||node.localName;
    const make=(role,signal,stream=null)=>({shape:type+'|'+position+'|'+signal,role,stream});
    const role=layout?.role?.(node);
    if(role==='ad'||root.getAttribute?.('data-sponsored')==='true'||root.getAttribute?.('data-ad')==='true')
      return make('ad','ad');
    if(node.localName==='img'&&originalPhoto(node))return make('photo','photo');
    const players=Array.from(root.querySelectorAll?.('video')||[]);
    if(players.some(player=>player.mediaKeys))return;
    const fromText=()=>{
      const stream=textVideo(node);
      return stream?make('thumbnail','text',stream):undefined;
    };
    if(players.length>1)return fromText();
    const player=players[0];
    const localHint=movieHint(node);
    const hint=localHint||movieHint(root);
    const image=clean(node.currentSrc||node.src||node.getAttribute?.('data-src'));
    const poster=clean(player?.poster);
    const marked=role==='thumbnail'||!!node.closest?.('[data-poster],.video-poster,[data-video-thumbnail]');
    const matchesPoster=!!image&&image.href===poster?.href;
    if(node.localName==='img'&&!localHint&&!marked&&!matchesPoster&&
       Array.from(root.querySelectorAll?.('img')||[]).length>1)return fromText();
    const playback=[hint,clean(player?.currentSrc||player?.src)].filter(fullVideoURL);
    const distinct=new Set(playback.map(url=>url.href));
    if(distinct.size>1)return;
    if(playback[0])return make('thumbnail',matchesPoster||marked?'poster':hint?'attribute':'player',playback[0].href);
    return fromText()||(marked?make('thumbnail','poster'):undefined);
  }
  function context(n,u,via){
    if(!u)return;
    const item=links.get(u.href);
    if(!item)return;
    item.evidencePath=via;
    item.cardEvidence=cardEvidence(n)??item.cardEvidence;
    if(liveNodes)liveNodes.set(u.href,n);
    const parent=n.closest?.('article,[data-post-id],[data-video-id],figure');
    const author=parent?.querySelector?.('[rel="author"],[itemprop="author"],[data-username]')?.textContent?.trim();
    if(author && author.length<=60)item.creator=author;
    const details=mediaText(n);
    if(details.caption)item.caption=details.caption;
    if(details.title)item.title=details.title;
    if(layout?.field?.(n,'title') && details.title)item.labelledTitle=true;
    if(layout?.field?.(n,'caption') && details.caption)item.labelledCaption=true;
    const perma=safeLink(n.getAttribute?.('data-permalink')||parent?.querySelector?.('a[rel="bookmark"]')?.href||n.closest?.('a[href]')?.href);
    if(perma && !isMovie(perma))item.postLink=perma.href;
    const labeled=layout?.field?.(n,'tag')||[];
    const labels=[...new Set([...labeled,...Array.from(parent?.querySelectorAll?.('a[rel="tag"],a[href*="/tag/"]')||[])]
      .slice(0,16).flatMap(el=>(el.textContent||'').trim().split(/[,·]|(?=#[\p{L}\p{N}])/u)).map(t=>t.trim()).filter(t=>t&&t.length<60))];
    if(labels.length)item.tags=labels;
    if(n.closest?.('[data-live="true"],[data-is-live="true"],[aria-label="Live now" i]')||n.duration===Infinity)item.live=true;
    if(layout){
      if(layout.role(n)==='video' && item.kind==='directVideo')item.evidencePath='Labelled full video';
      const text=(key,max)=>{
        const el=layout.field(n,key);
        if(!el||el.querySelector?.('input,textarea,[contenteditable="true"]'))return '';
        return (el.textContent||'').trim().slice(0,max);
      };
      const name=text('creator',80),desc=text('caption',3000);
      if(name)item.creator=name;
      if(desc)item.caption=desc;
      const back=safeLink(urlOf(layout.field(n,'permalink')));
      if(back&&!isMovie(back))item.postLink=back.href;
      const cover=layout.field(n,'thumbnail');
      const art=clean(cover?.currentSrc||cover?.src||cover?.getAttribute?.('data-src'));
      if(art&&!isMovie(art)){
        if(!item.previewURLs?.includes(item.thumbnail))item.thumbnail=art.href;
        if(layout.role(n)==='video' && item.kind==='directVideo' && art.href!==item.url){
          item.previewURLs=Array.from(new Set([...(item.previewURLs||[]),art.href])).slice(0,16);
        }
      }
      if(layout.rails.some(row=>row.contains(n)))return;
    }
    const group=n.closest?.('[aria-roledescription="carousel"],[data-carousel],.swiper-wrapper,.carousel-inner');
    if(!group||!parent||group.contains?.(parent)||group.closest?.('[role="feed"]')===group)return;
    if(!galleries.has(group))galleries.set(group,new Set());
    galleries.get(group).add(item);
  }
  for(const node of [...taughtNodes]){
    if(['img','a','video'].includes(node.localName))continue;
    for(const part of Array.from(node.querySelectorAll?.('video,img,a[rel="bookmark"]')||[]).slice(0,60))
      if(!suppressed(part))taughtNodes.add(part);
  }
  function pairMatches(target){
    const rule=globalThis.__pricoveryPair;
    if(!rule||!target||target.origin!==page.origin||target.href===page.href)return false;
    const actual=target.pathname.split('/').filter(Boolean), pattern=rule.route.split('/');
    if(actual.length!==pattern.length||!pattern.every((part,i)=>part==='*'||part===actual[i].toLowerCase()))return false;
    if(rule.idKey && ![...target.searchParams].some(([k,v])=>k.toLowerCase()===rule.idKey&&v))return false;
    return true;
  }
  function card(node,taught=false,repeat=false,confirmedPair=false){
    const prefer=preferLinks||confirmedPair;
    if(mode==='inline'||!node||node.mediaKeys||suppressed(node)||node.closest?.('[data-age-gate],form:has(input[type="password"]),[id*="captcha" i]'))return false;
    const role=layout?.role(node);
    if(role==='video'||role==='photo')return false;
    const isVideo=node.localName==='video'||videoSet.has(node);
    if(detail && isVideo && (node.controls || (!node.closest?.('a[href]') &&
       !node.closest?.('[data-preview],[data-preview-src],[data-hover-video],[class*="preview" i],[class*="thumb" i]'))))return false;
    if(node.localName==='img' && node.closest?.('nav,aside,header,footer,[role="banner"],[class*="avatar" i],[class*="logo" i]'))return false;
    if(node.localName==='img'){
      const orig=clean(node.closest?.('a[href]')?.href);
      if(orig && /\.(gif|avif|webp|jpe?g|png|heic)$/i.test(orig.pathname))return false;
      if(movieHint(node) && !orig)return false;
      if(!orig && !node.getAttribute?.('data-preview') && !node.closest?.('[class*="thumb" i],[data-preview]') && !node.parentElement)return false;
    }
    const isAnchor=node.localName==='a';
    const target=cardLink(node);
    if(!target && !prefer)return false;
    if(isVideo && !prefer && !node.closest?.('a[href]') &&
       (node.controls || (queryPost(page) && videos.length===1 && !node.loop)))return false;
    const resources=[node.currentSrc,node.src,node.getAttribute?.('data-src'),node.getAttribute?.('data-preview'),
      node.getAttribute?.('data-video-src'),...Array.from(node.querySelectorAll?.('source')||[]).slice(0,12).map(n=>n.src||n.getAttribute?.('data-src'))].map(clean).filter(Boolean);
    const marker=!!node.closest?.('[data-preview],[data-preview-src],[data-hover-video],[class*="preview" i],[class*="thumb" i],[class*="teaser" i]') ||
      resources.some(u=>/(?:^|[\/_.-])(?:previews?|hover|thumbs?|teaser|trailer)(?:[\/_.-]|$)/i.test(u.pathname));
    const hint=isVideo && !node.controls && (node.loop || node.muted || node.autoplay);
    if(target && !prefer && !(isWatch(target)||isMovie(target)||marker||hint||(isVideo&&!node.controls&&node.closest?.('a[href]')))){
      const sized=(node.naturalWidth||node.clientWidth||0)>=120 && (node.naturalHeight||node.clientHeight||0)>=100;
      if(isVideo || !(taught || repeat || hasPlayerCue(node.parentElement) ||
         (sized && (opaquePost(target)||repeatedTile(node,target)))))return false;
    }
    if(!target && !(isVideo||marker))return false;
    if(target && resources.some(u=>u.href===target.href))return false;
    if(explicitSources && resources.some(u=>explicitSources.has(u.href)))return false;
    const suppressedURLs=[];
    for(const u of resources){
      // A paired image belongs to this card. Other cards can independently
      // present the same bytes as a photo.
      if(isVideo || !confirmedPair){
        observed.add(u.href);
        links.delete(u.href);
      }
      suppressedURLs.push(u.href);
    }
    followed.add(node);
    if(!target||detail)return true;
    const w=node.videoWidth||node.naturalWidth||0, h=node.videoHeight||node.naturalHeight||0;
    const title=node.title||node.alt||node.closest?.('a[href]')?.title||node.textContent;
    const existing=links.get(target.href);
    const isTaught=taught||existing?.taught===true;
    const artwork=confirmedPair&&!isVideo&&!isAnchor?(node.currentSrc||node.getAttribute?.('data-src')||node.src):node.poster||(!isVideo&&!isAnchor?node.src:null);
    add(target.href,title,artwork,isMovie(target)?'directVideo':null,w,h,isTaught?510:140,h>w||short.test(target.pathname),true,isTaught);
    const result=links.get(target.href);
    if(result){
      result.linkedVideo=true;
      context(node,target,isTaught?'Taught preview → Post link':'Preview → Post link');
      result.previewURLs=Array.from(new Set([...(existing?.previewURLs||[]),...suppressedURLs])).slice(0,16);
    }
    return true;
  }
  if(globalThis.__pricoveryPair&&!detail){
    for(const node of allPhotos){
      if(pairMatches(cardLink(node)))card(node,true,true,true);
    }
  }
  if(layout){
    for(const node of [...videos,...allPhotos]){
      const role=layout.role(node);
      if(!['preview','thumbnail'].includes(role)||suppressed(node))continue;
      // Preserve the full link as a candidate. The teaser itself never becomes a post.
      const res=clean(node.currentSrc||node.src||node.getAttribute?.('data-src'));
      const observedVideo=role==='thumbnail'?clean(cardEvidence(node)?.stream):null;
      const full=observedVideo||safeLink(urlOf(layout.field(node,'permalink'))||urlOf(node.closest?.('a[href]')));
      if(!full||detail)continue;
      if(res&&role!=='thumbnail'){observed.add(res.href);links.delete(res.href)}
      // A labelled thumbnail consumes this node only; real photos can reuse the same resource.
      followed.add(node);
      add(full.href,node.alt,role==='thumbnail'?res?.href:null,isMovie(full)?'directVideo':null,0,0,145,false,true,true);
      context(node,full,'Labelled thumbnail → post');
      const card=links.get(full.href);
      if(card){
        card.linkedVideo=true;
        if(res)card.previewURLs=Array.from(new Set([...(card.previewURLs||[]),res.href])).slice(0,16);
        if(observedVideo&&res){card.thumbnail=res.href;card.evidencePath='Labelled thumbnail → observed video'}
      }
    }
    for(const rail of layout.rails.slice(0,6)){
      if(suppressed(rail))continue;
      for(const a of Array.from(rail.querySelectorAll('a[href]')).slice(0,24)){
        if(suppressed(a)||a.hasAttribute?.('download')||a.closest?.('form,button,[role="button"]'))continue;
        const u=safeLink(a.href);
        if(!u||u.protocol!=='https:')continue;
        const pic=a.querySelector('img');
        add(u.href,a.textContent,pic?.currentSrc||pic?.src,isMovie(u)?'directVideo':null,0,0,108,false,true,true);
        followed.add(a);
        if(pic)followed.add(pic);
      }
    }
  }
  for(const node of taughtNodes)if(!hidden(node)&&['a','video','img'].includes(node.localName))card(node,true);
  for(const v of videos)if(!followed.has(v))card(v,taughtNodes.has(v));
  for(const img of allPhotos) {
    if(!followed.has(img) && (preferLinks||img.closest?.('a[href]')||img.getAttribute?.('data-preview')||urlOf(img)||
      (img.parentElement && !/^(?:html|body|nav|main|form|section|footer)$/i.test(img.parentElement.localName))))card(img,taughtNodes.has(img));
  }

  if(shortsHost && !detail && /^\/shorts(?:\/|$)/i.test(page.pathname)){
    const renderers='ytm-reel-item-renderer[data-video-id],ytm-shorts-lockup-view-model[data-video-id],ytd-reel-video-renderer[video-id],[is-shorts][data-video-id]';
    for(const n of Array.from(document.querySelectorAll(renderers)).slice(0,120)){
      if(suppressed(n))continue;
      const id=n.getAttribute('data-video-id')||n.getAttribute('video-id');
      if(/^[\w-]{11}$/.test(id||''))add('/shorts/'+id,n.getAttribute('aria-label'),null,null,0,0,97,true,true);
    }
  }
  // A short-feed route can replace its URL without creating video links.
  for(const raw of [page.href,document.querySelector('link[rel="canonical"]')?.href,
                    document.querySelector('meta[property="og:url"]')?.content]){
    const u=postURL(raw);
    if(u && u.origin===page.origin && !detail &&
       !/[?&](?:action|logout|remove|delete|redirect|redirect_uri|return_to|unsubscribe)=/i.test(u.search) &&
       (/^\/(?:shorts|reels?|clips|spotlight|(?:@[^/]+\/)?video)\/[a-zA-Z0-9_-]+\/?$/i.test(u.pathname) || queryPost(u)))
      add(u.href,document.title,null,null,0,0,102,true);

  }
  for(const m of ['meta[property="og:video:secure_url"]','meta[property="og:video"]','meta[property="og:video:url"]']){
    const u=clean(document.querySelector(m)?.content);
    if(u && /\.(?:mp4|m4v|mov|m3u8)$/i.test(u.pathname)){
      add(u.href,document.title,null,'directVideo',0,0,115,false,true);
      if(links.has(u.href))links.get(u.href).evidencePath='Open Graph video';
    }
  }
  // Read declared media only. Never execute embedded structured data.
  let budget=250;
  function collectSchema(item,depth=0){
    if(depth>6 || !item || typeof item!=='object' || budget--<=0) return;
    if(Array.isArray(item)){for(const child of item.slice(0,80)) collectSchema(child,depth+1);return;}
    const types=[item['@type']].flat().map(x=>String(x).split('/').pop());
    const video=types.includes('VideoObject'), photo=types.includes('ImageObject');
    if(video || photo){
      const u=clean(item.contentUrl||item.contentURL);
      const w=Number(item.width?.value||item.width), h=Number(item.height?.value||item.height);
      if(u && u.protocol==='https:'){
        add(u.href,item.name,item.thumbnailUrl,video?'directVideo':'image',w,h,video?118:65,h>w,true);
        if(links.has(u.href))links.get(u.href).evidencePath='Structured media metadata';
      }
      else if(video){
        const link=clean(item.url);
        if(link && link.origin===page.origin && link.href!==page.href) add(link.href,item.name,item.thumbnailUrl,null,w,h,80,h>w);
      }
    }
    for(const k of ['@graph','mainEntity','itemListElement','item','video','associatedMedia','hasPart'])
      if(item[k]) collectSchema(item[k],depth+1);
  }
  for(const node of Array.from(document.querySelectorAll('script[type="application/ld+json"]')).slice(0,16)){
    if(budget<=0) break;
    const raw=node.textContent||'';
    if(raw.length<=262144) try{collectSchema(JSON.parse(raw));}catch{}
  }
  for(const node of Array.from(document.querySelectorAll('video source,source[type^="video/"]')).slice(0,60)){
    if(suppressed(node) || node.closest?.('video')?.mediaKeys || followed.has(node.closest?.('video'))) continue;
    const u=clean(node.src||node.getAttribute?.('data-src'));
    if(u) add(u.href,node.title,null,'directVideo',0,0,85,false,true);
  }
  for(const picked of taughtNodes) {
      if(followed.has(picked)||hidden(picked) || picked.mediaKeys || picked.closest?.('[data-age-gate],form:has(input[type="password"]),[id*="captcha" i]')) continue;
      const type=picked.localName;
      if(type==='img' && mode!=='inline' && (posters.has(clean(picked.currentSrc||picked.src)?.href)||picked.closest?.('picture,figure,[data-video-id]')?.querySelector?.('video')))continue;
      const hint=type!=='video'&&type!=='a'?movieHint(picked):null;
      const u=type==='a'?clean(picked.href):hint||[picked.getAttribute?.('data-original'),picked.getAttribute?.('data-lazy-src'),picked.getAttribute?.('data-src'),picked.currentSrc,picked.src,
        picked.getAttribute?.('data-video-src'),picked.querySelector?.('source')?.src].map(clean).find(Boolean);
      if(!u && type==='video') {
        const card=safeLink(urlOf(layout?.field(picked,'permalink'))||picked.closest?.('a[href]')?.href||picked.getAttribute?.('data-permalink'));
        if(card){
          add(card.href,picked.title,picked.poster,null,0,0,500,false,true,true);
          context(picked,card,'Labelled player → Post link');
        }
        continue;
      }
      if(!u) continue;
      const video=/\.(mp4|mov|m4v|m3u8)$/i.test(u.pathname);
      const photo=/\.(avif|gif|webp|jpe?g|png|heic)$/i.test(u.pathname);
      if(type==='a' && !video && !photo && (u.href===page.href || u.origin!==page.origin || /logout|delete|remove|signout|unsubscribe/i.test(u.pathname))) continue;
      add(u.href,picked.alt||picked.title,null,hint||type==='video'||video?'directVideo':type==='img'||photo?'image':null,
        picked.naturalWidth||picked.videoWidth,picked.naturalHeight||picked.videoHeight,500,false,true,true);
      context(picked,u,hint?'Taught video attribute':'Taught '+type);
      if(type==='img'&&!hint){
        if(layout?.role(picked)==='photo'){
          confirmedPhotos.add(u.href);
          if(links.has(u.href))links.get(u.href).evidencePath='Labelled photo';
        }
        else pendingVisual=true;
      }
    }
  function hidden(e) {return suppressed(e) || (e.getClientRects && !e.getClientRects().length);}
  // A blob: player can load a regular public HLS manifest. Only consider
  // media already requested by this document. Never replay fetches or keys.
  if(videos.some(v=>!followed.has(v) && !hidden(v) && !v.mediaKeys)){
    const resources=document.defaultView?.performance?.getEntriesByType?.('resource') || [];
    for(const entry of resources.slice(-240).reverse()){
      const u=clean(entry.name);
      if(!u || u.protocol!=='https:' || !['video','fetch','xmlhttprequest'].includes(entry.initiatorType)) continue;
      if(!/\.m3u8$/i.test(u.pathname) && !(entry.initiatorType==='video' && /\.(mp4|mov|m4v)$/i.test(u.pathname))) continue;
      if(/\/(ads?|preroll|vast)\//i.test(u.pathname)) continue;
      add(u.href,document.title,null,'directVideo',0,0,85,false,true);
    }
  }
  for (const v of videos) {
    if(v.mediaKeys || suppressed(v) || followed.has(v)) continue;
    const w=v.videoWidth, h=v.videoHeight, vertical=h>w && w>0;
    const direct=clean(v.currentSrc)||clean(v.src)||clean(v.getAttribute?.('data-src'))||clean(v.getAttribute?.('data-video-src'))||clean(v.querySelector?.('source')?.src);
    if (direct && !/\/videoplayback$|\.(?:m4s|ts|mpd|cmfv|cmfa)$/i.test(direct.pathname) && !direct.searchParams.has('range')) {
      add(direct.href,v.title,v.poster,'directVideo',w,h,vertical?110:92,vertical,true);
      context(v,direct,v.currentSrc?'video.currentSrc':'Video source');
    }
    else {
      const link=safeLink(v.closest('a[href]')?.href || v.getAttribute?.('data-permalink') ||
        v.closest('article,[data-video-id]')?.querySelector?.('a[rel="bookmark"],a[href*="/video/"],a[href*="/watch"]')?.href);
      if(link)add(link.href,v.title,v.poster,null,w,h,vertical?105:42);
    }
  }
  // A verified, same-card player supersedes its own poster link. A second
  // player makes the association ambiguous, so preserve both candidates.
  if(layout){
    const paired=new Map();
    for(const item of links.values()){
      if(item.kind==='directVideo' && item.postLink && item.taught)
        paired.set(item.postLink,paired.has(item.postLink)?null:item);
    }
    for(const [url,item] of paired){
      const cover=links.get(url);
      if(!item||!cover?.linkedVideo||cover.kind||!cover.previewURLs?.includes(item.thumbnail))continue;
      item.previewURLs=Array.from(new Set([...cover.previewURLs,...(item.previewURLs||[])])).slice(0,16);
      links.delete(url);
    }
  }
  const currentPost=shortsHost?postURL(page.href)?.href:page.href;
  if(!shortsHost && links.has(currentPost) && !links.get(currentPost).kind && !detail){
    const players=[...links.values()].filter(x=>x.kind==='directVideo' && !x.linkedVideo && !x.postLink &&
      ['Video source','video.currentSrc','Taught video'].includes(x.evidencePath));
    if(players.length===1){players[0].postLink=currentPost;links.delete(currentPost);}
  }
  for (const a of Array.from(document.querySelectorAll('a[href]')).slice(0,800)) {
    if(suppressed(a)||followed.has(a)) continue;
    const u=postURL(a.href);
    if (!u || links.get(u.href)?.linkedVideo) continue;
    const title=(a.getAttribute('aria-label') || a.textContent || a.title || '').trim();
    const path=u.pathname.replace(/\/+$/,'');
    const img=a.querySelector('img');
    const w=img?.naturalWidth || 0, h=img?.naturalHeight || 0;
    const portrait=h>w*1.12 && w>=100;
    const parts=path.split('/').filter(Boolean);
    const last=parts[parts.length-1] || '';
    const queryItem=queryPost(u);
    const isDirectory=!queryItem && (short.test(last) || (category.test(title) && !img && !a.querySelector('video')));
    if (isDirectory && u.origin===page.origin && u.href!==page.href && !u.search && parts.length<=3 && !/logout|delete|remove|signout|unsubscribe/i.test(path)) {
      directories.set(u.href,{url:u.href,name:title.slice(0,60)||last});
      continue;
    }
    const direct=/\.(mp4|mov|m4v|m3u8)$/i.test(path);
    const marked=short.test(path) && !isDirectory;
    const media=direct || marked || queryItem || /\/(watch|videos?|play|playlist|v|view|player)(\/|$)/i.test(path)
      || a.querySelector('video,[itemprop="duration"],[data-duration]') || /\b\d{1,2}:\d{2}\b/.test(title);
    // Ask the installed extractors about unfamiliar same-site poster cards.
    // No speculative clicks and no unbounded list of page links.
    if(!media&&!detail&&!isDirectory&&!shortsHost&&img&&safeLink(a.href)&&!observed.has(u.href)&&
       u.protocol==='https:'&&!u.port&&u.href.length<=1024&&matcherCards.size<24&&!links.has(u.href)&&
       !globalThis.__pricoveryExclude?.has(u.href)&&!globalThis.__pricoveryUnmatched?.has(u.href)&&!a.hasAttribute?.('download')&&
       !a.closest?.('nav,aside,form,header,footer,[role="dialog"],[class*="avatar" i],[class*="logo" i]')&&
       !suppressed(img)&&!['photo','avatar','ad'].includes(layout?.role?.(img))&&
       (Math.min(w,h)>=100||a.closest?.('article,[data-post-id]'))){
      matcherCards.set(u.href,{url:u.href,title:title.slice(0,250),thumbnail:clean(img.currentSrc||img.src)?.href||null,siteLabel});
    }
    if (!media || (!direct && !safeLink(a.href)) || isDirectory) continue;
    add(u.href,title || img?.alt,img?.currentSrc || img?.src,direct?'directVideo':null,0,0,
      marked?95:portrait?75:30,marked||portrait,queryItem);
    if(!direct && queryItem && links.has(u.href))links.get(u.href).linkedVideo=true;
  }
  for (const img of allPhotos) {
    if(hidden(img)||followed.has(img)||img.closest?.('nav,aside,header,footer,[role="banner"],[class*="avatar" i],[class*="logo" i]'))continue;
    const original=clean(img.closest?.('a[href]')?.href);
    const full=original && /\.(gif|jpe?g|png|avif|heic|webp)$/i.test(original.pathname);
    if(!full && original && links.has(original.href))continue;
    const w=img.naturalWidth||Number(img.getAttribute?.('width'))||img.clientWidth||0,
          h=img.naturalHeight||Number(img.getAttribute?.('height'))||img.clientHeight||0;
    const inContent=!!img.closest('figure,article,main,picture');
    const srcset=(img.getAttribute?.('data-srcset')||img.getAttribute?.('srcset')||'').split(',').pop()?.trim().split(/\s+/)[0];
    const lazy=img.getAttribute?.('data-original')||img.getAttribute?.('data-src')||img.getAttribute?.('data-lazy-src')||srcset;
    const src=clean(full?original.href:lazy||img.currentSrc||img.src);
    const hint=movieHint(img);
    if(hint){
      add(hint.href,img.alt,src?.href,'directVideo',w,h,125,h>w,true);
      context(img,hint,'Image with video attribute');
      continue;
    }
    if(!src||posters.has(src.href)||img.closest?.('figure,[data-video-id],picture')?.querySelector?.('video'))continue;
    if(!full && mode!=='inline' && img.closest?.('[data-poster],.video-poster,[data-preview],.video-thumbnail')){pendingVisual=true;continue}
    const enough=Math.min(w,h)>=120 && Math.max(w,h)>=300;
    if(!full&&!enough&&!(lazy && inContent && !(w>32&&h>32)))continue;
    const likely=Boolean(full || (inContent && (enough||lazy)) || (enough && Math.max(w,h)>=480));
    add(src.href,img.alt,null,'image',w,h,likely?55:5,h>w,likely);
    if(full)confirmedPhotos.add(src.href);
    context(img,src,full?'Full image link':lazy?'Lazy image':'Image');
    const tile=links.get(src.href);
    if(tile&&layout?.role?.(img)==='photo')tile.evidencePath='Labelled photo';
    if(tile&&!full&&!tile.postLink&&layout?.role?.(img)!=='photo'){
      const linked=cardLink(img);
      if(linked)tile.postLink=linked.href;
    }
  }
  for(const group of galleries.values()){
    const items=[...group].filter(item=>links.has(item.url)).slice(0,20);
    if(items.length<2)continue;
    const first=items[0];
    first.gallery=items.map(x=>({...x}));
    first.galleryID=first.url;
    for(const item of items.slice(1))links.delete(item.url);
  }
  const adaptive=globalThis.__pricoveryAdaptive;
  if(!detail&&!shortsHost&&adaptive?.page===page.href){
    const labels={player:'video.currentSrc',attribute:'Image with video attribute',metadata:'Page metadata',
      request:'Media request',link:'Direct media link',post:'Resolve post stream'};
    for(const choice of adaptive.choices){
      const u=clean(choice.url),post=choice.method==='post';
      if(!u||u.protocol!=='https:'||observed.has(u.href)||!labels[choice.method])continue;
      if(post&&!safeLink(u.href)&&u.href!==page.href)continue;
      if(choice.method==='request'&&links.size)continue;
      const score=(choice.playing?278:165)-choice.rank;
      let item=links.get(u.href);
      if(!item){
        add(u.href,'',null,post?null:'directVideo',0,0,score,false,true);
        item=links.get(u.href);
        if(item)item.evidencePath=labels[choice.method];
      }
      if(!item||item.kind==='image')continue;
      if(post&&!item.kind){item.linkedVideo=true;item.postLink=u.href}
      item.score=Math.max(item.score||0,score);
    }
  }
  const detected=globalThis.__pricoveryAutoPosts;
  if(!detail && detected?.page===page.href){
    for(const raw of detected.urls){
      const u=clean(raw);
      if(!u||u.origin!==page.origin)continue;
      if(!links.has(u.href))add(u.href,document.title,null,null,0,0,110,false,true);
      const item=links.get(u.href);
      if(item && !item.kind){
        item.linkedVideo=true;item.mediaEvidence=true;item.postLink=u.href;
        item.evidencePath='Resolve post stream';
      }
    }
  }
  for(const raw of taughtURLs){
    const u=clean(raw);
    if(!u || u.protocol!=='https:')continue;
    const resolve=lesson?.startsWith('resource:post:resolve:');
    const old=links.get(u.href);
    add(u.href,old?.title||document.title,old?.thumbnail||null,resolve?null:'directVideo',0,0,530,false,true,true);
    const item=links.get(u.href);
    if(item && resolve){
      item.kind=null;item.linkedVideo=true;item.taught=true;item.postLink=u.href;
      item.creator=old?.creator;item.caption=old?.caption;item.evidencePath='Resolve post stream';
    }else if(item)item.evidencePath='Taught video source';
  }
  // Resolve a post through yt-dlp. A player URL or rendition for that
  // same post wins if it was already found. Do not mix in channel artwork.
  const follow=globalThis.__pricoveryFollow;
  if(!detail&&follow?.page===page.href){
    const playable=new Set([...links.values()].filter(r=>r.kind==="directVideo").map(r=>r.postLink));
    for(const raw of follow.links){
      const u=clean(raw);
      if(!u||u.origin!==page.origin||playable.has(u.href)||globalThis.__pricoveryExclude?.has(u.href))continue;
      const isShort=shortsHost&&/^\/shorts\/[\w-]{11}$/.test(u.pathname);
      const old=links.get(u.href);
      if(!old)add(u.href,"",isShort?"https://i.ytimg.com/vi/"+u.pathname.split('/')[2]+"/hqdefault.jpg":null,null,0,0,370,isShort,true,true);
      const item=links.get(u.href);
      if(!item||item.kind)continue;
      item.mediaEvidence=true;item.linkedVideo=true;item.postLink=u.href;
      item.portraitHint=isShort||item.portraitHint;
      item.evidencePath=isShort?"Shorts post ID":"Matching post link";
      if(isShort){
        const id=u.pathname.split('/')[2];
        item.thumbnail="https://i.ytimg.com/vi/"+id+"/hqdefault.jpg";
        item.score=Math.max(item.score||0,page.pathname.replace(/\/$/,'')===u.pathname?470:370);
      }
    }
  }
  const explicitMovie=item=>item.kind==='directVideo' &&
    (item.evidencePath==='Taught video attribute'||item.evidencePath==='Image with video attribute') &&
    !/(?:^|[\/_.-])(?:previews?|hover|thumbs?|teaser|trailer)(?:[\/_.-]|$)/i.test(clean(item.url)?.pathname||'');
  const shortsOnly=!detail&&follow?.page===page.href&&follow.shortsOnly;
  const items=[...links.values()].filter(item=>!shortsOnly||/^\/shorts\/[\w-]{11}\/?$/.test(clean(item.postLink||item.url)?.pathname||'')).filter(item=>!preferLinks||item.linkedVideo||item.kind==="image"||explicitSources?.has(item.url)||explicitMovie(item)||item.evidencePath==='Labelled full video'||(!item.kind&&safeLink(item.url))).sort((a,b)=>b.score-a.score).slice(0,40);
  // Only an explicit link to an original image is definitive. A bare JPG, GIF or WebP may still turn into video.
  const videoFeed=/\/(?:shorts|reels?|clips?|spotlight)(?:\/[^/]+)?\/?$/i.test(page.pathname) ||
      /\/videos?\/?$/i.test(page.pathname) && /[?&](?:id|vid|v|video_?id)=/i.test(page.search);
  if(videoFeed && !detail){
    for(let i=items.length-1;i>=0;i--){
      const row=items[i];
      if(shortsHost && row.kind==='image' && !row.gallery && !confirmedPhotos.has(row.url) &&
         videos.length && !detail){
        // A Shorts player can share a wrapper with large author artwork.
        // Old generic image lessons cannot turn that wrapper into a photo post.
        items.splice(i,1);continue;
      }
      if(row.kind==='image' && !row.taught && !confirmedPhotos.has(row.url) && !row.gallery && !row.postLink)items.splice(i,1);
    }
  }
  const ambiguous=item=>item.kind==="image"&&!confirmedPhotos.has(item.url);
  const needsVisualCheck=pendingVisual||items.some(x=>ambiguous(x)||x.gallery?.some(ambiguous));
  if(liveNodes){
    const visible=[];
    for(const row of items){
      const node=liveNodes.get(row.url);
      if(!node?.isConnected||suppressed(node))continue;
      const box=node.getBoundingClientRect?.();if(!box)continue;
      const w=Math.min(box.right,innerWidth)-Math.max(0,box.left),h=Math.min(box.bottom,innerHeight)-Math.max(0,box.top);
      if(w<32||h<24)continue;
      visible.push({row,node,area:w*h,distance:Math.abs((box.top+box.bottom)/2-innerHeight/2)});
    }
    visible.sort((a,b)=>a.distance-b.distance||b.area-a.area);
    const hit=visible[0];
    if(!hit)return JSON.stringify({status:'No extracted media in view'});
    const {row,node}=hit,detail=mediaText(node);
    const field=(id)=>layout?.field?.(node,id);
    const thumbnail=!!row.thumbnail||!!row.previewURLs?.length;
    const verifiedCover=!!row.thumbnail&&row.previewURLs?.includes(row.thumbnail);
    const conflicting=['title','caption','binding','thumbnail','permalink'].filter(k=>layout?.ambiguous?.(node,k));
    const pair=conflicting.length?'Ambiguous labels: '+conflicting.join(', '):row.kind==='directVideo'&&verifiedCover?'Paired to observed video':row.cardEvidence?.role==='thumbnail'&&row.cardEvidence?.stream?'Video match found':
      row.kind==='image'&&(layout?.role?.(node)==='thumbnail'||row.cardEvidence?.role==='thumbnail')?'Unpaired or ambiguous thumbnail':
      row.linkedVideo?'Post link, video not yet verified':row.kind==='image'?'Photo candidate':'Video, no verified thumbnail';
    // Presentation only; no DOM edits, scrolling, clicks, requests or saved rules.
    for(const [el,color] of [[node,'#34c759'],[field('title'),'#0a84ff'],[field('caption'),'#bf5af2'],[field('thumbnail'),'#ff9f0a']]){
      if(el?.isConnected)el.animate?.([{outline:'3px solid '+color,outlineOffset:'-3px'},{outline:'3px solid '+color,outlineOffset:'-3px'}],{duration:2200});
    }
    return JSON.stringify({status:pair,title:conflicting.includes('title')?'':(detail.title||row.title||''),description:conflicting.includes('caption')?null:(detail.caption||row.caption||null),
      video:row.kind==='directVideo',thumbnail, evidence:row.evidencePath||'Extracted media',
      titleLabel:!!field('title'),descriptionLabel:!!field('caption'),candidate:row,
      rawRole:layout?.role?.(node)||node.localName,
      rawVideo:node.localName==='video'||!!mediaCard(node)?.querySelector?.('video'),
      rawThumbnail:!!field('thumbnail')||layout?.role?.(node)==='thumbnail',
      matchedRoles:['title','caption','binding','thumbnail','permalink','creator','tag'].filter(k=>!!field(k))});
  }
  return JSON.stringify({matcherCards:Array.from(matcherCards.values()),needsVisualCheck,pendingVisual,matched:taughtNodes.size+taughtURLs.length,adCount:adNodes.size,duplicates:repeated.size,items,directories:[...directories.values()].slice(0,4)});
})()
"""#
    static func settleVisual(_ web: WKWebView, initial: Result?, page: URL, profile: UUID,
                             detail: Bool = false, lesson: URL? = nil, pairedReplay: Bool = false, onGate: () -> Void) async -> Result? {
        guard web.url == page, !Task.isCancelled else { return nil }
        guard let start = initial, start.recheck else { return initial }
        var result = start
        let delays: [UInt64] = start.pendingVisual == true ? [300,650,950] : [350,550]
        for delay in delays {
            do { try await Task.sleep(nanoseconds:delay * 1_000_000) } catch { return nil }
            guard web.url == page, !Task.isCancelled else { return nil }
            let status = await SitePrivacy.apply(web, url:page, profile:profile, detail:detail, lesson:lesson,pairedReplay:pairedReplay)
            guard web.url == page, !Task.isCancelled else { return nil }
            if status == 2 || status == 3 { onGate(); return nil }
            if status == 1 { continue }
            if let next = await read(web), !next.items.isEmpty {
                result = next
                if !next.recheck { break }
            }
        }
        return result
    }
    static func read(_ web: WKWebView) async -> Result? {
        do {
            guard let json = await SitePrivacy.run(web, script, as: String.self), !Task.isCancelled else { return nil }
            var parsed = try JSONDecoder().decode(Result.self, from: Data(json.utf8))
            if let cards = parsed.matcherCards, !cards.isEmpty, let page = web.url, page.scheme == "https" {
                let matches = await PythonFlowRunner.pricoveryRecognize(page:page.absoluteString,links:cards.map(\.url))
                guard !Task.isCancelled, page == web.url else { return nil }
                for index in matches where cards.indices.contains(index) {
                    var item = cards[index]
                    guard let target = URL(string:item.url), sameListing(page,target,detail:false),
                          !parsed.items.contains(where:{ $0.url == item.url }) else { continue }
                    // Upgrade only the matching tile. Preserve real photo sets.
                    parsed.items.removeAll { $0.isImage && $0.gallery == nil && $0.url == item.thumbnail && $0.postLink == item.url }
                    item.linkedVideo = true
                    item.mediaEvidence = true
                    item.postLink = item.url
                    item.previewURLs = item.thumbnail.map { [$0] }
                    item.evidencePath = "yt-dlp matched post"
                    parsed.items.append(item)
                }
                let misses = cards.indices.filter { !matches.contains($0) }.map { cards[$0].url }
                if !misses.isEmpty {
                    _ = await SitePrivacy.run(web, """
                    const missed=(globalThis.__pricoveryUnmatched??=new Set());
                    for(const href of urls)missed.add(href);
                    while(missed.size>256)missed.delete(missed.values().next().value);
                    return true;
                    """,arguments:["urls":misses],as:Bool.self)
                }
                Diagnostics.note("scan.extractor.matches",matches.count)
            }
            Diagnostics.note("scan.dom", parsed.items.count)
            return parsed
        } catch { Diagnostics.note("scan.error", (error as NSError).code); return nil }
    }
    // Anonymous navigation only. Never use this comparison as a cookie or rule key.
    static func sameSite(_ a: String, _ b: String) -> Bool {
        guard !a.isEmpty, !b.isEmpty else { return false }
        if a == b { return true }
        func base(_ host: String) -> String? {
            var labels = host.lowercased().split(separator: ".", omittingEmptySubsequences: false)
            if let prefix = labels.first, ["www", "m", "mobile"].contains(String(prefix)) {
                labels.removeFirst()
            }
            guard labels.count >= 2, !labels.contains(where: { $0.isEmpty }),
                  let last = labels.last, last.contains(where: { $0.isLetter }) else { return nil }
            return labels.joined(separator: ".")
        }
        guard let left = base(a), let right = base(b) else { return false }
        return left == right
    }
    private var useSession = false
    private func permits(_ host: String) -> Bool {
        host == allowedHost || (!useSession && Self.sameSite(host, allowedHost))
    }
    private var allowedHost = ""
    private var finished = false
    private var failed = false
    private var documentID = UUID()
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        documentID = UUID()
    }
    static func sameListing(_ page: URL, _ current: URL?, detail: Bool) -> Bool {
        guard let current, current.scheme == "https", page.scheme == "https",
              current.user == nil, current.password == nil, current.port == nil,
              page.host?.lowercased() == current.host?.lowercased() else { return false }
        return !detail || current == page
    }
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, url.scheme == "https",
              action.targetFrame?.isMainFrame == true,
              let host = url.host?.lowercased(), permits(host),
              url.user == nil, url.password == nil, url.port == nil,
              action.request.httpMethod == "GET" else {
            if action.targetFrame?.isMainFrame == true { Diagnostics.note("scan.navigation.denied") }
            decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { finished = true }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { failed = true }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { failed = true }
    // Scroll the list that actually owns the media. A virtualized reel may
    // replace a node without changing either document height or location.
    // Only structural choices are shared. Each scan reads links from the
    // current document. No URL, playback token or literal tap is replayed.
    static let continuationScript = #"""
const page=new URL(location.href==="about:blank"?document.baseURI:location.href);
if(page.origin!==origin||page.protocol!=="https:"||page.username||page.password||page.port)return "";
const yt=h=>/^(?:www\.|m\.)?youtube\.com$/i.test(h);
const shorts=yt(page.hostname)&&/^\/shorts(?:\/|$)/.test(page.pathname);
const root=document.scrollingElement||document.documentElement;
const layout=globalThis.__pricoveryFields?.();
const blocked='[data-ad],[data-ad-unit],[data-ad-slot],[data-sponsored],[class*="advert" i],[aria-label="Sponsored" i],[data-pricovery-hidden],form,dialog,[role="dialog"],[aria-modal="true"],[inert],[hidden]';
const skip=n=>!!(n?.closest?.(blocked)||layout?.excluded?.(n)||['ad','avatar','preview'].includes(layout?.role?.(n)));
const out={x:0,y:0,next:false,moved:false,links:[]};
const done=()=>JSON.stringify(out);
if(document.querySelector('dialog[open],[role="dialog"],[aria-modal="true"],[data-age-gate],iframe[src*="captcha" i],input[autocomplete="bday"],input[type="password"]'))return done();
if(action==="read"){
  const urls=new Set();
  const validID=id=>typeof id==="string"&&/^[\w-]{11}$/.test(id);
  const addShort=id=>{
    if(!validID(id)||urls.size>=120)return;
    const url=origin+"/shorts/"+id;
    if(!globalThis.__pricoveryExclude?.has(url))urls.add(url);
  };
  if(shorts)addShort(page.pathname.match(/^\/shorts\/([\w-]{11})\/?$/)?.[1]);
  const youtube=yt(page.hostname)&&(shorts||route==='shorts/*'||/\/shorts\/?$/.test(page.pathname));
  const imageCard=n=>n.querySelector?.("img,video,picture,[data-poster],[data-duration]")||
    n.closest?.("article,[data-post-id],[data-video-id]")||n.getAttribute?.("rel")==="next";
  for(const a of Array.from(document.querySelectorAll('a[href],[data-href],[data-permalink],[data-video-url]')).slice(0,800)){
    if(urls.size>=120)break;
    if(skip(a)||a.hasAttribute?.("download")||a.getAttribute?.("aria-disabled")==="true")continue;
    const raw=a.href||a.getAttribute?.("data-href")||a.getAttribute?.("data-permalink")||a.getAttribute?.("data-video-url");
    if(!raw||raw.length>2048)continue;
    let u;try{u=new URL(raw,page)}catch{continue}
    if(u.username||u.password||u.protocol!=="https:"||u.port)continue;
    if(youtube){
      if(yt(u.hostname))addShort(u.pathname.match(/^\/shorts\/([\w-]{11})\/?$/)?.[1]);
      continue;
    }
    if(!route||u.origin!==origin||!imageCard(a)||u.hash)continue;
    const parts=u.pathname.split("/").filter(Boolean),shape=route.split("/");
    if(!shape.length||parts.length!==shape.length||!shape.every((s,i)=>s==="*"?/^[\w@.-]{1,140}$/.test(parts[i]):s===parts[i].toLowerCase()))continue;
    if(/(?:logout|signin|signout|login|auth|delete|remove|buy|report|subscribe|account|checkout|action|captcha|payment|download|redirect|register|token|password)|\.(?:mp4|m3u8|jpg|gif|webp|png)$/i.test(u.pathname))continue;
    const key=[...u.searchParams.keys()].find(k=>k.toLowerCase()===idKey);
    if(idKey&&(!key||!/^[\w.-]{1,140}$/.test(u.searchParams.get(key))))continue;
    if([...u.searchParams.keys()].some(k=>k!==key&&!/^(?:utm_\w+|fbclid|gclid|ref|feature|si)$/i.test(k)))continue;
    const safe=new URL(u.origin+u.pathname);
    if(key)safe.searchParams.set(key,u.searchParams.get(key));
    if(safe.href!==page.href&&!globalThis.__pricoveryExclude?.has(safe.href))urls.add(safe.href);
  }
  if(youtube){
    const cards='ytm-reel-item-renderer,ytd-reel-video-renderer,ytm-shorts-lockup-view-model,ytd-shorts-lockup-view-model,[is-shorts]';
    for(const n of Array.from(document.querySelectorAll(cards)).slice(0,160)){
      if(skip(n))continue;
      const rendererID=n.getAttribute?.("data-video-id")||n.getAttribute?.("video-id");
      if(validID(rendererID)){addShort(rendererID);continue}
      const art=n.querySelector?.("img,video[poster]");
      try{
        const u=new URL(art?.poster||art?.currentSrc||art?.src||"");
        if(u.protocol==="https:"&&/^i\d*\.ytimg\.com$/i.test(u.hostname))addShort(u.pathname.match(/^\/vi(?:_webp)?\/([\w-]{11})\//)?.[1]);
      }catch{}
    }
    // Read only already-published page data. Never evaluate page scripts.
    const cache=globalThis.__pricoveryShortData??=new WeakMap();
    let budget=3300000;
    for(const node of Array.from(document.querySelectorAll('script:not([src])')).slice(0,100)){
      const cached=cache.get(node);
      if(cached&&cached.first===node.firstChild&&cached.size===node.firstChild?.length){cached.ids.forEach(addShort);continue;}
      const text=node.textContent||"";
      if(!text||text.length>budget)continue;
      const prefix=/^\s*(?:(?:var|let|const)\s+)?(?:window(?:\[['"]ytInitialData['"]\]|\.ytInitialData)|ytInitialData)\s*=\s*/.exec(text);
      if(!prefix)continue;
      budget-=text.length;
      let tree;
      try{tree=JSON.parse(text.slice(prefix[0].length).trim().replace(/;$/,''))}catch{continue}
      const stack=[tree],ids=new Set();
      for(let scanned=0;stack.length&&scanned<22000&&ids.size<100;scanned++){
        const obj=stack.pop();
        if(!obj||typeof obj!=="object")continue;
        const id=obj.reelWatchEndpoint?.videoId||obj.reelItemRenderer?.videoId||obj.shortsLockupViewModel?.onTap?.innertubeCommand?.reelWatchEndpoint?.videoId;
        if(validID(id))ids.add(id);
        const items=Object.entries(obj);
        for(let i=items.length-1;i>=0&&stack.length<6000;i--){
          const [k,v]=items[i];
          if(v&&typeof v==="object"&&!/^(?:adSlot|adRenderer|adPlacement|playerAd|promoted|sponsored|displayAd|tracking|logging|responseContext|serviceTracking)/i.test(k))stack.push(v);
        }
      }
      if(node.firstChild)cache.set(node,{first:node.firstChild,size:node.firstChild.length,ids});
      ids.forEach(addShort);
    }
  }
  out.links=Array.from(urls);
  globalThis.__pricoveryFollow={page:page.href,links:out.links,shortsOnly:youtube&&route==="shorts/*"};
  return done();
}
let horizontal=null,vertical=null;
const active=Array.from(document.querySelectorAll("video,[role=feed],main,article")).slice(0,36);
for(const media of active){
  if(skip(media))continue;
  const r=media.getBoundingClientRect?.();
  if(r&&(r.bottom<=0||r.right<=0||r.top>=innerHeight||r.left>=innerWidth))continue;
  for(let n=media.parentElement;n;n=n.parentElement){
    if(n.closest?.('[data-carousel],[aria-roledescription="carousel"],.carousel-inner,[role="slider"],[data-gallery]')||skip(n))continue;
    const css=getComputedStyle(n);
    if(!horizontal&&n.clientWidth>=innerWidth*.5&&n.scrollWidth>n.clientWidth+4&&/auto|scroll|overlay/.test(css.overflowX))horizontal=n;
    if(!vertical&&n.clientHeight>160&&n.scrollHeight>n.clientHeight+4&&/auto|scroll|overlay/.test(css.overflowY))vertical=n;
  }
}
out.x=Math.round(horizontal?.scrollLeft||0);out.y=Math.round((vertical||root)?.scrollTop||0);
const valid=[];let count=0;
for(const b of Array.from(document.querySelectorAll('button[aria-label],button[title],[role="button"][aria-label]')).slice(0,180)){
  if(skip(b)||b.form||b.disabled||!b.isConnected||b.closest?.('a,[contenteditable="true"]')||
    b.getAttribute('aria-disabled')==='true'||b.getAttribute('href')||b.getAttribute('formaction'))continue;
  const labels=[b.getAttribute("aria-label"),b.getAttribute("title"),b.innerText].filter(v=>v?.trim());
  if(!labels.length||!labels.every(v=>/^(?:next (?:short|video|reel|clip|post)|nächstes video|nächster clip|下一(?:部影片|條片|段影片|个视频|個影片)|次の動画|siguiente vídeo|vidéo suivante)(?:\s*\([^)]{1,15}\))?$/i.test(v.trim())))continue;
  const holder=b.closest?.('[data-player],[role="feed"],[class*="player" i],main,article,figure');
  if(!holder?.querySelector?.("video,source,[poster]")&&!(shorts&&document.querySelector("video,ytm-reel-item-renderer,ytd-reel-video-renderer")))continue;
  const r=b.getBoundingClientRect(),css=getComputedStyle(b);
  if(r.width<20||r.height<20||css.display==='none'||css.visibility==='hidden'||css.opacity==='0')continue;
  const top=document.elementFromPoint((r.left+r.right)/2,(r.top+r.bottom)/2);
  count++;if(top===b||b.contains?.(top))valid.push(b);
}
out.next=count===1&&valid.length===1;
if(action==="restore"){
  const scroller=vertical||root;
  const beforeX=horizontal?.scrollLeft||0,beforeY=scroller?.scrollTop||0;
  if(horizontal&&Number.isFinite(restoreX))horizontal.scrollLeft=restoreX;
  if(scroller&&Number.isFinite(restoreY))scroller.scrollTop=restoreY;
  out.moved=(horizontal?.scrollLeft||0)!==beforeX||(scroller?.scrollTop||0)!==beforeY;
  if(out.moved)globalThis.__pricoveryMotion={done:true};
}
if(action==="move"){
  if(direction==="next"&&out.next){valid[0].click();out.moved=true}
  else if(horizontal&&["right","left"].includes(direction)){
    const before=horizontal.scrollLeft;
    horizontal.scrollBy({left:(direction==="left"?-1:1)*Math.floor(horizontal.clientWidth*.9),behavior:'instant'});
    out.moved=horizontal.scrollLeft!==before;
  }
  if(out.moved)globalThis.__pricoveryMotion={done:true};
}
return done();
"""#
    static func position(_ web: WKWebView, action: String, plan: FeedContinuation = FeedContinuation(),
                         checkpoint: Checkpoint? = nil) async -> FeedPosition? {
        guard let address = web.url, address.scheme == "https", address.port == nil,
              let host = address.host?.lowercased(), !Task.isCancelled, plan.safe else { return nil }
        let args: [String:Any] = ["origin":"https://" + host,"action":action,"direction":plan.direction.rawValue,
                                  "route":plan.route,"idKey":plan.idKey,
                                  "restoreX":checkpoint?.x ?? 0,"restoreY":checkpoint?.y ?? 0]
        guard let raw = await SitePrivacy.run(web,continuationScript,arguments:args,as:String.self),
              !Task.isCancelled, sameListing(address,web.url,detail:false) else { return nil }
        return try? JSONDecoder().decode(FeedPosition.self,from:Data(raw.utf8))
    }
    static func advance(_ web: WKWebView, plan: FeedContinuation) async -> Bool {
        await advanceAction(web,plan:plan) != nil
    }
    private static func advanceAction(_ web: WKWebView, plan: FeedContinuation) async -> FeedEvent? {
        guard let page = web.url, !web.isLoading, !Task.isCancelled else { return nil }
        let status = await SitePrivacy.checkPrompts(web,page:page,enabled:false,scanning:false)
        guard (status == 0 || status == 4), page == web.url, !Task.isCancelled else { return nil }
        let direction = plan.direction
        if direction == .next || direction == .left || direction == .right {
            guard await position(web,action:"move",plan:plan)?.moved == true else { return nil }
            return direction == .next ? .nextControl : .horizontalMove
        }
        let script = "return " + advanceScript.trimmingCharacters(in:.whitespacesAndNewlines)
        if await SitePrivacy.run(web,script,arguments:["reverseStep":direction == .up],as:Bool.self) == true { return .scroll }
        // Only a unique, visible Next video control may be used. No generic
        // Next, arrow, sign-in or form submissions.
        guard direction == .auto || direction == .down else { return nil }
        var button = plan
        button.direction = .next
        return await position(web,action:"move",plan:button)?.moved == true ? .nextControl : nil
    }
    static let advanceScript = #"""
(() => {
  const page=document.scrollingElement||document.documentElement;
  const roots=new Set(), candidates=[];
  const backward=typeof reverseStep==='boolean'&&reverseStep;
  // Only an explicitly labelled related row can move horizontally. Never swipe a gallery.
  const layout=globalThis.__pricoveryFields?.();
  if(layout)for(const rail of layout.rails.slice(0,6)){
    if(!rail.clientWidth||rail.scrollWidth<=rail.clientWidth+1||layout.excluded(rail)||
       rail.closest?.('form,dialog,[aria-modal="true"],[data-pricovery-hidden],[data-sponsored]'))continue;
    const spent=globalThis.__pricoveryRailMoves??=new WeakMap();
    if(!backward && (spent.get(rail)||0)>=3)continue;
    const was=rail.scrollLeft;
    const rtl=typeof getComputedStyle==='function' && getComputedStyle(rail).direction==='rtl';
    rail.scrollBy({left:(backward?-1:1)*(rtl?-1:1)*Math.floor(rail.clientWidth*.85),behavior:'instant'});
    if(was!==rail.scrollLeft){spent.set(rail,Math.max(0,(spent.get(rail)||0)+(backward?-1:1)));return true;}
  }
  const point=document.elementFromPoint(innerWidth/2,innerHeight/2);
  const skip='[data-ad-slot],[data-ad-unit],[data-sponsored="true"],[aria-label="Sponsored" i],[aria-label="Advertisement" i],.ad-container,.ad-slot,.sponsored,ins.adsbygoogle,[data-pricovery-hidden],dialog,[aria-modal="true"]';
  const selector=globalThis.__pricoveryMedia;
  if(selector && !selector.startsWith("resource:"))try{candidates.push(...Array.from(document.querySelectorAll(selector)).slice(-8));}catch{}
  candidates.push(...Array.from(document.querySelectorAll('video,[role="feed"],article,main')).slice(-24));
  if(point)candidates.push(point);
  for (const child of candidates){
    for(let n=child;n && n!==page;n=n.parentElement) {
      if(n.closest?.(skip))continue;
      if(typeof n.scrollBy!=='function' || roots.has(n) || !n.clientHeight || n.clientHeight<Math.min(180,innerHeight*.35) ||
          n.scrollHeight<=n.clientHeight+1) continue;
      if(/auto|scroll|overlay/.test(getComputedStyle(n).overflowY)) roots.add(n);
    }
  }
  roots.add(page);
  for(const n of roots) {
    if(!n || (backward?n.scrollTop<2:n.scrollHeight-n.clientHeight-n.scrollTop<2))continue;
    const was=n.scrollTop;
    const snap=getComputedStyle(n).scrollSnapType||'none';
    const step=(backward?-1:1)*Math.max(1,Math.floor(n.clientHeight*(snap==='none'?.87:1)));
    const target=n===page?document:n;
    const signal={done:false};
    globalThis.__pricoveryMotion=signal;
    target.addEventListener?.('scroll',()=>{signal.done=true;},{once:true,passive:true});
    n.scrollBy({top:step,left:0,behavior:'instant'});
    if(n.scrollTop!==was) return true;
  }
  return false;
})()
"""#
    // A scroll request is not proof of movement. WebKit scroll-snap/virtual
    // feeds can update asynchronously. Keep the actual target and offset only
    // in the current document, then wait for and verify its movement.
    static let taughtScrollScript = #"""
const page=document.scrollingElement||document.documentElement;
const skip='form,dialog,[aria-modal="true"],[data-pricovery-hidden],[data-ad-slot],[data-sponsored="true"],[aria-label="Sponsored" i],[aria-label="Advertisement" i]';
const nodes=[], seen=new Set();
const backward=direction==='up';
const media=[...document.querySelectorAll('video,[role="feed"],article,[data-post-id],[data-video-id],main')].slice(0,120);
const rootPoint=document.elementFromPoint(innerWidth/2,innerHeight/2);
if(rootPoint)media.unshift(rootPoint);
for(const el of media){
 if(el.closest?.(skip))continue;
 for(let n=el;n&&n!==page;n=n.parentElement){
  if(seen.has(n)||n.closest?.(skip)||typeof n.scrollBy!=='function')continue;
  seen.add(n);
  const r=n.getBoundingClientRect?.(), css=getComputedStyle(n);
  if(!r||r.width<innerWidth*.45||r.height<Math.min(150,innerHeight*.28)||r.bottom<=0||r.top>=innerHeight||
     !/auto|scroll|overlay/.test(css.overflowY)||n.scrollHeight<=n.clientHeight+1)continue;
  if(!n.querySelector?.('video,article,[data-post-id],[data-video-id],a[href]')&&!n.matches?.('main,[role="feed"]'))continue;
  nodes.push(n);
 }
}
if(page&&!page.closest?.(skip))nodes.push(page);
for(const n of nodes){
 if(typeof n.scrollBy!=='function')continue;
 const before=n.scrollTop, end=Math.max(0,n.scrollHeight-n.clientHeight);
 if(backward?before<=1:end-before<=1)continue;
 const snap=getComputedStyle(n).scrollSnapType||'none';
 const magnitude=Math.max(1,Math.floor(n.clientHeight*(snap==='none'?.72:1)));
 const top=(backward?-1:1)*magnitude;
 const signal={done:false,node:n,before:before,end:end};
 globalThis.__pricoveryMotion=signal;
 (n===page?document:n).addEventListener?.('scroll',()=>{signal.done=true},{once:true,passive:true});
 n.scrollBy({top,left:0,behavior:'instant'});
 // Request accepted; Swift confirms offset/event after settlement.
 return true;
}
return false;
"""#
    private func advanceTaught(_ web: WKWebView, plan: FeedContinuation) async -> FeedEvent? {
        guard let page = web.url, !web.isLoading, !Task.isCancelled else { return nil }
        let status = await SitePrivacy.checkPrompts(web,page:page,enabled:false,scanning:false)
        guard (status == 0 || status == 4), page == web.url, !Task.isCancelled else { return nil }
        if plan.direction == .left || plan.direction == .right || plan.direction == .next {
            if await Self.position(web,action:"move",plan:plan)?.moved == true { return plan.direction == .next ? .nextControl : .horizontalMove }
            // Do not guess other controls for an explicit Next or horizontal lesson.
            return nil
        }
        if await SitePrivacy.run(web,Self.taughtScrollScript,arguments:["direction":plan.direction.rawValue],as:Bool.self) == true {
            await settle(web)
            guard let current = web.url, Self.sameListing(page,current,detail:false), !Task.isCancelled else { return nil }
            if current != page { return .scroll }
            let moved = await SitePrivacy.run(web,"(()=>{const m=globalThis.__pricoveryMotion;return !!m && (m.done===true || Math.abs(m.node.scrollTop-m.before)>1)})()",as:Bool.self) == true
            if moved { return .scroll }
            // A requested scroll may still be loading; do not activate a
            // second action in this same pass. The caller waits and rereads.
            return nil
        }
        if plan.direction == .auto || plan.direction == .down {
            var next = plan; next.direction = .next
            if await Self.position(web,action:"move",plan:next)?.moved == true { return .nextControl }
        }
        return nil
    }
    static let nextPageScript = #"""
(() => {
  const page=new URL(location.href);
  if(page.protocol!=='https:')return '';
  page.hash='';
  for(const a of document.querySelectorAll('link[rel~="next"][href],a[rel~="next"][href],nav[aria-label*="pagination" i] a[aria-label="Next page" i][href]')){
    if(a.hasAttribute?.('download')||a.getAttribute?.('aria-disabled')==='true'||
       a.closest?.('form,dialog,[data-ad-slot],[data-sponsored],[data-pricovery-hidden],[role="dialog"]'))continue;
    let u; try{u=new URL(a.href,page);}catch{continue;}
    u.hash='';
    if(u.origin!==page.origin||u.username||u.password||u.href===page.href||u.href.length>2048)continue;
    const path=u.pathname.toLowerCase();
    if(/(?:logout|register|unsubscribe|delete|remove|redirect|signout|login|account|checkout|action|captcha|payment|download|auth|token)/i.test(path))continue;
    if([...u.searchParams.keys()].some(k=>/token|action|password|log.?out|remove|delete|redirect|session|signature|secret|auth|key/i.test(k)))continue;
    const sameList=u.pathname===page.pathname;
    const paged=/\/(?:page|p)\/\d+\/?$|\/page[-_]\d+\/?$/i.test(path);
    if(!sameList&&!paged)continue;
    if(sameList&&![...u.searchParams.keys()].some(k=>/^(?:p|page|offset|cursor|after|next|start|page_token)$/i.test(k)&&u.searchParams.get(k)!==page.searchParams.get(k)))continue;
    return u.href;
  }
  return '';
})()
"""#
    var observe: ((FeedEvent,Int) -> Void)?
    var onDirect: (([PricoveryClip]) -> Void)?
    // Used only by new taught-source initial arrivals; legacy scanners still return a batch.
    var onFresh: (([PricoveryClip]) -> Void)?
    // An ambiguous photo elsewhere in the DOM should not delay a complete video.
    private func offerDirect(_ result: Result) {
        guard result.recheck, let onDirect else { return }
        let direct = result.items.filter { clip in
            clip.kind == "directVideo" && clip.mediaEvidence == true && clip.gallery == nil
                && clip.linkedVideo != true && !demonstrated(clip) && !suppressedPoster(clip) && !known.contains(clip.id) && !knownPosts.contains(clip.stableKey)
                && ["video.currentSrc","Video source","Image with video attribute","Taught video attribute","Taught video","Labelled full video"].contains(clip.evidencePath ?? "")
        }
        guard !direct.isEmpty else { return }
        Diagnostics.note("scan.direct.early",direct.count)
        onDirect(direct)
    }
    private var lesson: URL?
    private var visited = Set<URL>()
    private func record(_ result: Result) {
        if let matched = result.matched { observe?(.selectorMatches,matched) }
        if !result.items.isEmpty { observe?(.observedMedia,result.items.count) }
        if !demonstrationKeys.isEmpty {
            let shown = result.items.filter { demonstrated($0) }
            for item in shown {
                crossedDemonstration.formUnion(PricoveryTeachingIdentity.keys(item).intersection(demonstrationKeys))
            }
            if !shown.isEmpty { observe?(.demonstrationSkipped,shown.count) }
        }
        if let ads = result.adCount, ads > 0 { observe?(.adMarks,ads) }
        if let seen = result.duplicates, seen > 0 { observe?(.seenBefore,seen) }
    }
    // Called after the browser has dismissed and only with session consent.
    func takeOver(_ web: WKWebView, page: URL, profile: UUID) -> Bool {
        guard let host = page.host?.lowercased(), page.scheme == "https",
              let current = web.url, PricoveryProfilePolicy.feedEntry(start:page,current:current) == page,
              web.superview == nil, !web.isLoading,
              SitePrivacy.key(page,profile) != nil else { return false }
        useSession = true
        allowedHost = host
        retainedPage = web
        listingProfile = profile
        web.navigationDelegate = self
        setDormant(web,true)
        visited = [page]
        lesson = page
        return true
    }
    private func advancePage(_ web: WKWebView, current: URL) async -> Bool {
        let next = await SitePrivacy.run(web,Self.nextPageScript,as:String.self)
        var destination: URL?
        if let next, !next.isEmpty, let target = URL(string:next), !visited.contains(target) {
            destination = target
        }
        // Only follow real post links already admitted by the same-origin
        // media scanner. Never increment IDs or reconstruct a signed URL.
        while destination == nil && !related.isEmpty {
            let post = related.removeFirst()
            if !visited.contains(post), post != current { destination = post }
        }
        if destination == nil, !triedShelf, let lesson, FeedContinuation.shortsRoot(lesson) {
            triedShelf = true
            destination = URL(string:"/",relativeTo:lesson)?.absoluteURL
        }
        guard let target = destination, target.scheme == "https",
              target.host?.lowercased() == current.host?.lowercased(),
              target.user == nil, target.password == nil, target.port == nil,
              web.url == current, retainedPage === web, !Task.isCancelled,
              visited.insert(target).inserted else { return false }
        finished = false
        failed = false
        web.load(URLRequest(url:target,timeoutInterval:8))
        for _ in 0..<45 {
            do { try await Task.sleep(nanoseconds:200_000_000) } catch { return false }
            if finished || failed { break }
        }
        guard !Task.isCancelled, retainedPage === web, finished && !failed,
              let landed = web.url, landed.host?.lowercased() == current.host?.lowercased() else {
            observe?(.navigationFailed,1)
            close()
            return false
        }
        visited.insert(landed)
        if visited.count > 512 { visited = [current,target,landed] }
        observe?(.nextPage,1)
        return true
    }

    struct Checkpoint {
        let page: URL
        let x,y: Int
        let moves: [FeedDirection]
    }
    private(set) var checkpoint: Checkpoint?
    var passive = false
    private var learnedMoves: [FeedDirection] = []
    private var retainedPage: WKWebView?
    private var dormant = false

    func owns(_ web: WKWebView) -> Bool { retainedPage === web }
    private func setDormant(_ web: WKWebView, _ value: Bool) {
        let suspend = passive || value
        guard retainedPage === web, dormant != suspend else { return }
        dormant = suspend
        web.setAllMediaPlaybackSuspended(suspend,completionHandler:nil)
    }

    private var known = Set<String>()
    private var knownPosts = Set<String>()
    var demonstrationKeys = Set<String>()
    var draftRules: SitePrivacy.Rules?
    private var crossedDemonstration = Set<String>()
    var crossedExamples: Int { crossedDemonstration.count }
    var taughtReplay = false
    var learnedMedia:FeedContinuation?
    private func demonstrated(_ clip: PricoveryClip) -> Bool { PricoveryTeachingIdentity.excludes(clip,demonstrationKeys) }
    private func suppressedPoster(_ clip:PricoveryClip) -> Bool {
        learnedMedia?.suppressedPoster(clip) == true || learnedMedia?.excludedAd(clip) == true
    }
    private var related = [URL]()
    private var triedShelf = false
    private var stagnant = 0
    func seed(_ items: [PricoveryClip]) {
        for item in items where !suppressedPoster(item) {
            knownPosts.insert(item.stableKey)
            known.insert(item.id)
            known.insert(item.url)
        }
    }
    private var listingProfile: UUID?
    private var advancing = false
    var canAdvance: Bool { retainedPage != nil && stagnant < 6 }
    func livePage(profile: UUID) -> WKWebView? {
        guard listingProfile == profile, !advancing, let web = retainedPage,
              web.superview == nil, !web.isLoading else { return nil }
        return web
    }
    func canHandOff(_ page: URL, profile: UUID, signedIn: Bool) -> Bool {
        canAdvance && !advancing && lesson == page && listingProfile == profile && useSession == signedIn
    }
    func close() {
        retainedPage?.navigationDelegate = nil
        retainedPage?.stopLoading()
        retainedPage = nil
        dormant = false
        checkpoint = nil
        learnedMoves.removeAll()
        visited.removeAll()
        lesson = nil
        listingProfile = nil
        known.removeAll()
        knownPosts.removeAll()
        related.removeAll()
        triedShelf = false
    }
    private func remember(_ items: [PricoveryClip], on web: WKWebView) async {
        var ids = Set<String>()
        for clip in items where !suppressedPoster(clip) {
            if related.count < 40, ["Matching post link","Shorts post ID","yt-dlp matched post"].contains(clip.evidencePath ?? ""),
               clip.linkedVideo == true, let post = URL(string:clip.url), let entry = lesson,
               Self.sameListing(entry,post,detail:false), !PricoveryProfilePolicy.playlist(post), post != web.url, !visited.contains(post), !related.contains(post) {
                related.append(post)
            }
            ids.insert(clip.id)
            if clip.kind == "directVideo", let post = clip.postLink { ids.insert(post) }
            for child in clip.gallery ?? [] { ids.insert(child.url) }
        }
        // Bound memory independently of the length of the feed.
        if known.count > 1500 { known.removeAll(); knownPosts.removeAll() }
        seed(items)
        known.formUnion(ids)
        _ = await SitePrivacy.run(web, """
        const seen=(globalThis.__pricoveryExclude??=new Set());
        for(const id of ids)seen.add(id);
        while(seen.size>1500)seen.delete(seen.values().next().value);
        return true;
        """, arguments: ["ids":Array(ids)], as: Bool.self)
    }
    func begin(_ url: URL, profile: UUID, signedIn: Bool, onGate: () -> Void,
               load: @MainActor (WKWebView,URL) -> Void = { web, target in
                   web.load(URLRequest(url:target, timeoutInterval:8))
               }) async -> [PricoveryClip] {
        await scan(url, profile:profile, signedIn:signedIn, singlePage:false, retain:true, onGate:onGate, load:load)
    }
    // A detached WKWebView can coalesce scroll events and throttle lazy
    // loaders. Keep it in the active scene during scans and refills, below the
    // app and an opaque shield. It cannot present UI or receive taps.
    // An opted-in layout can request a brief muted playback probe.
    static func renderListing(_ web: WKWebView) -> UIView? {
        guard web.superview == nil else { return nil }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.first(where: { $0.activationState == .foregroundActive })?.windows.first(where: { $0.isKeyWindow }) else { return nil }
        let backing = UIView(frame:web.bounds)
        backing.isUserInteractionEnabled = false
        backing.accessibilityElementsHidden = true
        backing.clipsToBounds = true
        let cover = UIView(frame:backing.bounds)
        cover.backgroundColor = .black
        backing.addSubview(web)
        backing.addSubview(cover)
        window.insertSubview(backing,at:0)
        backing.layoutIfNeeded()
        return backing
    }
    func restore(_ saved: Checkpoint, profile: UUID) async {
        guard let web = livePage(profile:profile), let page = web.url,
              PricoveryProfilePolicy.listingURL(page) == saved.page else { return }
        let base = draftRules?.continuation ?? SitePrivacy.rules(lesson ?? page,profile).continuation ?? FeedContinuation()
        let moved = await Self.position(web,action:"restore",plan:base,checkpoint:saved)?.moved == true
        if moved { await settle(web) }
        else if saved.x == 0 && saved.y == 0 {
            for direction in saved.moves.prefix(6) {
                guard !Task.isCancelled, retainedPage === web, web.url == page else { break }
                var step = base
                step.direction = direction
                guard await Self.advance(web,plan:step) else { break }
                learnedMoves.append(direction)
                await settle(web)
            }
        }
        await saveCheckpoint(web,plan:base)
    }

    func locateTape(_ clip: PricoveryClip, post: URL?, profile: UUID, earlier: Bool,
                    current: @MainActor () -> Bool) async -> WKWebView? {
        guard let web = livePage(profile:profile) else { return nil }
        advancing = true
        let backing = Self.renderListing(web)
        defer {
            if let backing { web.removeFromSuperview(); backing.removeFromSuperview() }
            advancing = false
        }
        for step in 0...3 {
            guard current(), !Task.isCancelled, retainedPage === web, let page = web.url else { return nil }
            let arguments: [String:Any] = ["expected":page.absoluteString,"resource":clip.url,
                                           "post":post?.absoluteString ?? "","focus":true]
            if await SitePrivacy.run(web,Self.exactTape,arguments:arguments,as:Bool.self) == true {
                do { try await Task.sleep(nanoseconds:90_000_000) } catch { return nil }
                guard current(), retainedPage === web, web.url == page else { return nil }
                var check = arguments
                check["focus"] = false
                if await SitePrivacy.run(web,Self.exactTape,arguments:check,as:Bool.self) == true,
                   current(), retainedPage === web { return web }
            }
            guard step < 3, current(), retainedPage === web, web.url == page else { break }
            var plan = draftRules?.continuation ?? SitePrivacy.rules(lesson ?? page,profile).continuation ?? FeedContinuation()
            if earlier {
                switch plan.direction {
                case .left: plan.direction = .right
                case .right: plan.direction = .left
                case .up: plan.direction = .down
                default: plan.direction = .up
                }
            }
            guard await Self.advance(web,plan:plan) else { break }
            await settle(web)
        }
        return nil
    }

    static let exactTape = #"""
    if(location.href!==expected)return false;
    const elements=Array.from(document.querySelectorAll('video,img')).slice(0,700);
    const cardOf=n=>n.closest('article,[role="article"],[data-post-id],[data-video-id]:not(video):not(img)');
    const permitted=n=>!n.closest('form,dialog,[aria-modal="true"],[inert],[hidden],[data-pricovery-hidden],[data-sponsored]');
    const match=elements.filter(n=>permitted(n)&&(n.currentSrc||n.src)===resource);
    if(match.length>1)return false;
    const candidates=new Set();
    if(post&&post===location.href){
      const videos=elements.filter(n=>n.localName==='video'&&permitted(n));
      if(videos.length===1)candidates.add(videos[0]);
    }
    if(post){
      for(const link of Array.from(document.querySelectorAll('a[href]')).slice(0,700)){
        if(link.href!==post||!permitted(link))continue;
        const card=cardOf(link);
        if(!card)continue;
        const videos=elements.filter(n=>n.localName==='video'&&cardOf(n)===card&&permitted(n));
        if(videos.length===1)candidates.add(videos[0]);
      }
    }
    if(candidates.size>1)return false;
    const byPost=[...candidates][0];
    const byMedia=match[0];
    if(byPost&&byMedia&&byPost!==byMedia)return false;
    if(post&&byMedia){
      const card=cardOf(byMedia);
      const declared=card&&Array.from(card.querySelectorAll('a[rel="bookmark"],a[data-permalink]')).find(a=>a.href);
      if(declared&&declared.href!==post)return false;
    }
    const node=byMedia||byPost;
    if(!node||!node.isConnected)return false;
    if(focus)node.scrollIntoView({block:'center',inline:'center',behavior:'instant'});
    const r=node.getBoundingClientRect();
    return node.isConnected&&r.width>0&&r.height>0&&r.bottom>0&&r.right>0&&r.top<innerHeight&&r.left<innerWidth;
    """#

    func currentCheckpoint(profile: UUID) async -> Checkpoint? {
        guard let web = livePage(profile:profile), let page = web.url else { return nil }
        let plan = draftRules?.continuation ?? SitePrivacy.rules(lesson ?? page,profile).continuation ?? FeedContinuation()
        return await readCheckpoint(web,plan:plan)
    }

    private func readCheckpoint(_ web: WKWebView, plan: FeedContinuation) async -> Checkpoint? {
        guard retainedPage === web, let current = web.url, let page = PricoveryProfilePolicy.listingURL(current),
              let position = await Self.position(web,action:"inspect",plan:plan),
              retainedPage === web, web.url == current else { return nil }
        return .init(page:page,x:position.x,y:position.y,moves:learnedMoves)
    }

    private func saveCheckpoint(_ web: WKWebView, plan: FeedContinuation) async {
        if let position = await readCheckpoint(web,plan:plan) { checkpoint = position }
    }

    private func settle(_ web: WKWebView) async {
        for delay in [80,140,220,350,500,700] {
            do { try await Task.sleep(nanoseconds:UInt64(delay)*1_000_000) } catch { return }
            if await SitePrivacy.run(web, "globalThis.__pricoveryMotion?.done===true", as:Bool.self) == true { return }
        }
        Diagnostics.note("scan.scroll.delayed")
    }
    private static let motionSignature = #"""
const playable=[...document.querySelectorAll('video,[data-video-id],[data-post-id]')].slice(0,120).map(n=>
    [n.currentSrc||'',n.getAttribute('data-video-id')||'',n.getAttribute('data-post-id')||'']);
const links=[...document.querySelectorAll('a[href]')].slice(0,120).map(n=>n.href);
const root=document.scrollingElement;
return JSON.stringify([location.href,root?.scrollLeft,root?.scrollTop,playable,links]).slice(0,48000);
"""#
    private var nextMovement = 0

    func more(profile: UUID, goal: Int = 4, maxPasses: Int = 14, batchLimit: Int = 4,
              requireAdvance: Bool = false, onGate: () -> Void) async -> [PricoveryClip] {
        guard !advancing, let web = retainedPage, web.superview == nil,
              listingProfile == profile, canAdvance else { return [] }
        advancing = true
        setDormant(web,false)
        let backing = Self.renderListing(web)
        defer {
            setDormant(web,true)
            if let backing { web.removeFromSuperview(); backing.removeFromSuperview() }
            advancing = false
        }
        var batch: [PricoveryClip] = []
        var movedAtLeastOnce = false
        var waitingAfterPage = false
        let entry = lesson ?? web.url
        let startedAt = crossedExamples
        var plan = draftRules?.continuation ?? entry.flatMap { SitePrivacy.rules($0,profile).continuation }
            ?? entry.map { FeedContinuation.pattern($0) } ?? FeedContinuation()
        if plan.direction == .auto, let motion = DiscoveryMemory.load(profile).preferredDirection,
           let direction = FeedDirection(rawValue:motion) { plan.direction = direction }
        let directions = [plan.direction] + (plan.additionalDirections ?? []).filter { $0 != plan.direction }
        var attemptsByDirection: [FeedDirection:Int] = [:]
        var exhaustedDirections = Set<FeedDirection>()
        var noChange = 0
        let hasLesson = lesson.flatMap { SitePrivacy.rules($0,profile).media } != nil
        var lastMatched: Int?
        // Capture the current DOM before moving, including any delayed insertions.
        var movedList = false
        for pass in 0..<max(1,min(14,maxPasses)) {
            guard !Task.isCancelled, retainedPage === web else { return [] }
            if pass > 0 && !waitingAfterPage {
                var step = plan
                if directions.count > 1 {
                    let candidates = directions.indices.map { (nextMovement + $0) % directions.count }
                    guard let index = candidates.first(where:{ index in
                        let direction = directions[index]
                        return !exhaustedDirections.contains(direction) &&
                            ((direction != .left && direction != .right) || attemptsByDirection[direction,default:0] < 2)
                    }) else { break }
                    step.direction = directions[index]
                    nextMovement = (index + 1) % directions.count
                    attemptsByDirection[step.direction,default:0] += 1
                } else if noChange >= 2 && noChange.isMultiple(of:2) && (plan.direction == .auto || plan.direction == .down) {
                    step.direction = .next
                }
                if taughtReplay { observe?(.advanceAttempt,1) }
                let documentBefore = documentID
                let before = requireAdvance ? await SitePrivacy.run(web,Self.motionSignature,as:String.self) : nil
                let action: FeedEvent?
                if taughtReplay || requireAdvance { action = await advanceTaught(web,plan:step) }
                else { action = await Self.advanceAction(web,plan:step) }
                let moved = action != nil
                movedList = moved
                if let action {
                    if learnedMoves.count < 6 { learnedMoves.append(action == .nextControl ? .next : step.direction) }
                    observe?(action,1)
                    await settle(web)
                    for _ in 0..<24 {
                        if !web.isLoading || Task.isCancelled { break }
                        try? await Task.sleep(nanoseconds:150_000_000)
                    }
                } else {
                    if directions.count > 1 { exhaustedDirections.insert(step.direction) }
                    observe?(.noMovement,1)
                }
                if moved, requireAdvance, action == .nextControl, documentBefore == documentID {
                    let after = await SitePrivacy.run(web,Self.motionSignature,as:String.self)
                    movedList = before != nil && after != nil && before != after
                }
                movedAtLeastOnce = movedAtLeastOnce || movedList
                let delay: UInt64 = moved ? 260 : (stagnant < 2 ? 500 : 950)
                do { try await Task.sleep(nanoseconds:delay*1_000_000) } catch { return [] }
            }
            waitingAfterPage = false
            guard !Task.isCancelled, retainedPage === web, let current = web.url,
                  current.scheme == "https", current.port == nil,
                  let host = current.host?.lowercased(), permits(host) else { break }
            let document = documentID
            let validRead = { @MainActor in
                !Task.isCancelled && self.retainedPage === web && self.documentID == document &&
                Self.sameListing(current,web.url,detail:false)
            }
            let status = await SitePrivacy.apply(web, url:current, profile:profile, lesson:lesson, probe:true,draft:draftRules,pairedReplay:taughtReplay)
            if status == 2 || status == 3 { onGate(); close(); return batch }
            if status == 1 { try? await Task.sleep(nanoseconds:500_000_000); continue }
            guard validRead() else { break }
            guard let result = await Self.read(web) else { observe?(.readFailed,1); continue }
            record(result)
            lastMatched = result.matched
            guard validRead() else { break }
            offerDirect(result)
            var fresh = result.items.filter { !demonstrated($0) && !suppressedPoster($0) && !known.contains($0.id) && !knownPosts.contains($0.stableKey) && (!$0.isImage || $0.mediaEvidence == true) }
            if ((movedList || taughtReplay) && fresh.isEmpty && pass > 0) || result.recheck {
                // A lazy loader can swap the resource after the scroll event.
                do { try await Task.sleep(nanoseconds:470_000_000) } catch { return [] }
                guard validRead(), let visible = web.url else { break }
                let later = await SitePrivacy.apply(web, url:visible, profile:profile, lesson:lesson,pairedReplay:taughtReplay)
                if later == 2 || later == 3 { onGate(); close(); return batch }
                guard validRead() else { break }
                if later == 1 { continue }
                if let late = await Self.read(web) {
                    record(late)
                    lastMatched = late.matched
                    guard validRead() else { break }
                    // Preserve links from the previous slot when a virtualized page
                    // swaps it while a lazy image is settling. Drop stale posters.
                    var kept = Set<String>()
                    fresh = (fresh.filter { !$0.isImage } + late.items).filter {
                        !demonstrated($0) && !suppressedPoster($0) && !known.contains($0.id) && !knownPosts.contains($0.stableKey) && (!$0.isImage || $0.mediaEvidence == true) && kept.insert($0.id).inserted
                    }
                }
            }
            guard !Task.isCancelled, retainedPage === web else { return [] }
            if !result.items.isEmpty || !fresh.isEmpty { await remember(result.items + fresh, on:web) }
            if requireAdvance && !movedAtLeastOnce { continue }
            batch += fresh
            if !fresh.isEmpty { stagnant = 0; observe?(.newLinks,fresh.count); onFresh?(fresh) }
            else if pass > 0 { stagnant = movedList ? 0 : stagnant + 1 }
            noChange = fresh.isEmpty ? noChange + 1 : 0
            if (stagnant == 2 || (noChange >= 12 && noChange.isMultiple(of:3))), pass < 13,
               await advancePage(web,current:current) {
                movedAtLeastOnce = true
                stagnant = 0
                movedList = false
                waitingAfterPage = true
                continue
            }
            if stagnant >= 6 {
                if taughtReplay {
                    observe?(movedAtLeastOnce ? .stalled : .noSafeAdvance,1)
                } else if hasLesson && lastMatched == 0 { observe?(.noMatch,1) }
                else { observe?(movedAtLeastOnce ? .stalled : .noSafeAdvance,1) }
                if passive { await saveCheckpoint(web,plan:plan) }
                else { close() }
                break
            }
            if batch.count >= max(1,min(batchLimit,goal)) { break }
        }
        if batch.isEmpty && !Task.isCancelled && retainedPage != nil {
            if movedAtLeastOnce && crossedExamples == startedAt { observe?(.stalled,1) }
            else if !movedAtLeastOnce && !waitingAfterPage {
                observe?(.noSafeAdvance,1)
                if passive { stagnant = 6 } else { close() }
            }
        }
        await saveCheckpoint(web,plan:plan)
        Diagnostics.note("scan.refill",batch.count)
        return batch
    }

    static func collect(_ url: URL, profile: UUID, signedIn: Bool,
                        singlePage: Bool = false, passive: Bool = false, onGate: () -> Void = {},
                        load: @MainActor (WKWebView, URL) -> Void = { web, target in
                            web.load(URLRequest(url: target, timeoutInterval: 5))
                        }) async -> [PricoveryClip] {
        // WKWebView keeps its delegate weakly. Own it across every suspension.
        let scanner = PortraitScanner()
        scanner.passive = passive
        defer { withExtendedLifetime(scanner) {} }
        return await scanner.scan(url, profile: profile, signedIn: signedIn, singlePage: singlePage, onGate: onGate, load: load)
    }
    private func scan(_ url: URL, profile: UUID, signedIn: Bool,
                      singlePage: Bool, retain: Bool = false, onGate: () -> Void,
                      load: @MainActor (WKWebView, URL) -> Void) async -> [PricoveryClip] {
        guard let host = url.host?.lowercased(), url.scheme == "https", url.port == nil else { return [] }
        allowedHost = host
        useSession = signedIn
        if !singlePage { lesson = url }
        let config = WKWebViewConfiguration()
        config.websiteDataStore = signedIn ? PricoverySessions.store(profileID: profile) : .nonPersistent()
        config.allowsInlineMediaPlayback = true
        // Only a page the current profile opted in can start muted video on a fresh scan.
        // Audible playback still needs user action. The interactive browser keeps its own policy.
        config.mediaTypesRequiringUserActionForPlayback = !passive && SitePrivacy.shouldTryPlay(url,profile) ? .audio : .all
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        let web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844), configuration: config)
        if passive { await web.setAllMediaPlaybackSuspended(true) }
        _ = await SitePrivacy.install(web, url: url, profile: profile)
        web.navigationDelegate = self
        defer {
            if retainedPage === web { setDormant(web,true) }
            else { web.stopLoading(); web.navigationDelegate = nil }
        }
        let shield = Self.renderListing(web)
        defer { if let shield { web.removeFromSuperview(); shield.removeFromSuperview() } }
        var target = url
        var candidates: [PricoveryClip] = []
        for depth in 0...1 {
            guard !Task.isCancelled else { return [] }
            finished = false
            failed = false
            load(web, target)
            for _ in 0..<50 {
                do { try await Task.sleep(nanoseconds: 200_000_000) } catch { return [] }
                if finished || failed { break }
            }
            guard finished, !failed, !Task.isCancelled else { observe?(.navigationFailed,1); Diagnostics.note("scan.navigation.failed", failed ? 1 : 0); break }
            let landed = web.url ?? target
            if singlePage, PricoveryProfilePolicy.listingURL(landed) != PricoveryProfilePolicy.listingURL(target) {
                observe?(.navigationFailed,1)
                return []
            }
            guard let landedHost = landed.host?.lowercased(), permits(landedHost) else {
                observe?(.navigationFailed,1); Diagnostics.note("scan.unexpected.origin"); break
            }
            let document = documentID
            let stillHere = { @MainActor in
                !Task.isCancelled && self.documentID == document &&
                Self.sameListing(landed,web.url,detail:singlePage)
            }
            var overlay = await SitePrivacy.apply(web, url: landed, profile: profile, detail: singlePage, lesson:lesson, probe:true,draft:draftRules,pairedReplay:taughtReplay)
            if overlay == 1 {
                try? await Task.sleep(nanoseconds: 600_000_000)
                overlay = await SitePrivacy.apply(web, url: landed, profile: profile, detail: singlePage, lesson:lesson, probe:true,draft:draftRules,pairedReplay:taughtReplay)
            }
            if overlay == 2 || overlay == 3 { observe?(.prompt,1); onGate(); return [] }
            var blocked = false
            let snapshot = await Self.read(web)
            guard stillHere() else { return [] }
            if retain, !singlePage, overlay == 0, let snapshot { offerDirect(snapshot) }
            var result = await Self.settleVisual(web,initial:snapshot,page:landed,profile:profile,
                                                 detail:singlePage,lesson:lesson,pairedReplay:taughtReplay) { blocked = true }
            if blocked { observe?(.prompt,1); onGate(); return [] }
            guard stillHere() else { return [] }
            if web.url != landed, let visible = web.url {
                let status = await SitePrivacy.apply(web,url:visible,profile:profile,detail:singlePage,lesson:lesson,pairedReplay:taughtReplay)
                if status == 2 || status == 3 { onGate(); return [] }
                guard stillHere() else { return [] }
                let latest = await Self.read(web)
                result = latest?.items.isEmpty == false ? latest : snapshot
            }
            let awaitMethod = SitePrivacy.rules(lesson ?? landed,profile).media?.hasPrefix("resource:") == true
            for delay in [350, 700, 1200, 1700] {
                if let rows = result?.items, rows.contains(where:{ row in
                    if awaitMethod { return row.taught == true }
                    if singlePage { return row.kind == "directVideo" }
                    return row.mediaEvidence == true || row.kind == "directVideo" || row.portraitRank == 0
                }) { break }
                do { try await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000) } catch { return [] }
                guard stillHere(), let visible = web.url else { return [] }
                let late = await SitePrivacy.apply(web, url: visible, profile: profile, detail: singlePage, lesson:lesson, probe:true,draft:draftRules,pairedReplay:taughtReplay)
                if late == 2 || late == 3 { onGate(); return [] }
                guard stillHere() else { return [] }
                if late == 1 { continue }
                result = await Self.read(web) ?? result
            }
            guard let result, stillHere() else { break }
            record(result)
            candidates += result.items.filter { !$0.isImage || $0.mediaEvidence == true }
            if singlePage || candidates.contains(where: { $0.taught == true }) { break }
            if SitePrivacy.rules(url,profile).media != nil {
                if result.matched == 0 && !taughtReplay { observe?(.noMatch,1) }
                break
            }
            guard depth == 0, let next = result.directories.compactMap({ URL(string: $0.url) }).first(where: {
                $0.host?.lowercased() == landedHost && $0.scheme == "https" && $0.query == nil &&
                ["shorts", "reels", "spotlight", "short-videos", "shortvideos", "clips", "vertical"].contains($0.lastPathComponent.lowercased())
            }) else { break }
            target = next
            lesson = next
        }
        if retain, !Task.isCancelled, finished, !failed,
           let current = web.url, let host = current.host?.lowercased(), permits(host) {
            retainedPage = web
            dormant = passive
            visited.insert(current)
            listingProfile = profile
            let observed = candidates
            candidates.removeAll { demonstrated($0) || suppressedPoster($0) || known.contains($0.id) || knownPosts.contains($0.stableKey) }
            await remember(observed, on:web)
            // The caller schedules further reads. Start the playlist probe
            // without forcing an empty DOM through a full scroll cycle first.
        }
        var seen = Set<String>()
        return candidates.filter { seen.insert($0.id).inserted }
    }
}

private struct PricoveryContinuationEvidence {
    private var accepted: [(keys: Set<String>, asset: String, round: Int)] = []
    var rounds: Int { Set(accepted.map(\.round)).count }
    var ready: Bool { accepted.count >= 5 && rounds >= 3 }

    mutating func exclude(_ keys: Set<String>, assets: Set<String> = []) {
        accepted.removeAll { !$0.keys.isDisjoint(with:keys) || assets.contains($0.asset) }
    }
    mutating func record(_ keys: Set<String>, asset: String, round: Int) -> Bool {
        guard round > 0, !keys.isEmpty, !asset.isEmpty,
              !accepted.contains(where:{ $0.asset == asset || !$0.keys.isDisjoint(with:keys) }) else { return false }
        accepted.append((keys,asset,round))
        return true
    }
}

private struct PricoveryFrameEvidence {
    private var first: Double?
    mutating func record(_ seconds: Double) -> Bool {
        guard seconds.isFinite else { return false }
        if let first { return seconds - first >= 0.12 }
        first = seconds
        return false
    }
    @MainActor mutating func observe(_ output: AVPlayerItemVideoOutput, item: AVPlayerItem) -> Bool {
        let time = item.currentTime()
        guard time.seconds.isFinite, output.hasNewPixelBuffer(forItemTime:time) else { return false }
        var presented = CMTime.invalid
        guard output.copyPixelBuffer(forItemTime:time,itemTimeForDisplay:&presented) != nil else { return false }
        return record(presented.seconds)
    }
}

@MainActor
private final class PricoverySamplePlayer: ObservableObject {
    private(set) var player = AVPlayer()
    func detach() -> AVPlayer {
        revision = UUID()
        let verified = player
        verified.pause()
        player = AVPlayer()
        return verified
    }
    private var revision = UUID()
    enum Result: String {
        case video = "Video played"
        case timeout = "No moving video before timeout"
        case failed = "Could not play this stream"
        case unresolved = "No compatible stream found for this post"
        case cancelled = "Stopped"
    }
    func reset() {
        revision = UUID()
        player.pause()
        player.replaceCurrentItem(with:nil)
    }
    // A poster, audio-only resource, loaded manifest, advancing clock or a
    // single decoded frame alone is insufficient. Require two presentation times.
    private(set) var resolvedIdentity: String?
    func sample(_ url: URL, post: Bool, model: PricoveryFeedModel, profile: UUID, keep: Bool, session: Bool? = nil, entry: URL? = nil) async -> Result {
        resolvedIdentity = nil
        let stamp = revision
        if PricoveryProfilePolicy.isYouTube(url) {
            guard let page = PricoveryProfilePolicy.youtubePlaybackPost(url.absoluteString) else { return .unresolved }
            var expected = stamp
            var result: Result = .unresolved
            _ = await model.playYouTube(page,owner:entry,profile:profile,session:session,isCurrent:{
                self.revision == expected && result != .cancelled
            }) { address in
                result = await self.check(address,seconds:keep ? 7 : 3.6,keep:keep)
                if result != .cancelled { expected = self.revision }
                if result == .video { self.resolvedIdentity = PricoverySourceTrial.Candidate.identity(address) }
                return result == .video
            }
            return revision == expected && !Task.isCancelled && profile == model.profileID ? result : .cancelled
        }
        let urls: [URL]
        if post {
            urls = await model.browserStreams(url,profile:profile,session:session,entry:entry)
        }
        else { urls = [url] }
        guard revision == stamp, !Task.isCancelled, model.profileID == profile else { return .cancelled }
        var result: Result = .unresolved
        for address in urls.prefix(keep ? 3 : 2) {
            guard !Task.isCancelled, model.profileID == profile else { return .cancelled }
            result = await check(address,seconds:keep ? 7 : 3.6,keep:keep)
            if result == .video {
                resolvedIdentity = PricoverySourceTrial.Candidate.identity(address)
                return result
            }
            if result == .cancelled { break }
        }
        if post, result != .cancelled, let entry, !Task.isCancelled, model.profileID == profile {
            let fallbackStamp = revision
            let alternates = await model.previewPost(url,entry:entry,profile:profile,useSession:session == true,requireExactPost:true)
            guard fallbackStamp == revision, !Task.isCancelled, model.profileID == profile else { return .cancelled }
            for address in alternates.prefix(2) where !urls.contains(address) {
                guard !Task.isCancelled, model.profileID == profile else { return .cancelled }
                result = await check(address,seconds:keep ? 7 : 3.6,keep:keep)
                if result == .video {
                    resolvedIdentity = PricoverySourceTrial.Candidate.identity(address)
                    break
                }
                if result == .cancelled { break }
            }
        }
        return result
    }
    private func check(_ url: URL, seconds: Double, keep: Bool) async -> Result {
        reset()
        guard !Task.isCancelled, url.scheme == "https", url.user == nil, url.password == nil,
              url.port == nil, url.host != nil else { return .failed }
        return await checkItem(AVPlayerItem(url:url),seconds:seconds,keep:keep)
    }
    func checkItem(_ item: AVPlayerItem, seconds: Double, keep: Bool) async -> Result {
        let stamp = revision
        item.preferredForwardBufferDuration = 1.5
        item.preferredPeakBitRate = 900_000
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes:nil)
        item.add(output)
        player.isMuted = true
        player.allowsExternalPlayback = false
        player.replaceCurrentItem(with:item)
        player.playImmediately(atRate:1)
        var verified = false
        defer {
            item.remove(output)
            if revision == stamp && (!keep || !verified) { reset() }
        }
        let end = ProcessInfo.processInfo.systemUptime + seconds
        var evidence = PricoveryFrameEvidence()
        while revision == stamp && !Task.isCancelled && ProcessInfo.processInfo.systemUptime < end {
            if item.status == .failed || player.status == .failed { return .failed }
            if evidence.observe(output,item:item) {
                verified = true
                return .video
            }
            do { try await Task.sleep(nanoseconds:70_000_000) } catch { return .cancelled }
        }
        return revision == stamp && !Task.isCancelled ? .timeout : .cancelled
    }
}

@MainActor
private struct PricoveryEvidencePreview: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    let profileID: UUID
    let web: WKWebView
    let page: URL
    let rows: [SitePrivacy.Evidence]
    let use: (SitePrivacy.Evidence) -> Void
    let outline: (SitePrivacy.Evidence) -> Void
    let testPage: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var current: Int
    @State private var frame: UIImage?
    @State private var note = ""
    @State private var waiting = false
    @State private var valid = false
    @State private var generation = UUID()
    @StateObject private var motion = PricoverySamplePlayer()
    @State private var hasStream = false
    @Environment(\.scenePhase) private var scenePhase
    init(web: WKWebView, profileID: UUID, page: URL, rows: [SitePrivacy.Evidence], selected: SitePrivacy.Evidence,
         use: @escaping (SitePrivacy.Evidence) -> Void, outline: @escaping (SitePrivacy.Evidence) -> Void,
         testPage: @escaping () -> Void) {
        self.web = web
        self.profileID = profileID
        self.page = page
        let available = rows.filter { $0.canPreview }
        self.rows = available.isEmpty ? [selected] : available
        self.use = use
        self.outline = outline
        self.testPage = testPage
        _current = State(initialValue:available.firstIndex { $0.id == selected.id } ?? 0)
    }
    private func reset() {
        generation = UUID()
        motion.reset()
        hasStream = false
        valid = false
        waiting = false
        note = ""
        frame = nil
    }
    private func load(_ row: SitePrivacy.Evidence) async {
        reset()
        let stamp = generation
        waiting = true
        defer { if generation == stamp { waiting = false } }
        let unavailable = "Playback unverified. Tap Play on the website, then test sources again."
        guard let host = page.host, page == web.url else { note = "Page changed. Rescan."; return }
        let args: [String:Any] = ["origin":"https://" + host.lowercased(),"action":"preview","actionIndex":row.id]
        let raw = await SitePrivacy.run(web,SitePrivacy.inventory,arguments:args,as:String.self)
        guard generation == stamp, !Task.isCancelled, page == web.url else { return }
        guard let raw, let sample = try? JSONDecoder().decode(SitePrivacy.Sample.self,from:Data(raw.utf8)) else {
            note = unavailable
            return
        }
        if let frameData = sample.frame, frameData.hasPrefix("data:image/jpeg;base64,"), frameData.utf8.count < 600_000,
           let data = Data(base64Encoded:String(frameData.dropFirst("data:image/jpeg;base64,".count))),
           let picture = UIImage(data:data) {
            frame = picture
            note = "Still image only · video playback unverified"
            return
        }
        guard let url = sample.url, row.canUse, url.scheme == "https", url.port == nil,
              url.user == nil, url.password == nil, url.host?.lowercased() == row.host else {
            note = unavailable
            return
        }
        if row.resolvesPost {
            let policy = "return " + SitePrivacy.overlayPolicy.trimmingCharacters(in:.whitespacesAndNewlines)
            guard url.host?.lowercased() == page.host?.lowercased(),
                  await SitePrivacy.run(web,policy,arguments:["filterEnabled":false],as:Int.self) == 0,
                  generation == stamp, page == web.url else {
                if generation == stamp { note = "Check the page and finish any prompt first." }
                return
            }
        }
        note = row.resolvesPost ? "Finding the stream for this post…" : "Checking video playback…"
        hasStream = true
        let result = await motion.sample(url,post:row.resolvesPost,model:model,profile:profileID,keep:true)
        guard generation == stamp, !Task.isCancelled else { return }
        guard page == web.url else { reset(); note = "Page changed. Rescan."; return }
        valid = result == .video
        hasStream = valid
        note = valid ? "Video played · starts muted" : result.rawValue + ". Try Play on the page."
    }
    var body: some View {
        let row = rows[current]
        NavigationStack {
            ScrollView {
                VStack(spacing:16) {
                    HStack {
                        Button { reset(); current -= 1 } label: { Image(systemName:"chevron.left").frame(width:44,height:44) }
                            .disabled(current == 0).accessibilityLabel("Previous candidate")
                        Spacer()
                        Text("\(current + 1) of \(rows.count)").monospacedDigit()
                        Spacer()
                        Button { reset(); current += 1 } label: { Image(systemName:"chevron.right").frame(width:44,height:44) }
                            .disabled(current + 1 == rows.count).accessibilityLabel("Next candidate")
                    }
                    ZStack {
                        Color.black
                        if hasStream { VideoPlayer(player:motion.player) }
                        else if let frame { Image(uiImage:frame).resizable().scaledToFit() }
                        else if !waiting { Image(systemName:"photo").font(.largeTitle).foregroundStyle(.gray) }
                        if waiting { ProgressView().tint(.white).allowsHitTesting(false) }
                    }.frame(height:300).clipShape(RoundedRectangle(cornerRadius:16))
                    if valid {
                        Button("Replay",systemImage:"arrow.counterclockwise") {
                            motion.player.seek(to:.zero)
                            motion.player.play()
                        }
                    }
                    Text(note).font(.footnote).foregroundStyle(.secondary)
                    Text(String(row.id + 1) + " · " + row.kind + " · " + row.format.uppercased()).font(.headline)
                    Text(row.via + " · " + row.host).font(.caption).lineLimit(2)
                    if row.canUse {
                        Button("Teach this method") { use(row) }.buttonStyle(.borderedProminent).disabled(!valid)
                    }
                    if !waiting && !valid {
                        Button("Test sources on this page",systemImage:"play.circle") { testPage() }
                    }
                    if row.inView && !row.ancestry.isEmpty {
                        Button("Outline on page") { outline(row) }
                    }
                }.padding()
            }
            .navigationTitle("Preview").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { dismiss() } } }
            .task(id:row.id) { await load(row) }
            .onChange(of:scenePhase) { _,phase in if phase != .active { motion.player.pause() } }
            .onDisappear { reset() }
        }
    }
}

@MainActor
private final class PricoverySourceTrial: ObservableObject {
    struct Candidate: Decodable {
        let id: Int
        let url: URL
        let method, host, post: String
        let playing: Bool
        var token: String { PricoveryBookmarks.fingerprint(url.absoluteString) }
        var mediaKey: String { Self.identity(url) }
        var canonicalPost: String {
            guard post.hasPrefix("post:"), let parts = URLComponents(string:"https://fixture.invalid" + String(post.dropFirst(5))) else { return post }
            let keys = ["id","v","video_id","clip_id","vid","reel_id"]
            if let value = parts.queryItems?.first(where:{ keys.contains($0.name.lowercased()) })?.value,
               value.range(of:#"^[\w.-]{1,140}$"#,options:.regularExpression) != nil { return "id:" + value }
            let components = parts.path.split(separator:"/")
            let routes = ["short","shorts","reel","reels","video","watch","post","posts","clip","status","detail","p"]
            if components.count >= 2, routes.contains(components[components.count-2].lowercased()),
               let value = components.last, value.range(of:#"^[\w.-]{1,140}$"#,options:.regularExpression) != nil { return "id:" + value }
            return post
        }
        var resolvesPost: Bool { method.hasPrefix("resource:post:resolve:") }
        static func identity(_ url: URL) -> String {
            let host = url.host?.lowercased() ?? ""
            // Different signed URLs for one resource cannot prove different clips.
            let parts = URLComponents(url:url,resolvingAgainstBaseURL:false)
            let ids = (parts?.queryItems ?? []).filter {
                ["id","v","video_id","clip_id","vid","reel_id"].contains($0.name.lowercased())
            }.compactMap { $0.value }
            return PricoveryBookmarks.fingerprint(host + url.path + "|" + ids.sorted().joined(separator:"|"))
        }
    }
    struct Snapshot: Decodable {
        let rows: [Candidate]
        let opaque, playing: Bool
    }
    struct Method: Identifiable {
        let id, host: String
        var before = Set<String>(), after = Set<String>()
        var attempts = Set<String>(), played = Set<String>(), timedOut = Set<String>()
        var posts = Set<String>(), assets = Set<String>()
        var name: String {
            let parts = id.split(separator:":").map(String.init)
            if id.hasPrefix("resource:post:resolve:") { return "Post stream · yt-dlp" }
            guard parts.count == 4 else { return host }
            let source = ["player":"Player","link":"Direct link","attribute":"Video attribute",
                          "request":"Media request","metadata":"Page metadata"][parts[1]] ?? "Source"
            return source + " · " + parts[2].uppercased()
        }
        var verdict: String {
            if posts.count >= 2 { return "Played on \(posts.count) distinct posts" }
            if played.isEmpty { return attempts.isEmpty ? "Not tested yet" : "No verified playback" }
            return posts.isEmpty ? "Played · post unknown" : "Played on one identified post"
        }
        mutating func record(_ row: Candidate, result: PricoverySamplePlayer.Result, identity: String? = nil) {
            guard result != .cancelled else { return }
            attempts.insert(row.token)
            if result == .timeout { timedOut.insert(row.token) }
            guard result == .video else { return }
            played.insert(row.token)
            guard !row.post.isEmpty, assets.insert(identity ?? row.mediaKey).inserted else { return }
            posts.insert(row.canonicalPost)
        }
    }
    @Published private(set) var methods = [String:Method]()
    @Published private(set) var running = false
    @Published private(set) var message = ""
    @Published private(set) var action = ""
    @Published private(set) var completed = 0
    @Published private(set) var remaining = 0
    private var scope: String?
    private var startPage: URL?
    private var observing = false
    private var demonstrationPosts = Set<String>()
    private var demonstrationMedia = Set<String>()
    private var independent = false
    @Published private(set) var checkingPage = false
    private var task: Task<Void,Never>?
    private var generation = UUID()
    private let probe = PricoverySamplePlayer()
    private var outcomes = [String:PricoverySamplePlayer.Result]()
    private var identities = [String:String]()
    var ranked: [Method] {
        methods.values.sorted {
            if $0.posts.count != $1.posts.count { return $0.posts.count > $1.posts.count }
            if $0.played.count != $1.played.count { return $0.played.count > $1.played.count }
            if $0.attempts.count != $1.attempts.count { return $0.attempts.count < $1.attempts.count }
            return $0.id < $1.id
        }
    }
    func matches(_ page: URL, profile: UUID) -> Bool {
        scope != nil && scope == SitePrivacy.layoutID(page,profile:profile)
    }
    func accept(_ page: URL, profile: UUID) -> Bool {
        if matches(page,profile:profile) { return true }
        // A genuine tap can navigate from a directory into a new document.
        // Follow at most one transition to a recognisable post on the same origin.
        guard observing, running, let start = startPage, start.host?.lowercased() == page.host?.lowercased(),
              let key = SitePrivacy.layoutID(page,profile:profile),
              PricoveryFeedModel.queryFeed(page) ||
              page.path.range(of:#"/(?:shorts?|reels?|video|watch|posts?|clip|status|detail|p)/[\w.-]+/?$"#,
                  options:[.regularExpression,.caseInsensitive]) != nil else { return false }
        startPage = nil
        scope = key
        return true
    }
    func verdict(_ row: Candidate) -> String? {
        guard methods[row.method]?.attempts.contains(row.token) == true else { return nil }
        return outcomes[row.token]?.rawValue
    }
    func checkNow() { checkingPage = false }
    func stop(clear: Bool = false) {
        generation = UUID()
        checkingPage = false
        observing = false
        startPage = nil
        task?.cancel()
        task = nil
        probe.reset()
        if running { message = "Stopped. Completed checks are available." }
        running = false
        if clear {
            methods.removeAll()
            outcomes.removeAll()
            identities.removeAll()
            scope = nil
            independent = false
            demonstrationPosts.removeAll()
            demonstrationMedia.removeAll()
            message = ""
            action = ""
            remaining = 0
            completed = 0
        }
    }
    func discardOthers(_ id: String) {
        guard !running, let selected = methods[id] else { return }
        methods = [id:selected]
        outcomes = outcomes.filter { selected.attempts.contains($0.key) }
        identities = identities.filter { selected.attempts.contains($0.key) }
    }
    static func snapshot(_ web: WKWebView, page: URL, profile: UUID, scanning: Bool = false) async -> Snapshot? {
        guard let host = page.host?.lowercased(), SitePrivacy.key(page,profile) != nil,
              page == web.url, !web.isLoading else { return nil }
        let enabled = scanning && SitePrivacy.rules(page,profile).enabled
        let status = await SitePrivacy.checkPrompts(web,page:page,enabled:enabled,scanning:scanning)
        guard (status == 0 || status == 4), page == web.url else { return nil }
        await SitePrivacy.applyFields(web,page:page,profile:profile)
        guard page == web.url, let raw = await SitePrivacy.run(web,SitePrivacy.inventory,
              arguments:["origin":"https://" + host,"trialBatch":true],as:String.self),
              page == web.url, !Task.isCancelled else { return nil }
        return try? JSONDecoder().decode(Snapshot.self,from:Data(raw.utf8))
    }
    // Snapshot IDs are local to the scan. Use the complete resource digest to
    // deduplicate aliases, then discard URLs once this test stops.
    private func collect(_ snapshot: Snapshot, before: Bool, rows: inout [Candidate]) {
        var index = methods
        var seen = Set(rows.map { $0.method + $0.token })
        for row in snapshot.rows {
            if independent && (row.post.isEmpty || demonstrationPosts.contains(row.canonicalPost) || demonstrationMedia.contains(row.mediaKey)) { continue }
            let key = row.token
            var method = index[row.method] ?? Method(id:row.method,host:row.host)
            if before { method.before.insert(key) } else { method.after.insert(key) }
            if let result = outcomes[key] { method.record(row,result:result,identity:identities[key]) }
            index[row.method] = method
            if seen.insert(row.method + key).inserted { rows.append(row) }
        }
        methods = index
    }
    // Prefer a running player, then sample each method before its alternatives.
    static func ordered(_ candidates: [Candidate]) -> [Candidate] {
        var used = Set<String>(), methods = Set<String>()
        var first = [Candidate](), rest = [Candidate]()
        for row in candidates.filter(\.playing) + candidates.filter({ !$0.playing }) {
            guard used.insert(row.token).inserted else { continue }
            if methods.insert(row.method).inserted { first.append(row) } else { rest.append(row) }
        }
        return first + rest
    }
    func start(_ web: WKWebView, page: URL, profile: UUID, advance: Bool, model: PricoveryFeedModel,
               excluding demonstration: (posts: Set<String>, media: Set<String>)? = nil) {
        guard !running, let id = SitePrivacy.layoutID(page,profile:profile) else { return }
        if scope != id || outcomes.count >= 420 || demonstration != nil { stop(clear:true) }
        if let demonstration {
            independent = true
            demonstrationPosts = demonstration.posts
            demonstrationMedia = demonstration.media
        }
        scope = id
        startPage = page
        observing = true
        checkingPage = true
        let stamp = UUID()
        generation = stamp
        running = true
        completed = 0
        remaining = 0
        action = ""
        message = "Checking the page before Play…"
        task = Task { @MainActor [weak self,weak web] in
            guard let self, let web else { return }
            defer {
                if self.generation == stamp {
                    self.observing = false
                    self.checkingPage = false
                    self.startPage = nil
                    self.running = false
                    self.task = nil
                    if let landed = web.url, !self.matches(landed,profile:profile) { self.stop(clear:true) }
                }
            }
            await self.run(web,page:page,profile:profile,advance:advance,model:model,stamp:stamp)
        }
    }
    private func run(_ web: WKWebView, page: URL, profile: UUID, advance: Bool, model: PricoveryFeedModel, stamp: UUID) async {
        func current() -> Bool {
            guard !Task.isCancelled, stamp == generation, let p = web.url else { return false }
            return accept(p,profile:profile)
        }
        var candidates = [Candidate]()
        guard let baseline = await Self.snapshot(web,page:page,profile:profile,scanning:true), current() else {
            if stamp == generation { message = "Wait for the page or complete its prompt, then retry." }
            return
        }
        collect(baseline,before:true,rows:&candidates)
        let request = await SitePrivacy.requestPlay(web,page:page,profile:profile,manual:true)
        guard current() else { return }
        switch request {
        case "playing": action = "The page was already playing."
        case "attempt": action = "Requested muted Play."
        case "button": action = "Pressed the labelled Play button."
        case "prompt","protected": message = "Complete the prompt or use the site’s player."; return
        default: action = "No automatic Play target."
        }
        message = "Tap Play or the thumbnail on the website if needed. Watching for new video…"
        var opaque = false, moving = false, moves = 0, misses = 0
        var after = [Candidate]()
        var nudge = false
        let original = Set(baseline.rows.map(\.url))
        for tick in 0..<18 {
            do { try await Task.sleep(nanoseconds:tick < 2 ? 520_000_000 : 800_000_000) } catch { return }
            guard current(), let visible = web.url else { return }
            guard let snap = await Self.snapshot(web,page:visible,profile:profile,scanning:true) else {
                if !current() { return }
                misses += 1
                if misses >= 3 { message = "Page interrupted. Complete any prompt and retry."; return }
                continue
            }
            guard current() else { return }
            misses = 0
            opaque = opaque || snap.opaque
            moving = moving || snap.playing
            collect(snap,before:false,rows:&after)
            if !checkingPage { break }
            if nudge, !snap.playing {
                nudge = false
                _ = await SitePrivacy.requestPlay(web,page:visible,profile:profile,manual:false)
                guard current() else { return }
                continue
            }
            nudge = false
            let identified = Set(after.map(\.post).filter { !$0.isEmpty })
            // Leave time for a genuine tap. A post ID alone does not mean that
            // this page has started playing or exposed its stream.
            let started = snap.playing || snap.rows.contains { !$0.resolvesPost && !original.contains($0.url) }
            let ready = started || (tick >= 7 && !identified.isEmpty)
            if (identified.count >= 3 && ready) || (!advance && !after.isEmpty && (started || tick >= 7)) { break }
            if tick >= 1 && tick % 2 == 1 && !after.isEmpty && ready && moves < 2 && advance {
                moves += 1
                let plan = SitePrivacy.rules(page,profile).continuation ?? FeedContinuation.pattern(page)
                let moved = await PortraitScanner.advance(web,plan:plan)
                guard current() else { return }
                if moved != true { break }
                nudge = true
                message = "Checking another post. Tap Play if the site asks."
            } else if moves >= 2 && tick >= 5 && !after.isEmpty { break }
            else if after.isEmpty && snap.opaque && snap.playing && tick >= 4 { break }
        }
        guard current() else { return }
        observing = false
        checkingPage = false
        startPage = nil
        // Later player URLs take priority over old requests. Collect previous
        // candidates too, in case the site removed a card as it scrolled.
        let queue = Self.ordered(after + candidates).filter { outcomes[$0.token] == nil }
        remaining = queue.count
        var lookups = 0
        for row in queue {
            if completed >= 12 { break }
            if row.resolvesPost {
                guard lookups < 3, row.url.host?.lowercased() == page.host?.lowercased() else { continue }
                lookups += 1
            }
            guard current() else { return }
            message = "Checking video \(completed + 1) of \(min(queue.count,12)) · muted"
            if row.resolvesPost { message = "Finding a stream for post \(lookups)…" }
            let result = await probe.sample(row.url,post:row.resolvesPost,model:model,profile:profile,keep:false)
            guard current(), result != .cancelled else { return }
            let key = row.token
            outcomes[key] = result
            identities[key] = probe.resolvedIdentity
            // Resolved aliases of a demonstrated asset are not unseen evidence.
            if independent, let resolved = probe.resolvedIdentity, demonstrationMedia.contains(resolved) {
                outcomes[key] = .failed
                completed += 1
                remaining -= 1
                continue
            }
            var updated = methods
            for alias in (after + candidates) where alias.url == row.url {
                updated[alias.method]?.record(alias,result:result,identity:identities[key])
            }
            methods = updated
            completed += 1
            remaining -= 1
        }
        guard current() else { return }
        let played = ranked.first?.played.count ?? 0
        if independent {
            message = "Independent sample: \(ranked.first?.posts.count ?? 0) distinct unseen posts played. Full continuation is not verified."
        } else if played > 0 { message = ranked.first?.verdict ?? "Video played" }
        else if opaque { message = "Browser-only player detected. No direct video verified." }
        else if moving { message = "The website played video. No separate stream verified." }
        else if methods.isEmpty { message = "No video yet. Press Play on the site and try again." }
        else { message = "No video verified. Check the site player or retry." }
        Diagnostics.note("trial.checked",completed)
        Diagnostics.note("trial.posts",ranked.first?.posts.count ?? 0)
    }
}

private struct FeedDirectionChoices: View {
    @Binding var choices: [FeedDirection]
    var body: some View {
        VStack(alignment:.leading,spacing:4) {
            Text("Find more").font(.caption).foregroundStyle(.secondary)
            ForEach(FeedDirection.allCases,id:\.self) { value in
                Button {
                    if value == .auto { choices = [.auto] }
                    else {
                        var next = choices.filter { $0 != .auto }
                        if next.contains(value) { next.removeAll { $0 == value } }
                        else { next.append(value) }
                        choices = next.isEmpty ? [.auto] : next
                    }
                } label: {
                    HStack {
                        Text(value.title)
                        Spacer()
                        if choices.contains(value) { Image(systemName:"checkmark").accessibilityHidden(true) }
                    }.frame(minHeight:44).contentShape(Rectangle())
                }.buttonStyle(.plain)
                 .accessibilityAddTraits(choices.contains(value) ? .isSelected : [])
            }
        }
    }
}

// Native review owns the teaching UI. Its scanner runs behind the app and
// never presents the source page or asks the user to clear a site prompt.
@MainActor
private struct PricoveryNativeTeaching: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    let entry: URL
    let owner: URL
    let pairSeed: PricoveryClip?
    let correction: PricoveryFeedModel.Correction?
    let originalWebsite: URL?
    let onCollect: (BrowserFeed) -> Void
    @State private var examples: [FeedObservation] = []
    @State private var ignored = Set<String>()
    @State private var scanner: PortraitScanner?
    @State private var verified: BrowserFeed?
    @State private var review: FeedSurvey?
    @State private var currentCorrection: PairSnapshot?
    @State private var showWebsiteTools = false
    @State private var openWebsiteAfterReview = false
    @State private var websiteResult: BrowserFeed?
    @State private var gatedSource = false
    @State private var work: Task<Void,Never>?
    @State private var request = UUID()
    @State private var profile: UUID?
    @State private var status = "Scan this source to find examples."
    @State private var direction: FeedDirection = .auto
    @State private var additionalDirections: [FeedDirection] = []
    private var movements: Binding<[FeedDirection]> {
        Binding(get:{ [direction] + additionalDirections },set:{ values in
            direction = values.first ?? .auto
            additionalDirections = Array(values.dropFirst())
        })
    }
    @State private var sampleLimit = 30

    private var signedIn: Bool {
        model.isSessionEnabled(owner.absoluteString) && owner.host?.lowercased() == entry.host?.lowercased()
    }
    private var usable: [FeedObservation] { examples.filter { !ignored.contains($0.id) } }
    private var exampleKeys: Set<String> { Set(examples.flatMap { PricoveryTeachingIdentity.keys($0.clip) }) }

    private func stop(_ message: String? = nil) {
        request = UUID()
        work?.cancel()
        work = nil
        scanner?.close()
        scanner = nil
        verified?.verifiedCursor?.close()
        verified = nil
        if let message { status = message }
    }

    private func startScan() {
        guard work == nil, let profile, model.profileID == profile, entry.scheme == "https",
              !model.teachingSourcePaused(owner) else {
            status = "This source is unavailable. Check its settings in Sources."
            return
        }
        verified?.verifiedCursor?.close()
        verified = nil
        let browser = scanner ?? PortraitScanner()
        var scanRules = SitePrivacy.rules(entry,profile)
        var scanPlan = scanRules.continuation ?? FeedContinuation.pattern(entry)
        scanPlan.setMovements([direction] + additionalDirections)
        scanRules.continuation = scanPlan
        browser.draftRules = scanRules
        let continuing = browser.canAdvance
        scanner = browser
        let token = UUID(), account = model.profileID, session = signedIn
        request = token
        status = "Finding media…"
        work = Task { @MainActor in
            defer { if request == token { work = nil } }
            var gated = false
            var rows = continuing
                ? await browser.more(profile:account,goal:FeedRefillWindow.initialGoal,onGate:{ gated = true })
                : await browser.begin(entry,profile:account,signedIn:session,onGate:{ gated = true })
            guard request == token, !Task.isCancelled, account == model.profileID,
                  session == signedIn else { browser.close(); return }
            if let pairSeed, !continuing, !gated,
               let post = FeedPairPolicy.post(pairSeed,entry:entry) {
                var linked = PricoveryClip(url:post.absoluteString,title:pairSeed.title,thumbnail:pairSeed.url,
                                          accountSource:owner.absoluteString,mediaEvidence:true,linkedVideo:true)
                linked.postLink = post.absoluteString
                rows.insert(linked,at:0)
            }
            var seen = Set(examples.map { $0.clip.stableKey })
            for var clip in rows where seen.insert(clip.stableKey).inserted {
                if examples.count >= sampleLimit { break }
                clip.accountSource = owner.absoluteString
                examples.append(.init(clip:clip,page:entry,method:nil,playing:false))
            }
            work = nil
            gatedSource = gated
            if gated {
                scanner = nil
                browser.close()
                status = "This source requires access that is unavailable to Pricovery."
            } else if rows.isEmpty {
                status = examples.isEmpty ? "No media found. Retry the scan or review another source." :
                    "No more examples in this scan. You can review what you found."
            } else {
                status = "\(usable.count) examples ready to review."
            }
        }
    }

    private func beginReview(_ preferred: PricoveryClip? = nil) {
        guard !usable.isEmpty else { return }
        var report = FeedSurvey(entry:entry,page:entry,mode:.automatic)
        report.samples = examples
        report.skipped = ignored
        report.direction = direction
        report.additionalDirections = additionalDirections
        report.preferred = preferred.flatMap { URL(string:$0.url) }
        review = report
    }

    private func save(_ batch: ReviewedFeed, session: Bool, play: Bool, purpose: ReviewedFeedPurpose) -> String? {
        guard let profile, model.profileID == profile, phase == .active, !model.teachingSourcePaused(owner) else {
            return "The source or profile changed. Close this review and try again."
        }
        if purpose == .add {
            guard model.canInstallReviewed(batch,owner:owner) else {
                return "This post could not be added. Check playback or choose another example."
            }
            onCollect(BrowserFeed(page:entry,profile:profile,useSession:false,live:nil,reviewed:batch,
                                  savedOwner:owner,itemOnly:true))
            return nil
        }
        if let current = currentCorrection, let pair = batch.confirmedPairs.first {
            var match = PairSnapshot.make(entry:owner,profile:profile,rows:[pair.video],
                actual:{ _ in pair.actual },seed:current.seed,correctionID:current.correctionID,allowWithoutPairs:false)
            match.feedGeneration = current.feedGeneration
            guard model.correctSnapshotPair(match,pair) else { return model.message }
            dismiss()
            return nil
        }
        let existing = SitePrivacy.rules(entry,profile)
        var rules = batch.testedRules ?? existing
        var plan = rules.continuation ?? FeedContinuation.pattern(entry)
        if batch.testedRules != nil { plan.inheritPrivateMediaEvidence(existing.continuation) }
        plan.direction = batch.direction
        if let more = batch.additionalDirections { plan.setMovements([batch.direction] + more) }
        plan.recordManualPairs(batch.confirmedPairs,entry:entry)
        if let pair = batch.confirmedPairs.first(where:{ $0.group != nil }),
           let post = pair.post, let group = pair.group {
            let shape = FeedContinuation.pattern(post)
            plan.route = shape.route
            plan.idKey = shape.idKey
            plan.thumbnailGroup = group
            plan.explicitThumbnailPair = true
        }
        rules.continuation = plan
        var excluded = exampleKeys
        if batch.testedRules == nil {
            excluded.formUnion(PricoveryTeachingIdentity.keys(batch.focus))
            for pair in batch.confirmedPairs {
                excluded.formUnion(PricoveryTeachingIdentity.keys(pair.poster))
                excluded.formUnion(PricoveryTeachingIdentity.keys(pair.video))
                excluded.insert(PricoveryTeachingIdentity.mediaDigest(PricoverySourceTrial.Candidate.identity(pair.actual)))
            }
        }
        let useSession = signedIn && session
        let saved = SitePrivacy.writeLesson([entry],profile:profile) {
            guard SitePrivacy.save(rules,entry,profile),
                  SitePrivacy.setTryPlay(play,page:entry,profile:profile) else { return nil as URL? }
            return model.rememberLesson(entry,session:useSession,demonstration:excluded,configuredOwner:owner)
        }
        guard let saved else { return model.message.isEmpty ? "Could not save this lesson. Your examples are still here." : model.message }
        if !batch.focus.isImage {
            let route = DiscoveryRoute.classify(method:nil,evidence:batch.focus.evidencePath,linked:batch.focus.kind != "directVideo")
            DiscoveryMemory.remember([route],direction:batch.testedRules?.continuation?.direction.rawValue,profile:profile)
        }
        let handoff = batch.testedRules == nil ? nil : verified?.verifiedCursor
        if handoff == nil { verified?.verifiedCursor?.close() }
        verified = nil
        onCollect(BrowserFeed(page:entry,profile:profile,useSession:useSession,live:nil,reviewed:batch,
                              savedOwner:saved,verifiedCursor:handoff,demonstrationKeys:excluded))
        return nil
    }

    private func checkContinuation() {
        guard work == nil, let profile, !usable.isEmpty, model.profileID == profile else { return }
        guard model.automatic else {
            status = "Turn on continuous loading in Tapes settings to check this source."
            return
        }
        verified?.verifiedCursor?.close()
        verified = nil
        let proofScanner = PortraitScanner()
        let session = signedIn
        let excluded = exampleKeys
        proofScanner.demonstrationKeys = excluded
        proofScanner.seed(model.pages)
        var rules = SitePrivacy.rules(entry,profile)
        var plan = rules.continuation ?? FeedContinuation.pattern(entry)
        plan.setMovements([direction] + additionalDirections)
        rules.continuation = plan
        proofScanner.draftRules = rules
        let token = UUID()
        request = token
        status = "Checking automatic loading…"
        work = Task { @MainActor in
            var keep = false
            defer { if !keep { proofScanner.close() }; if request == token { work = nil } }
            @MainActor func current() -> Bool {
                request == token && !Task.isCancelled && model.profileID == profile && session == signedIn &&
                    phase == .active && model.automatic
            }
            var gated = false
            _ = await proofScanner.begin(entry,profile:profile,signedIn:session,onGate:{ gated = true })
            let player = PricoverySamplePlayer()
            var evidence = PricoveryContinuationEvidence()
            var played = [PricoveryClip]()
            for round in 1...14 {
                guard current(), !gated, proofScanner.canAdvance else { break }
                let rows = await proofScanner.more(profile:profile,goal:2,maxPasses:6,requireAdvance:true,onGate:{ gated = true })
                guard current(), !gated else { break }
                for clip in rows.filter({ !$0.isImage && $0.gallery == nil }).prefix(2) {
                    let keys = PricoveryTeachingIdentity.keys(clip)
                    guard keys.isDisjoint(with:excluded), clip.live != true,
                          !model.isTeachingExcluded(clip), let url = PricoveryFeedModel.webURL(clip.url),
                          clip.kind == "directVideo" || PortraitScanner.sameListing(entry,url,detail:false) else { continue }
                    let outcome = await player.sample(url,post:clip.kind != "directVideo",model:model,profile:profile,
                                                      keep:true,session:session,entry:entry)
                    guard current() else { return }
                    guard outcome == .video, let asset = player.player.currentItem?.asset as? AVURLAsset,
                          let identity = player.resolvedIdentity,
                          !excluded.contains(PricoveryTeachingIdentity.mediaDigest(identity)),
                          !model.excluded(asset.url), clip.allowsPlayback(asset.url),
                          evidence.record(keys,asset:identity,round:round) else { continue }
                    played.append(clip)
                    status = "\(played.count) new videos played across \(evidence.rounds) loads."
                    if evidence.ready {
                        let batch = ReviewedFeed(rows:Array(played.dropLast()),focus:clip,ignored:[],
                            actual:asset.url,player:player.detach(),image:nil,replace:false,
                            direction:plan.direction,additionalDirections:plan.additionalDirections,testedRules:rules)
                        verified = BrowserFeed(page:entry,profile:profile,useSession:session,live:nil,
                                               reviewed:batch,verifiedCursor:proofScanner)
                        keep = true
                        return
                    }
                }
            }
            if current() {
                status = gated ? "This source requires access that is unavailable to Pricovery." :
                    "Automatic loading is still unverified. Review the examples or try another scan."
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(status).accessibilityIdentifier("teaching.status")
                    if work != nil {
                        ProgressView()
                        Button("Stop") { stop("Stopped. Your examples are still here.") }
                    } else {
                        if let verified {
                            Label("Automatic loading verified",systemImage:"checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Refresh Tapes to start with new posts beyond your examples.").font(.footnote)
                            Button("Refresh Tapes") {
                                guard model.automatic, verified.profile == model.profileID,
                                      verified.useSession == signedIn,
                                      verified.reviewed.player?.currentItem?.status == .readyToPlay else {
                                    stop("The playback check expired. Check automatic loading again.")
                                    return
                                }
                                if let error = save(verified.reviewed,session:verified.useSession,
                                                    play:SitePrivacy.shouldTryPlay(entry,verified.profile),purpose:.teach) {
                                    status = error
                                }
                            }.accessibilityIdentifier("teaching.refresh")
                        }
                        if !usable.isEmpty {
                            Button("Review examples") { beginReview() }
                            Button("Check automatic loading") { checkContinuation() }
                        }
                        Button(scanner?.canAdvance == true ? "Find more examples" : "Retry scan") {
                            if examples.count >= sampleLimit, sampleLimit < 600 { sampleLimit = min(600,sampleLimit + 30) }
                            startScan()
                        }.disabled(examples.count >= 600)
                    }
                    Button(gatedSource ? "Troubleshoot on site" : "Teach or troubleshoot on site") {
                        stop()
                        showWebsiteTools = true
                    }.frame(minHeight:44)
                }
                Section("Scan settings") {
                    FeedDirectionChoices(choices:movements)
                    Picker("Example limit",selection:$sampleLimit) {
                        ForEach([10,30,60,120,300,600],id:\.self) { Text(String($0)).tag($0) }
                    }
                    if signedIn { Text("Using this source’s existing session permission.").font(.footnote) }
                }.disabled(work != nil)
                Section("Media examples") {
                    if examples.isEmpty { Text("No examples yet.").foregroundStyle(.secondary) }
                    ForEach(usable) { row in
                        Button {
                            beginReview(row.clip)
                        } label: {
                            HStack {
                                PricoveryArtwork(model:model,clip:row.clip)
                                    .frame(width:48,height:60).clipped().accessibilityHidden(true)
                                Text(row.clip.displayTitle.isEmpty ? row.clip.formatName : row.clip.displayTitle)
                            }.frame(minHeight:44)
                        }.disabled(work != nil)
                    }
                }
            }
            .navigationTitle(entry.host ?? "Teach source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.cancellationAction) { Button("Close") { stop(); dismiss() } } }
        }
        .onAppear {
            guard profile == nil else { return }
            profile = model.profileID
            let existing = model.sourceMovements(owner)
            direction = existing.first ?? .auto
            additionalDirections = Array(existing.dropFirst())
            if let pairSeed, let clip = model.pages.first(where:{ $0.id == model.selected && $0.accountSource == owner.absoluteString }),
               let current = model.pairFromFeed(clip), current.seed?.id == pairSeed.id {
                currentCorrection = current
            }
            if correction == .ad || originalWebsite != nil { showWebsiteTools = true }
            else { startScan() }
        }
        .onChange(of:model.profileID) { _,_ in stop(); dismiss() }
        .onChange(of:phase) { _,value in if value != .active { stop("Scan paused. Your examples are still here.") } }
        .onChange(of:direction) { _,_ in if verified != nil { stop("Movement changed. Check automatic loading again.") } }
        .onChange(of:additionalDirections) { _,_ in if verified != nil { stop("Movement changed. Check automatic loading again.") } }
        .fullScreenCover(isPresented:$showWebsiteTools,onDismiss:{
            if let result = websiteResult {
                websiteResult = nil
                onCollect(result)
            } else if originalWebsite != nil { dismiss() }
        }) {
            if let profile {
                PricoveryBrowserView(url:entry,profileID:profile,
                    correction:correction,pairSeed:pairSeed,autoTeach:originalWebsite == nil && !gatedSource && correction != .ad,
                    startingPost:originalWebsite,retainedWeb:originalWebsite == nil ? nil : model.originalWebsiteWeb,
                    initialExamples:examples,initialIgnored:ignored,onDraft:{ report in
                        guard report.entry == entry, model.profileID == profile else { return }
                        examples = report.samples.map { observation in
                            var clip = observation.clip
                            clip.accountSource = owner.absoluteString
                            return .init(clip:clip,page:observation.page,method:observation.method,playing:observation.playing)
                        }
                        ignored = report.skipped
                        if let more = report.additionalDirections {
                            direction = report.direction
                            additionalDirections = more
                        } else if additionalDirections.isEmpty && direction == .auto {
                            direction = report.direction
                        }
                        if !examples.isEmpty { status = "\(usable.count) examples ready to review." }
                    },onRetry:{
                        guard let source = model.activeProfile.sources.first(where:{ $0.url == owner.absoluteString }),
                              model.setSession(true,source:source) else {
                            status = "Could not enable this source’s session."
                            showWebsiteTools = false
                            return
                        }
                        status = "Session allowed. Retry the source scan."
                        showWebsiteTools = false
                    },
                    sessionAllowed:{ model.browserSessionAllowed($0) },
                    onCollect:{ result in websiteResult = result; showWebsiteTools = false })
                    .environmentObject(model)
            }
        }
        .sheet(item:$review,onDismiss:{
            if openWebsiteAfterReview {
                openWebsiteAfterReview = false
                stop()
                showWebsiteTools = true
            }
        }) { report in
            if let profile {
                PricoveryFeedReview(report:report,profile:profile,useSession:signedIn,replace:false,pairSeed:pairSeed,
                    nativeOnly:true,siteTools:{ excluded in
                        ignored = excluded
                        openWebsiteAfterReview = true
                        review = nil
                    },finish:{ _,batch,session,play,purpose in
                        save(batch,session:session,play:play,purpose:purpose)
                    },demonstrate:{ _, skipped, _, _, _, _, moves in
                        direction = moves.first ?? .auto
                        additionalDirections = Array(moves.dropFirst())
                        ignored = skipped
                        review = nil
                        startScan()
                    })
                    .environmentObject(model)
            }
        }
    }
}

@MainActor
private struct PricoveryFeedReview: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @StateObject private var motion = PricoverySamplePlayer()
    let report: FeedSurvey
    let profile: UUID
    let nativeOnly: Bool
    let siteTools: ((Set<String>) -> Void)?
    let finish: (FeedObservation,ReviewedFeed,Bool,Bool,ReviewedFeedPurpose) -> String?
    let demonstrate: (URL?,Set<String>,Bool,Bool,Bool,PricoveryClip?,[FeedDirection]) -> Void
    @State private var index: Int
    @State private var useSession: Bool
    @State private var tryPlay: Bool
    @State private var replace: Bool
    @State private var direction: FeedDirection
    @State private var additionalDirections: [FeedDirection]
    private var movements: Binding<[FeedDirection]> {
        Binding(get:{ [direction] + additionalDirections },set:{ values in
            direction = values.first ?? .auto
            additionalDirections = Array(values.dropFirst())
        })
    }
    @State private var ignored = Set<String>()
    @State private var failed = Set<String>()
    @State private var picture: PricoveryImagePayload?
    @State private var checked: String?
    @State private var actual: URL?
    @State private var checking = false
    @State private var request = UUID()
    @State private var status = ""
    @State private var usePost = false
    @State private var saving = false
    @State private var pairPoster: PricoveryClip?
    @State private var stage: PairSnapshot?
    @State private var stagedPairs: [SnapshotPair]?
    @State private var retryPairs: [SnapshotPair]?
    @State private var verifiedStreams = [String:URL]()

    init(report:FeedSurvey,profile:UUID,useSession:Bool,replace:Bool,pairSeed:PricoveryClip? = nil,nativeOnly:Bool = false,
         siteTools: ((Set<String>) -> Void)? = nil,
         finish:@escaping (FeedObservation,ReviewedFeed,Bool,Bool,ReviewedFeedPurpose)->String?,
         demonstrate:@escaping (URL?,Set<String>,Bool,Bool,Bool,PricoveryClip?,[FeedDirection])->Void) {
        self.report = report
        self.profile = profile
        self.nativeOnly = nativeOnly
        self.siteTools = siteTools
        self.finish = finish
        self.demonstrate = demonstrate
        _index = State(initialValue:report.first)
        _ignored = State(initialValue:report.skipped)
        _useSession = State(initialValue:useSession)
        _replace = State(initialValue:replace)
        _pairPoster = State(initialValue:pairSeed)
        let existing = SitePrivacy.rules(report.entry,profile).continuation
        _direction = State(initialValue:report.additionalDirections != nil ? report.direction : report.direction == .auto ? (existing?.direction ?? .auto) : report.direction)
        _additionalDirections = State(initialValue:report.additionalDirections ?? existing?.additionalDirections ?? [])
        _tryPlay = State(initialValue:report.play ?? SitePrivacy.shouldTryPlay(report.entry,profile))
    }
    private var row: FeedObservation { report.samples[index] }
    private var post: URL? {
        let clip = row.clip
        let address = clip.postLink ?? (clip.linkedVideo == true ? clip.url : nil)
        guard let address, let url = PricoveryFeedModel.webURL(address),
              url.scheme == "https", url.port == nil,
              url.host?.lowercased() == report.entry.host?.lowercased(), url != report.entry else { return nil }
        return url
    }
    private var chosen: PricoveryClip {
        let current = row.clip
        guard usePost, let url = post else { return current }
        return PricoveryClip(url:url.absoluteString,title:current.title,thumbnail:current.thumbnail ?? current.url,
                              mediaEvidence:true,taught:true,linkedVideo:true,previewURLs:[current.url],
                              postLink:url.absoluteString,evidencePath:"Reviewed full post",siteLabel:current.siteLabel)
    }
    private func reset() {
        request = UUID()
        motion.reset()
        checking = false
        picture = nil
        actual = nil
        checked = nil
        status = ""
    }
    private func step(_ delta: Int) {
        reset()
        usePost = false
        index = (index + report.total + delta) % report.total
    }
    private func preview(_ token: UUID) async {
        guard token == request, phase == .active, profile == model.profileID else { return }
        let clip = chosen
        guard let url = PricoveryFeedModel.webURL(clip.url), !model.excluded(url),
              !model.excluded(URL(string:clip.stableKey) ?? url), !(model.skipLive && clip.live == true) else {
            failed.insert(row.id)
            status = "Excluded by this profile."
            return
        }
        checking = true
        defer { if token == request { checking = false } }
        if clip.isImage {
            let payload = await model.loadImage(clip)
            guard request == token, !Task.isCancelled, profile == model.profileID else { return }
            picture = payload
            if payload != nil { checked = row.id; status = clip.formatName + " loaded" }
            else { status = "Image unavailable." }
        } else {
            let youtube = PricoveryProfilePolicy.youtubePlaybackPost(clip.url,attributedPost:clip.postLink)
            let isYouTube = isYouTubePreview
            let session = useSession && (youtube ?? url).host?.lowercased() == report.entry.host?.lowercased()
            var result: PricoverySamplePlayer.Result = .unresolved
            if !isYouTube || youtube != nil {
                result = await motion.sample(youtube ?? url,post:youtube != nil || clip.kind != "directVideo",model:model,profile:profile,
                                             keep:true,session:session,entry:report.entry)
            }
            if isYouTube {
                Diagnostics.note("shorts.preview." + (result == .video ? "frames" :
                    result == .unresolved ? "noStream" : result == .timeout ? "noFrames" :
                    result == .cancelled ? "cancelled" : "playerFailed"))
            }
            guard request == token, !Task.isCancelled, profile == model.profileID else { return }
            if result != .video && result != .cancelled, !isYouTube, clip.kind != "directVideo", let post, post == url {
                status = "Checking the post’s player…"
                let options = await model.previewPost(post,entry:report.entry,profile:profile,useSession:session)
                guard request == token, !Task.isCancelled, profile == model.profileID else { return }
                for address in options.prefix(2) where clip.allowsPlayback(address) {
                    result = await motion.sample(address,post:false,model:model,profile:profile,keep:true)
                    guard request == token, !Task.isCancelled, profile == model.profileID else { return }
                    if result == .video { break }
                }
            }
            status = result.rawValue
            if result == .video, let asset = motion.player.currentItem?.asset as? AVURLAsset,
               clip.allowsPlayback(asset.url), !model.excluded(asset.url) {
                actual = asset.url
                verifiedStreams[clip.id] = asset.url
                checked = row.id
            } else {
                motion.reset()
                if isYouTube {
                    status = result == .unresolved ? "No compatible YouTube stream. Retry or choose another video." :
                        "This YouTube stream could not play. Retry or choose another video."
                } else {
                    status = nativeOnly ? "This video could not play. Retry or choose another example." : "No playable full video. Open the post or try another result."
                }
            }
        }
        if checked == nil { failed.insert(row.id) } else { failed.remove(row.id) }
    }
    private var canSave: Bool {
        !saving && !checking && checked == row.id && !ignored.contains(row.id) && model.profileID == profile
    }
    private var canOpenPairStage: Bool { !saving && !checking && model.profileID == profile && !report.samples.isEmpty }
    private func openPairStage() {
        guard canOpenPairStage else { return }
        motion.player.pause()
        stage = PairSnapshot.make(entry:report.entry,profile:profile,rows:report.samples.filter { !ignored.contains($0.id) }.map(\.clip),actual:{ clip in
            if clip.id == chosen.id, let actual { return actual }
            return verifiedStreams[clip.id] ?? model.downloadURL(clip)
        },seed:pairPoster,allowWithoutPairs:canSave && pairPoster == nil)
    }
    private func save(_ purpose: ReviewedFeedPurpose, pairs: [SnapshotPair] = []) {
        guard model.profileID == profile, !saving, canSave || (purpose == .teach && !pairs.isEmpty) else { return }
        if pairs.isEmpty && !chosen.isImage && (motion.player.status == .failed || motion.player.currentItem?.status != .readyToPlay) {
            checked = nil
            failed.insert(row.id)
            status = "Playback stopped. Retry the preview."
            return
        }
        saving = true
        let accepted = report.samples.filter {
            !ignored.contains($0.id) && !failed.contains($0.id) && $0.id != row.id &&
            ($0.clip.isImage || $0.playing || $0.clip.linkedVideo == true || $0.clip.taught == true || ($0.method != nil && $0.method == row.method))
        }
        let rejected = report.samples.filter { ignored.contains($0.id) }.map(\.clip)
        var focus = chosen
        var confirmed: String? = nil
        var resolved = actual
        if purpose == .teach, let pair = pairs.first(where:{ $0.group != nil }) ?? pairs.first {
            focus = pair.video
            focus.thumbnail = pair.poster.url
            focus.postLink = pair.post?.absoluteString ?? pair.video.postLink
            focus.linkedVideo = true
            focus.previewURLs = Array(Set((focus.previewURLs ?? []) + [pair.poster.url]).prefix(16))
            focus.evidencePath = "Explicit thumbnail → verified full video"
            confirmed = pair.group
            resolved = pair.actual
        }
        let feed = ReviewedFeed(rows:purpose == .add ? [] : accepted.map(\.clip),focus:focus,ignored:purpose == .add ? [] : rejected,actual:resolved,
                                player:purpose == .teach || actual == nil ? nil : motion.detach(),image:picture,replace:purpose == .add || nativeOnly ? false : replace,direction:direction,additionalDirections:additionalDirections,
                                confirmedThumbnailGroup:confirmed,confirmedPairs:pairs)
        let focusRow = report.samples.first(where:{ $0.clip.id == focus.id }) ?? row
        if let error = finish(focusRow,feed,useSession,tryPlay,purpose) {
            saving = false
            if purpose == .add { reset() }
            status = error
            retryPairs = purpose == .teach ? pairs : nil
        }
    }
    private var player: some View {
        ZStack {
            Color.black
            if let picture {
                PricoveryImageSurface(image:picture)
            } else if !chosen.isImage {
                VideoPlayer(player:motion.player)
            }
            if checking { ProgressView().tint(.white).allowsHitTesting(false) }
            else if checked == nil {
                Button("Retry preview",systemImage:"arrow.clockwise") { reset() }.buttonStyle(.borderedProminent)
            }
        }
        .frame(height:280).clipShape(RoundedRectangle(cornerRadius:14))
        .task(id:request) { await preview(request) }
    }
    private var isYouTubePreview: Bool {
        [chosen.url,chosen.postLink].compactMap { $0 }.compactMap(PricoveryFeedModel.webURL)
            .contains(where:PricoveryProfilePolicy.isYouTube)
    }
    private var controls: some View {
        VStack(spacing:10) {
            HStack {
                Button("Previous",systemImage:"chevron.left") { step(-1) }.labelStyle(.iconOnly)
                Spacer()
                Text("\(index+1) of \(report.total) · \(chosen.formatName)").monospacedDigit()
                Spacer()
                Button("Next",systemImage:"chevron.right") { step(1) }.labelStyle(.iconOnly)
            }.disabled(report.total < 2).frame(minHeight:40)
            Text(status.isEmpty ? "Checking playback…" : status).font(.footnote)
            if let method = row.method {
                Text(method.hasPrefix("resource:request:") ? "Player request · Check that this is the right video" :
                     report.repeated(method) ? "Same method observed on multiple posts" : "One example so far · Try another post to compare")
                    .font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Button(ignored.contains(row.id) ? "Undo exclusion" : "Exclude ad or avatar") {
                    if !ignored.insert(row.id).inserted { ignored.remove(row.id) }
                    else if report.total > 1 { step(1) }
                }
                if let post, post.absoluteString != row.clip.url {
                    Button(usePost ? "Original" : "Try full post") { reset(); usePost.toggle() }
                }
            }.buttonStyle(.bordered)
            FeedDirectionChoices(choices:movements)
            if nativeOnly {
                Button("Find more examples") { demonstrate(nil,ignored,useSession,tryPlay,false,pairPoster,movements.wrappedValue) }
                    .frame(minHeight:44)
                if !isYouTubePreview, let siteTools {
                    Button("Teach or troubleshoot on site") { siteTools(ignored) }.frame(minHeight:44)
                }
            } else {
            if !isYouTubePreview {
                HStack {
                    if let post { Button("Open post") { demonstrate(post,ignored,useSession,tryPlay,replace,pairPoster,movements.wrappedValue) } }
                    Spacer()
                    Button("Show me on the site") { demonstrate(nil,ignored,useSession,tryPlay,replace,pairPoster,movements.wrappedValue) }
                }
            }
            Divider()
            Toggle("Replace this source if the preview doesn’t match",isOn:$replace)
            Toggle("Use this profile’s website session",isOn:$useSession)
                .onChange(of:useSession) { _,_ in if !chosen.isImage && chosen.kind != "directVideo" { reset() } }
            if !chosen.isImage { Toggle("Try muted Play on future scans",isOn:$tryPlay) }
            Text("Teaching looks for unseen posts and skips these examples. Adding this post keeps your current source settings.")
                .font(.caption).foregroundStyle(.secondary)
            }
            if nativeOnly {
                Text("Teaching skips these examples when looking for new posts. Adding a post keeps your source settings.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }.font(.subheadline)
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:10) {
                    Text(report.summary).font(.caption).foregroundStyle(.secondary)
                    player
                    controls
                    if let pairs = retryPairs {
                        Button("Retry saving lesson") { save(.teach,pairs:pairs) }.disabled(saving)
                    }
                    Button("Save site lesson") { save(.teach) }.frame(minHeight:44).disabled(!canSave || pairPoster != nil)
                    Button("Pair thumbnail") { openPairStage() }.frame(minHeight:44).disabled(!canOpenPairStage)
                    Button("Add this post to Tapes",systemImage:"plus") { save(.add) }
                        .buttonStyle(.bordered).frame(minHeight:44).disabled(!canSave)
                }.padding(.horizontal)
            }
            .navigationTitle("Preview feed").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .sheet(item:$stage,onDismiss:{
            if let pairs = stagedPairs { stagedPairs = nil; save(.teach,pairs:pairs) }
        }) { snapshot in
            SnapshotPairPicker(snapshot:snapshot,findMore:{
                demonstrate(nil,ignored,useSession,tryPlay,replace,pairPoster,movements.wrappedValue)
            }) { pairs in stagedPairs = pairs; return true }
        }
        .onChange(of:phase) { _,_ in reset() }
        .onChange(of:model.profileID) { _,_ in reset(); dismiss() }
        .onDisappear { motion.reset() }
    }
}

@MainActor
private struct PricoveryBrowserView: View {
    @EnvironmentObject private var feedModel: PricoveryFeedModel
    let url: URL
    let onCollect: (BrowserFeed) -> Void
    let sessionAllowed: (URL) -> Bool
    let pairSeed: PricoveryClip?
    let autoTeach: Bool
    let initialExamples: [FeedObservation]
    let initialIgnored: Set<String>
    let onDraft: ((FeedSurvey) -> Void)?
    @State private var offeredTeaching = false
    @State private var reviewPairSeed: PricoveryClip?
    @State private var correction: PricoveryFeedModel.Correction?
    @State private var teachWithSession = false
    @State private var collecting = false
    @Environment(\.dismiss) private var dismiss
    @State private var survey: FeedSurvey?
    @State private var teachingReport: FeedSurvey?
    @State private var continuationTask: Task<Void,Never>?
    @State private var continuationID = UUID()
    @State private var testedDirection: FeedDirection?
    @State private var testedExampleCount = 0
    @State private var continuationBatch: ReviewedFeed?
    @State private var continuationCursor: PortraitScanner?
    @State private var continuationStatus = ""
    @State private var offerRefresh = false
    @State private var exampleLimit = 120
    @State private var searchTask: Task<Void,Never>?
    @State private var searchID = UUID()
    @State private var suggestedSection: PortraitScanner.SectionLink?
    @State private var web: WKWebView
    private let startingPost: URL?
    private let usesRetainedWeb: Bool
    @Environment(\.openURL) private var openURL
    @State private var showSourceTools = false
    @State private var returnToTapesAfterTools = false
    let profileID: UUID
    let onRetry: () -> Void
    @State private var started = false
    @State private var picking: Bool?
    @State private var notice = ""
    @State private var showInspector = false
    private struct LiveTeachingCheck: Decodable {
        let status: String
        var title: String? = nil
        var description: String? = nil
        var video: Bool? = nil
        var thumbnail: Bool? = nil
        var evidence: String? = nil
        var titleLabel: Bool? = nil
        var descriptionLabel: Bool? = nil
        var candidate: PricoveryClip? = nil
        var rawRole: String? = nil
        var rawVideo: Bool? = nil
        var rawThumbnail: Bool? = nil
        var matchedRoles: [String]? = nil
    }
    // Samples are in-memory digests only; neither text nor viewing URLs persist.
    private struct LiveTeachingSamples {
        var scope = ""
        var rules: [String:String] = [:]
        var confirmed: Set<String> = []
        mutating func update(scope: String, rules: [String:String]) {
            if self.scope != scope || self.rules != rules { confirmed.removeAll(); self.scope = scope; self.rules = rules }
        }
        mutating func accept(_ identity: String) -> Bool {
            guard !identity.isEmpty, confirmed.count < 3 else { return false }
            return confirmed.insert(identity).inserted
        }
    }
    @State private var liveSamples = LiveTeachingSamples()
    @State private var displayedTeachingRules: [String:String] = [:]
    @State private var tapeCheck = ""
    @State private var liveCheckFeedback = ""
    @State private var liveTeachingCheck: LiveTeachingCheck?
    @State private var liveCheckBusy = false
    @State private var liveCheckToken = UUID()
    private func checkVisibleTeaching(confirm: Bool = false) {
        guard !liveCheckBusy, let page = web.url, page == displayedURL, !web.isLoading,
              SitePrivacy.key(page,profileID) != nil, let host = page.host else { return }
        let expected = confirm ? liveTeachingCheck?.candidate.flatMap(LearnedMediaIdentity.subject) : nil
        let entry = feedEntry(from:page) ?? page
        let rules = SitePrivacy.appliedFields(page,lesson:entry,profile:profileID)
        let priorRules = displayedTeachingRules
        liveSamples.update(scope:entry.absoluteString,rules:rules)
        displayedTeachingRules = rules
        let stamp = UUID(); liveCheckToken = stamp; liveCheckBusy = true; liveTeachingCheck = nil; tapeCheck = ""; liveCheckFeedback = ""
        Task { @MainActor in
            defer { if liveCheckToken == stamp { liveCheckBusy = false } }
            await SitePrivacy.applyFields(web,page:page,profile:profileID,lesson:feedEntry(from:page))
            guard liveCheckToken == stamp, web.url == page, feedModel.profileID == profileID else { return }
            let script = """
            if(location.origin!==origin||location.href!==expectedPage)return '';
            const previous=globalThis.__pricoveryLiveCheck;
            try{globalThis.__pricoveryLiveCheck=true;return \(PortraitScanner.script.trimmingCharacters(in:.whitespacesAndNewlines));}
            finally{globalThis.__pricoveryLiveCheck=previous;}
            """
            let raw = await SitePrivacy.run(web,script,arguments:["origin":"https://" + host,"expectedPage":page.absoluteString],as:String.self)
            guard liveCheckToken == stamp, web.url == page, feedModel.profileID == profileID else { return }
            let result = raw.flatMap { try? JSONDecoder().decode(LiveTeachingCheck.self,from:Data($0.utf8)) } ?? LiveTeachingCheck(status:"Page changed or could not be read. Check again.")
            guard SitePrivacy.appliedFields(page,lesson:entry,profile:profileID) == rules else { liveCheckFeedback = "Labels changed; check again."; return }
            liveTeachingCheck = result
            if let candidate = result.candidate { tapeCheck = feedModel.teachingTapeStatus(candidate,entry:entry) }
            if confirm {
                guard priorRules == rules, let candidate = result.candidate, let expected,
                      LearnedMediaIdentity.subject(candidate) == expected,
                      result.status == "Paired to observed video", result.titleLabel == true,
                      result.title?.isEmpty == false else {
                    liveCheckFeedback = "Not confirmed: post or labels changed, or pairing is unresolved. Correct the labels and check again."; return
                }
                liveCheckFeedback = liveSamples.accept(expected) ?
                    (liveSamples.confirmed.count == 3 ? "Third distinct post matched without changing labels. Playback still unverified." : "Sample matched. Scroll to a different post, then check again.") :
                    "Already checked this post or three samples completed."
            }
        }
    }
    private var liveTeachingCheckView: some View {
        VStack(alignment:.leading,spacing:4) {
            Button("Check current post",systemImage:"scope") { checkVisibleTeaching() }
                .disabled(liveCheckBusy || savingPick || collecting || web.isLoading)
            if liveCheckBusy { ProgressView() }
            DisclosureGroup("Learned positions · \(displayedTeachingRules.count)") {
                if displayedTeachingRules.isEmpty { Text("No labels applied to this layout.") }
                ForEach(displayedTeachingRules.keys.sorted(),id:\.self) { path in
                    VStack(alignment:.leading,spacing:1) {
                        Text(SitePrivacy.Role(rawValue:displayedTeachingRules[path] ?? "")?.title ?? "Label").fontWeight(.semibold)
                        Text(path).foregroundStyle(.secondary).font(.caption2).lineLimit(2)
                    }
                }
            }
            if let result = liveTeachingCheck {
                Text(result.status).font(.subheadline.weight(.semibold))
                if let title = result.title { Text("Title" + (result.titleLabel == true ? " (labelled): " : ": ") + (title.isEmpty ? "None" : title)).lineLimit(2) }
                if result.title != nil { Text("Description" + (result.descriptionLabel == true ? " (labelled): " : ": ") + (result.description ?? "None")).lineLimit(3) }
                if let video = result.video, let thumb = result.thumbnail {
                    Text("Video: " + (video ? "Observed" : "Not verified") + " · Thumbnail: " + (thumb ? "Observed" : "None"))
                }
                DisclosureGroup("1 · Website capture") {
                    let role = result.rawRole ?? "None"
                    let video = result.rawVideo == true ? "Yes" : "No"
                    let thumbnail = result.rawThumbnail == true ? "Yes" : "No"
                    let roles = result.matchedRoles ?? []
                    let matched = roles.isEmpty ? "None" : roles.joined(separator:", ")
                    Text("Role: \(role) · Video node: \(video) · Thumbnail label: \(thumbnail)")
                    Text("Matched labels: \(matched)")
                }
                Text("2 · Extracted candidate: " + (result.evidence ?? "None")).foregroundStyle(.secondary)
                Text("3 · Tapes: " + (tapeCheck.isEmpty ? "No matching result" : tapeCheck)).foregroundStyle(.secondary)
                HStack {
                    Text(liveSamples.confirmed.count == 2 ? "Next: blind third post" : "Samples: \(liveSamples.confirmed.count)/3").fontWeight(.semibold)
                    Spacer()
                    Button("Matches") { checkVisibleTeaching(confirm:true) }
                        .disabled(liveCheckBusy || result.status != "Paired to observed video" || result.titleLabel != true || liveSamples.confirmed.count >= 3)
                    Button("Needs correction") { liveCheckFeedback = "No match recorded. Use Label this layout, then check again." }
                }
                if !liveCheckFeedback.isEmpty { Text(liveCheckFeedback).foregroundStyle(.secondary) }
                Text("Scroll to a different post and check again. Changing labels resets verification.").foregroundStyle(.secondary)
            }
        }.font(.caption).frame(maxWidth:.infinity,alignment:.leading).padding(.horizontal)
    }
    @State private var pendingReview: (page:URL,entry:URL,rules:SitePrivacy.Rules,preferred:URL,play:Bool?)?
    private func inspectorClosed() {
        guard let next = pendingReview else { return }
        pendingReview = nil
        guard web.url == next.page, feedModel.profileID == profileID else {
            notice = "The page changed. Inspect the new page."
            return
        }
        findStreams(.playing,entry:next.entry,draft:next.rules,preferred:next.preferred,play:next.play)
    }
    @StateObject private var trials = PricoverySourceTrial()
    @State private var testNext = true
    @State private var testedRows = [Int:PricoverySourceTrial.Candidate]()
    @Environment(\.scenePhase) private var browserPhase
    @State private var showLessons = false
    @State private var lessonsChanged = false
    @State private var throughPrompts = false
    @State private var evidence: [SitePrivacy.Evidence] = []
    @State private var inspectMessage = ""
    @State private var inspectVersion = UUID()
    @State private var lastPoint: CGPoint?
    @State private var targetLayer = 0
    @State private var layerTotal = 0
    @State private var temporaryHide = false
    private var inspectBinding: Binding<Bool> {
        Binding(get:{ throughPrompts },set:{ value in
            guard let page = web.url, SitePrivacy.key(page,profileID) != nil,
                  SitePrivacy.key(page,profileID) == SitePrivacy.key(displayedURL,profileID) else { return }
            SitePrivacy.setInspect(value,page:page,profile:profileID)
            throughPrompts = value
            notice = value ? "Inspecting loaded media even with popups. No page reload." : "Automatic inspection paused at prompts."
            if value { inspect() }
            else {
                inspectVersion = UUID()
                showInspector = false
                evidence = []
            }
        })
    }
    private func inspect(prompt: Bool = false, findStream: Bool = false, focus: String = "") {
        guard let page = web.url, let host = SitePrivacy.key(page,profileID),
              host == SitePrivacy.key(displayedURL,profileID) else { notice = "Open an HTTPS page first."; return }
        if displayedURL != page { showHost(page) }
        let version = UUID()
        inspectVersion = version
        evidence = []
        testedRows.removeAll()
        previewRow = nil
        labelled = SitePrivacy.fields(page,profileID)
        inspectMessage = "Reading this page…"
        showInspector = true
        Task { @MainActor in
            let rows = await SitePrivacy.inspect(web,page:page,profile:profileID,focus:focus)
            guard version == inspectVersion else { return }
            guard web.url == page else {
                inspectMessage = "The page moved. Rescan its current media."
                return
            }
            // Keep stable evidence IDs. Group the current player before older requests.
            let unsorted = rows ?? []
            evidence = unsorted.filter { $0.playing && $0.inView } + unsorted.filter { !$0.playing || !$0.inView }
            inspectMessage = rows == nil ? "This page changed or was unreadable. Rescan when it settles." :
                prompt ? "The site is displaying a prompt. These signals were already on the page. Complete any required verification in the browser." :
                "These are signals from the loaded page. A request can be a preview or an ad. Rescan after opening a post to see what changed."
            if findStream {
                let streams = evidence.filter { $0.canUse }
                let selected = streams.filter { $0.picked }
                evidence = selected + streams.filter { !$0.picked } + evidence.filter { !$0.canUse }
                let visible = streams.filter { $0.playing && $0.inView }
                let preferred: SitePrivacy.Evidence?
                if selected.count == 1 { preferred = selected.first }
                else if !focus.isEmpty { preferred = nil }
                else if visible.count == 1 { preferred = visible.first }
                else { preferred = streams.count == 1 ? streams.first : nil }
                if let preferred, preferred.canPreview { previewRow = preferred }
                inspectMessage = streams.isEmpty
                    ? "The player has no usable address yet. Test sources, tap Play on the page or label the original post link."
                    : "Check the post stream or direct video before saving. A browser object cannot play separately."
            }
            if trials.matches(page,profile:profileID), !trials.running,
               let snapshot = await PricoverySourceTrial.snapshot(web,page:page,profile:profileID),
               inspectVersion == version, web.url == page {
                for candidate in snapshot.rows where candidate.id >= 0 { testedRows[candidate.id] = candidate }
            }
        }
    }
    @State private var previewRow: SitePrivacy.Evidence?
    @State private var continueLabelling = false
    @State private var labelling: SitePrivacy.Role?
    @State private var labelled: [String:String] = [:]
    @State private var inspectorBusy = false
    @State private var openedPost: URL?
    @State private var parentListing: URL?
    private func actOnEvidence(_ row: SitePrivacy.Evidence, open: Bool) {
        guard !inspectorBusy, !collecting, let page = web.url, page == displayedURL,
              let host = page.host?.lowercased(), SitePrivacy.key(page,profileID) != nil else {
            inspectMessage = "The page changed. Rescan to see its current media."
            return
        }
        let version = inspectVersion
        inspectorBusy = true
        Task { @MainActor in
            defer { inspectorBusy = false }
            if !open {
                let status = await SitePrivacy.apply(web,url:page,profile:profileID)
                guard version == inspectVersion, showInspector else { return }
                if status == 2 || status == 3 {
                    inspectMessage = "Finish the website prompt before teaching this feed."
                    return
                }
            }
            let args: [String:Any] = ["origin":"https://" + host, "actionIndex":row.id, "action":open ? "open" : "use"]
            let raw = await SitePrivacy.run(web,SitePrivacy.inventory,arguments:args,as:String.self)
            guard version == inspectVersion, showInspector, !Task.isCancelled else { return }
            guard page == web.url, let raw, !raw.isEmpty else {
                inspectMessage = "This item changed. Rescan and select it again."
                return
            }
            if open {
                guard let link = PricoveryFeedModel.webURL(raw), link.scheme == "https",
                      link.port == nil, link.host?.lowercased() == row.openHost else {
                    inspectMessage = "This link is no longer available."
                    return
                }
                parentListing = link.host?.lowercased() == host ? page : nil
                openedPost = link
                showInspector = false
                web.load(URLRequest(url:link))
                return
            }
            guard row.canUse, let choice = try? JSONDecoder().decode(SitePrivacy.StreamChoice.self,from:Data(raw.utf8)),
                  choice.url.scheme == "https", choice.url.host?.lowercased() == row.host, choice.url.port == nil,
                  choice.url.user == nil, choice.url.password == nil, choice.method.hasPrefix("resource:"),
                  PricoveryProfilePolicy.listingURL(page) != nil else {
                inspectMessage = "Choose a direct HTTPS video or playlist."
                return
            }
            guard let entry = feedEntry(from:page) else {
                inspectMessage = "Open the feed page to teach a method."
                return
            }
            let target = openedPost == page && parentListing != nil ? page : entry
            var rules = SitePrivacy.rules(target,profileID)
            rules.media = choice.method
            rules.previewMode = "auto"
            pendingReview = (page:page,entry:entry,rules:rules,preferred:choice.url,play:nil)
            showInspector = false
        }
    }
    private func evidenceRow(_ row: SitePrivacy.Evidence) -> some View {
        VStack(alignment:.leading,spacing:6) {
            Text(String(row.id + 1) + " · " + row.kind + (row.format.isEmpty ? "" : " · " + row.format.uppercased())).font(.headline)
            Text(row.via + (row.host.isEmpty ? "" : " · " + row.host)).font(.subheadline)
            if row.playing { Label("Playing on page",systemImage:"play.fill").font(.caption.bold()).foregroundStyle(.green) }
            if row.picked && row.canUse { Label("Selected element",systemImage:"scope").font(.caption) }
            if let tested = testedRows[row.id], let verdict = trials.verdict(tested) {
                Text("Test · " + verdict).font(.caption.weight(.medium))
            }
            if let role = SitePrivacy.Role(rawValue:row.role) {
                Label(role.title,systemImage:"tag").font(.caption.bold())
            }
            if !row.connected.isEmpty && (row.playing || row.role == "video" || row.role == "photo") {
                Text("Same post · " + row.connected.compactMap { SitePrivacy.Role(rawValue:$0)?.title }
                    .joined(separator:", ")).font(.caption).foregroundStyle(.secondary)
            }
            if !row.ancestry.isEmpty { Text(row.ancestry).font(.caption.monospaced()) }
            if row.canPreview {
                Button("Preview",systemImage:"eye") { previewRow = row }
            }
            if row.changed { Text("Changed since previous scan").font(.caption).foregroundStyle(.blue) }
            if row.covered { Label("Covered by another layer",systemImage:"square.stack").font(.caption) }
            else if !row.inView && !row.ancestry.isEmpty { Text("Outside the viewport or hidden").font(.caption) }
            quickLabels(row)
            if !row.openHost.isEmpty {
                Button("Open link · " + row.openHost,systemImage:"arrow.right.circle") {
                    actOnEvidence(row,open:true)
                }
            }
            if row.canUse {
                Button("Preview as feed",systemImage:"play.rectangle") { actOnEvidence(row,open:false) }
            }
            if row.inView && !row.ancestry.isEmpty && row.kind != "Protected" {
                let media = row.kind != "Marked ad" && row.kind != "Ad slot"
                Button(media ? "Outline media" : "Outline ad layer",systemImage:"scope") {
                    guard web.url == displayedURL else { inspectMessage = "Page changed. Rescan to continue."; return }
                    showInspector = false
                    beginPick(media)
                    pick(.zero,media:media,evidenceIndex:row.id)
                }
            }
        }
        .buttonStyle(.borderless)
        .disabled(inspectorBusy)
    }

    @State private var afterPreview: SitePrivacy.Evidence?
    @State private var outlineAfterPreview = false
    @State private var testAfterPreview = false
    private func finishPreview() {
        defer { afterPreview = nil; outlineAfterPreview = false; testAfterPreview = false }
        if testAfterPreview { testSources(); return }
        guard let item = afterPreview, web.url == displayedURL, showInspector else { return }
        if outlineAfterPreview {
            showInspector = false
            beginPick(true)
            pick(.zero,media:true,evidenceIndex:item.id)
        } else { actOnEvidence(item,open:false) }
    }
    @ViewBuilder private func quickLabels(_ row: SitePrivacy.Evidence) -> some View {
        if row.inView && !row.ancestry.isEmpty && row.kind != "Protected" {
            Menu("Label this element") {
                ForEach(SitePrivacy.Role.allCases,id:\.rawValue) { field in
                    Button(field.title) {
                        guard web.url == displayedURL else { inspectMessage = "Page changed. Rescan."; return }
                        showInspector = false
                        beginPick(true,field:field)
                        if !field.isText { pick(.zero,media:true,evidenceIndex:row.id) }
                    }
                }
            }
        }
    }
    private func testSources() {
        guard !collecting, !inspectorBusy, let page = web.url, page == displayedURL,
              !web.isLoading, SitePrivacy.key(page,profileID) != nil else {
            inspectMessage = "Wait for this page to finish, then rescan."
            return
        }
        showInspector = false
        continueLabelling = false
        trials.start(web,page:page,profile:profileID,advance:testNext,model:feedModel)
    }
    private func keepVerified(_ method: PricoverySourceTrial.Method, play: Bool) {
        guard !inspectorBusy, !collecting, !trials.running, let page = web.url,
              page == displayedURL, trials.matches(page,profile:profileID),
              PricoveryProfilePolicy.listingURL(page) != nil else { return }
        let stamp = inspectVersion
        inspectorBusy = true
        Task { @MainActor in
            defer { inspectorBusy = false }
            let now = await PricoverySourceTrial.snapshot(web,page:page,profile:profileID)
            guard stamp == inspectVersion, showInspector, web.url == page else { return }
            guard let entry = feedEntry(from:page), let match = now?.rows.first(where:{
                $0.method == method.id && $0.host == method.host && method.played.contains($0.token)
            }) else {
                inspectMessage = "This tested stream has changed. Test the current post before saving."
                return
            }
            let target = openedPost == page && parentListing != nil ? page : entry
            var rules = SitePrivacy.rules(target,profileID)
            rules.media = method.id
            rules.previewMode = "auto"
            pendingReview = (page:page,entry:entry,rules:rules,preferred:match.url,play:play)
            showInspector = false
            trials.stop(clear:true)
        }
    }
    private var trialBar: some View {
        VStack(spacing:4) {
            Text(trials.message).font(.footnote).multilineTextAlignment(.center)
            HStack {
                if trials.running {
                    ProgressView().controlSize(.small)
                    if trials.checkingPage {
                        Button("Check now") { trials.checkNow() }
                    } else { Button("Stop") { trials.stop() } }
                } else {
                    Button("Clear tests") { trials.stop(clear:true) }
                }
                Spacer()
                Button(trials.running ? "Stop and review" : "Results") {
                    trials.stop()
                    inspect()
                }.fontWeight(.semibold)
            }
        }.padding(.horizontal).padding(.vertical,6)
    }
    private func report(_ method: PricoverySourceTrial.Method) -> some View {
        VStack(alignment:.leading,spacing:6) {
            Text(method.name).font(.headline)
            Text(method.host).font(.caption).foregroundStyle(.secondary)
            Text(method.verdict).font(.subheadline.weight(.medium))
            Text("Before \(method.before.count) · After \(method.after.count) · New \(method.after.subtracting(method.before).count)")
            Text("\(method.played.count) of \(method.attempts.count) addresses played · \(method.timedOut.count) timed out")
            if !method.played.isEmpty {
                if let example = evidence.first(where:{ row in
                    guard let tested = testedRows[row.id] else { return false }
                    return row.canPreview && tested.method == method.id && method.played.contains(tested.token)
                }) {
                    Button("Preview tested video",systemImage:"play.rectangle") { previewRow = example }
                }
                Button("Preview this method",systemImage:"play.rectangle") { keepVerified(method,play:SitePrivacy.shouldTryPlay(displayedURL,profileID)) }
                if trials.methods.count > 1 {
                    Button("Discard other tests",systemImage:"minus.circle") { trials.discardOthers(method.id) }
                }
            }
        }.font(.footnote).buttonStyle(.borderless).disabled(inspectorBusy || trials.running)
    }
    @ViewBuilder private var trialSection: some View {
        Section {
            Button(trials.remaining > 0 ? "Test more sources" : "Test sources",systemImage:"play.circle") { testSources() }
                .disabled(inspectorBusy || trials.running || collecting)
            Toggle("Check the next two positions",isOn:$testNext)
            if trials.matches(displayedURL,profile:profileID), !trials.message.isEmpty {
                Text(trials.message).font(.subheadline)
                if !trials.action.isEmpty { Text(trials.action).font(.footnote) }
                if trials.remaining > 0 { Text("\(trials.remaining) more candidates in the last scan").font(.caption) }
                ForEach(trials.ranked) { method in report(method) }
                Button("Clear test results") { trials.stop(clear:true) }
            }
        } header: { Text("Playback test") } footer: {
            Text("Tests up to 12 new candidates per pass, including up to three post lookups. Native samples start muted. May press your labelled Play button, scroll the page and affect site history. Tap the site yourself if needed. Results accumulate for this layout. A second post needs a different ID and media. Clear to retry. Only Keep changes a source.")
        }
    }
    @ViewBuilder private var filterControls: some View {
        Toggle("Inspect behind popups",isOn:inspectBinding)
        Button("Hide Distracting Items",systemImage:"eye.slash") {
            showInspector = false
            startVisualPicker()
        }
        Button("Show Hidden Items",systemImage:"arrow.counterclockwise") { reveal("restore") }
    }
    private var browserInspector: some View {
        NavigationStack {
            List {
                Section(SitePrivacy.filterLabel) { filterControls }
                Section {
                    Text(inspectMessage).font(.footnote).foregroundStyle(.secondary)
                    Button("Rescan this page",systemImage:"arrow.clockwise") { inspect() }.disabled(inspectorBusy)
                    fieldMenu
                    if !labelled.isEmpty {
                        Text("Labels · " + SitePrivacy.Role.allCases.filter { labelled.values.contains($0.rawValue) }
                            .map { $0.title }.joined(separator:", ")).font(.footnote)
                    }
                    if inspectorBusy { ProgressView("Checking the selected item…") }
                } footer: {
                    Text("Label a repeating post first, then its fields. Preview plays a muted stream when available. Rescan reads the page again. Labels remember positions for this source without saving names or text from the page.")
                }
                trialSection
                Section("Loaded signals · \(evidence.count)") {
                    if evidence.isEmpty { Text("No media signals yet. Play a video or scroll, then rescan.") }
                    ForEach(evidence) { row in evidenceRow(row) }
                }
                Section {
                    Button("Teach a media location",systemImage:"scope") { showInspector = false; beginPick(true) }
                    Button("Inspect an overlay",systemImage:"square.stack") { showInspector = false; beginPick(false) }
                }
            }
            .navigationTitle("Media inspector").navigationBarTitleDisplayMode(.inline)
            .sheet(item:$previewRow,onDismiss:finishPreview) { row in
                PricoveryEvidencePreview(web:web,profileID:profileID,page:displayedURL,rows:evidence,selected:row,
                    use:{ item in afterPreview = item; outlineAfterPreview = false; previewRow = nil },
                    outline:{ item in afterPreview = item; outlineAfterPreview = true; previewRow = nil },
                    testPage:{ testAfterPreview = true; previewRow = nil })
            }
            .onDisappear { if previewRow == nil { inspectVersion = UUID(); evidence = []; testedRows = [:]; afterPreview = nil } }
            .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { showInspector = false } } }
        }
    }

    @State private var confirmRetry = false
    @State private var protection: Bool
    @State private var displayedURL: URL
    @State private var canUndoHide = false
    @State private var hasLesson = false
    @State private var previewMode = "auto"
    @State private var teachingMode = "auto"
    init(url: URL, profileID: UUID, correction: PricoveryFeedModel.Correction? = nil, pairSeed: PricoveryClip? = nil, autoTeach: Bool = false,
         startingPost: URL? = nil, retainedWeb: WKWebView? = nil, initialExamples: [FeedObservation] = [], initialIgnored: Set<String> = [],
         onDraft: ((FeedSurvey) -> Void)? = nil, onRetry: @escaping () -> Void,
         sessionAllowed: @escaping (URL) -> Bool, onCollect: @escaping (BrowserFeed) -> Void) {
        _correction = State(initialValue:correction)
        self.sessionAllowed = sessionAllowed
        self.pairSeed = pairSeed
        self.autoTeach = autoTeach
        self.initialExamples = initialExamples
        self.initialIgnored = initialIgnored
        self.onDraft = onDraft
        _reviewPairSeed = State(initialValue:pairSeed)
        self.url = url
        self.startingPost = startingPost
        usesRetainedWeb = retainedWeb != nil
        self.profileID = profileID
        _displayedURL = State(initialValue: startingPost ?? url)
        _openedPost = State(initialValue: startingPost == url ? nil : startingPost)
        _parentListing = State(initialValue: startingPost != nil && startingPost != url ? url : nil)
        self.onRetry = onRetry
        self.onCollect = onCollect
        let config = WKWebViewConfiguration()
        config.websiteDataStore = PricoverySessions.store(profileID: profileID)
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .audio
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        _web = State(initialValue: retainedWeb ?? WKWebView(frame: .zero, configuration: config))
        _throughPrompts = State(initialValue:SitePrivacy.inspecting(url,profileID))
        _protection = State(initialValue: SitePrivacy.rules(url, profileID).enabled)
    }
    private func showHost(_ current: URL) {
        liveCheckToken = UUID(); liveCheckBusy = false; liveTeachingCheck = nil
        if !trials.message.isEmpty, !trials.accept(current,profile:profileID) { trials.stop(clear:true) }
        labelling = nil
        visualMode = false
        visualBusy = false
        mediaHandoff = nil
        if current != openedPost { openedPost = nil; parentListing = nil }
        let rules = SitePrivacy.rules(current, profileID)
        if current != displayedURL {
            continueLabelling = false
            evidence = []
            inspectVersion = UUID()
            showInspector = false
        }
        displayedURL = current
        throughPrompts = SitePrivacy.inspecting(current,profileID)
        protection = rules.enabled
        canUndoHide = !rules.hidden.isEmpty
        labelled = SitePrivacy.fields(current,profileID)
        hasLesson = rules.media != nil
        previewMode = rules.previewMode ?? "auto"
        if !collecting && !showReview { survey = nil }
        clearPick()
        picking = nil
        guard autoTeach, !offeredTeaching, !collecting,
              let original = PricoveryProfilePolicy.listingURL(url),
              PricoveryProfilePolicy.listingURL(current) == original else { return }
        offeredTeaching = true
        let launch = searchID
        Task { @MainActor in
            for _ in 0..<12 where web.isLoading {
                do { try await Task.sleep(nanoseconds:100_000_000) } catch { return }
            }
            guard !Task.isCancelled, launch == searchID, web.url == current, !web.isLoading,
                  browserPhase == .active, !showInspector, !showReview, !visualMode,
                  picking == nil, feedModel.profileID == profileID else { return }
            findStreams(.manual,entry:original)
        }
    }
    private func changeRules(_ change: (inout SitePrivacy.Rules) -> Void) {
        guard let current = web.url, SitePrivacy.key(current, profileID) != nil,
              SitePrivacy.key(current, profileID) == SitePrivacy.key(displayedURL, profileID) else {
            notice = "Wait for an HTTPS page to finish loading."
            return
        }
        var rules = SitePrivacy.rules(current, profileID)
        let before = rules
        change(&rules)
        let edited = rules.media != before.media || rules.previewMode != before.previewMode || rules.continuation != before.continuation
        guard SitePrivacy.save(rules, current, profileID,publishMethod:edited) else { notice = "Could not save this rule."; return }
        showHost(current)
        Task {
            let ready = await SitePrivacy.install(web, url: current, profile: profileID)
            guard web.url == current else { return }
            notice = ready ? (edited ? "Playback method saved for this source and profile." : "Saved for this site and profile.") : "Some network filters are unavailable."
            web.reload()
        }
    }
    private func refreshLessons() {
        guard lessonsChanged, let page = web.url else { return }
        lessonsChanged = false
        trials.stop(clear:true)
        showHost(page)
        Task { @MainActor in
            _ = await SitePrivacy.install(web,url:page,profile:profileID)
            if web.url == page { web.reload() }
        }
    }
    private var fieldMenu: some View {
        Menu {
            Section("Text labels") {
                ForEach(SitePrivacy.Role.allCases.filter(\.isText),id:\.rawValue) { role in
                    Button(role.title) {
                        showInspector = false
                        beginPick(true,field:role)
                    }
                }
            }
            Section("Layout labels for this source") {
                ForEach(SitePrivacy.Role.allCases.filter { !$0.isText },id:\.rawValue) { role in
                    Button(role.title) {
                        showInspector = false
                        beginPick(true,field:role)
                    }
                }
            }
            if !labelled.isEmpty {
                Menu("Forget a label") {
                    ForEach(SitePrivacy.Role.allCases.filter { labelled.values.contains($0.rawValue) },id:\.rawValue) { role in
                        Button(role.title,role:.destructive) { forget(role) }
                    }
                }
            }
        } label: { Label("Label this layout",systemImage:"tag") }
        .disabled(savingPick || inspectorBusy || collecting)
    }
    private func forget(_ role: SitePrivacy.Role) {
        guard let page = web.url, page == displayedURL else { return }
        let target = SitePrivacy.labelScope(page,entry:feedEntry(from:page))
        let current = SitePrivacy.fields(target,profileID)
        let next = current.filter { $0.value != role.rawValue }
        guard SitePrivacy.storeFields(next,page:target,profile:profileID) else {
            notice = "Could not remove the label."
            inspectMessage = notice
            return
        }
        labelled = next
        displayedTeachingRules = SitePrivacy.appliedFields(page,lesson:feedEntry(from:page),profile:profileID)
        liveSamples.update(scope:(feedEntry(from:page) ?? page).absoluteString,rules:displayedTeachingRules)
        feedModel.invalidateTeachingMetadata(page: target)
        liveCheckToken = UUID(); liveCheckBusy = false; liveTeachingCheck = nil
        notice = role.title + " labels removed for this layout."
        Task { @MainActor in
            if target == page { await SitePrivacy.applyFields(web,page:page,profile:profileID) }
            else { _ = await SitePrivacy.apply(web,url:page,profile:profileID,lesson:target,passive:true) }
            if showInspector, web.url == page { inspect() }
        }
    }
    private func saveLabel(_ field: SitePrivacy.Role, path: String, page: URL, host: String, token: UUID, text: String? = nil) async {
        let target = SitePrivacy.labelScope(page,entry:feedEntry(from:page))
        var fields = SitePrivacy.fields(target,profileID)
        let args: [String:Any] = ["origin":"https://" + host,"expectedPage":page.absoluteString,"selector":path,"role":field.rawValue,"fields":fields,"expectedText":text ?? ""]
        let result = await SitePrivacy.run(web,SitePrivacy.labelSelection,arguments:args,as:String.self)
        guard token == pickToken, page == web.url, picking == true, labelling == field,
              text == nil ? path == selectedBox?.selector :
                 (path == inspectedCandidate?.selector && text == inspectedCandidate?.text) else { return }
        guard let key = result, !key.isEmpty else {
            example = text == nil ? "Choose a matching element. Try another layer or move the slider to its parent." :
                "That text changed. Scan the page text and choose it again."
            return
        }
        fields[key] = field.rawValue
        guard SitePrivacy.storeFields(fields,page:target,profile:profileID) else {
            example = "Could not save this label. Remove unused labels and try again."
            return
        }
        labelled = fields
        displayedTeachingRules = SitePrivacy.appliedFields(page,lesson:feedEntry(from:page),profile:profileID)
        liveSamples.update(scope:(feedEntry(from:page) ?? page).absoluteString,rules:displayedTeachingRules)
        feedModel.invalidateTeachingMetadata(page: target)
        liveCheckToken = UUID(); liveCheckBusy = false; liveTeachingCheck = nil
        clearPick()
        picking = nil
        labelling = nil
        notice = "Saved " + field.title + "."
        continueLabelling = true
        if target == page {
            await SitePrivacy.applyFields(web,page:page,profile:profileID)
        } else {
            _ = await SitePrivacy.apply(web,url:page,profile:profileID,lesson:target,passive:true)
        }
    }
    private var privacyMenu: some View {
        Menu {
            Section("Inspect this site") {
                Button("Media inspector",systemImage:"waveform.path.ecg") { inspect() }
                Button("Check current post",systemImage:"scope") { continueLabelling = true; checkVisibleTeaching() }
                streamMenu
                Button("Website lessons",systemImage:"square.stack.3d.up") { showLessons = true }
                fieldMenu
            }
            Section("Tapes") {
                Button("Teach media location", systemImage: "scope") { beginPick(true) }
                Picker("Video thumbnails",selection:Binding(get:{ previewMode },set:{ value in
                    changeRules { $0.previewMode = value }
                })) {
                    Text("Detect previews automatically").tag("auto")
                    Text("Thumbnails are previews · Open full videos").tag("linked")
                    Text("Use inline videos").tag("inline")
                }.pickerStyle(.menu)
                if hasLesson {
                    Button("Forget media location", systemImage: "xmark.circle") { changeRules { $0.media = nil; $0.continuation = nil } }
                }
                Button("Preview this page as a source", systemImage: "bookmark") {
                    guard let page = web.url, let clean = PricoveryProfilePolicy.feedEntry(start:page,current:page) else {
                        notice = "Choose a standard HTTPS page to save its address."
                        return
                    }
                    showHost(page)
                    findStreams(.automatic,entry:clean)
                }
                Button("Use session and retry discovery", systemImage: "arrow.clockwise") { confirmRetry = true }
                    .disabled(SitePrivacy.key(url, profileID) == nil || SitePrivacy.key(url, profileID) != SitePrivacy.key(displayedURL, profileID))
            }
            Section(SitePrivacy.filterLabel) {
                filterControls
                Button("Always hide an element", systemImage: "shield.slash") { beginPick(false) }
                if canUndoHide {
                    Button("Undo last hide", systemImage: "arrow.uturn.backward") {
                        changeRules { if !$0.hidden.isEmpty { $0.hidden.removeLast() } }
                    }
                }
                if hasLesson || canUndoHide || previewMode != "auto" {
                    Button("Reset element choices", systemImage: "eraser") {
                        changeRules { $0.hidden = []; $0.media = nil; $0.previewMode = nil; $0.continuation = nil }
                    }
                }
                Button(protection ? "Disable filters for this site" : "Enable filters for this site", systemImage: "shield") {
                    changeRules { $0.enabled.toggle() }
                }
            }
        } label: { Image(systemName: protection ? "shield.lefthalf.filled" : "shield.slash") }
        .accessibilityLabel("Site privacy and media tools")
    }
    // Selecting a visible layer is independent of parsing media and saving rules.
    // The isolated WebKit world owns the exact nodes and their undo history.
    private struct VisualResult: Decodable {
        let boxes: [PickedRect]
        let count: Int
        let changed: Bool
    }
    @State private var visualMode = false
    @State private var visualBusy = false
    @State private var hiddenLayers = 0
    @State private var mediaHandoff: String?
    private func startVisualPicker() {
        guard let page = web.url, ["http","https"].contains(page.scheme?.lowercased() ?? ""),
              page.host != nil else { notice = "Open a page first."; return }
        web.endEditing(true)
        showHost(page)
        visualMode = true
        survey = nil
        lastPoint = nil
        reveal("count")
    }
    private func finishVisualPicker() {
        clearPick()
        visualMode = false
        visualBusy = false
        lastPoint = nil
        notice = hiddenLayers > 0 ? "Items hidden. Use Show Hidden Items to restore them." : ""
    }
    private func reveal(_ command: String, at point: CGPoint? = nil) {
        guard !visualBusy, let page = web.url, let host = page.host?.lowercased(),
              let scheme = page.scheme?.lowercased(), ["https","http"].contains(scheme),
              let previous = displayedURL.host?.lowercased(), previous == host,
              page.scheme == displayedURL.scheme, page.port == displayedURL.port else { return }
        if command == "hide" && selectedBox == nil { return }
        if let point { lastPoint = point }
        let here = lastPoint ?? .zero
        let origin = scheme + "://" + host + (page.port.map { ":" + String($0) } ?? "")
        let args: [String:Any] = ["origin":origin, "command":command, "selection":selectedBox?.selector ?? "",
            "px":Double(here.x / max(1,web.bounds.width)), "py":Double(here.y / max(1,web.bounds.height))]
        let stamp = UUID()
        pickToken = stamp
        visualBusy = true
        Task { @MainActor in
            let raw = await SitePrivacy.run(web,SitePrivacy.visualPicker,arguments:args,as:String.self)
            guard stamp == pickToken else { return }
            visualBusy = false
            choices = []
            pickLevel = 0
            guard web.url == page, let raw,
                  let result = try? JSONDecoder().decode(VisualResult.self,from:Data(raw.utf8)) else {
                notice = "Page changed. Tap the cover again."
                return
            }
            displayedURL = page
            choices = result.boxes
            hiddenLayers = result.count
            if command == "restore" { notice = "Hidden items restored."; return }
            if command == "hide" && !result.changed { notice = "Page moved. Check the new selection."; return }
            if command == "hide" { notice = "Tap another item or choose Use media."; return }
            notice = result.boxes.isEmpty ? "Tap an item, then tap Hide." : ""
        }
    }
    private func useVisibleElement() {
        guard let box = selectedBox, let page = web.url, !visualBusy else { return }
        guard page == displayedURL, SitePrivacy.key(page,profileID) != nil else {
            notice = "Open the current HTTPS page to save a media location."
            return
        }
        let identifier = box.selector
        finishVisualPicker()
        beginPick(true)
        mediaHandoff = identifier
    }
    private var visualControls: some View {
        VStack(spacing:4) {
            HStack(spacing:12) {
                Text(hiddenLayers == 0 ? "Hide Distracting Items" : String(hiddenLayers) + " hidden")
                    .font(.subheadline.weight(.semibold)).lineLimit(1)
                Spacer()
                Button("Browse elements",systemImage:"slider.horizontal.3") {
                    finishVisualPicker()
                    beginPick(false)
                    temporaryHide = true
                    scanLabelText(nil)
                }.font(.subheadline)
            }
            HStack(spacing:10) {
                Text("Child")
                Slider(value:$pickLevel,in:0...Double(max(1,choices.count - 1)),step:1)
                    .accessibilityLabel("Element level").disabled(choices.count < 2)
                Text("Parent")
                Button("Hide") { reveal("hide") }
                    .buttonStyle(.borderedProminent).disabled(selectedBox == nil)
                    .accessibilityLabel("Hide selected layer")
            }.font(.subheadline)
            Text(notice.isEmpty ? "Tap Hide to show what’s underneath." : notice)
                .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                .frame(maxWidth:.infinity,minHeight:36,alignment:.leading)
        }
        .padding(.horizontal,16).disabled(visualBusy)
    }

    private func findStream() {
        guard !savingPick, !collecting, !trials.running else { return }
        let focus = picking == true ? selectedBox?.selector ?? "" : ""
        clearPick()
        picking = nil
        continueLabelling = false
        inspect(findStream:true,focus:focus)
    }
    @State private var textCandidates: [PricoveryElementCandidate] = []
    @State private var inspectionPosition = 0.0
    @State private var scanningText = false
    @State private var showingTextCandidates = false
    @State private var textSearchQuery = ""
    @State private var textSearchRevision = UUID()
    @FocusState private var textSearchFocused: Bool

    private var inspectedCandidate: PricoveryElementCandidate? {
        let index = Int(inspectionPosition.rounded())
        return showingTextCandidates && textCandidates.indices.contains(index) ? textCandidates[index] : nil
    }

    private func scanLabelText(_ field: SitePrivacy.Role?) {
        guard !savingPick, let page = web.url, page == displayedURL,
              let host = page.host, !web.isLoading else { return }
        let stamp = pickToken
        let search = UUID(), query = textSearchQuery
        textSearchRevision = search
        showingTextCandidates = true
        scanningText = true
        textCandidates = []
        inspectionPosition = 0
        choices = []
        Task { @MainActor in
            let raw = await SitePrivacy.run(web,SitePrivacy.textLabelCandidates,
                arguments:["origin":"https://" + host,"scanMode":field?.isText == true ? "text" : "elements","searchText":field?.isText == true ? query : ""],as:String.self)
            guard stamp == pickToken, search == textSearchRevision, page == web.url, labelling == field, showingTextCandidates else { return }
            textCandidates = raw.flatMap { try? JSONDecoder().decode([PricoveryElementCandidate].self,from:Data($0.utf8)) } ?? []
            scanningText = false
        }
    }

    private func outlineCandidate(_ item: PricoveryElementCandidate) async {
        guard let page = web.url, page == displayedURL, let host = page.host else { return }
        let stamp = pickToken
        choices = []
        let expected = labelling?.isText == true ? item.text : ""
        let args = ["origin":"https://" + host,"expectedPage":page.absoluteString,"selector":item.selector,"expectedText":expected]
        let raw = await SitePrivacy.run(web,SitePrivacy.outlineInspectionCandidate,arguments:args,as:String.self)
        guard stamp == pickToken, page == web.url, inspectedCandidate?.id == item.id, !Task.isCancelled else { return }
        if let raw, let box = try? JSONDecoder().decode(PickedRect.self,from:Data(raw.utf8)) {
            choices = [box]
            pickLevel = 0
            pickedPath = item.selector
            example = ""
        } else {
            example = "This element moved. Scan again or select it directly."
        }
    }

    private var elementBrowser: some View {
        VStack(spacing:4) {
            if labelling?.isText == true {
                HStack {
                    TextField("Type visible text",text:$textSearchQuery)
                        .focused($textSearchFocused).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.search).onSubmit { textSearchFocused = false; scanLabelText(labelling) }
                        .onChange(of:textSearchQuery) { _,_ in
                            textSearchRevision = UUID()
                            textCandidates = []
                            choices = []
                            scanningText = false
                        }
                        .disabled(savingPick).accessibilityIdentifier("teaching.text.query")
                    Button("Search") { textSearchFocused = false; scanLabelText(labelling) }
                        .disabled(savingPick).accessibilityIdentifier("teaching.text.search")
                }.frame(minHeight:44)
            }
            HStack {
                Button(showingTextCandidates ? "Scan again" : "Browse elements",systemImage:"text.magnifyingglass") {
                    scanLabelText(labelling)
                }.disabled(scanningText || savingPick)
                if showingTextCandidates {
                    Button("Select visually") {
                        clearPick()
                    }.disabled(savingPick)
                }
            }.frame(minHeight:44)
            if showingTextCandidates {
                if scanningText { ProgressView() }
                else if textCandidates.isEmpty { Text("No matching elements here.").font(.caption) }
                else {
                    PricoveryElementSlider(candidates:textCandidates,position:$inspectionPosition,label:"Page elements")
                        .disabled(savingPick)
                }
            }
        }
        .task(id:(inspectedCandidate?.id ?? "") + "|" + textSearchRevision.uuidString) {
            guard let item = inspectedCandidate else { return }
            await outlineCandidate(item)
        }
    }
    private var selectionControls: some View {
        VStack(spacing:4) {
            if let box = selectedBox {
                let name = picking == true ? "Media" : "Hide"
                Text("\(name) · \(box.tag) · \(Int(pickLevel) + 1) of \(choices.count)").font(.footnote.weight(.semibold))
            } else { Text(notice).font(.footnote).lineLimit(2) }
            if picking == true, let field = labelling {
                Label(field.title,systemImage:"tag").font(.headline)
                Text(example.isEmpty ? (field == .binding ?
                    "Choose text that identifies the same post on its thumbnail and video cards." :
                    "Choose an element on the page. Only its position is saved for this source.") : example)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(3)
            } else if picking == true {
                Picker("Video thumbnails",selection:$teachingMode) {
                    Text("Auto").tag("auto")
                    Text("Full links").tag("linked")
                    Text("Inline").tag("inline")
                }.pickerStyle(.segmented).disabled(savingPick)
                Button("Find stream",systemImage:"waveform.path.ecg") { findStream() }
                    .disabled(savingPick).font(.subheadline)
                Toggle("Use this browser session for this source",isOn:$teachWithSession)
                    .font(.footnote).disabled(savingPick)
                Text(!example.isEmpty ? example : teachingMode == "linked" ? "Open the full video linked to each preview." :
                     teachingMode == "inline" ? "Use the media playing on this page." : "Choose Full links if thumbnails play previews.")
                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
            } else {
                HStack {
                    Text("Child")
                    Slider(value:$pickLevel,in:0...Double(max(1,choices.count - 1)),step:1)
                        .accessibilityLabel("Element level").disabled(choices.count < 2 || savingPick)
                    Text("Parent")
                }.font(.caption)
            }
            if picking == true && (labelling == .thumbnail || (labelling == nil && teachingMode == "linked")) {
                Button("Match thumbnail and video by text",systemImage:"text.magnifyingglass") {
                    beginPick(true,field:.binding)
                }.font(.subheadline).disabled(savingPick)
            }
            elementBrowser
            HStack {
                Button("Layer \(targetLayer + 1) of \(max(1,layerTotal))") {
                    if let point = lastPoint, let media = picking { pick(point,media:media,depth:(targetLayer + 1) % max(1,layerTotal)) }
                }.disabled(lastPoint == nil || layerTotal < 2 || savingPick)
                if picking == false { Toggle("Temporary hide",isOn:$temporaryHide).font(.footnote) }
                else if choices.count > 1 {
                    Slider(value:$pickLevel,in:0...Double(choices.count - 1),step:1).accessibilityLabel("Media or parent container")
                }
            }.font(.footnote)
        }.frame(minHeight:picking == true ? 178 : 104).padding(.horizontal,16)
        .task(id:(selectedBox?.selector ?? "") + "|" + teachingMode + pickToken.uuidString) {
            example = ""
            matchCount = nil
            guard let box = selectedBox, picking == true, labelling == nil else { return }
            do { try await Task.sleep(nanoseconds:140_000_000) } catch { return }
            await previewSelection(box,mode:teachingMode)
        }
    }
    @ViewBuilder private var pickOverlay: some View {
        if visualMode || picking != nil {
            let mode = picking == true
            GeometryReader { geo in
                ZStack(alignment:.topLeading) {
                    Color.clear.contentShape(Rectangle()).gesture(SpatialTapGesture().onEnded {
                        if visualMode { reveal("pick",at:$0.location) }
                        else { pick($0.location,media:mode) }
                    })
                    if let rect = selectedBox {
                        let color: Color = mode ? .green : .cyan
                        Rectangle().fill(color.opacity(0.22))
                            .overlay(Rectangle().strokeBorder(.black,lineWidth:5))
                            .overlay(Rectangle().strokeBorder(color,lineWidth:3))
                            .frame(width:geo.size.width*CGFloat(rect.width),height:geo.size.height*CGFloat(rect.height))
                            .offset(x:geo.size.width*CGFloat(rect.x),y:geo.size.height*CGFloat(rect.y))
                            .allowsHitTesting(false)
                    }
                }.onChange(of:geo.size) { _,_ in
                    visualBusy = false
                    // The keyboard resizes this viewport while the user types a query.
                    // Text confirmation uses the exact DOM identity, not stale geometry.
                    if labelling?.isText != true || !showingTextCandidates {
                        clearPick()
                        notice = "Tap the target again."
                    }
                }
            }
        }
    }

    private struct PickedRect: Decodable, Equatable {
        let selector: String
        let tag: String
        let x,y,width,height: Double
        func samePosition(_ previous: PickedRect) -> Bool {
            selector == previous.selector && abs(x-previous.x) < 0.015 && abs(y-previous.y) < 0.015 &&
            abs(width-previous.width) < 0.015 && abs(height-previous.height) < 0.015
        }
    }
    @State private var example = ""
    @State private var matchCount: Int?
    @State private var choices: [PickedRect] = []
    @State private var pickLevel = 0.0
    @State private var pickToken = UUID()
    @State private var pickedPath = ""
    @State private var savingPick = false
    private var selectedBox: PickedRect? {
        let i = Int(pickLevel.rounded())
        return choices.indices.contains(i) ? choices[i] : nil
    }
    private func clearPick() {
        example = ""
        matchCount = nil
        choices = []
        textCandidates = []
        scanningText = false
        showingTextCandidates = false
        textSearchQuery = ""
        textSearchRevision = UUID()
        textSearchFocused = false
        pickLevel = 0
        pickToken = UUID()
        pickedPath = ""
        savingPick = false
    }
    private func boxes(for path: String, on host: String, media: Bool) async -> [PickedRect] {
        let args: [String:Any] = ["origin":"https://" + host, "media":media, "selector":path,"includeParents":true]
        guard let json = await SitePrivacy.run(web,SitePrivacy.targetBox,arguments:args,as:String.self),
              let result = try? JSONDecoder().decode([PickedRect].self,from:Data(json.utf8)) else { return [] }
        return result
    }
    private func beginPick(_ media: Bool, field: SitePrivacy.Role? = nil) {
        guard let current = web.url, SitePrivacy.key(current, profileID) != nil else {
            notice = "Open a standard HTTPS page to teach this profile."
            return
        }
        showHost(current)
        labelling = field
        teachWithSession = sessionAllowed(current)
        teachingMode = SitePrivacy.rules(current,profileID).previewMode ?? "auto"
        lastPoint = nil
        layerTotal = 0
        targetLayer = 0
        temporaryHide = !protection
        picking = media
        notice = field.map { "Tap the " + $0.title.lowercased() + "." } ??
            (media ? "Tap a video, image or media link." : "Tap an ad, then adjust the highlighted area.")
        if let field, field.isText { scanLabelText(field) }
    }
    private func pick(_ point: CGPoint, media: Bool, depth: Int = 0, evidenceIndex: Int = -1, visualID: String = "") {
        guard !savingPick, let current = web.url, let host = current.host?.lowercased(),
              SitePrivacy.key(current,profileID) != nil,
              SitePrivacy.key(current,profileID) == SitePrivacy.key(displayedURL,profileID),
              web.bounds.width > 0, web.bounds.height > 0 else { return }
        if current != displayedURL {
            guard evidenceIndex < 0 else { notice = "This item changed. Rescan in Media inspector."; return }
            displayedURL = current
        }
        clearPick()
        lastPoint = visualID.isEmpty ? point : nil
        targetLayer = depth
        let token = pickToken
        let args: [String:Any] = ["px":Double(point.x / web.bounds.width), "py":Double(point.y / web.bounds.height),
                                  "origin":"https://" + host, "media":media,"targetDepth":depth,"evidenceIndex":evidenceIndex,"visualID":visualID,
                                  "fieldRole":media ? (labelling?.rawValue ?? "") : ""]
        Task {
            let path = await SitePrivacy.run(web,SitePrivacy.picker,arguments:args,as:String.self) ?? ""
            let layers = await SitePrivacy.run(web,"Number(globalThis.__pricoveryLayerCount || 0)",as:Int.self) ?? 0
            let result: [PickedRect] = path.isEmpty || path.count > 800 ? [] : await boxes(for:path,on:host,media:media)
            guard token == pickToken, current == web.url, picking == media else { return }
            layerTotal = evidenceIndex >= 0 || !visualID.isEmpty ? 0 : layers
            guard !result.isEmpty else {
                if !visualID.isEmpty {
                    picking = nil
                    notice = "This layer has no reusable path. Choose a loaded video in Media inspector."
                    inspect()
                    return
                }
                if evidenceIndex >= 0 {
                    notice = "This item changed, is outside the page or belongs to a protected prompt. Rescan or tap a different target."
                    return
                }
                notice = layers > 1 ? "No target on this layer. Switch layers below." : "No accessible target. Try Media inspector or complete the prompt."
                return
            }
            pickedPath = path
            choices = result
            notice = ""
        }
    }
    // Compare the selected structural rule with every matching card on this
    // document. Restore the active isolated-world values even on JS errors.
    private func previewSelection(_ box: PickedRect, mode: String) async {
        guard picking == true, let page = web.url, page == displayedURL, let host = page.host?.lowercased() else { return }
        let token = pickToken
        let wrapper = """
        if (location.origin !== origin) return -1;
        const old = [globalThis.__pricoveryMedia,globalThis.__pricoveryMode];
        try {
            globalThis.__pricoveryMedia = selector;
            globalThis.__pricoveryMode = mode;
            const result = JSON.parse(\(PortraitScanner.script.trimmingCharacters(in:.whitespacesAndNewlines)));
            return result.items.filter(n=>n.taught===true).length;
        } finally {
            [globalThis.__pricoveryMedia,globalThis.__pricoveryMode]=old;
        }
        """
        let data: [String:Any] = ["origin":"https://" + host,"selector":box.selector,"mode":mode]
        let count = await SitePrivacy.run(web,wrapper,arguments:data,as:Int.self)
        guard token == pickToken, web.url == page, box == selectedBox, teachingMode == mode, !Task.isCancelled else { return }
        matchCount = count
        example = count.map { $0 > 0 ? "\($0) media matches · " + box.tag : "No direct match. Try Find stream or press Play on the page." } ?? "Could not read the selection."
    }
    private func confirmPick() {
        guard !savingPick, let media = picking, let current = web.url,
              let host = current.host?.lowercased(), SitePrivacy.key(current,profileID) != nil else { return }
        // Explicit typed choice must match the same visible text/selector on this
        // exact page; a covering layer cannot invalidate its DOM identity.
        if media, let field = labelling, field.isText, let candidate = inspectedCandidate, !scanningText {
            guard current == displayedURL else { clearPick(); return }
            let token = pickToken
            savingPick = true
            Task {
                defer { if token == pickToken { savingPick = false } }
                await saveLabel(field,path:candidate.selector,page:current,host:host,token:token,text:candidate.text)
            }
            return
        }
        guard let box = selectedBox else { return }
        guard current == displayedURL else {
            clearPick()
            notice = "The page changed. Tap the target again."
            return
        }
        let token = pickToken
        savingPick = true
        Task {
            defer { if token == pickToken { savingPick = false } }
            let live = await boxes(for:pickedPath,on:host,media:media)
            guard token == pickToken, media == picking else { return }
            guard current == web.url, live.contains(where:{ $0.samePosition(box) }) else {
                clearPick()
                notice = "Page changed. Tap the target again."
                return
            }
            let path = box.selector
            if media, let field = labelling {
                let text = field.isText ? inspectedCandidate?.text : nil
                await saveLabel(field,path:path,page:current,host:host,token:token,text:text)
                return
            }
            var rules = SitePrivacy.rules(current, profileID)
            if !media && temporaryHide {
                let script = """
                if (location.origin!==origin) return false;
                const target=document.querySelector(selector);
                if(!target||!target.contains(globalThis.__pricoveryTarget))return false;
                const state=globalThis.__pricoveryVisual??={stack:[],active:new Map(),seq:0};
                const style=target.style;
                state.stack.push({node:new WeakRef(target),value:style.getPropertyValue('display'),priority:style.getPropertyPriority('display')});
                style.setProperty('display','none','important');
                return true;
                """
                let ok = await SitePrivacy.run(web,script,arguments:["origin":"https://" + host,"selector":path],as:Bool.self)
                guard token == pickToken, web.url == current else { return }
                if ok == true { clearPick(); picking = nil; notice = "Hidden until reload. Undo in the picker." }
                else { notice = "The target changed. Tap it again." }
                return
            }
            if media {
                await previewSelection(box,mode:teachingMode)
                guard token == pickToken, current == web.url, box == selectedBox, media == picking else { return }
                if (matchCount ?? 0) <= 0 {
                    example = rules.media == nil ? "No file on this element. Tap Find stream or start the video." : "No matches. The previous working rule was kept."
                    return
                }
                rules.media = path
                rules.previewMode = teachingMode
                guard let entry = feedEntry(from:current) else { notice = "Open the listing to scan a feed."; return }
                clearPick()
                picking = nil
                findStreams(.playing,entry:entry,draft:rules,session:teachWithSession)
                return
            }
            if !rules.hidden.contains(path) { rules.hidden = Array((rules.hidden + [path]).suffix(24)) }
            guard SitePrivacy.save(rules,current,profileID,publishMethod:false) else { notice = "Could not save this selection."; return }
            showHost(current)
            Diagnostics.note(media ? "privacy.media" : "privacy.hide")
            let status = await SitePrivacy.apply(web, url: current, profile: profileID)
            guard status != 3 && status != 2 else {
                notice = "Selection saved. Complete the website prompt to continue."
                if SitePrivacy.inspecting(current,profileID) { inspect(prompt:true) }
                return
            }
            notice = "Hidden on this site. Undo from the shield."
        }
    }
    private func sectionAlert(_ section: PortraitScanner.SectionLink) -> Alert {
        Alert(title: Text("Explore \(section.name)?"),
              message: Text("This site links to a possible short-video section."),
              primaryButton: .default(Text("Open section")) {
                  if let url = URL(string: section.url) { _ = web.load(URLRequest(url: url)) }
              },
              secondaryButton: .cancel(Text("Stay here")) {
                  notice = "You can keep scanning this page."
              })
    }

    private var browserContent: some View {
        VStack(spacing: 0) {
            if started {
                PricoveryWebSurface(web:web,url:startingPost ?? url,profile:profileID,retained:usesRetainedWeb,onVisit:showHost)
                    .overlay { pickOverlay }
            } else { ProgressView() }
            if picking == nil && !visualMode && !showInspector && !trials.message.isEmpty { trialBar }
            if visualMode { visualControls }
            else if picking != nil {
                selectionControls.task(id:mediaHandoff) {
                    guard let identifier = mediaHandoff else { return }
                    await Task.yield()
                    guard !Task.isCancelled, picking == true, mediaHandoff == identifier else { return }
                    mediaHandoff = nil
                    pick(.zero,media:true,visualID:identifier)
                }
            }
            else if collecting {
                HStack {
                    ProgressView()
                    Text(notice).font(.footnote).lineLimit(2)
                    if manual, let report = teachingReport, report.total > 0 {
                        Button("Review examples") { finishManual = true }.disabled(finishManual)
                    }
                    if manual {
                        Menu {
                            Picker("Review after",selection:$exampleLimit) {
                                ForEach([10,30,60,120,300,600],id:\.self) { Text("\($0) examples").tag($0) }
                            }
                            Toggle("Use this profile’s website session",isOn:$teachWithSession)
                        } label: { Image(systemName:"slider.horizontal.3").frame(minWidth:44,minHeight:44) }
                        .accessibilityLabel("Teaching settings")
                    }
                }.padding(8)
                if manual, !continuationStatus.isEmpty {
                    Text(continuationStatus).font(.footnote).foregroundStyle(continuationBatch == nil ? Color.secondary : Color.green)
                    if continuationBatch != nil { Button("Refresh Tapes with new videos") { refreshVerifiedTapes() }.frame(minHeight:44) }
                }
            }
            else if let result = survey, !continueLabelling { surveyControls(result) }
            else if continueLabelling {
                VStack(spacing:6) {
                    Text(notice).font(.footnote).lineLimit(2)
                    liveTeachingCheckView
                    HStack {
                        fieldMenu
                        Spacer()
                        streamMenu
                        Button("Done") { continueLabelling = false; notice = "" }
                    }
                }.padding(.horizontal)
            }
            else if let lesson = correction, displayedURL.host?.lowercased() == url.host?.lowercased() {
                VStack(spacing:4) {
                    Text(pairSeed != nil ? "Find streams, choose the matching video and confirm the thumbnail pair." : lesson == .thumbnail ? "Find a preview, then select its card or full link." : "Find the ad, then select the layer to hide in this profile.")
                        .font(.footnote).multilineTextAlignment(.center)
                    HStack {
                        Button("Cancel") { correction = nil; reviewPairSeed = nil }
                        Spacer()
                        if let poster = reviewPairSeed {
                            Button("Find matching video") {
                                guard let page = web.url, page == displayedURL, let entry = feedEntry(from:page), !web.isLoading else {
                                    notice = "Wait for the original HTTPS page to finish loading."
                                    return
                                }
                                correction = nil
                                findStreams(.manual,entry:entry,navigate:FeedPairPolicy.post(poster,entry:entry))
                            }.buttonStyle(.borderedProminent).frame(minHeight:44)
                        } else {
                            Button(lesson == .thumbnail ? "Pick full link" : "Pick ad layer") {
                                guard let page = web.url, page == displayedURL, SitePrivacy.key(page,profileID) != nil else {
                                    notice = "Wait for the original HTTPS page to finish loading."
                                    return
                                }
                                beginPick(true)
                                if lesson == .thumbnail { teachingMode = "linked" }
                                else { labelling = .ad }
                                correction = nil
                            }.buttonStyle(.borderedProminent)
                        }
                    }
                    if !notice.isEmpty { Text(notice).font(.footnote) }
                }.padding(.horizontal)
            }
            else if !notice.isEmpty { Text(notice).font(.footnote).padding(6) }

        }
        .task {
            guard !started else { return }
            if !(await SitePrivacy.install(web, url: url, profile: profileID)) { notice = "Network ad blocking unavailable." }
            started = true
        }
    }

    private var browserDialogs: some View {
        browserContent
        .confirmationDialog("Use this profile’s website session for extraction from " + (url.host ?? "this website") + "?", isPresented: $confirmRetry, titleVisibility: .visible) {
            Button("Enable session and retry") { onRetry() }
            Button("Cancel", role: .cancel) {}
        }
        .alert("I can keep loading new videos",isPresented:$offerRefresh) {
            Button("Refresh Tapes") { refreshVerifiedTapes() }
            Button("Keep teaching",role:.cancel) {}
        } message: {
            Text("Five new videos played across at least three automatic loads. Refresh this source and return to Tapes?")
        }
        .onChange(of:teachWithSession) { _,_ in stopContinuationCheck() }
        .alert(item: $suggestedSection) { sectionAlert($0) }
    }

    private var browserPanels: some View {
        browserDialogs
        .onDisappear {
            if let draft = teachingReport ?? survey, draft.total > 0, feedModel.profileID == profileID {
                onDraft?(draft)
            }
            cancelSearch()
            if !showInspector { trials.stop(clear:true) }
        }
        .onChange(of:browserPhase) { _,phase in if phase != .active { pauseTeaching(); trials.stop() } }
        .onChange(of:feedModel.profileID) { _,new in
            if new != profileID { cancelSearch(); trials.stop(clear:true); dismiss() }
        }
        .sheet(isPresented:$showSourceTools,onDismiss:{
            if returnToTapesAfterTools { dismiss() }
        }) {
            PricoverySourceWorkspace(model:feedModel,source:feedModel.browserOwner ?? url) {
                returnToTapesAfterTools = true
            }
        }
        .sheet(isPresented:$showInspector,onDismiss:inspectorClosed) { browserInspector }
        .sheet(isPresented:$showReview,onDismiss:leaveReview) { reviewSheet }
        .sheet(isPresented:$showLessons,onDismiss:refreshLessons) {
            NavigationStack {
                PricoveryLessons(profile:profileID,pages:[displayedURL],site:displayedURL.host?.lowercased()) {
                    lessonsChanged = true
                }
                .toolbar { ToolbarItem(placement:.cancellationAction) { Button("Done") { showLessons = false } } }
            }
        }
    }

    var body: some View {
        NavigationStack {
            browserPanels
            .navigationTitle(displayedURL.host ?? "Browse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .primaryAction) { privacyMenu.disabled(visualBusy || savingPick || trials.running || collecting) }
                ToolbarItemGroup(placement: .bottomBar) {
                    if trials.running {
                        Text("Testing sources").font(.footnote)
                    } else if visualMode {
                        Button("Done") { finishVisualPicker() }.disabled(visualBusy)
                        Spacer()
                        Button("Undo",systemImage:"arrow.uturn.backward") { reveal("undo") }
                            .disabled(hiddenLayers == 0 || visualBusy)
                            .accessibilityValue(String(hiddenLayers) + " hidden")
                        Spacer()
                        Button("Use media") { useVisibleElement() }.fontWeight(.semibold)
                            .disabled(selectedBox == nil || visualBusy)
                    } else if let mode = picking {
                        Button("Cancel") { clearPick(); picking = nil; notice = "" }
                        Spacer()
                        Button { confirmPick() } label: { Image(systemName:"checkmark").fontWeight(.bold) }
                            .accessibilityLabel(mode ? (labelling == nil ? "Preview media location" : "Save label") : "Confirm block")
                            .disabled((selectedBox == nil && !(labelling?.isText == true && inspectedCandidate != nil && !scanningText)) || savingPick)
                    } else {
                    Button { web.goBack() } label: { Image(systemName: "chevron.left") }.accessibilityLabel("Back")
                    Spacer()
                    Button { startVisualPicker() } label: { Image(systemName:"eye.slash") }
                        .accessibilityLabel("Hide Distracting Items")
                        .disabled(collecting)
                    Spacer()
                    if collecting { Button("Stop") { pauseTeaching() } }
                    else { streamMenu.fontWeight(.semibold) }
                    Spacer()
                    Menu {
                        Button("Reload",systemImage:"arrow.clockwise") { web.reload() }
                        Button("Source controls",systemImage:"slider.horizontal.3") { showSourceTools = true }
                        Button("Label this layout",systemImage:"tag") { beginPick(true,field:.post) }
                    } label: { Image(systemName:"ellipsis.circle") }
                    .accessibilityLabel("Source tools")
                    .disabled(collecting)
                    Button {
                        if let current = web.url, let page = PricoveryProfilePolicy.listingURL(current) {
                            openURL(page)
                        }
                    } label: { Image(systemName:"safari") }
                    .accessibilityLabel("Open in browser")
                    .disabled(web.url == nil || collecting)
                    }
                }
            }
        }
    }
    private func feedEntry(from page: URL) -> URL? {
        var parent = openedPost == page ? parentListing : nil
        // A regular watch page opened from the listing can be the first
        // observation. Do not learn another watch page as its parent.
        if parent == nil, let back = web.backForwardList.backItem?.url,
           let listing = PricoveryProfilePolicy.feedEntry(start:back,current:back),
           listing == PricoveryProfilePolicy.listingURL(url),
           FeedSurvey.detail(page,from:listing) != nil,
           !PricoveryFeedModel.queryFeed(listing),
           listing.path.range(of:#"/(login|auth|oauth|signin|watch|video|shorts|reels?)/.+"#,options:.regularExpression) == nil {
            parent = listing
        }
        return PricoveryProfilePolicy.feedEntry(start:url,current:page,parent:parent)
    }
    @State private var showReview = false
    @State private var manual = false
    @State private var finishManual = false
    @State private var demonstrateAgain = false
    @State private var openForDemo: URL?
    @State private var approved: BrowserFeed?
    @State private var replaceUnmatched = true
    private var streamMenu: some View {
        Menu("Find streams") {
            Button("Auto scan",systemImage:"arrow.up.arrow.down") { findStreams() }
            Button("Playing now",systemImage:"play.rectangle") { findStreams(.playing) }
            Button("Follow my taps and swipes",systemImage:"hand.tap") { findStreams(.manual) }
        }.disabled(collecting || trials.running || savingPick || inspectorBusy)
    }
    private func surveyControls(_ result: FeedSurvey) -> some View {
        VStack(spacing:6) {
            Text(result.summary).font(.footnote.weight(.semibold))
            if result.interrupted { Text("Finish the site prompt, then continue teaching.").font(.caption) }
            else if result.total == 0 { Text("No media examples yet. Play a video or continue teaching.").font(.caption) }
            if !notice.isEmpty { Text(notice).font(.caption) }
            HStack {
                fieldMenu
                Spacer()
                Button("Inspect") { inspect() }
                Spacer()
                Button("Continue teaching") { findStreams(.manual,entry:result.entry,seed:result) }
                if result.total > 0 {
                    Spacer()
                    Button("Preview") { showReview = true }
                }
            }.font(.subheadline)
        }.padding(8)
    }
    private var reviewSheet: some View {
        Group {
            if let report = survey, report.total > 0 {
                PricoveryFeedReview(report:report,profile:profileID,useSession:teachWithSession,replace:replaceUnmatched,pairSeed:reviewPairSeed,
                    finish:{ row,batch,session,play,purpose in
                        approve(report,row:row,batch:batch,session:session,play:play,purpose:purpose)
                    },demonstrate:{ post,ignored,session,play,replace,poster,moves in
                        reviewPairSeed = poster
                        var continuation = report
                        continuation.direction = moves.first ?? .auto
                        continuation.additionalDirections = Array(moves.dropFirst())
                        continuation.skipped = ignored
                        continuation.play = play
                        survey = continuation
                        teachWithSession = session
                        replaceUnmatched = replace
                        openForDemo = post
                        demonstrateAgain = true
                        showReview = false
                    })
                    .environmentObject(feedModel)
            }
        }
        .onAppear { web.setAllMediaPlaybackSuspended(true,completionHandler:nil) }
    }
    private func leaveReview() {
        if let batch = approved {
            approved = nil
            onCollect(batch)
            return
        }
        web.setAllMediaPlaybackSuspended(false,completionHandler:nil)
        if demonstrateAgain, let report = survey {
            demonstrateAgain = false
            let link = openForDemo
            openForDemo = nil
            findStreams(.manual,entry:report.entry,play:report.play,session:teachWithSession,navigate:link,seed:report)
        }
    }
    private func approve(_ report: FeedSurvey, row: FeedObservation, batch: ReviewedFeed, session: Bool, play: Bool, purpose: ReviewedFeedPurpose) -> String? {
        guard approved == nil, profileID == feedModel.profileID, browserPhase == .active,
              let page = web.url, page == report.page,
              PortraitScanner.sameListing(report.entry,page,detail:false),
              !web.isLoading, report.id == survey?.id,
              let clean = PricoveryProfilePolicy.feedEntry(start:report.entry,current:report.entry),
              batch.focus.isImage ? batch.image != nil : batch.actual != nil else {
            return "The page changed. Reopen this preview to teach the current page."
        }
        if purpose == .add {
            let owner = feedModel.browserOwner ?? clean
            guard feedModel.canInstallReviewed(batch,owner:owner) else {
                return "This post could not be added. Check playback or choose another example."
            }
            approved = BrowserFeed(page:clean,profile:profileID,useSession:false,live:nil,reviewed:batch,
                                   savedOwner:owner,itemOnly:true)
            showReview = false
            return nil
        }
        let detail = FeedSurvey.detail(row.page,from:clean)
        let linked = detail != nil && PricoveryProfilePolicy.feedEntry(start:clean,current:row.page) != clean
        let target = linked ? (detail ?? clean) : clean
        let original = SitePrivacy.rules(target,profileID)
        var rules = original
        if let draft = report.draft, batch.focus.url == row.clip.url, row.clip.taught == true || report.preferred?.absoluteString == row.clip.url {
            rules.media = draft.media
            rules.previewMode = draft.previewMode
        } else if let method = row.method, batch.focus.url == row.clip.url, method.hasPrefix("resource:"), !batch.focus.isImage {
            rules.media = method
            rules.previewMode = "auto"
        } else if batch.focus.linkedVideo == true && !linked {
            rules.media = nil
            rules.previewMode = "linked"
        }
        let oldListing = SitePrivacy.rules(clean,profileID)
        var listing = oldListing
        let distinct = linked && SitePrivacy.layoutID(clean,profile:profileID) != SitePrivacy.layoutID(target,profile:profileID)
        let address = batch.focus.postLink.flatMap { URL(string:$0) } ?? detail ??
            (batch.focus.linkedVideo == true ? URL(string:batch.focus.url) : nil)
        var plan = FeedContinuation.learn(entry:clean,post:address,motion:batch.direction)
        plan.thumbnailGroup = oldListing.continuation?.thumbnailGroup
        plan.inheritPrivateMediaEvidence(oldListing.continuation)
        let manualOnly = purpose == .teach && !batch.confirmedPairs.isEmpty && batch.confirmedThumbnailGroup == nil
        if manualOnly {
            plan = oldListing.continuation ?? FeedContinuation.learn(entry:clean,post:nil,motion:batch.direction)
            plan.direction = batch.direction
        }
        if !manualOnly, let address, !batch.focus.isImage, address != clean,
           (linked || rules.previewMode == "linked" || batch.focus.linkedVideo == true),
           PortraitScanner.sameListing(clean,address,detail:false) {
            plan.thumbnailGroup = FeedContinuation.cardGroup(address) ?? plan.thumbnailGroup
        }
        if let group = batch.confirmedThumbnailGroup, purpose == .teach,
           let address, FeedContinuation.cardGroup(address) == group {
            let shape = FeedContinuation.pattern(address)
            guard shape.safe, !shape.route.isEmpty else { return "The thumbnail pair needs an identifiable post. Review the match." }
            plan.route = shape.route; plan.idKey = shape.idKey
            plan.thumbnailGroup = group; plan.explicitThumbnailPair = true
            // Use the narrow per-post relationship rather than treating every photo as a video.
            if !distinct { rules.previewMode = "auto" }
        } else if !plan.route.isEmpty && plan.thumbnailGroup == oldListing.continuation?.thumbnailGroup {
            plan.explicitThumbnailPair = oldListing.continuation?.explicitThumbnailPair
        }
        if manualOnly {
            rules.previewMode = original.previewMode
            rules.media = original.media
        }
        if let tested = batch.testedRules {
            plan = tested.continuation ?? plan
            plan.inheritPrivateMediaEvidence(oldListing.continuation)
            rules.media = tested.media
            rules.previewMode = tested.previewMode
        }
        if let more = batch.additionalDirections { plan.setMovements([batch.direction] + more) }
        plan.recordManualPairs(batch.confirmedPairs,entry:clean)
        if distinct {
            if !manualOnly { listing.media = nil }
            listing.previewMode = manualOnly ? oldListing.previewMode : plan.explicitThumbnailPair == true ? "auto" : "linked"
            listing.continuation = plan
        } else { rules.continuation = plan }
        let oldPlay = SitePrivacy.shouldTryPlay(target,profileID)
        var demonstration: Set<String>? = nil
        if purpose == .teach {
            var keys = teachingExamples(report)
            if batch.testedRules == nil { keys.formUnion(PricoveryTeachingIdentity.keys(batch.focus)) }
            for pair in batch.confirmedPairs {
                keys.formUnion(PricoveryTeachingIdentity.keys(pair.poster))
                keys.formUnion(PricoveryTeachingIdentity.keys(pair.video))
                keys.insert(PricoveryTeachingIdentity.mediaDigest(PricoverySourceTrial.Candidate.identity(pair.actual)))
            }
            if batch.testedRules == nil, let actual = batch.actual {
                keys.insert(PricoveryTeachingIdentity.mediaDigest(PricoverySourceTrial.Candidate.identity(actual)))
            }
            demonstration = keys
        }
        let savedOwner = SitePrivacy.writeLesson([clean,target],profile:profileID) {
            guard (rules == original || SitePrivacy.save(rules,target,profileID)),
                  (!distinct || SitePrivacy.save(listing,clean,profileID)),
                  (batch.focus.isImage || play == oldPlay || SitePrivacy.setTryPlay(play,page:target,profile:profileID)) else {
                return nil as URL?
            }
            let owner = feedModel.browserOwner.flatMap { feedModel.entryURL($0) == clean ? $0 : nil }
            return feedModel.rememberLesson(clean,session:session,demonstration:demonstration,configuredOwner:owner)
        }
        guard let owner = savedOwner else { return "Could not save this lesson. Your selection is still available." }
        let keep = session && (page == clean || PricoveryProfilePolicy.feedEntry(start:clean,current:page) == clean)
        if purpose == .teach {
            trials.stop(clear:true)
            if !batch.focus.isImage {
                let route = DiscoveryRoute.classify(method:row.method,evidence:batch.focus.evidencePath,
                    linked:batch.focus.kind != "directVideo")
                DiscoveryMemory.remember([route],direction:batch.testedRules?.continuation?.direction.rawValue,profile:profileID)
            }
        }
        let verifiedCursor = batch.testedRules == nil ? nil : continuationCursor
        if verifiedCursor != nil { continuationCursor = nil }
        approved = BrowserFeed(page:clean,profile:profileID,useSession:session,live:keep ? web : nil,
                               reviewed:batch,savedOwner:owner,verifiedCursor:verifiedCursor,demonstrationKeys:demonstration)
        showReview = false
        return nil
    }
    private func teachingExamples(_ report: FeedSurvey) -> Set<String> {
        var keys = report.observedExampleKeys
        keys.formUnion(report.demonstrationPosts.map(PricoveryTeachingIdentity.postDigest))
        keys.formUnion(report.demonstrationMedia.map(PricoveryTeachingIdentity.mediaDigest))
        for sample in report.samples { keys.formUnion(PricoveryTeachingIdentity.keys(sample.clip)) }
        return keys
    }
    private func stopContinuationCheck() {
        continuationID = UUID()
        continuationTask?.cancel()
        continuationTask = nil
        testedDirection = nil
        testedExampleCount = 0
        continuationBatch = nil
        continuationCursor?.close()
        continuationCursor = nil
        continuationStatus = ""
        offerRefresh = false
    }
    private func checkContinuation(_ report: FeedSurvey, id: UUID) {
        guard UserDefaults.standard.object(forKey:"pricovery.continuous") as? Bool != false,
              !report.interrupted, report.samples.filter(\.playing).count >= 2 else { return }
        if testedDirection != nil && testedDirection != report.direction { stopContinuationCheck() }
        guard continuationTask == nil, continuationBatch == nil,
              testedDirection != report.direction || report.total >= testedExampleCount + 4 else { return }
        let entry = report.entry, session = teachWithSession
        let browser = PortraitScanner()
        browser.demonstrationKeys = teachingExamples(report)
        browser.seed(feedModel.pages)
        var rules = report.draft ?? SitePrivacy.rules(entry,profileID)
        var plan = rules.continuation ?? FeedContinuation.pattern(entry)
        plan.direction = report.direction
        if let more = report.additionalDirections { plan.setMovements([report.direction] + more) }
        if let sample = report.samples.last(where:{ $0.playing && report.repeated($0.method) }),
           let method = sample.method, method.hasPrefix("resource:") {
            rules.media = method
            rules.previewMode = "auto"
            if let post = sample.clip.postLink.flatMap(URL.init(string:)) {
                let pattern = FeedContinuation.pattern(post)
                if !pattern.route.isEmpty { plan.route = pattern.route; plan.idKey = pattern.idKey }
            }
        }
        rules.continuation = plan
        browser.draftRules = rules
        testedDirection = report.direction
        testedExampleCount = report.total
        continuationStatus = "Checking automatic loading…"
        let checkID = continuationID
        continuationTask = Task { @MainActor in
            var retained = false
            defer {
                if !retained { browser.close() }
                if continuationID == checkID { continuationTask = nil }
            }
            var gated = false
            @MainActor func valid() -> Bool {
                !Task.isCancelled && searchID == id && continuationID == checkID &&
                    collecting && browserPhase == .active && feedModel.profileID == profileID && teachWithSession == session &&
                    UserDefaults.standard.object(forKey:"pricovery.continuous") as? Bool != false
            }
            _ = await browser.begin(entry,profile:profileID,signedIn:session,onGate:{ gated = true })
            let player = PricoverySamplePlayer()
            var proof = PricoveryContinuationEvidence()
            var verified = [(clip:PricoveryClip, asset:String)]()
            for round in 1...14 {
                guard valid(), browser.canAdvance, !gated else { break }
                if let teachingReport { browser.demonstrationKeys.formUnion(teachingExamples(teachingReport)) }
                let rows = await browser.more(profile:profileID,goal:2,maxPasses:6,requireAdvance:true,onGate:{ gated = true })
                guard valid(), !gated else { break }
                for clip in rows.filter({ !$0.isImage && $0.gallery == nil }).prefix(2) {
                    let keys = PricoveryTeachingIdentity.keys(clip)
                    guard keys.isDisjoint(with:browser.demonstrationKeys),
                          feedModel.library?.recent(key:clip.stableKey,profile:profileID) != true,
                          let url = PricoveryFeedModel.webURL(clip.url),
                          !feedModel.excluded(url), clip.live != true,
                          clip.kind == "directVideo" || PortraitScanner.sameListing(entry,url,detail:false) else { continue }
                    let outcome = await player.sample(url,post:clip.kind != "directVideo",model:feedModel,profile:profileID,
                                                      keep:true,session:session,entry:entry)
                    guard valid(), let current = teachingReport, outcome == .video,
                          let actual = (player.player.currentItem?.asset as? AVURLAsset)?.url,
                          let identity = player.resolvedIdentity, !feedModel.excluded(actual),
                          clip.allowsPlayback(actual) else { continue }
                    let excluded = teachingExamples(current)
                    proof.exclude(excluded,assets:current.demonstrationMedia)
                    verified.removeAll {
                        !PricoveryTeachingIdentity.keys($0.clip).isDisjoint(with:excluded) ||
                            current.demonstrationMedia.contains($0.asset)
                    }
                    guard keys.isDisjoint(with:excluded), !current.demonstrationMedia.contains(identity),
                          proof.record(keys,asset:identity,round:round) else { continue }
                    verified.append((clip,identity))
                    continuationStatus = "\(verified.count) new videos played · \(proof.rounds) automatic loads"
                    guard proof.ready else { continue }
                    continuationBatch = ReviewedFeed(rows:verified.dropLast().map(\.clip),focus:clip,ignored:[],
                        actual:actual,player:player.detach(),image:nil,replace:false,direction:plan.direction,additionalDirections:plan.additionalDirections,
                        testedRules:rules,testedAssets:Set(verified.map(\.asset)))
                    continuationCursor = browser
                    retained = true
                    offerRefresh = true
                    return
                }
            }
            if valid() {
                continuationStatus = gated ? "Automatic loading hit a site prompt." : "Automatic loading is still unverified. Keep teaching or review."
            }
        }
    }
    private func refreshVerifiedTapes() {
        guard UserDefaults.standard.object(forKey:"pricovery.continuous") as? Bool != false,
              let report = teachingReport, let batch = continuationBatch,
              let actual = batch.actual, batch.player?.currentItem?.status == .readyToPlay,
              !feedModel.excluded(actual), batch.testedAssets.isDisjoint(with:report.demonstrationMedia),
              (batch.rows + [batch.focus]).allSatisfy({
                  PricoveryTeachingIdentity.keys($0).isDisjoint(with:teachingExamples(report))
              }) else {
            stopContinuationCheck()
            notice = "The examples changed. Keep teaching to check again."
            return
        }
        survey = report
        let row = FeedObservation(clip:batch.focus,page:report.entry,method:nil,playing:true)
        if let error = approve(report,row:row,batch:batch,session:teachWithSession,
                               play:SitePrivacy.shouldTryPlay(report.entry,profileID),purpose:.teach) {
            continuationStatus = error
        } else {
            cancelSearch()
            leaveReview()
        }
    }
    private func pauseTeaching() {
        if let latest = teachingReport { survey = latest }
        cancelSearch()
        notice = (survey?.total ?? 0) > 0 ? "Scan stopped. Your examples are still here." : "Scan stopped. Continue teaching or retry."
    }
    private func cancelSearch() {
        stopContinuationCheck()
        teachingReport = nil
        searchID = UUID()
        searchTask?.cancel()
        searchTask = nil
        if collecting { notice = "Search stopped." }
        collecting = false
        finishManual = false
    }
    private func findStreams(_ mode: FeedScanMode = .automatic, entry requested: URL? = nil,
                             draft: SitePrivacy.Rules? = nil, preferred: URL? = nil, play: Bool? = nil,
                             session: Bool? = nil, navigate: URL? = nil, seed: FeedSurvey? = nil) {
        guard !collecting, !trials.running, !showInspector, let page = web.url,
              let entry = requested ?? feedEntry(from:page), !web.isLoading,
              PortraitScanner.sameListing(entry,page,detail:false) else {
            notice = "Wait for the feed to load first."
            return
        }
        cancelSearch()
        let id = searchID
        survey = nil
        collecting = true
        manual = mode == .manual
        continueLabelling = false
        teachWithSession = session ?? sessionAllowed(page)
        if seed == nil { replaceUnmatched = true }
        notice = manual ? "Play posts or swipe to show how the site loads more." : "Looking for videos, photos and GIFs…"
        if let navigate, PortraitScanner.sameListing(entry,navigate,detail:false) {
            parentListing = entry
            openedPost = navigate
            web.load(URLRequest(url:navigate))
        }
        searchTask = Task { @MainActor in
            defer {
                if mode == .manual {
                    Task { @MainActor in
                        _ = await SitePrivacy.gestures(web,page:entry,token:id,stop:true)
                    }
                }
                if id == searchID { collecting = false; searchTask = nil; stopContinuationCheck() }
            }
            var report = FeedSurvey(entry:entry,page:page,mode:mode,draft:draft,preferred:preferred,play:play)
            if let seed, seed.entry == entry {
                report.direction = seed.direction
                report.additionalDirections = seed.additionalDirections
                report.samples = seed.samples
                report.identities = seed.identities
                report.positions = seed.positions
                report.skipped = seed.skipped
                report.demonstrationPosts = seed.demonstrationPosts
                report.demonstrationMedia = seed.demonstrationMedia
                report.observedExampleKeys = seed.observedExampleKeys
                report.gestureCounts = seed.gestureCounts
            } else if PricoveryProfilePolicy.listingURL(url) == entry {
                report.record(initialExamples.map(\.clip),nil,at:entry,position:0)
                report.skipped = initialIgnored
            }
            await observe(&report,id:id)
        }
    }
    private func observe(_ report: inout FeedSurvey, id: UUID) async {
        let entry = report.entry, mode = report.mode
        var directory: PortraitScanner.SectionLink?
        var moved = 0
        let ready = { @MainActor in !Task.isCancelled && id == searchID && browserPhase == .active &&
            profileID == feedModel.profileID && PortraitScanner.sameListing(entry,web.url,detail:false) }
        let seededCount = report.total
        let deadline = mode == .manual ? Date.distantFuture : Date().addingTimeInterval(17)
        let script = "return " + PortraitScanner.advanceScript.trimmingCharacters(in:.whitespacesAndNewlines)
        positions: for step in 0..<(mode == .automatic ? 4 : 1) {
            guard ready() else { break }
            if step > 0 {
                let reverse = step == 3 || (step == 2 && moved == 0)
                let didMove: Bool
                if reverse {
                    didMove = await SitePrivacy.run(web,script,arguments:["reverseStep":true],as:Bool.self) == true
                } else {
                    let plan = SitePrivacy.rules(entry,profileID).continuation ?? FeedContinuation.pattern(entry)
                    didMove = await PortraitScanner.advance(web,plan:plan)
                }
                if didMove != true { if step == 1 { continue }; break }
                moved += 1
                try? await Task.sleep(nanoseconds:420_000_000)
            }
            var attempted = false
            let ticks = mode == .manual ? Int.max : (step == 0 ? 15 : 3)
            for tick in 0..<ticks {
                if tick > 0 { try? await Task.sleep(nanoseconds:460_000_000) }
                guard ready(), Date() < deadline, let current = web.url else { break positions }
                if web.isLoading { if finishManual { break positions }; continue }
                let detail = PricoveryProfilePolicy.feedEntry(start:entry,current:current) != entry
                let status = await SitePrivacy.apply(web,url:current,profile:profileID,
                    lesson:detail ? nil : entry,probe:false,draft:report.draft,passive:mode != .automatic)
                guard ready() else { break positions }
                if current != web.url { continue }
                if status == 2 || status == 3 {
                    report.interrupted = true
                    stopContinuationCheck()
                    if mode != .manual || finishManual { break positions }
                    notice = "Finish the site prompt or review earlier results."
                    continue
                }
                report.interrupted = false
                if status == 1 { continue }
                if mode == .automatic && !attempted {
                    attempted = true
                    let action = await SitePrivacy.requestPlay(web,page:current,profile:profileID,manual:true)
                    if action == "attempt" || action == "button" { try? await Task.sleep(nanoseconds:360_000_000) }
                    guard ready(), web.url == current, !web.isLoading else { continue }
                }
                let gesture = mode == .manual ? await SitePrivacy.gestures(web,page:current,token:id) : nil
                guard ready(), web.url == current else { continue }
                let snapshot = await PricoverySourceTrial.snapshot(web,page:current,profile:profileID)
                guard ready(), current == web.url else { continue }
                let result = await PortraitScanner.read(web)
                guard ready(), current == web.url, !web.isLoading else { continue }
                directory = directory ?? result?.directories.first
                let previous = report.total
                let samplesBeforeReview = seededCount >= exampleLimit ? max(seededCount + 30,exampleLimit) : exampleLimit
                report.sampleLimit = max(samplesBeforeReview,report.total)
                report.record(result?.items ?? [],snapshot,at:current,position:mode == .manual ? tick : step)
                report.recordGesture(gesture)
                let point = await PortraitScanner.position(web,action:"measure")
                if ready(), web.url == current { report.moved(to:point,from:previous) }
                if mode == .manual {
                    notice = "\(report.total) found · Play, go back or swipe, then tap Review."
                    teachingReport = report
                    if let batch = continuationBatch {
                        let examples = teachingExamples(report)
                        if !batch.testedAssets.isDisjoint(with:report.demonstrationMedia) ||
                            (batch.rows + [batch.focus]).contains(where:{
                                !PricoveryTeachingIdentity.keys($0).isDisjoint(with:examples)
                            }) { stopContinuationCheck() }
                    }
                    if finishManual || report.total >= samplesBeforeReview { break positions }
                    checkContinuation(report,id:id)
                    continue
                }
                let playing = snapshot?.rows.contains(where:{ $0.playing }) == true
                let settle = (result?.recheck == true || attempted && report.samples.contains(where:{ !$0.clip.isImage })) ? 7 : 3
                if report.total > 0 && (playing || step > 0 || tick >= settle || report.preferred != nil) { break }
                notice = "Tap Play or open a post. Watching for the player…"
            }
        }
        guard ready() else {
            if searchID == id { notice = "Left the original site. Return to it and try again." }
            return
        }
        if report.interrupted && report.total == 0 && throughPrompts { inspect(prompt:true); return }
        survey = report
        notice = report.total > 0 ? "" : "No media examples found."
        if report.total > 0 { showReview = true }
        else if !report.interrupted { suggestedSection = directory }
    }
}
@MainActor
private struct PricoveryWebSurface: UIViewRepresentable {
    let web: WKWebView
    let url: URL
    let profile: UUID
    let retained: Bool
    let onVisit: (URL) -> Void
    final class Coordinator: NSObject, WKNavigationDelegate {
        let url: URL
        let profile: UUID
        var check: Task<Void, Never>?
        weak var previousDelegate: (any WKNavigationDelegate)?
        let onVisit: (URL) -> Void
        var host: String?
        init(url: URL, profile: UUID, onVisit: @escaping (URL) -> Void) {
            self.url = url; self.profile = profile; self.onVisit = onVisit
            host = url.host
        }
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let address = action.request.url, let target = action.targetFrame else {
                decisionHandler(.cancel); return
            }
            guard target.isMainFrame else { decisionHandler(.allow); return }
            guard PricoveryFeedModel.webURL(address.absoluteString) != nil else { decisionHandler(.cancel); return }
            guard address.host != host else { decisionHandler(.allow); return }
            check?.cancel()
            Task { @MainActor in
                _ = await SitePrivacy.install(webView, url: address, profile: profile)
                host = address.host
                decisionHandler(.allow)
            }
        }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            check?.cancel()
            guard let landed = webView.url else { return }
            onVisit(landed)
            check = Task { @MainActor [weak webView] in
                for delay in [0, 700, 2000] {
                    do { try await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000) } catch { return }
                    guard let webView, !Task.isCancelled else { return }
                    let status = await SitePrivacy.apply(webView, url: landed, profile: self.profile)
                    if status == 2 || status == 3 { break }
                }
            }
        }
    }
    func makeCoordinator() -> Coordinator { Coordinator(url: url, profile: profile, onVisit: onVisit) }
    func makeUIView(context: Context) -> WKWebView {
        context.coordinator.previousDelegate = retained ? web.navigationDelegate : nil
        web.navigationDelegate = context.coordinator
        if retained, let current = web.url {
            web.setAllMediaPlaybackSuspended(false,completionHandler:nil)
            Task { @MainActor in onVisit(current) }
        } else { web.load(URLRequest(url:url)) }
        return web
    }
    static func dismantleUIView(_ web: WKWebView, coordinator: Coordinator) {
        coordinator.check?.cancel()
        if web.navigationDelegate === coordinator {
            web.stopLoading()
            if coordinator.previousDelegate != nil { web.setAllMediaPlaybackSuspended(true,completionHandler:nil) }
            web.navigationDelegate = coordinator.previousDelegate
        }
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}


@MainActor
private struct PricoveryImageSurface: UIViewRepresentable {
    let image: PricoveryImagePayload
    var fill = false
    final class Coordinator { var loaded: Data?; var fill = false }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let web = WKWebView(frame: .zero, configuration: config)
        web.scrollView.isScrollEnabled = false
        web.isOpaque = false
        web.backgroundColor = .black
        return web
    }
    func updateUIView(_ web: WKWebView, context: Context) {
        guard context.coordinator.loaded != image.data || context.coordinator.fill != fill else { return }
        context.coordinator.fill = fill
        context.coordinator.loaded = image.data
        // Render GIF/WebP animation using WebKit, without remote HTML or scripts.
        let encoded = image.data.base64EncodedString()
        web.loadHTMLString("""
        <!doctype html><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
        <style>html,body{margin:0;width:100%;height:100%;background:#000;overflow:hidden}img{width:100%;height:100%;object-fit:\(fill ? "cover" : "contain");display:block}</style>
        <img alt="" src="data:\(image.mime);base64,\(encoded)">
        """, baseURL: nil)
    }
}


@MainActor
private struct PricoveryGlassChrome<Surface: Shape>: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let shape: Surface
    var interactive = false
    var fallback: Color? = nil

    func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(fallback ?? Color(.secondarySystemBackground),in:shape)
        } else if #available(iOS 26.0, *) {
            content.glassEffect(interactive ? .regular.interactive() : .regular,in:shape)
        } else if let fallback {
            content.background(fallback.opacity(0.65),in:shape)
        } else {
            content.background(.regularMaterial,in:shape)
        }
    }
}

@MainActor
private struct PricoveryProfileSheet: View {
    @ObservedObject var model: PricoveryFeedModel
    @Environment(\.dismiss) private var dismiss
    @State private var profileName = ""
    @State private var interestTag = ""
    @State private var interestDraftOwner: UUID?
    @State private var deletingProfile: PricoveryProfile?
    private func requestDelete(_ profile: PricoveryProfile) {
        guard model.profiles.count > 1, !model.cleaningProfiles else { return }
        deletingProfile = profile
    }
    private var rankedTags: [String] {
        let weights = model.activeProfile.learnedTags
        return Array(weights.keys.sorted { a, b in
            let left = abs(weights[a] ?? 0), right = abs(weights[b] ?? 0)
            return left == right ? a < b : left > right
        }.prefix(12))
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Switch profile") {
                    ForEach(model.profiles) { profile in
                        Button {
                            model.selectProfile(profile.id)
                        } label: {
                            HStack {
                                Text(profile.name).font(.headline).foregroundStyle(.primary)
                                Spacer()
                                Text("\(profile.sources.count) sources").font(.caption).foregroundStyle(.secondary)
                                if model.chosen && model.profileID == profile.id {
                                    Text("Current").font(.caption).foregroundStyle(.secondary)
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        .accessibilityAddTraits(model.chosen && model.profileID == profile.id ? .isSelected : [])
                        .swipeActions(edge:.trailing,allowsFullSwipe:false) {
                            Button("Delete profile",systemImage:"trash",role:.destructive) { requestDelete(profile) }
                                .disabled(model.profiles.count <= 1 || model.cleaningProfiles)
                        }
                        .accessibilityAction(named:Text("Delete profile")) { requestDelete(profile) }
                    }
                    HStack {
                        TextField("New profile name", text: $profileName)
                        Button { if model.createProfile(profileName) { profileName = "" } }
                        label: { Image(systemName: "plus.circle.fill").font(.title2) }
                        .accessibilityLabel("Create profile")
                        .disabled(profileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    if model.profiles.count == 1 { Text("Create another profile before deleting the last one.").font(.footnote).foregroundStyle(.secondary) }
                    if model.cleaningProfiles { ProgressView("Removing private profile data…") }
                    else if !model.pendingProfileDeletions.isEmpty {
                        Button("Retry private profile data removal") { Task { await model.finishProfileDeletions() } }
                    }
                    if let message = model.profileDeletionMessage, !model.cleaningProfiles { Text(message).font(.footnote).foregroundStyle(.secondary) }
                }
                Section("Startup") {
                    Toggle("Open this profile on launch", isOn: Binding(
                        get: { model.defaultProfile == model.profileID },
                        set: { model.setDefault($0) }
                    ))
                    if model.defaultProfile != nil {
                        Button("Use the last profile instead") { model.setDefault(false) }
                    }
                }
                Section("Interests · \(model.activeProfile.name)") {
                    HStack {
                        TextField("Add a preferred tag", text: $interestTag)
                            .onChange(of:interestTag) { _,_ in interestDraftOwner = model.profileID }
                        Button {
                            if let owner = interestDraftOwner, model.addInterest(interestTag,owner:owner) { interestTag = "" }
                        }
                        label: { Image(systemName: "plus.circle.fill").font(.title2) }
                        .accessibilityLabel("Add interest tag")
                    }
                    ForEach(model.activeProfile.preferredTags, id: \.self) { tag in
                        let owner = model.profileID
                        HStack {
                            Text(tag)
                            Spacer()
                            Button(role: .destructive) { model.removeInterest(tag,owner:owner) }
                            label: { Image(systemName: "minus.circle") }.buttonStyle(.borderless)
                            .accessibilityLabel("Remove \(tag)")
                        }
                        .swipeActions(edge:.trailing,allowsFullSwipe:false) {
                            Button("Remove",systemImage:"trash",role:.destructive) { model.removeInterest(tag,owner:owner) }
                        }
                    }
                    ForEach(Array(model.activeProfile.learnedTags.keys.sorted { a, b in
                        let left = abs(model.activeProfile.learnedTags[a] ?? 0), right = abs(model.activeProfile.learnedTags[b] ?? 0)
                        return left == right ? a < b : left > right
                    }.prefix(12)), id: \.self) { tag in
                        let value = model.activeProfile.learnedTags[tag] ?? 0
                        let owner = model.profileID
                        HStack {
                            Text(tag).lineLimit(1)
                            Spacer()
                            Text(value > 0 ? "+\(value)" : "\(value)").monospacedDigit().foregroundStyle(value > 0 ? Color.green : Color.secondary)
                        }.font(.subheadline)
                            .swipeActions(edge:.trailing,allowsFullSwipe:false) {
                                Button("Remove",systemImage:"trash",role:.destructive) { model.removeInterest(tag,learned:true,owner:owner) }
                            }
                            .accessibilityAction(named:Text("Remove learned tag")) { model.removeInterest(tag,learned:true,owner:owner) }
                    }
                    if !model.activeProfile.learnedTags.isEmpty {
                        Button("Reset learned interests", role: .destructive) { model.clearLearnedInterests() }
                    }
                    if let message = model.interestEditMessage { Text(message).foregroundStyle(.secondary).font(.footnote) }
                    Text("Likes and watch time use topics from titles and metadata. Pricovery ignores URLs and site labels. Tags you add yourself stay separate. Interested trains this profile and saves a local like. Not interested lowers rank and hides the post. Undo exclusions in Queue and media locations. Playing past 2.5 seconds and longer watches add weight. A quick swipe after playback starts lowers it. Pauses and stalls do not count. Website controls require your own tap; local feedback does not update the website.").font(.footnote).foregroundStyle(.secondary)
                }
                Section {
                    Text("Each profile has its own persistent browser sessions. Sign in normally on a website, then enable session use for that source if desired. Websites can still expire or reject sessions.").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Profiles")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of:model.profileID) { _,_ in interestTag = ""; interestDraftOwner = nil }
            .alert("Delete profile?",isPresented:Binding(get:{ deletingProfile != nil },set:{ if !$0 { deletingProfile = nil } }),presenting:deletingProfile) { profile in
                Button("Delete profile",role:.destructive) { model.deleteProfile(profile.id) }
                Button("Cancel",role:.cancel) {}
            } message: { profile in
                Text("Permanently remove \(profile.name), its sources, interests, likes, bookmarks, history, playlists and private website sessions. Other profiles, shared lessons and downloaded files stay.")
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}


// Use a real button for VoiceOver. Holding shows help without firing its tap.
@MainActor
private struct DiscoverTool<Content: View>: View {
    let help: String
    @Binding var tip: String?
    let perform: () -> Void
    @ViewBuilder let content: () -> Content
    @State private var held = false
    @State private var timer: Task<Void,Never>?
    @AppStorage("pricovery.hints") private var hints = true
    var body: some View {
        Button {
            if !held { perform() }
            held = false
        } label: { content().frame(minWidth:44,minHeight:44).contentShape(Rectangle()) }
        .buttonStyle(.plain)
        .simultaneousGesture(LongPressGesture(minimumDuration:0.42,maximumDistance:10)
            .onChanged { _ in held = false }
            .onEnded { _ in
                guard hints else { return }
                held = true
                tip = help
                timer?.cancel()
                timer = Task {
                    do { try await Task.sleep(nanoseconds:1_800_000_000) } catch { return }
                    if tip == help { tip = nil }
                }
            })
        .accessibilityLabel(help)
        .accessibilityHint(hints ? "Hold for a description" : "")
    }
}

@MainActor
private struct PricoveryLessons: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    let profile: UUID
    let pages: [URL]
    var site: String? = nil
    var changed: () -> Void = {}
    @State private var records: [SitePrivacy.SiteRecord] = []
    private func load() {
        guard model.profileID == profile else { records = []; return }
        records = SitePrivacy.records(profile,pages:pages,sources:model.activeProfile.sources)
            .filter { site == nil || $0.host == site }
    }
    var body: some View {
        List {
            if records.isEmpty {
                ContentUnavailableView("No saved lessons",systemImage:"square.stack.3d.up",
                    description:Text("Use the browser shield to label a post or save a media method."))
            }
            Section {
                ForEach(records) { record in
                    NavigationLink {
                        PricoverySiteEditor(profile:profile,original:record,draft:record) {
                            load()
                            changed()
                        }
                    } label: {
                        VStack(alignment:.leading,spacing:4) {
                            Text(record.host)
                            Text("\(record.layouts.count) layouts · \(record.starts.count) start pages · \(record.local?.hidden.count ?? 0) hidden items")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            } footer: {
                Text("New media lessons belong to this listing and profile. Older layout rules can still be used. Editing a lesson keeps sources, sessions and Library items.")
            }
        }
        .navigationTitle("Website lessons")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { load() }
    }
}

@MainActor
private struct PricoverySiteEditor: View {
    @EnvironmentObject private var model: PricoveryFeedModel
    let profile: UUID
    let original: SitePrivacy.SiteRecord
    @State var draft: SitePrivacy.SiteRecord
    let changed: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var confirm = false
    @State private var failed = false
    private func edit(_ item: SitePrivacy.Lesson, _ change: (inout SitePrivacy.Lesson) -> Void) {
        if let i = draft.layouts.firstIndex(where:{ $0.id == item.id }) { change(&draft.layouts[i]) }
    }
    @ViewBuilder private func layout(_ item: SitePrivacy.Lesson) -> some View {
        Section {
            Text(item.summary)
            if let path = item.method, path.hasPrefix("body>") {
                Text(path).font(.caption.monospaced()).foregroundStyle(.secondary)
            }
            Picker("Thumbnail handling",selection:Binding(
                get:{ item.preview },set:{ value in edit(item) { $0.preview = value } }
            )) {
                Text("Automatic").tag("auto")
                Text("Follow post link").tag("linked")
                Text("Inline video").tag("inline")
            }
            FeedDirectionChoices(choices:Binding(
                get:{ item.continuation?.movements ?? [.auto] },set:{ values in
                    edit(item) {
                        var next = $0.continuation ?? FeedContinuation()
                        next.setMovements(values)
                        $0.continuation = next
                    }
                }
            ))
            Toggle("Try muted Play in this profile",isOn:Binding(
                get:{ item.tryPlay },set:{ value in edit(item) { $0.tryPlay = value } }
            ))
            if item.continuation?.hiddenPhotoIntents?.isEmpty == false {
                Button("Restore hidden thumbnails",role:.destructive) {
                    edit(item) {
                        $0.continuation?.hiddenPhotoIntents = nil
                        $0.continuation?.cardRules?.removeAll { $0.action == .hide }
                    }
                }
            }
            if item.continuation?.exactAdIntents?.isEmpty == false || item.continuation?.cardRules?.contains(where:{ $0.action == .ad }) == true {
                Button("Forget source ad corrections",role:.destructive) {
                    edit(item) {
                        $0.continuation?.exactAdIntents = nil
                        $0.continuation?.cardRules?.removeAll { $0.action == .ad }
                    }
                }
            }
            if item.continuation?.exactPhotoIntents?.isEmpty == false || item.continuation?.cardRules?.contains(where:{ $0.action == .photo }) == true {
                Button("Forget photo corrections",role:.destructive) {
                    edit(item) {
                        $0.continuation?.exactPhotoIntents = nil
                        $0.continuation?.cardRules?.removeAll { $0.action == .photo }
                    }
                }
            }
            ForEach(item.labels.keys.sorted(),id:\.self) { path in
                DisclosureGroup(SitePrivacy.Role(rawValue:item.labels[path] ?? "")?.title ?? "Label") {
                    Text(path).font(.caption.monospaced()).foregroundStyle(.secondary)
                    Button("Forget this position",role:.destructive) { edit(item) { $0.labels[path] = nil } }
                }
            }
            if item.continuation?.thumbnailGroup != nil || item.continuation?.cardRules?.contains(where:{ $0.action == .pair }) == true {
                Text("Matching covers open their full posts.").font(.footnote)
                Button("Stop matching covers on new posts") {
                    edit(item) {
                        $0.continuation?.cardRules?.removeAll { $0.action == .pair }
                        $0.continuation?.thumbnailGroup = nil
                        $0.continuation?.explicitThumbnailPair = nil
                        $0.continuation?.route = ""
                        $0.continuation?.idKey = ""
                        if $0.preview == "linked" { $0.preview = "auto" }
                    }
                }
            }
            if item.continuation?.exactMediaPairs?.isEmpty == false || item.continuation?.manualPairEvidence?.isEmpty == false {
                Button("Forget saved thumbnail pairs",role:.destructive) {
                    edit(item) {
                        $0.continuation?.exactMediaPairs = nil
                        $0.continuation?.manualPairEvidence = nil
                    }
                }
            }
            if item.method != nil || item.continuation != nil {
                Button("Use automatic detection") { edit(item) { $0.method = nil; $0.continuation = nil; $0.preview = "auto" } }
            }
            Button("Reset this layout",role:.destructive) { draft.layouts.removeAll { $0.id == item.id } }
        } header: { Text(item.title) } footer: {
            Text("Re-label positions in the browser. Muted Play can use data and affect watch history. Only a foreground test can press a labelled button.")
        }
    }
    var body: some View {
        Form {
            ForEach(draft.layouts) { item in
                if item.id.hasPrefix("pricovery.method.v2.") {
                    Section {
                        LabeledContent(item.title,value:item.summary)
                        Text("Older shared layout. Teach this source to save a private rule.").font(.footnote)
                    }
                } else { layout(item) }
            }
            if !draft.starts.isEmpty {
                Section {
                    ForEach(draft.starts) { start in
                        VStack(alignment:.leading,spacing:4) {
                            Text(URL(string:start.url)?.path ?? "/").font(.caption)
                            Text(URL(string:start.listing)?.path ?? "/").lineLimit(2)
                            Button("Return to original source",role:.destructive) {
                                draft.starts.removeAll { $0.id == start.id }
                            }
                        }
                    }
                } header: { Text("Learned start pages · this profile") } footer: {
                    Text("Query values stay private. Teach this source again to choose a new start page.")
                }
            }
            Section {
                if let local = draft.local {
                    Toggle("Filter ads",isOn:Binding(get:{ local.enabled },set:{ draft.local?.enabled = $0 }))
                    if local.media != nil || local.previewMode != nil {
                        Button("Forget older site-wide method",role:.destructive) {
                            draft.local?.media = nil
                            draft.local?.previewMode = nil
                        }
                    }
                    ForEach(Array(local.hidden.enumerated()),id:\.offset) { index,path in
                        DisclosureGroup("Hidden item \(index + 1)") {
                            Text(path).font(.caption.monospaced())
                            Button("Show this item") { draft.local?.hidden.removeAll { $0 == path } }
                        }
                    }
                }
                Toggle("Inspect behind popups",isOn:$draft.inspect)
                Button("Reset profile rules",role:.destructive) {
                    draft.local = nil
                    draft.inspect = false
                    for i in draft.layouts.indices where !draft.layouts[i].id.hasPrefix("pricovery.method.v2.") {
                        draft.layouts[i].tryPlay = false
                    }
                }
            } header: { Text("This profile") }
            Section {
                Button("Reset all lessons for this site",role:.destructive) {
                    draft.layouts.removeAll { !$0.id.hasPrefix("pricovery.method.v2.") }
                    draft.starts.removeAll()
                    draft.local = nil
                    draft.inspect = false
                }
                if failed { Text("Unable to save. Reopen this site to check for changes.").foregroundStyle(.red) }
            } footer: {
                Text("Changes apply to this profile’s lessons and learned start pages when you save.")
            }
        }
        .navigationTitle(original.host).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement:.confirmationAction) {
                Button("Save") { confirm = true }.disabled(original == draft)
            }
        }
        .confirmationDialog("Save changes for this website?",isPresented:$confirm,titleVisibility:.visible) {
            Button("Save changes") {
                guard model.applyLessonEdit(original,draft,profile:profile) else { failed = true; return }
                changed()
                dismiss()
            }
            Button("Cancel",role:.cancel) {}
        } message: { Text("Refresh Tapes to apply these changes to this profile’s feed.") }
    }
}

@MainActor
struct PricoveryPreferences: View {
    @EnvironmentObject private var library: PricoveryBookmarks
    @State private var clearHistory = false
    @State private var cacheMessage = ""
    @AppStorage("pricovery.savePreviews") private var savePreviews = true
    @AppStorage("pricovery.motion") private var motion = true
    @AppStorage("pricovery.autoplay") private var autoplay = true
    @AppStorage("pricovery.advance") private var advance = false
    @AppStorage("pricovery.quality") private var quality = "auto"
    @AppStorage("pricovery.hideSeen") private var hideSeen = true
    @AppStorage("pricovery.muted") private var muted = true
    @AppStorage("pricovery.continuous") private var continuous = true
    @AppStorage("pricovery.thumbnails") private var thumbnails = true
    @AppStorage("pricovery.learning") private var learning = true
    @AppStorage("pricovery.hints") private var hints = true
    @AppStorage("pricovery.adRules") private var adRules = true
    @AppStorage("pricovery.fullScreenTimeline") private var keepTimeline = true
    var body: some View {
        Form {
            Section {
                Toggle("Hide recently viewed posts for seven days",isOn:$hideSeen)
                Button("Clear this profile’s history",role:.destructive) { clearHistory = true }
                    .confirmationDialog("Clear viewing history?",isPresented:$clearHistory,titleVisibility:.visible) {
                        Button("Clear history",role:.destructive) { library.clearHistory() }
                    }
                Toggle("Load more while swiping",isOn:$continuous)
                Toggle("Learn from watch time and skips",isOn:$learning)
            } header: { Text("Feed") } footer: {
                Text("In Tapes, tap Sources to reorder or pause sites. Search loaded posts in Explore. Likes and bookmarks belong to the current profile. More → Suggest less adjusts topics, creators and sites.")
            }
            Section {
                Toggle("Autoplay videos in Tapes",isOn:$autoplay)
                Toggle("Go to the next post (photos: 4 seconds)",isOn:$advance).disabled(!autoplay)
                Picker("Streaming quality",selection:$quality) {
                    Text("Auto").tag("auto")
                    Text("Data saver").tag("saver")
                    Text("Higher quality").tag("higher")
                }
                Text("Applies to newly loaded videos when the site offers alternatives. Auto favours lower data use in Low Power Mode. Videos loop unless you enable the next post. Photos advance after four seconds when enabled; tap to pause or resume.")
                    .font(.footnote).foregroundStyle(.secondary)
                Toggle("Mute videos",isOn:$muted)
                Toggle("Preload scrub previews",isOn:$thumbnails)
                Toggle("Animate small GIF and WebP previews in Explore",isOn:$motion)
                Toggle("Cache Library stills on this device",isOn:$savePreviews)
                Button("Clear this profile’s cached stills") {
                    if let owner = library.owner {
                        Task {
                            let ok = await PricoveryPosterDisk.shared.clear(owner)
                            if owner == library.owner { cacheMessage = ok ? "Cached stills cleared." : "Could not clear the cache." }
                        }
                    }
                }.disabled(library.owner == nil)
                if !cacheMessage.isEmpty { Text(cacheMessage).font(.footnote) }
                Toggle("Keep timeline in full screen",isOn:$keepTimeline)
                Toggle("Show help on long press",isOn:$hints)
            } header: { Text("Playback") } footer: {
                Text("Bookmark saves a post to Library. Download media is in More. Hold the center for a clean view or tap Full screen, then tap to return. Hold either video edge for 2× speed. Drag the timeline to preview and release to seek. Some streams provide time only. Preview frames use extra data and stay in memory.")
            }
            Section {
                if let owner = library.owner {
                    NavigationLink {
                        let sources = library.profiles.first(where:{ $0.id == owner })?.sources ?? []
                        PricoveryLessons(profile:owner,pages:sources.compactMap { URL(string:$0.listing) }).id(owner)
                    } label: {
                        Label("Website lessons",systemImage:"square.stack.3d.up")
                    }
                }
                Toggle("Filter ads on new sites",isOn:$adRules)
                Label(SitePrivacy.filterLabel,systemImage:"shield.lefthalf.filled").font(.footnote)
            } header: { Text("Browser and discovery") } footer: {
                Text("Open More → Correct this media to hide an ad or follow a thumbnail. Teach a full link to use it for this source in this profile. Hidden layers, exclusions, sessions and Inspect behind popups stay in this profile. The shield shows loaded media. Complete verification on the website.")
            }
        }.navigationTitle("Tapes and Explore").navigationBarTitleDisplayMode(.inline)
    }
}



@MainActor
private struct PricoverySourceWorkspace: View {
    @ObservedObject var model: PricoveryFeedModel
    let source: URL
    var onPlay: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @State private var error: String?
    @State private var movements: [FeedDirection] = []
    private var queue: [PricoveryClip] { model.pages.filter { $0.accountSource == source.absoluteString } }
    var body: some View {
        NavigationStack {
            List {
                Section("Source") {
                    Toggle("Hide images for this source",isOn:Binding(
                        get:{ model.imagesHidden(for:source) },set:{ model.setImagesHidden($0,for:source) }))
                    NavigationLink {
                        List {
                            ForEach(FeedDirection.allCases,id:\.self) { direction in
                                let current = movements
                                Button {
                                    var next = current.filter { $0 != .auto }
                                    if direction == .auto { next = [.auto] }
                                    else if next.contains(direction) { next.removeAll { $0 == direction } }
                                    else { next.append(direction) }
                                    if model.setSourceMovements(next,for:source) {
                                        movements = model.sourceMovements(source)
                                        error = nil
                                    } else { error = "Could not save this source’s movements." }
                                } label: {
                                    HStack {
                                        Text(direction.title)
                                        Spacer()
                                        if current.contains(direction) {
                                            Image(systemName:"checkmark").accessibilityLabel("Selected")
                                        }
                                    }.frame(minHeight:32)
                                }
                            }
                            if let error { Text(error) }
                        }.navigationTitle("Fetch directions")
                            .onAppear { movements = model.sourceMovements(source) }
                    } label: {
                        Label("Fetch directions",systemImage:"arrow.up.and.down.and.arrow.left.and.right")
                    }
                    Button("Retry this source",systemImage:"arrow.clockwise") { model.retryListing(source); dismiss() }
                }
                Section("Queue") {
                    ForEach(queue) { item in
                        Button {
                            model.jump(item.id)
                            onPlay()
                            dismiss()
                        } label: {
                            HStack {
                                PricoveryArtwork(model:model,clip:item).frame(width:40,height:48).clipped()
                                    .accessibilityHidden(true)
                                Text(item.displayTitle.isEmpty ? item.formatName : item.displayTitle).lineLimit(2)
                                Spacer()
                                if model.selected == item.id { Image(systemName:"play.fill").accessibilityLabel("Selected") }
                            }
                        }
                    }
                    if queue.isEmpty { Text("No media queued").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle(source.host ?? "Source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

private enum DiscoverPanel: String, Identifiable {
    case order, add, media, less, diagnostics
    var id: String { rawValue }
}
@MainActor
private struct DiscoverOptions: View {
    @ObservedObject var model: PricoveryFeedModel
    let panel: DiscoverPanel
    @Binding var reload: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var blockedHost: PricoveryClip?
    @State private var blockedDirectory: PricoveryFeedModel.DirectoryRule?
    private func host(_ clip: PricoveryClip) -> String {
        (model.downloadURL(clip) ?? URL(string:clip.url))?.host ?? "Unknown host"
    }
    private func description(_ clip: PricoveryClip) -> String {
        let media = model.downloadURL(clip)
        let type = media == nil ? "Page" : clip.isImage ? "Image" : media?.pathExtension.lowercased() == "m3u8" ? "HLS" : "Video"
        let taught = (clip.linkedVideo == true ? " · Full video link" : "") + (clip.taught == true ? " · Taught" : "")
        let state = model.isPlayableInFeed(clip) ? type : "Unverified " + type.lowercased()
        return state + taught + " · " + host(clip)
    }
    @Binding var browse: URL?
    @Binding var shortURL: URL?
    @State private var address = ""
    @FocusState private var adding: Bool
    private struct RemovedSource {
        let position: Int
        let source: PricoverySource
        let owner: UUID
        let lesson: [String:Any]
    }
    @State private var removed: [RemovedSource] = []
    private struct SourceEdit: Identifiable {
        let original: PricoverySource
        let owner: UUID
        var id: String { original.id }
    }
    @State private var editingSource: SourceEdit?
    @State private var editedAddress = ""
    @State private var sourceEditError: String?
    private var current: PricoveryClip? { model.pages.first { $0.id == model.selected } }
    private func open(_ source: PricoverySource) {
        browse = PricoveryFeedModel.webURL(source.url)
        dismiss()
    }
    private func add(_ url: URL, show: Bool) {
        guard model.addSource(url) else {
            sourceEditError = model.message.isEmpty ? "Could not add this website." : model.message
            return
        }
        sourceEditError = nil
        address = ""
        reload = true
        if show { browse = url; dismiss() }
    }
    private func sourceRow(_ source: PricoverySource) -> some View {
        VStack(alignment:.leading,spacing:9) {
            let url = URL(string:source.url)
            HStack {
                Button {
                    editedAddress = source.url
                    sourceEditError = nil
                    editingSource = SourceEdit(original:source,owner:model.profileID)
                } label: {
                    VStack(alignment:.leading,spacing:4) {
                        Text(url?.host ?? "Website").font(.headline)
                        Text(url?.path.isEmpty == false ? url?.path ?? "/" : "/").font(.caption).lineLimit(1)
                    }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityLabel("Edit website URL: " + (url?.host ?? "Website"))
                Toggle("Enabled",isOn:Binding(get:{source.isEnabled},set:{ value in model.setSourceEnabled(value,source:source); reload = true }))
                    .labelsHidden().accessibilityLabel("Enable " + (url?.host ?? "Website"))
            }
            if let taught = source.taughtPage, let page = URL(string:taught) {
                let mode = SitePrivacy.rules(page,model.profileID).previewMode ?? "auto"
                Label("Taught · " + (page.path.isEmpty ? "/" : page.path) + " · " +
                      (mode == "linked" ? "Full links" : mode == "inline" ? "Inline" : "Auto"),systemImage:"scope")
                    .font(.caption).lineLimit(2)
            }
            if source.isEnabled, let info = model.activity[source.url] {
                Text(info.status).font(.caption).foregroundStyle(.secondary)
            }
            if let url {
                Toggle("Hide images for this source",isOn:Binding(
                    get:{ model.imagesHidden(for:url) },set:{ model.setImagesHidden($0,for:url) }))
            }
            Toggle("Use signed-in session for extraction",isOn:Binding(
                get:{ model.isSessionEnabled(source.url) },
                set:{ model.setSession($0,source:source); reload = true }
            )).font(.subheadline)
            HStack {
                Button("Open Original",systemImage:"safari") { open(source) }
                if source.interestControls?.isEmpty == false {
                    let owner = model.profileID
                    Button("Reset feedback controls") {
                        if model.resetInterestControls(source,owner:owner) { reload = true }
                        else { sourceEditError = "Could not reset the website controls." }
                    }
                }
                Spacer()
                if let url, let choice = ShortDestination.match(url) {
                    Button(choice.name) { shortURL = URL(string:choice.address); dismiss() }
                }
            }.font(.subheadline).buttonStyle(.borderless)
        }.padding(.vertical,4)
    }
    private func sourceEditSheet(_ item: SourceEdit) -> some View {
        let url = PricoveryFeedModel.sourceInputURL(editedAddress)
        let replacement = url.flatMap { PricoveryListPolicy.replacement(item.original,url:$0) }
        let duplicate = replacement.map { candidate in model.activeProfile.sources.contains(where:{ $0.url == candidate.url }) } ?? false
        return NavigationStack {
            Form {
                Section("Website or feed URL") {
                    TextField("Website or feed URL",text:$editedAddress)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    if duplicate { Text("This website is already in this profile.").foregroundStyle(.red) }
                    else if url == nil { Text("Enter a valid website URL.").foregroundStyle(.secondary) }
                    if let sourceEditError { Text(sourceEditError).foregroundStyle(.red) }
                }
                if let replacement {
                    Section {
                        Text("The source keeps its priority and enabled state. Its learned start page, examples and queued media are reset; teach the new URL again if needed.")
                        if item.original.useSession && !replacement.useSession { Text("The new address will not inherit the signed-in session permission.") }
                        else if replacement.useSession { Text("The signed-in session permission stays for this same secure website origin.") }
                    } header: { Text("What changes") }
                }
            }
            .navigationTitle("Edit source URL").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Cancel") { editingSource = nil } }
                ToolbarItem(placement:.confirmationAction) {
                    Button("Save") {
                        guard let url, model.editSource(item.original,owner:item.owner,url:url) else {
                            sourceEditError = "Unable to save. The source or profile may have changed. Reopen it and try again."; return
                        }
                        reload = true
                        editingSource = nil
                    }.disabled(replacement == nil || duplicate || item.owner != model.profileID)
                }
            }
        }
    }
    private var sources: some View {
        List {
            Section("Add website") {
                HStack {
                    TextField("Website or feed URL",text:$address).focused($adding)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                        .submitLabel(.go).onSubmit {
                            if let url = PricoveryFeedModel.sourceInputURL(address) { add(url,show:false) }
                        }
                    Button("Add") {
                        if let url = PricoveryFeedModel.sourceInputURL(address) { add(url,show:false) }
                    }.buttonStyle(.borderless).disabled(PricoveryFeedModel.sourceInputURL(address) == nil)
                }
                if let sourceEditError, editingSource == nil {
                    Text(sourceEditError).font(.footnote).foregroundStyle(.secondary)
                }
                Button("Scan and teach",systemImage:"scope") {
                    if let url = PricoveryFeedModel.sourceInputURL(address) { add(url,show:true) }
                }.disabled(PricoveryFeedModel.sourceInputURL(address) == nil)
            }
            Section {
                ForEach(model.activeProfile.sources) { source in sourceRow(source) }
                    .onMove { from,to in model.moveSources(from,to:to); reload = true }
                    .onDelete { offsets in
                        let list = model.activeProfile.sources
                        removed = offsets.sorted().compactMap { index in
                            let source = list[index], owner = model.profileID
                            let lesson = URL(string:source.listing).map { SitePrivacy.lessonSnapshot($0,profile:owner) } ?? [:]
                            return model.removeSource(source) ? RemovedSource(position:index,source:source,owner:owner,lesson:lesson) : nil
                        }
                        if !removed.isEmpty { reload = true }
                    }
            } header: { Text("Source priority · " + model.activeProfile.name) } footer: {
                Text("Edit to reorder. Swipe left to remove. A disabled site keeps its settings. Changes apply when you close Sources.")
            }
            if !removed.isEmpty {
                Button("Undo removal") {
                    removed = removed.filter { item in
                        !model.restoreSource(item.source,at:item.position,owner:item.owner,lesson:item.lesson)
                    }
                    if !removed.isEmpty { sourceEditError = "Some sources could not be restored. Try again." }
                    reload = true
                }
            }
        }.onAppear { adding = panel == .add }
            .sheet(item:$editingSource) { item in sourceEditSheet(item) }
            .onChange(of:model.profileID) { _,_ in editingSource = nil; removed = [] }
    }
    private var diagnostics: some View {
        List {
            ForEach(model.activeProfile.sources) { source in
                Section(URL(string:source.url)?.host ?? "Website") {
                    if let sourceURL = PricoveryFeedModel.webURL(source.url) {
                        LabeledContent("Source routing",value:model.sourceRouteLabel(sourceURL))
                    }
                    if let info = model.activity[source.url] {
                        Text(source.isEnabled ? info.status : "Site paused")
                        let n = info.counts
                        LabeledContent("Playable / queued",value:"\(n[.playable,default:0]) / \(n[.queued,default:0])")
                        DisclosureGroup("Scan details") {
                            if let matches = info.matches { LabeledContent("Last selector matches",value:String(matches)) }
                            LabeledContent("New links / duplicates",value:"\(n[.newLinks,default:0]) / \(n[.seenBefore,default:0])")
                            LabeledContent("Rejected / excluded",value:"\(n[.rejected,default:0]) / \(n[.excluded,default:0])")
                            if n[.imageAuth] != nil || n[.imageType] != nil || n[.imageSize] != nil || n[.imageDecode] != nil {
                                LabeledContent("Images denied / wrong type",value:"\(n[.imageAuth,default:0]) / \(n[.imageType,default:0])")
                                LabeledContent("Too large / decode failed",value:"\(n[.imageSize,default:0]) / \(n[.imageDecode,default:0])")
                            }
                            LabeledContent("Scrolls / stalled",value:"\(n[.scroll,default:0]) / \(n[.noMovement,default:0])")
                            LabeledContent("Preview examples / new queued",value:"\(n[.previewed,default:0]) / \(n[.continued,default:0])")
                            LabeledContent("Fresh posts played or ready",value:String(n[.freshPlayable,default:0]))
                            LabeledContent("yt-dlp scans / errors",value:"\(n[.extractorPage,default:0]) / \(n[.extractorError,default:0])")
                            LabeledContent("Ad markers / next pages",value:"\(n[.adMarks,default:0]) / \(n[.nextPage,default:0])")
                        }
                    } else { Text(source.isEnabled ? "No scan yet" : "Site paused") }
                    if source.isEnabled, let url = PricoveryFeedModel.webURL(source.url) {
                        Button("Retry this site") { model.retryListing(url); dismiss() }
                    }
                    Button("Open Original",systemImage:"safari") { open(source) }
                }
            }
            Text("In the browser, open the shield and select Media inspector to check a covered video or ad. Export a diagnostic file in Settings → Console.").font(.footnote)
        }
    }
    private var suggestions: some View {
        var options = model.avoided
        if let clip = current {
            options.formUnion(clip.displayTopics)
            options.insert(model.siteName(clip))
            if let creator = clip.creator { options.insert(creator) }
        }
        return List {
            Section("Hide from this profile") {
                Toggle("Skip identified live streams",isOn:Binding(get:{model.skipLive},set:{ v in model.setSkipLive(v); if !v { reload = true } }))
            }
            Section {
                ForEach(options.sorted(),id:\.self) { word in
                    Toggle(word,isOn:Binding(get:{model.avoided.contains(word)},set:{ value in
                        if value != model.avoided.contains(word) { model.toggleLess(word) }
                    }))
                }
            } header: { Text("Suggest less") } footer: {
                Text("Reduce a topic, creator or site in upcoming posts. Turn it off to undo. Use Exclude to hide a specific item.")
            }
        }
    }
    private var title: String {
        switch panel {
        case .order,.add: return "Sources"
        case .media: return "Queue"
        case .diagnostics: return "Source diagnostics"
        case .less: return "Suggest less"
        }
    }

    @ViewBuilder private func entry(_ item: PricoveryClip) -> some View {
        HStack {
            Button { model.jump(item.id); dismiss() } label: {
                HStack(spacing:12) {
                    PricoveryArtwork(model:model,clip:item).frame(width:44,height:54).clipped()
                        .accessibilityHidden(true)
                    VStack(alignment:.leading,spacing:5) {
                        HStack {
                            if model.selected == item.id { Image(systemName:"play.fill").foregroundStyle(.blue).accessibilityLabel("Current media") }
                            Text(item.title.isEmpty || item.title.contains("://") || item.title == "/" ? "Media" : item.title).lineLimit(1)
                        }
                        Text(description(item)).font(.caption).foregroundStyle(.secondary)
                        if let source = URL(string:item.accountSource ?? item.sourceURL)?.host, source != host(item) {
                            Text("From " + source).font(.caption2).foregroundStyle(.secondary)
                        }
                        Text(model.stateLabel(item)).font(.caption).foregroundStyle(.blue)
                    }
                }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
            }.buttonStyle(.plain)
            Menu {
                if model.canCorrect(item,photo:false) {
                    Button("This is a thumbnail") {
                        if let source = PricoveryFeedModel.webURL(item.accountSource ?? item.sourceURL) {
                            model.openBrowser(source,correction:.thumbnail,pair:item.isImage ? item : nil)
                            dismiss()
                        }
                    }
                }
                if item.isImage {
                    Button("Hide this thumbnail") { model.hideThumbnail(item) }
                    if let source = item.accountSource.flatMap(PricoveryFeedModel.webURL) {
                        Toggle("Hide images for this source",isOn:Binding(
                            get:{ model.imagesHidden(for:source) },set:{ model.setImagesHidden($0,for:source) }))
                    }
                }
                if item.isImage || model.canCorrect(item,photo:true) {
                    Button("This is a photo") { model.jump(item.id); model.changeInterpretation(item,photo:true); dismiss() }
                }
                Button("Exclude this item",systemImage:"minus.circle",role:.destructive) { model.block(item,domain:false) }
                if let path = model.directoryRule(item) {
                    Button("Exclude this path…",systemImage:"folder.badge.minus",role:.destructive) { blockedDirectory = path }
                }
                Button("Exclude this host…",systemImage:"nosign",role:.destructive) { blockedHost = item }
            } label: { Image(systemName:"ellipsis.circle").font(.title2).frame(width:44,height:44) }
            .accessibilityLabel("Media options")
        }
    }
    private var locations: some View {
        List {
            if !model.exclusions.isEmpty {
                Section("Excluded in this profile") {
                    ForEach(model.exclusions) { rule in
                        HStack {
                            VStack(alignment:.leading) {
                                Text(rule.domain)
                                Text(rule.scopeLabel).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Undo") { model.unblock(rule); reload = true }
                        }
                    }
                }
            }
            Section {
                ForEach(model.foundMedia) { item in entry(item) }
                if model.foundMedia.isEmpty { Text("No media in the queue.").foregroundStyle(.secondary) }
            } header: { Text("Current and upcoming") } footer: {
                Text("Pages still need a stream. Use Exclude this item for a single ad. Excluding a shared host can also hide other videos. Undo refreshes the feed.")
            }
        }
        .confirmationDialog("Exclude this path?",isPresented:Binding(get:{ blockedDirectory != nil },
            set:{ if !$0 { blockedDirectory = nil } }),titleVisibility:.visible,presenting:blockedDirectory) { option in
            Button("Exclude path",role:.destructive) { model.blockDirectory(option) }
            Button("Cancel",role:.cancel) {}
        } message: { option in
            Text("Hide all posts under " + option.label + " in this profile, including subfolders. Undo in Queue.")
        }
        .alert("Exclude this host?", isPresented:Binding(get:{blockedHost != nil},set:{if !$0 { blockedHost = nil }}),presenting:blockedHost) { item in
            Button("Exclude host",role:.destructive) { model.block(item,domain:true) }
            Button("Cancel",role:.cancel) {}
        } message: { item in Text("Hide all media from \(host(item)) in this profile, including videos from other sites that use the same host.") }
    }
    var body: some View {
        NavigationStack {
            Group {
                switch panel {
                case .order, .add: sources
                case .media: locations
                case .less: suggestions
                case .diagnostics: diagnostics
                }
            }
                .navigationTitle(title)
                .toolbar { ToolbarItem(placement:.topBarLeading) { if panel == .order || panel == .add { EditButton() } } }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}


// Separate from the file library and yt-dlp download queue. Only the metadata
// needed to replay the chosen item belongs here. Never persist a cookie jar.
@MainActor
final class PricoveryBookmarks: ObservableObject {
    struct Entry: Identifiable, Codable, Equatable {
        let id: String
        let owner: UUID
        let title: String
        let target: String
        let kind: String?
        let sourceKey: String?
        let linked: Bool
        let saved: Date
        var post: String? = nil
        var child: Int? = nil
        var siteLabel: String? = nil
    }
    struct Playlist: Identifiable, Codable, Equatable {
        var id = UUID()
        var name: String
        var entries: [Entry] = []
    }
    struct Collections: Codable {
        var likes: [Entry] = []
        var history: [Entry] = []
        var playlists: [Playlist] = []
    }
    private var historyIndex: [String:Date] = [:]
    private var likedIDs: Set<String> = []
    @Published private(set) var collections = Collections() {
        didSet {
            // Replace both indexes, including on an empty profile or failed restore.
            historyIndex = Dictionary(collections.history.map { ($0.id,$0.saved) }, uniquingKeysWith: { max($0,$1) })
            likedIDs = Set(collections.likes.map(\.id))
        }
    }
    private var lockedCollections = false
    private func archive(_ owner: UUID) -> URL {
        folder.appendingPathComponent("groups-" + owner.uuidString + ".json")
    }
    private func restoreCollections(_ id: UUID) {
        let path = archive(id)
        guard FileManager.default.fileExists(atPath:path.path) else { return }
        do {
            let saved = try JSONDecoder().decode(Collections.self,from:Data(contentsOf:path))
            let entries = saved.likes + saved.history + saved.playlists.flatMap(\.entries)
            guard entries.allSatisfy({ $0.owner == id && PricoveryFeedModel.webURL($0.target) != nil }) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            collections = saved
        } catch {
            lockedCollections = true
            self.error = "Collections are unavailable. Unlock your device and refresh."
        }
    }
    @discardableResult private func edit(_ body: (inout Collections) -> Void) -> Bool {
        guard let owner, !lockedCollections else { return false }
        var copy = collections
        body(&copy)
        do {
            var directory = folder
            try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try directory.setResourceValues(values)
            let file = archive(owner)
            let bytes = try JSONEncoder().encode(copy)
            try bytes.write(to:file,options:[.atomic,.completeFileProtection])
            guard try Data(contentsOf:file,options:.mappedIfSafe) == bytes else {
                throw CocoaError(.fileWriteUnknown)
            }
            collections = copy
            return true
        } catch {
            self.error = "Could not save your library. Check device storage."
            return false
        }
    }
    fileprivate func containsSavedBookmark(_ entry: Entry) -> Bool { owner == entry.owner && items.contains(where:{ $0.id == entry.id }) }
    fileprivate func addSavedBookmark(_ entry: Entry) -> Bool {
        guard owner == entry.owner else { return false }
        guard persist([entry] + items.filter({ $0.id != entry.id })) else { return false }
        showingBookmarks = true
        return true
    }
    fileprivate func containsSavedLike(_ entry: Entry) -> Bool { owner == entry.owner && likedIDs.contains(entry.id) }
    fileprivate func setSavedLike(_ entry: Entry, liked: Bool) -> Bool {
        guard owner == entry.owner else { return false }
        return edit { data in
            data.likes.removeAll { $0.id == entry.id }
            if liked { data.likes.insert(entry,at:0) }
        }
    }
    fileprivate func currentLikeKeys(_ profile: UUID) -> Set<String>? {
        owner == profile && !lockedCollections ? likedIDs : nil
    }
    fileprivate func isLiked(_ clip: PricoveryClip, profile: UUID) -> Bool {
        guard owner == profile else { return false }
        let key = Self.fingerprint(clip.stableKey)
        return likedIDs.contains(key)
    }
    fileprivate func setLike(_ clip: PricoveryClip, profile: UUID, actual: URL?, liked: Bool) -> Bool {
        guard let entry = makeEntry(clip,profile:profile,actual:actual) else { return false }
        return edit { data in
            data.likes.removeAll { $0.id == entry.id }
            if liked { data.likes.insert(entry,at:0) }
        }
    }
    fileprivate func markViewed(_ clip: PricoveryClip, profile: UUID, actual: URL?) {
        guard let entry = makeEntry(clip,profile:profile,actual:actual) else { return }
        edit { data in
            data.history.removeAll { $0.id == entry.id }
            data.history.insert(entry,at:0)
            if data.history.count > 1500 { data.history.removeLast(data.history.count - 1500) }
        }
    }
    fileprivate func recent(_ clip: PricoveryClip, profile: UUID) -> Bool {
        recent(key:clip.stableKey,profile:profile)
    }
    fileprivate func recent(key: String, profile: UUID) -> Bool {
        guard owner == profile, !historyIndex.isEmpty,
              let saved = historyIndex[Self.fingerprint(key)] else { return false }
        return saved > Date().addingTimeInterval(-7 * 86400)
    }
    @discardableResult func removeHistory(_ entry: Entry) -> Bool {
        guard owner == entry.owner, collections.history.contains(entry) else { return false }
        guard edit({ $0.history.removeAll { $0.id == entry.id } }) else { return false }
        let shared = items + collections.likes + collections.playlists.flatMap(\.entries)
        if !shared.contains(where:{ $0.id == entry.id && ($0.child ?? 0) == (entry.child ?? 0) }) {
            Task {
                let cleared = await PricoveryPosterDisk.shared.remove(entry.owner,id:entry.id,child:entry.child)
                if !cleared && owner == entry.owner { error = "History removed, but a cached still could not be cleared." }
            }
        }
        return true
    }
    func clearHistory() {
        edit { $0.history = [] }
        if let id = owner {
            var keep: [String:[Int]] = [:]
            for entry in items + collections.likes + collections.playlists.flatMap({ $0.entries }) where entry.owner == id {
                keep[entry.id,default:[]].append(entry.child ?? 0)
            }
            Task {
                let cleared = await PricoveryPosterDisk.shared.clear(id,preserving:keep)
                if !cleared && owner == id { error = "Could not clear cached stills." }
            }
        }
    }
    @discardableResult
    func createList(_ value: String, owner expected: UUID? = nil) -> UUID? {
        let name = String(value.trimmingCharacters(in:.whitespacesAndNewlines).prefix(70))
        guard let owner, expected == nil || owner == expected, !name.isEmpty else { return nil }
        let list = Playlist(name:name)
        return edit { $0.playlists.append(list) } ? list.id : nil
    }
    @discardableResult func deleteList(_ id: UUID, owner expected: UUID? = nil) -> Bool {
        guard expected == nil || owner == expected, collections.playlists.contains(where:{ $0.id == id }) else { return false }
        return edit { $0.playlists.removeAll { $0.id == id } }
    }
    func place(_ entry: Entry, in list: UUID, remove: Bool = false) {
        guard owner == entry.owner, let index = collections.playlists.firstIndex(where:{ $0.id == list }) else { return }
        edit { data in
            data.playlists[index].entries.removeAll { $0.id == entry.id }
            if !remove { data.playlists[index].entries.append(entry) }
        }
    }
    func move(_ from: IndexSet, to index: Int, in list: UUID) {
        guard let i = collections.playlists.firstIndex(where:{ $0.id == list }) else { return }
        edit { $0.playlists[i].entries.move(fromOffsets:from,toOffset:index) }
    }

    @Published private(set) var profiles: [PricoveryProfile] = []
    @Published private(set) var owner: UUID?
    @Published private(set) var items: [Entry] = []
    @Published private(set) var error: String?
    @Published var showingBookmarks = UserDefaults.standard.object(forKey:"pricovery.library.bookmarks") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showingBookmarks,forKey:"pricovery.library.bookmarks") }
    }
    private var unreadable = false
    private let folder = URL.applicationSupportDirectory.appendingPathComponent("PricoveryBookmarks",isDirectory:true)
    private func file(_ id: UUID) -> URL { folder.appendingPathComponent(id.uuidString + ".json") }
    fileprivate func eraseRemovedProfile(_ id: UUID) -> Bool {
        guard owner != id, !profiles.contains(where:{ $0.id == id }) else { return false }
        let fm = FileManager.default
        var ok = true
        for url in [file(id),archive(id)] {
            do { try fm.removeItem(at:url) }
            catch let error as CocoaError where error.code == .fileNoSuchFile || error.code == .fileReadNoSuchFile { }
            catch { ok = false }
        }
        return ok
    }
    nonisolated static func fingerprint(_ text: String) -> String {
        Data(SHA256.hash(data:Data(text.utf8))).base64EncodedString()
    }
    func sync(_ known: [PricoveryProfile], current: UUID?) {
        profiles = known
        if current != owner { select(current) }
    }
    @Published private(set) var previewRequest = UUID()
    func refreshCollections() {
        select(owner)
        previewRequest = UUID()
    }
    func select(_ id: UUID?) {
        owner = id
        collections = Collections()
        lockedCollections = false
        items = []
        error = nil
        unreadable = false
        guard let id, profiles.contains(where:{ $0.id == id }) else { owner = nil; return }
        restoreCollections(id)
        let url = file(id)
        guard FileManager.default.fileExists(atPath:url.path) else { return }
        do {
            let saved = try JSONDecoder().decode([Entry].self,from:Data(contentsOf:url))
            guard saved.allSatisfy({ $0.owner == id && PricoveryFeedModel.webURL($0.target) != nil }),
                  Set(saved.map(\.id)).count == saved.count else { throw CocoaError(.fileReadCorruptFile) }
            items = saved
        } catch {
            unreadable = true
            self.error = "Bookmarks could not be read. Unlock your device and refresh."
        }
    }
    private func persist(_ list: [Entry]) -> Bool {
        guard let owner, !unreadable, list.allSatisfy({ $0.owner == owner }) else { return false }
        do {
            var directory = folder
            try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try directory.setResourceValues(values)
            let bytes = try JSONEncoder().encode(list)
            try bytes.write(to:file(owner), options:[.atomic,.completeFileProtection])
            guard try Data(contentsOf:file(owner),options:.mappedIfSafe) == bytes else {
                throw CocoaError(.fileWriteUnknown)
            }
            items = list
            error = nil
            return true
        } catch {
            self.error = "Could not save your change. Check device storage and try again."
            return false
        }
    }
    fileprivate func storedKey(_ clip: PricoveryClip, profile: UUID) -> String? {
        guard owner == profile else { return nil }
        let stable = Self.fingerprint(clip.stableKey)
        let legacy = Self.fingerprint(clip.id)
        return items.first(where:{ $0.id == stable || $0.id == legacy })?.id
    }
    fileprivate func contains(_ clip: PricoveryClip, profile: UUID) -> Bool {
        storedKey(clip,profile:profile) != nil
    }
    private func makeEntry(_ clip: PricoveryClip, profile: UUID, actual: URL?) -> Entry? {
        guard owner == profile, let url = PricoveryFeedModel.webURL(clip.url) else { return nil }
        let key = Self.fingerprint(clip.stableKey)
        // Prefer a stable item link for future extraction. Never replay a
        // directory as if it were the same item on a rotating feed.
        let listing = url.pathComponents.last?.lowercased() ?? ""
        let directory = (url.path.isEmpty || url.path == "/" || ["feed","shorts","reels","explore","popular","trending","home","videos"].contains(listing)) && url.query == nil
        let useDirect = clip.isImage || clip.kind == "directVideo" || directory
        let target: URL?
        if !useDirect { target = url }
        else if let actual { target = actual }
        else { target = directory ? nil : url }
        guard let target, PricoveryFeedModel.webURL(target.absoluteString) != nil else { return nil }
        let kind: String? = clip.isImage ? "image" : useDirect ? "directVideo" : nil
        let title = PricoveryProfilePolicy.topicText(clip.title).trimmingCharacters(in:.whitespacesAndNewlines).isEmpty ||
            clip.title.contains("://") || clip.title == "/" ? (url.host ?? "Saved media") : String(clip.title.prefix(200))
        return Entry(id:key,owner:profile,title:title,target:target.absoluteString,kind:kind,
            sourceKey:clip.accountSource.map { Self.fingerprint($0) },linked:clip.linkedVideo == true,saved:Date(),post:clip.postLink,child:clip.child ?? (clip.gallery == nil ? nil : 0),siteLabel:PricoveryDisplayMetadata.nonblank(clip.siteLabel))
    }
    fileprivate func add(_ clip: PricoveryClip, profile: UUID, actual: URL?) -> Bool {
        guard let entry = makeEntry(clip,profile:profile,actual:actual) else { return false }
        let key = storedKey(clip,profile:profile) ?? entry.id
        let legacy = Self.fingerprint(clip.id)
        guard persist([entry] + items.filter({ $0.id != key && $0.id != entry.id && $0.id != legacy })) else { return false }
        showingBookmarks = true
        Diagnostics.note("bookmark.saved")
        return true
    }
    @discardableResult func remove(_ key: String) -> Bool {
        guard items.contains(where:{ $0.id == key }) else { return false }
        let removed = persist(items.filter { $0.id != key })
        if removed { Diagnostics.note("bookmark.removed") }
        return removed
    }
}

@MainActor
struct PricoveryBookmarkList: View {
    let onPlayLiked: ([PricoveryBookmarks.Entry], String) -> Void
    @EnvironmentObject private var feed: PricoveryFeedModel
    @EnvironmentObject private var store: PricoveryBookmarks
    @State private var replay: PricoveryBookmarks.Entry?
    @State private var section = "Bookmarks"
    @State private var listID: UUID?
    @State private var name = ""
    private var currentList: PricoveryBookmarks.Playlist? {
        store.collections.playlists.first { $0.id == listID }
    }
    private var entries: [PricoveryBookmarks.Entry] {
        switch section {
        case "Liked": return store.collections.likes
        case "History": return store.collections.history
        case "Playlists": return currentList?.entries ?? []
        default: return store.items
        }
    }
    private func row(_ entry: PricoveryBookmarks.Entry) -> some View {
        HStack(spacing:12) {
            PricoveryStoredPoster(entry:entry).id(entry.owner.uuidString + entry.id + String(entry.child ?? 0))
            VStack(alignment:.leading,spacing:4) {
                Text(entry.title).font(.body.weight(.medium)).lineLimit(2)
                Text(URL(string:entry.post ?? entry.target)?.host ?? "Website").lineLimit(1)
                    .font(.caption).foregroundStyle(.secondary)
                HStack(spacing:4) {
                    Text(entry.saved,style:.date)
                    Text(entry.saved,style:.time)
                    if let kind = entry.kind { Text(kind == "image" ? "Photo" : "Video") }
                }.font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
        }.contentShape(Rectangle())
    }
    @ViewBuilder private func organize(_ entry: PricoveryBookmarks.Entry) -> some View {
        if let link = entry.post.flatMap({ URL(string:$0) }), link.query == nil && link.fragment == nil {
            ShareLink(item:link) { Label("Share original link",systemImage:"square.and.arrow.up") }
        }
        ForEach(store.collections.playlists) { list in
            Button("Add to " + list.name,systemImage:"text.badge.plus") { store.place(entry,in:list.id) }
        }
        Button("Organize playlists",systemImage:"folder.badge.plus") { section = "Playlists" }
        if section == "Bookmarks" {
            Button("Remove bookmark",role:.destructive) { if store.owner == entry.owner { store.remove(entry.id) } }
        } else if section == "Liked" {
            Button("Remove like",role:.destructive) { _ = store.setSavedLike(entry,liked:false) }
        } else if section == "Playlists", let id = listID {
            Button("Remove from playlist",role:.destructive) { store.place(entry,in:id,remove:true) }
        }
    }
    @ViewBuilder private func entryRow(_ entry: PricoveryBookmarks.Entry) -> some View {
        if section == "History" {
            row(entry).accessibilityElement(children:.combine)
                .swipeActions(edge:.trailing,allowsFullSwipe:false) {
                    Button("Remove",systemImage:"trash",role:.destructive) { store.removeHistory(entry) }
                }
                .accessibilityAction(named:Text("Remove from history")) { store.removeHistory(entry) }
        } else {
            HStack {
                Button { replay = entry } label: { row(entry) }.buttonStyle(.plain)
                Menu { organize(entry) } label: { Image(systemName:"ellipsis.circle").frame(width:44,height:44) }
                    .accessibilityLabel("Organize saved post")
            }
            .swipeActions(edge:.trailing,allowsFullSwipe:false) {
                if section == "Playlists", let id = listID {
                    Button("Remove",systemImage:"trash",role:.destructive) { store.place(entry,in:id,remove:true) }
                }
            }
        }
    }
    private func savedTile(_ entry: PricoveryBookmarks.Entry) -> some View {
        Button {
            if section == "Liked" { onPlayLiked(entries,entry.id) }
            else { replay = entry }
        } label: {
            VStack(alignment:.leading,spacing:4) {
                Rectangle().fill(.clear).aspectRatio(0.78,contentMode:.fit)
                    .overlay { PricoveryStoredPoster(entry:entry,grid:true) }
                    .clipped()
                if section == "Bookmarks" {
                    Text(entry.title).font(.subheadline.weight(.medium)).lineLimit(2)
                        .multilineTextAlignment(.leading).padding(.horizontal,6).padding(.bottom,6)
                }
            }.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.title.isEmpty ? "Saved post" : entry.title)
        .accessibilityHint("Opens the post. Touch and hold for playlist options.")
        .contextMenu { organize(entry) }
        .id(entry.owner.uuidString + entry.id + String(entry.child ?? 0))
    }
    // Keep List's row recycling. A single grid inside one List row eagerly reads every still.
    private func savedGrid(_ items: [PricoveryBookmarks.Entry]) -> some View {
        ForEach(0..<((items.count + 1) / 2),id:\.self) { i in
            let j = i * 2
            HStack(alignment:.top,spacing:2) {
                savedTile(items[j]).frame(maxWidth:.infinity)
                if j+1 < items.count { savedTile(items[j+1]).frame(maxWidth:.infinity) }
                else { Color.clear.frame(maxWidth:.infinity,maxHeight:1) }
            }
            .listRowInsets(EdgeInsets(top:1,leading:0,bottom:1,trailing:0))
            .listRowSeparator(.hidden)
        }
    }
    var body: some View {
        List {
            if !feed.previewProgress.isEmpty {
                HStack {
                    Text(feed.previewProgress).font(.footnote).foregroundStyle(.secondary)
                    if feed.repairingPreviews {
                        Spacer()
                        Button("Stop") { feed.stopPreviewRefresh() }
                    }
                }
            }
            if let error = store.error { Text(error).foregroundStyle(.secondary) }
            if section == "Playlists" {
                Section {
                    HStack {
                        TextField("New playlist",text:$name)
                        Button("Create") {
                            if let id = store.createList(name,owner:feed.profileID) {
                                listID = id
                                name = ""
                            }
                        }.disabled(name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
                    }
                    ForEach(store.collections.playlists) { list in
                        let owner = store.owner
                        Button { listID = list.id } label: {
                            HStack {
                                Label(list.name,systemImage:"folder")
                                Spacer()
                                Text("\(list.entries.count)")
                                if listID == list.id { Image(systemName:"checkmark") }
                            }
                        }.swipeActions(allowsFullSwipe:false) {
                            Button("Delete playlist",role:.destructive) {
                                if store.deleteList(list.id,owner:owner), listID == list.id { listID = nil }
                            }
                        }
                    }
                } footer: { Text("Touch and hold a bookmark or like to add it. Deleting a playlist keeps the original items.") }
            }
            Section {
                if entries.isEmpty { Text("No posts here yet.").foregroundStyle(.secondary) }
                if section == "Playlists", let id = listID {
                    ForEach(entries) { entry in entryRow(entry) }
                        .onMove { from,to in store.move(from,to:to,in:id) }
                } else if section == "Liked" || section == "Bookmarks" {
                    savedGrid(entries)
                } else {
                    ForEach(entries) { entry in entryRow(entry) }
                }
            } header: {
                if section == "Playlists" {
                    HStack {
                        Text(currentList?.name ?? "Select a playlist")
                        Spacer()
                        if currentList != nil { EditButton() }
                    }
                }
            } footer: {
                if section == "History" { Text("Swipe left to remove an individual item from viewing history. Clear all in Settings.") }
                else if section == "Playlists" { Text("Replay uses the original site or saved stream. Some links expire.") }
            }
        }
        .safeAreaInset(edge:.bottom,spacing:0) {
            Picker("Collection",selection:$section) {
                ForEach(["Bookmarks","Liked","History","Playlists"],id:\.self) { Text($0).tag($0) }
            }.pickerStyle(.segmented).padding(.horizontal,16).padding(.vertical,8).background(.bar)
        }
        .refreshable { await MainActor.run { store.refreshCollections() } }
        .onChange(of:store.previewRequest) { _,_ in
            feed.library = store
            feed.refreshPreviews(first:entries)
        }
        .onChange(of:store.owner) { _,_ in replay = nil; listID = nil; name = ""; section = "Bookmarks" }
        .fullScreenCover(item:$replay) { item in
            if store.owner == item.owner { PricoveryReplay(entry:item) }
        }
    }
}


@MainActor
private struct PricoveryReplay: View {
    let entry: PricoveryBookmarks.Entry
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @StateObject private var player = PricoveryFeedModel()
    @State private var unavailable = false
    @State private var triedPost = false
    @State private var started = false
    private func start() {
        started = true
        triedPost = false
        unavailable = !player.replay(entry)
    }
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                if unavailable || player.failedID != nil {
                    VStack(spacing:16) {
                        Text("This bookmark could not play. The link may have expired or the site may require sign-in.")
                            .multilineTextAlignment(.center)
                        Button("Retry") { start() }.buttonStyle(.borderedProminent)
                    }.padding(30)
                } else if let id = player.selected, let image = player.images[id] {
                    if ["image/gif","image/webp"].contains(image.mime) {
                        PricoveryImageSurface(image:image).allowsHitTesting(false)
                    } else { Image(uiImage:image.preview).resizable().scaledToFit() }
                } else if let id = player.selected, let active = player.players[id] {
                    VideoPlayer(player:active)
                } else { ProgressView().tint(.white) }
            }
            .navigationTitle(entry.title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Done") { dismiss() } }
                ToolbarItem(placement:.primaryAction) {
                    if let id = player.selected, let active = player.players[id] {
                        ReplaySoundControl(player:active,change:player.setMuted)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { if !started { start() } }
        .onChange(of:phase) { _,state in if !unavailable { player.setEnabled(state == .active) } }
        .task(id:player.failedID) {
            guard player.failedID == entry.target, !triedPost, let post = entry.post,
                  post != entry.target, PricoveryFeedModel.webURL(post) != nil else { return }
            triedPost = true
            if entry.kind == "image" || entry.child != nil {
                _ = await player.retrySavedResource(entry)
            } else if entry.kind == "directVideo" {
                unavailable = !player.replay(entry,usePost:true)
            }
        }
        .onDisappear { player.setEnabled(false) }
    }
}
@MainActor
private struct ReplaySoundControl: View {
    let player: AVPlayer
    let change: (Bool) -> Void
    @State private var muted = false
    var body: some View {
        Button {
            muted.toggle()
            change(muted)
        } label: { Image(systemName:muted ? "speaker.slash.fill" : "speaker.wave.2.fill") }
            .accessibilityLabel(muted ? "Unmute replay" : "Mute replay")
            .onAppear { muted = player.isMuted }
    }
}

