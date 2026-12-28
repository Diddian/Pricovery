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

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $selectedTab) {
                PricoveryFeedView(engineBusy: isRunning || isPackageRunning, onDownload: { link in
                    urlText = link
                    selectedTab = .download
                }, model:feed, onSearch:{ feed.exploreSearchOpen = true; selectedTab = .explore })
                .tabItem { Label("Tapes", systemImage: "play.rectangle") }
                .tag(AppTab.discover)

                PricoveryExplore(model:feed) { selectedTab = .discover }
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
                    onOpenOptions: openSavedDownloadActions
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
            .onChange(of:selectedTab) { _,tab in if tab == .console { selectedTab = .settings } }
            .environmentObject(bookmarks)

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
        }
        .onChange(of: isPackageRunning, initial: true) { _, _ in
            Diagnostics.note("packages.running", isPackageRunning ? 1 : 0)
            syncIdleTimerDisabled()
            BackgroundShortcutDownloader.shared.isAppBusy = isRunning || isPackageRunning
            consumePendingSharedDownloadIfNeeded()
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
import AVFAudio

struct PricoverySource: Codable, Identifiable, Hashable {
    let url: String
    var useSession = false
    var enabled: Bool? = nil
    var isEnabled: Bool { enabled ?? true }
    // Keep source identity, order and session permission stable across lessons.
    var taughtPage: String? = nil
    var id: String { url }
    var listing: String { taughtPage ?? url }
}
struct PricoveryProfile: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var sources: [PricoverySource]
    var preferredTags: [String] = []
    var learnedTags: [String: Int] = [:]
    init(id: UUID, name: String, sources: [PricoverySource], preferredTags: [String] = [], learnedTags: [String: Int] = [:]) {
        self.id = id; self.name = name; self.sources = sources
        self.preferredTags = preferredTags; self.learnedTags = learnedTags
    }
    private enum CodingKeys: String, CodingKey { case id, name, sources, preferredTags, learnedTags }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        sources = try c.decode([PricoverySource].self, forKey: .sources)
        preferredTags = try c.decodeIfPresent([String].self, forKey: .preferredTags) ?? []
        learnedTags = try c.decodeIfPresent([String: Int].self, forKey: .learnedTags) ?? [:]
    }
}
enum PricoveryProfilePolicy {
    static func listingURL(_ page: URL) -> URL? {
        guard page.scheme?.lowercased() == "https", page.user == nil, page.password == nil, page.port == nil,
              let host = page.host, !host.isEmpty,
              var c = URLComponents(url:page,resolvingAgainstBaseURL:false) else { return nil }
        // Save navigation parameters only. Ignore trackers, session keys,
        // playback credentials and redirect targets obtained while browsing.
        let allowed: Set<String> = ["q","s","search","query","category","sort","sort_by","order","type","tag","filter","sub","section","view","tab","topic","channel","id","v","vid","video_id","videoid","clip_id","reel_id","lang","page","p"]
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
    static let ahead = 6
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
    static func upcoming(index: Int, count: Int) -> Range<Int> {
        guard index >= 0, index < count else { return 0..<0 }
        return (index + 1)..<min(count, index + 1 + ahead)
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

private struct PricoveryClip: Codable, Identifiable, Hashable {
    let url: String
    let title: String
    let thumbnail: String?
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
    var formatName: String {
        switch URL(string:url)?.pathExtension.lowercased() {
        case "gif": return "GIF"
        case "webp": return "WebP"
        default: return isImage ? "Photo" : "Video"
        }
    }
    var stableKey: String {
        guard var parts = URLComponents(string:postLink ?? galleryID ?? url) else { return id }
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
    var id: String { galleryID ?? url }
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
    let streams: [String]?
    let more: Bool?
    let cached: Bool?
}

private enum FeedEvent: String {
    case saved, reopened, resumed, publicScan, sessionScan, selectorMatches, seenBefore, adMarks, newLinks, scroll, noMovement, nextPage
    case imageAuth, imageSize, imageType, imageDecode
    case queued, playable, excluded, rejected, noMatch, exhausted, stalled, retry, limit, navigationFailed, readFailed, prompt, disabled, capacity, duplicateBatch, missingSource
}
private struct SourceActivity {
    let number: Int
    var last: FeedEvent?
    var counts: [FeedEvent:Int] = [:]
    var matches: Int?
    var status: String {
        switch last {
        case .saved: return "Location saved. Tap Add media in the browser."
        case .resumed: return "Continuing from the taught page."
        case .reopened, .publicScan: return "Scanning a fresh copy without the website session."
        case .sessionScan: return "Scanning with the profile’s website session."
        case .noMatch: return "The saved location found no more media. Check the page and teach it again."
        case .exhausted: return "The page stopped moving and offered no next page."
        case .stalled: return "The page moved but exposed no new media links."
        case .duplicateBatch: return "The site returned the same or excluded items repeatedly."
        case .limit: return "Reached the scan limit. Retry to restart this source."
        case .capacity: return "This source paused to limit the number of open pages. Retry to resume it."
        case .navigationFailed: return "Could not load the listing page. Check it in the browser."
        case .readFailed: return "WebKit could not read the page."
        case .prompt: return "Open the browser to complete the site’s prompt."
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
        case .scroll, .nextPage: return "Looking for more media."
        default: return "Waiting for a scan."
        }
    }
    mutating func record(_ event: FeedEvent, _ count: Int) {
        counts[event,default:0] += count
        if event == .selectorMatches { matches = count; return }
        if event == .adMarks || event == .seenBefore || event == .noMovement { return }
        let stopped: [FeedEvent] = [.noMatch,.exhausted,.stalled,.duplicateBatch,.limit,.capacity,.navigationFailed,.readFailed,.prompt,.disabled]
        if let last, stopped.contains(last), [.playable,.queued,.rejected,.excluded,.newLinks].contains(event) { return }
        last = event
    }
}
@MainActor
private struct BrowserBatch {
    let page: URL
    let links: [PricoveryClip]
    let profile: UUID
    let live: WKWebView?
}


@MainActor
private final class PricoveryFeedModel: ObservableObject {
    @Published private(set) var activity: [String:SourceActivity] = [:]
    private var nextNumber = 0
    var hasCandidates: Bool { !pending.isEmpty || !restarts.isEmpty || !refills.isEmpty || !cursors.isEmpty || (automatic && !pageOffsets.isEmpty) }
    weak var library: PricoveryBookmarks?
    @Published var exploreQuery = ""
    @Published var exploreSearchOpen = false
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
              let slot = profiles[i].sources.firstIndex(where:{ $0.id == source.id }),
              profiles[i].sources[slot].isEnabled != value else { return }
        profiles[i].sources[slot].enabled = value
        chosen = true
        saveProfiles()
        Diagnostics.note("source.enabled",value ? 1 : 0)
        resetFeed()
    }
    func restoreSource(_ source: PricoverySource, at index: Int) {
        guard let i = profiles.firstIndex(where:{ $0.id == profileID }),
              !activeProfile.sources.contains(where:{ $0.id == source.id }) else { return }
        profiles[i].sources.insert(source,at:min(index,profiles[i].sources.count))
        saveProfiles()
    }
    func refreshFromTop(busy: Bool) async {
        guard enabled, !busy, scrubbingID == nil, !loading else { return }
        refresh(busy:false)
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
        child.galleryID = clip.id
        child.postLink = clip.postLink ?? gallery.first?.postLink
        child.accountSource = clip.accountSource
        child.child = n
        players.removeValue(forKey:clip.id)?.pause()
        images[clip.id] = nil
        pinned[clip.id] = nil
        playbackRoutes[clip.id] = nil
        clips[index] = child
        activate(clip.id)
    }
    func canCorrect(_ clip: PricoveryClip, photo: Bool) -> Bool {
        guard let raw = photo ? clip.thumbnail : clip.postLink, raw != clip.url,
              let url = Self.webURL(raw), !excluded(url) else { return false }
        if photo { return !clip.isImage }
        guard let origin = Self.webURL(clip.accountSource ?? clip.originalPage ?? clip.url) else { return false }
        return url.scheme == "https" && url.host?.lowercased() == origin.host?.lowercased()
    }
    func changeInterpretation(_ clip: PricoveryClip, photo: Bool) {
        guard canCorrect(clip,photo:photo) else {
            message = "Teach the full link or photo on the original website."
            return
        }
        if let slot = pending.firstIndex(where:{ $0.id == clip.id }) {
            clips.append(contentsOf:pending.prefix(slot + 1))
            pending.removeFirst(slot + 1)
        }
        guard let index = clips.firstIndex(where:{ $0.id == clip.id }) else { return }
        let target = photo ? clip.thumbnail : clip.postLink
        guard let target, Self.webURL(target) != nil else {
            message = "No matching link. Open the source and teach a media location."
            return
        }
        var copy = PricoveryClip(url:target,title:clip.title,thumbnail:photo ? nil : (clip.isImage ? clip.url : clip.thumbnail),
                                 kind:photo ? "image" : nil,originalPage:clip.sourceURL,accountSource:clip.accountSource,tags:clip.tags)
        copy.linkedVideo = !photo
        copy.galleryID = clip.id
        copy.postLink = clip.postLink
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
    }
    private func replaceMedia(at index: Int, with copy: PricoveryClip) {
        let clip = clips[index]
        guard clip.id == copy.id else { return }
        if selected == clip.id { stop() }
        rejected.remove(clip.id)
        if failedID == clip.id { failedID = nil }
        if let file = temporaryVideos.removeValue(forKey:clip.id) { try? FileManager.default.removeItem(at:file) }
        players.removeValue(forKey:clip.id)?.pause()
        images[clip.id] = nil
        pinned[clip.id] = nil
        playbackRoutes[clip.id] = nil
        clips[index] = copy
        if selected == clip.id { activate(selected) }
    }
    // A site may recycle the same DOM slot while the browser is open. Do
    // not replace the visible item on proximity, list rank or URL host alone.
    private func applyConfirmedLink(_ links: [PricoveryClip], owner: String) {
        guard correction == .thumbnail, let id = selected,
              let index = clips.firstIndex(where:{ $0.id == id }) else { return }
        let clip = clips[index]
        guard clip.accountSource == owner, clip.gallery == nil else { return }
        let matches = links.filter { candidate in
            candidate.taught == true && !candidate.isImage && candidate.url != clip.url
                && (candidate.previewURLs?.contains(clip.url) == true || clip.postLink == candidate.url)
        }
        guard matches.count == 1, var replacement = matches.first, !isExcluded(replacement),
              !(skipLive && replacement.live == true),
              let page = Self.webURL(owner), let link = Self.webURL(replacement.url),
              page.scheme == "https", link.scheme == "https", page.host == link.host, page.port == link.port,
              !clips.contains(where:{ $0.id != id && $0.stableKey == replacement.stableKey }) else { return }
        replacement.galleryID = id
        replacement.accountSource = owner
        if replacement.postLink == nil && replacement.kind != "directVideo" { replacement.postLink = replacement.url }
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
    private func markViewed(_ clip: PricoveryClip) {
        guard !replaying, enabled, activeID == clip.id, observed.insert(clip.id).inserted else { return }
        if let source = clip.accountSource, let url = Self.webURL(source) { restored.remove(url) }
        viewerSiteCounts[siteName(clip),default:0] += 1
        orderOffset += 1
        library?.markViewed(clip,profile:profileID,actual:downloadURL(clip))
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
        activity[key] = state
        // Only a session-local number, fixed event type and integer count
        // leave this model. Never put the account, URL or DOM path in logs.
        Diagnostics.note("source.\(state.number).\(event.rawValue)",count)
    }
    private func reportClip(_ clip: PricoveryClip, _ event: FeedEvent) {
        if let value = clip.accountSource, let owner = Self.webURL(value) { report(owner,event) }
    }
    private func newScanner(_ url: URL) -> PortraitScanner {
        let scanner = PortraitScanner()
        let account = profileID, token = generation
        scanner.observe = { [weak self, weak scanner] event,value in
            guard let self, let scanner, self.profileID == account,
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
        if let scanner = cursors[owner], scanner.canAdvance {
            cursorOrder.removeAll { $0 == owner }
            cursorOrder.insert(owner,at:0)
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
    private var cursorOrder: [URL] = []
    @Published private(set) var refilling = false
    private var refills: [URL:(id:UUID, task:Task<Void,Never>)] = [:] {
        didSet {
            if refilling != !refills.isEmpty { refilling = !refills.isEmpty }
        }
    }
    private func cancelRefill(_ owner: URL) {
        refills.removeValue(forKey:owner)?.task.cancel()
    }
    private func cancelRefills() {
        for job in refills.values { job.task.cancel() }
        refills.removeAll()
    }
    private var restarts: [URL] = []
    private var refillMisses: [URL:Int] = [:]
    private var pinned: [String:URL] = [:]
    private var playbackRoutes: [String:String] = [:]
    func routeSummary(_ clip: PricoveryClip) -> String {
        let signal = clip.evidencePath ?? (clip.linkedVideo == true ? "Full post link" : clip.taught == true ? "Taught selector" : "Page candidate")
        if let route = playbackRoutes[clip.id] { return signal + " → " + route }
        if images[clip.id] != nil { return signal + " → Image decoder" }
        return signal
    }
    private var mute = UserDefaults.standard.bool(forKey:"pricovery.muted")
    private var audioActive = false
    private var automatic: Bool { prefs.object(forKey:"pricovery.continuous") as? Bool ?? true }
    private var filtersKey: String { "pricovery.excluded.v1." + profileID.uuidString }
    struct Exclusion: Identifiable, Codable, Equatable {
        let domain: String
        let key: String?
        var id: String { domain + "|" + (key ?? "*") }
        var isDirectory: Bool { key?.hasPrefix("directory.v1.") == true }
        var scopeLabel: String {
            guard let key else { return "Entire host" }
            if isDirectory { return "Website path · " + String(key.suffix(7)) }
            return "Single item · " + String(key.prefix(6))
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
    private func saveExclusions() {
        if let data = try? JSONEncoder().encode(exclusions) { prefs.set(data,forKey:filtersKey) }
    }
    func excluded(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased(), !exclusions.isEmpty else { return false }
        let rules = self.exclusions.filter { $0.domain == host }
        guard !rules.isEmpty else { return false }
        if rules.contains(where:{ $0.key == nil }) { return true }
        let itemKey = identifier(url)
        if rules.contains(where:{ $0.key == itemKey }) { return true }
        guard rules.contains(where:{ $0.isDirectory }) else { return false }
        return directoryKeys(for:url).contains { rules.contains($0.exclusion) }
    }
    private func isExcluded(_ clip: PricoveryClip) -> Bool {
        guard !exclusions.isEmpty else { return false }
        let stable = clip.stableKey
        if let resource = Self.webURL(clip.url), excluded(resource) { return true }
        if stable != clip.url, let post = Self.webURL(stable), excluded(post) { return true }
        if let actual = downloadURL(clip), actual.absoluteString != clip.url, excluded(actual) { return true }
        return false
    }
    func unblock(_ item: Exclusion) {
        exclusions.removeAll { $0.id == item.id }
        saveExclusions()
    }
    func block(_ clip: PricoveryClip, domain: Bool) {
        // An item exclusion follows the stable post, even when the CDN rotates its stream URL.
        let target = domain ? (downloadURL(clip) ?? Self.webURL(clip.url)) : Self.webURL(clip.stableKey)
        guard let url = target, let host = url.host?.lowercased() else { return }
        applyExclusion(Exclusion(domain:host, key:domain ? nil : identifier(url)))
    }
    private func applyExclusion(_ rule: Exclusion) {
        if !exclusions.contains(rule) {
            exclusions = Array((exclusions + [rule]).suffix(200))
            saveExclusions()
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
            if !value && key == activeID { enableAudio(player) }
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
            try session.setCategory(.playback,mode:.moviePlayback)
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
        cancelRefills()
        for cursor in cursors.values { cursor.close() }
        cursors.removeAll()
        cursorOrder.removeAll()
        restored.removeAll(); queuedRestores.removeAll()
        restarts.removeAll()
        refillMisses.removeAll()
    }
    private func retainCursor(_ scanner: PortraitScanner, for url: URL) {
        guard automatic, scanner.canAdvance else { scanner.close(); return }
        if let old = cursors[url], old !== scanner { old.close() }
        cursorOrder.removeAll { $0 == url }
        while cursorOrder.count >= 6 {
            let slot = cursorOrder.firstIndex(where:{ refills[$0] == nil }) ?? 0
            let victim = cursorOrder.remove(at:slot)
            cancelRefill(victim)
            cursors.removeValue(forKey:victim)?.close()
            if !restored.contains(victim) { queuedRestores.insert(victim) }
            report(victim,.capacity)
        }
        cursors[url] = scanner
        cursorOrder.append(url)
    }
    private func scanListing(_ url: URL, profile: UUID, signedIn: Bool, token: UUID, onGate: () -> Void) async -> [PricoveryClip] {
        guard enabledSource(url.absoluteString) else { return [] }
        let entry = entryURL(url)
        let authorized = signedIn && entry.host?.lowercased() == url.host?.lowercased()
        if !automatic {
            report(url,.disabled)
            return await PortraitScanner.collect(entry, profile:profile, signedIn:authorized, onGate:onGate)
        }
        let scanner = newScanner(url)
        report(url,authorized ? .sessionScan : .publicScan)
        let result = await scanner.begin(entry,profile:profile,signedIn:authorized,onGate:onGate)
        guard generation == token, profileID == profile, !Task.isCancelled else { scanner.close(); return [] }
        if !result.isEmpty || scanner.canAdvance { retainCursor(scanner,for:url) } else { scanner.close() }
        return result
    }
    // A site may wait for DOM mutations for several seconds. It gets its own
    // cancellable task. A playlist page must never run inside the player pump.
    private func refillListings() {
        guard enabled, automatic, pending.count < 150 else { return }
        // While other websites are starting, allow just one existing listing
        // to continue. Never queue another extraction behind a busy interpreter.
        let limit = loading || ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 2
        guard refills.count < limit else { return }
        if let waiting = queuedRestores.first(where:{ owner in
            !pending.contains(where:{ $0.accountSource == owner.absoluteString }) && cursors[owner] == nil
        }) {
            queuedRestores.remove(waiting)
            restored.insert(waiting)
            if enabledSource(waiting.absoluteString) { restarts.append(waiting) }
        }
        let available = pending.reduce(into:[String:Int]()) { counts, clip in
            if let source = clip.accountSource { counts[source,default:0] += 1 }
        }
        while refills.count < limit {
            let reload = restarts.first { !loading && refills[$0] == nil && enabledSource($0.absoluteString) }
            let cursor = cursorOrder.first { url in
                refills[url] == nil && cursors[url]?.canAdvance == true && enabledSource(url.absoluteString)
                    && (available[url.absoluteString] ?? 0) < 3
            }
            let page = pageOffsets.filter {
                !loading && refills[$0.key] == nil && cursors[$0.key] == nil && enabledSource($0.key.absoluteString)
                    && (available[$0.key.absoluteString] ?? 0) < 3
            }.min { a,b in a.value == b.value ? a.key.absoluteString < b.key.absoluteString : a.value < b.value }
            guard let url = reload ?? cursor ?? page?.key else { break }
            let offset = reload == nil && cursor == nil ? page?.value : nil
            scheduleRefill(url, reopen:reload != nil, offset:offset)
        }
    }
    private func scheduleRefill(_ url: URL, reopen: Bool, offset: Int?) {
        let stamp = UUID(), token = generation, profile = profileID
        let task = Task { @MainActor [weak self] in
            guard let self, !Task.isCancelled, self.refills[url]?.id == stamp else { return }
            defer {
                if self.refills[url]?.id == stamp {
                    self.refills[url] = nil
                    self.refillListings()
                }
            }
            var gated = false
            let batch: [PricoveryClip]
            let old = self.activity[url.absoluteString]?.counts[.queued] ?? 0
            if let offset {
                batch = await self.fetch(url,profile:profile,token:token,offset:offset)
            } else if reopen {
                batch = await self.scanListing(url,profile:profile,signedIn:self.isSessionEnabled(url.absoluteString),
                                               token:token,onGate:{ gated = true })
            } else if let scanner = self.cursors[url] {
                let index = self.clips.firstIndex(where:{ $0.id == self.selected }) ?? -1
                let shallow = self.clips.count - index - 1 < 2
                batch = await scanner.more(profile:profile,goal:shallow ? 1 : 4,onGate:{ gated = true })
            } else { return }
            guard !Task.isCancelled, self.refills[url]?.id == stamp, self.generation == token,
                  self.profileID == profile, self.enabledSource(url.absoluteString) else { return }
            self.restarts.removeAll { $0 == url }
            self.cursorOrder.removeAll { $0 == url }
            if gated { self.review(url); self.report(url,.prompt); self.pageOffsets[url] = nil }
            let mapped = batch.map { clip in
                var copy = clip
                copy.accountSource = url.absoluteString
                return copy
            }
            self.append(mapped)
            if (self.activity[url.absoluteString]?.counts[.queued] ?? 0) == old && !reopen { self.refillMisses[url,default:0] += 1 }
            else { self.refillMisses[url] = 0 }
            let repeated = (self.refillMisses[url] ?? 0) >= 3
            if self.cursors[url]?.canAdvance == true, !gated, !repeated {
                self.cursorOrder.append(url)
            } else {
                if !gated && repeated {
                    self.pageOffsets[url] = nil
                    self.report(url,.duplicateBatch)
                } else if let offset, self.pageOffsets[url] == offset {
                    // A failed attempt must not immediately request the same page forever.
                    self.pageOffsets[url] = nil
                    self.report(url,.stalled)
                }
                self.cursors.removeValue(forKey:url)?.close()
            }
        }
        refills[url] = (stamp,task)
    }
    func continuousChanged(_ value: Bool) {
        if !value {
            endCursors()
            for item in activeProfile.sources {
                if let url = Self.webURL(item.url) { report(url,.disabled) }
            }
        } else if chosen {
            for item in activeProfile.sources where item.taughtPage != nil && item.isEnabled {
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
    @Published var selected: String?
    enum Correction { case thumbnail, ad }
    private(set) var correction: Correction?
    @Published var browserURL: URL?
    @Published private(set) var reviewSites: [URL] = []
    private func review(_ url: URL) {
        if !reviewSites.contains(url) { reviewSites.append(url) }
        Diagnostics.note("privacy.review")
    }
    func retryUsingSession(_ url: URL, busy: Bool) {
        guard !busy else { message = "Wait for the current download before retrying."; return }
        guard let source = activeProfile.sources.first(where: { $0.url == url.absoluteString }) else { return }
        if !source.useSession {
            guard let index = profiles.firstIndex(where: { $0.id == profileID }),
                  let slot = profiles[index].sources.firstIndex(where: { $0.id == source.id }) else { return }
            profiles[index].sources[slot].useSession = true
            saveProfiles()
        }
        reviewSites.removeAll { $0 == url }
        discover(url.absoluteString, busy: false)
    }
    @Published private(set) var profiles: [PricoveryProfile]
    @Published private(set) var profileID: UUID
    var activeProfile: PricoveryProfile { profiles.first(where: { $0.id == profileID }) ?? profiles[0] }
    private static let profileKey = "pricovery.profiles.v1"
    private static let defaultKey = "pricovery.defaultProfile.v1"
    @Published private(set) var defaultProfile: UUID?
    @Published private(set) var chosen = false
    init() {
        PricoverySessions.clearStaleTemporaryFiles()
        SitePrivacy.warmUp()
        let stored = UserDefaults.standard.data(forKey: Self.profileKey).flatMap { try? JSONDecoder().decode([PricoveryProfile].self, from: $0) } ?? []
        let loaded = stored.isEmpty ? [PricoveryProfile(id: UUID(), name: "Personal", sources: [])] : stored
        let saved = UserDefaults.standard.string(forKey: Self.defaultKey)
        let last = UserDefaults.standard.string(forKey:"pricovery.lastProfile")
        let legacy = loaded.count == 1 && !loaded[0].sources.isEmpty ? loaded[0] : nil
        let startup = loaded.first { $0.id.uuidString == saved } ?? loaded.first { $0.id.uuidString == last } ?? legacy
        profiles = loaded
        profileID = startup?.id ?? loaded[0].id
        defaultProfile = loaded.first { $0.id.uuidString == saved }?.id
        chosen = startup != nil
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
    private func saveProfiles() {
        guard let data = try? JSONEncoder().encode(profiles) else { message = "Could not save profiles."; return }
        prefs.set(data, forKey: Self.profileKey)
        if chosen && !replaying { prefs.set(profileID.uuidString,forKey:"pricovery.lastProfile") }
        library?.sync(profiles,current:chosen ? profileID : nil)
    }
    private func resetFeed() {
        generation = UUID()
        postponed.removeAll(); stableIDs.removeAll(); observed.removeAll()
        rejected.removeAll(); withheld = 0; viewerSiteCounts.removeAll(); orderOffset = 0
        dragLock = false; pendingReorder = false; selectedByUser = nil; resumePaused = nil
        pressureTask?.cancel()
        endCursors()
        pinned.removeAll()
        artworkCache.removeAllObjects()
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
        correction = nil
        selected = nil; source = nil; browserURL = nil; loading = false; message = ""
        failedID = nil
    }
    func selectProfile(_ id: UUID) {
        guard profiles.contains(where: { $0.id == id }) else { return }
        chosen = true
        guard id != profileID else { saveProfiles(); return }
        resetFeed()
        activity.removeAll()
        profileID = id
        showSeen = false
        exploreQuery = ""
        exploreSearchOpen = false
        readChoices()
        loadExclusions()
        Diagnostics.note("profile.switch")
        saveProfiles()
    }
    func createProfile(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        let profile = PricoveryProfile(id: UUID(), name: String(clean.prefix(50)), sources: [])
        profiles.append(profile)
        selectProfile(profile.id)
    }
    func renameProfile(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let index = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[index].name = String(clean.prefix(50))
        saveProfiles()
    }
    func addInterest(_ raw: String) {
        let tag = PricoveryProfilePolicy.normalizeTag(raw)
        guard !tag.isEmpty, let i = profiles.firstIndex(where: { $0.id == profileID }),
              !profiles[i].preferredTags.contains(tag), profiles[i].preferredTags.count < 50 else { return }
        profiles[i].preferredTags.append(tag)
        rankPending()
        saveProfiles()
    }
    func removeInterest(_ tag: String) {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[i].preferredTags.removeAll { $0 == tag }
        rankPending()
        saveProfiles()
    }
    func clearLearnedInterests() {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[i].learnedTags = [:]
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
    func feedback(_ clip: PricoveryClip, delta: Int, toggle: Bool = true) {
        guard selected == clip.id, clips.contains(where: { $0.id == clip.id }) else { return }
        let liked = library?.isLiked(clip, profile:profileID) ?? false
        let old = reactions[clip.id] ?? (liked ? 3 : 0)
        let value = old == delta && toggle ? 0 : delta
        guard old != value else { return }
        if let library, (value > 0) != liked {
            guard library.setLike(clip,profile:profileID,actual:downloadURL(clip),liked:value > 0) else {
                message = "Could not save your like."; return
            }
        }
        reactions[clip.id] = value == 0 ? nil : value
        learn(clip, points: value - old, reason: "feedback")
        message = value == 0 ? "Feedback removed" : value > 0 ? "More like this" : "Less like this"
        // Feedback changes the pending mix only. Preserve the already buffered window.
    }
    func movedForward(from clip: PricoveryClip) {
        guard enabled, activeID == clip.id, pausedID == nil, !clip.isImage,
              playedSeconds >= 0.35, playedSeconds < 1.4, reactions[clip.id] == nil,
              !learnedThisSession.contains(clip.id), players[clip.id]?.timeControlStatus == .playing,
              quickSkips.insert(clip.id).inserted else { return }
        learn(clip, points: -1, reason: "learn.skip")
    }
    func addSource(_ url: URL) {
        guard let index = profiles.firstIndex(where: { $0.id == profileID }),
              !profiles[index].sources.contains(where: { $0.url == url.absoluteString }) else { return }
        Diagnostics.note("source.add")
        chosen = true
        profiles[index].sources.append(PricoverySource(url: url.absoluteString))
        saveProfiles()
    }
    func setSession(_ enabled: Bool, source: PricoverySource) {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }),
              let s = profiles[i].sources.firstIndex(where: { $0.id == source.id }) else { return }
        Diagnostics.note("source.session.changed")
        resetFeed()
        profiles[i].sources[s].useSession = enabled
        saveProfiles()
    }
    func removeSource(_ source: PricoverySource) {
        guard let i = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        resetFeed()
        profiles[i].sources.removeAll(where: { $0.id == source.id })
        activity[source.url] = nil
        saveProfiles()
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
        clips.append(clip)
        reportClip(clip,.playable)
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
                for slot in PlaybackPolicy.upcoming(index: index, count: self.clips.count) {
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
                if let missing = PlaybackPolicy.upcoming(index: index, count: self.clips.count).first(where: {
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
                guard self.clips.count - index - 1 < PlaybackPolicy.ahead else { break }
                guard !self.pending.isEmpty else { break }
                let candidate = self.pending[0]
                self.yieldSlowCandidate(candidate.id)
                let start = ProcessInfo.processInfo.systemUptime
                if candidate.isImage {
                    let free = PlaybackPolicy.ahead - (self.clips.count - index - 1)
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
                self.refillListings()
                Diagnostics.note("candidate.ms", Int((ProcessInfo.processInfo.systemUptime - start) * 1000))
                if self.isExcluded(candidate) {
                    self.players.removeValue(forKey:candidate.id)?.pause()
                    self.images[candidate.id] = nil
                    self.pinned[candidate.id] = nil
                    self.reportClip(candidate,.excluded)
                    continue
                }
                if self.players[candidate.id] != nil || self.images[candidate.id] != nil {
                    let starting = self.selected == nil
                    self.admitValidated(candidate)
                    // Give activation the first turn without tying the remaining queue to startup.
                    if starting && !candidate.isImage { await Task.yield() }
                } else {
                    self.reportClip(candidate,.rejected)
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
            if player.timeControlStatus == .playing || player.rate > 0 {
                hold(clip.id, down: false)
                Diagnostics.note("pause")
                pausedID = clip.id
                player.pause()
            } else {
                if let item = player.currentItem, item.duration.isNumeric && player.currentTime() >= item.duration {
                    player.seek(to: .zero)
                }
                pausedID = nil
                player.play()
                monitorStart(clip.id)
            }
        } else {
            stop()
            players.removeValue(forKey: clip.id)
            activate(clip.id)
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
        if !dragLock, selectedByUser != id, let index = clips.firstIndex(where: { $0.id == id }), index + 1 < clips.count, skips < 5 {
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
                                 accountSource:source,linkedVideo:entry.linked)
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
    func entryURL(_ source: URL) -> URL {
        guard let item = activeProfile.sources.first(where:{ $0.url == source.absoluteString }),
              let page = item.taughtPage.flatMap(Self.webURL),
              page.scheme == "https", page.port == nil,
              source.host?.lowercased() == page.host?.lowercased() else { return source }
        return page
    }
    // A redirect to a different host must never inherit extraction permission.
    private func ownerURL(_ page: URL) -> URL? {
        guard let entry = PricoveryProfilePolicy.listingURL(page) else { return nil }
        if let same = activeProfile.sources.first(where:{ $0.url == entry.absoluteString || $0.listing == entry.absoluteString }) {
            return Self.webURL(same.url)
        }
        if let source, source.host?.lowercased() == entry.host?.lowercased(),
           activeProfile.sources.contains(where:{ $0.url == source.absoluteString }) { return source }
        return entry
    }
    func browserSessionAllowed(_ page: URL) -> Bool {
        guard let owner = ownerURL(page) else { return false }
        return isSessionEnabled(owner.absoluteString)
    }
    @discardableResult
    func rememberLesson(_ page: URL, session: Bool?) -> URL? {
        guard let entry = PricoveryProfilePolicy.listingURL(page), let owner = ownerURL(page),
              let i = profiles.firstIndex(where:{ $0.id == profileID }) else { return nil }
        chosen = true
        if !profiles[i].sources.contains(where:{ $0.url == owner.absoluteString }) {
            profiles[i].sources.append(PricoverySource(url:owner.absoluteString))
        }
        guard let j = profiles[i].sources.firstIndex(where:{ $0.url == owner.absoluteString }) else { return nil }
        let old = profiles[i].sources[j]
        profiles[i].sources[j].taughtPage = entry.absoluteString
        if let session { profiles[i].sources[j].useSession = session }
        if old != profiles[i].sources[j] {
            cancelRefill(owner)
            cursors.removeValue(forKey:owner)?.close()
            cursorOrder.removeAll { $0 == owner }
            restarts.removeAll { $0 == owner }
            pageOffsets[owner] = nil
            refillMisses[owner] = nil
        }
        saveProfiles()
        source = owner
        report(owner,.saved)
        return owner
    }

    var browserOwner: URL? { source }
    func teach(_ clip: PricoveryClip, as issue: Correction) {
        guard let page = Self.webURL(clip.accountSource ?? clip.originalPage ?? clip.sourceURL) else { return }
        openBrowser(page,correction:issue)
    }
    func openBrowser(_ url: URL, correction: Correction? = nil) {
        self.correction = correction
        Diagnostics.note("browser.explicit")
        source = url
        browserURL = entryURL(url)
    }
    func discover(_ text: String, busy: Bool, focus: Bool = false) {
        guard !busy else { message = "Wait for the current download or package update."; return }
        guard let url = Self.sourceInputURL(text) else { message = "Enter a website or playlist URL."; return }
        chosen = true
        guard enabledSource(url.absoluteString) else { message = "Turn this source on in Sources first."; return }
        if focus { resetFeed() }
        addSource(url)
        source = url
        discoveryTask?.cancel()
        cancelRefills()
        let token = UUID(), account = profileID
        generation = token
        loading = true
        message = ""
        discoveryTask = Task {
            let items = await fetch(url, profile: account, token: token)
            guard !Task.isCancelled, generation == token, profileID == account else { return }
            loading = false
            if !items.isEmpty { append(items) }
            else { message = "No playable media found. Open the browser and tap the shield to teach Tapes." }
            pump()
        }
    }
    func refresh(busy: Bool) {
        guard chosen, !busy, !loading else { return }
        let urls = activeProfile.sources.filter(\.isEnabled).compactMap { Self.webURL($0.url) }
        resetFeed()
        guard !urls.isEmpty else {
            message = activeProfile.sources.isEmpty ? "Add a source to this profile first." : "All sources are off. Enable one in Sources."
            return
        }
        let token = generation, account = profileID
        loading = true
        discoveryTask = Task { @MainActor in
            // Feed up to three independent WebKit scans. The interpreter still
            // has one owner. A slow site does not serialize the entire profile.
            var failed = 0
            await withTaskGroup(of: (Int,[PricoveryClip]).self) { group in
                var cursor = 0
                while cursor < min(3,urls.count) {
                    let i = cursor
                    group.addTask { [weak self] in
                        let items = await self?.fetch(urls[i],profile:account,token:token) ?? []
                        return (i,items)
                    }
                    cursor += 1
                }
                while let (_,items) = await group.next() {
                    guard !Task.isCancelled, self.generation == token, self.profileID == account else {
                        group.cancelAll(); return
                    }
                    if items.isEmpty { failed += 1 }
                    else { self.append(items) }
                    if cursor < urls.count {
                        let i = cursor
                        group.addTask { [weak self] in
                            let items = await self?.fetch(urls[i],profile:account,token:token) ?? []
                            return (i,items)
                        }
                        cursor += 1
                    }
                }
            }
            guard !Task.isCancelled, generation == token, profileID == account else { return }
            loading = false
            pump()
            if failed == urls.count { message = "No playable media. Check Source diagnostics or teach a source." }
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
    private func fetch(_ url: URL, profile: UUID, token: UUID, offset: Int = 0) async -> [PricoveryClip] {
        guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
        guard enabledSource(url.absoluteString) else { return [] }
        let learned = activeProfile.sources.contains { $0.url == url.absoluteString && $0.taughtPage != nil }
        if offset == 0 && learned {
            var stopped = false
            let rows = await scanListing(url,profile:profile,signedIn:isSessionEnabled(url.absoluteString),
                                         token:token,onGate:{ stopped = true })
            guard !Task.isCancelled, generation == token, profileID == profile else { return [] }
            if stopped { report(url,.prompt); review(url); return [] }
            if !rows.isEmpty || SitePrivacy.rules(entryURL(url),profile).previewMode == "linked" {
                if rows.isEmpty { review(url) }
                return order(rows.map { row in var item = row; item.accountSource = url.absoluteString; return item })
            }
            // A stale lesson must not disable extraction of the source the user entered.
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
        let scanFirst = url.scheme == "https" && url.port == nil &&
            (!pageLink || listing || shortSection || Self.queryFeed(url) || SitePrivacy.rules(url, profile).media != nil ||
             prefs.integer(forKey: key(url, "play.dom")) > 0)
        if offset == 0 && scanFirst && !learned {
            let found = await scanListing(url, profile: profile, signedIn: authorized, token:token, onGate: { gated = true })
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            if gated { report(url,.prompt); review(url); return [] }
            scanned = found.map { item in var copy = item; copy.accountSource = url.absoluteString; return copy }
            Diagnostics.note("scan", scanned.count)
            if SitePrivacy.rules(url,profile).previewMode == "linked" {
                if scanned.isEmpty { review(url) }
                return order(scanned)
            }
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
        let cookieFile = await PricoverySessions.temporaryCookieFile(profileID: profile, url: url, authorized: authorized)
        defer { PricoverySessions.remove(cookieFile) }
        guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
        let routes = offset > 0 ? ["extractor"] : galleryScore > extractScore ? ["gallery", "extractor"] : ["extractor", "gallery"]
        for route in routes {
            // Release the interpreter before other routes or WebKit fallback.
            guard await Self.acquirePython() else { return [] }
            defer { Self.pythonBusy = false }
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            var items: [PricoveryClip] = []
            if route == "extractor" {
                let raw = await PythonFlowRunner.pricoveryDiscover(url: url.absoluteString, resolve: false, cookieFilePath: cookieFile?.path, pageOffset: offset)
                guard !Task.isCancelled, token == generation, profile == profileID else { return [] }
                let response = try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8))
                items = response?.items ?? []
                if offset > 0 { Diagnostics.note("refill.page", offset / 30) }
                pageOffsets[url] = response?.more == true ? offset + 30 : nil
                if items.isEmpty && response?.error != nil { Diagnostics.note("extractor.empty") }
            } else {
                let gallery = await PythonFlowRunner.resolveGallery(url: url.absoluteString, cookieFilePath: cookieFile?.path, packageSourceJSON: "{}", liveLogFD: nil)
                items = gallery.items.filter { $0.mediaType == .image || $0.mediaType == .video }.prefix(40).map {
                    PricoveryClip(url: $0.url, title: $0.title, thumbnail: $0.thumbnailURL, kind: $0.mediaType == .image ? "image" : "directVideo", originalPage: url.absoluteString)
                }
            }
            guard !Task.isCancelled, profileID == profile, generation == token else { return [] }
            let skipDirectory = shortSection || Self.emptyQueryFeed(url)
            let valid = items.filter {
                Self.webURL($0.url) != nil && (!skipDirectory || $0.url != url.absoluteString)
            }.map { item in
                var item = item
                item.accountSource = url.absoluteString
                item.evidencePath = route == "gallery" ? "Gallery extraction" : "yt-dlp listing"
                return item
            }
            Diagnostics.note("discovery." + route, valid.count)
            reward(url, route, valid.isEmpty ? -1 : 1)
            if !valid.isEmpty { return order(valid + scanned) }
        }
        if offset == 0 && scanned.isEmpty && !scanFirst && !learned {
            let other = await scanListing(url, profile: profile, signedIn: authorized, token:token, onGate: { gated = true })
            guard !Task.isCancelled, generation == token, profileID == profile else { return [] }
            if gated { report(url,.prompt); review(url); return [] }
            scanned = other.map { item in var copy = item; copy.accountSource = url.absoluteString; return copy }
        }
        if scanned.isEmpty { Diagnostics.note("source.empty"); if offset == 0 { review(url) } }
        return order(scanned)
    }
    private func order(_ clips: [PricoveryClip]) -> [PricoveryClip] {
        let current = activeProfile
        let vertical = preferVertical
        return ranking.ordered(clips, profile: current, vertical: vertical)
    }
    func append(_ items: [PricoveryClip]) {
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
        for clip in order(items) where pending.count + accepted.count < capacity {
            guard Self.webURL(clip.url) != nil else { continue }
            if let owner = clip.accountSource, disabled.contains(owner) { continue }
            if isExcluded(clip) || (skipLive && clip.live == true) { count(clip,.excluded); continue }
            let key = clip.stableKey
            if hideSeen, library?.recent(key:key,profile:profileID) == true { hiddenCount += 1; continue }
            if stableIDs.contains(key) { count(clip,.seenBefore); continue }
            guard seenIDs.insert(clip.id).inserted else { count(clip,.seenBefore); continue }
            stableIDs.insert(key)
            accepted.append(clip)
            count(clip,.queued)
        }
        if hiddenCount > 0 { withheld += hiddenCount }
        for (site,summary) in counters {
            guard let url = Self.webURL(site) else { continue }
            for event in [FeedEvent.seenBefore, .excluded, .queued] {
                if let total = summary[event] { report(url,event,total) }
            }
        }
        if !accepted.isEmpty { pending.append(contentsOf:accepted) }
        if !accepted.isEmpty && pending.count > 1 {
            rankPending()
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
    func appendBrowserLinks(_ batch: BrowserBatch) {
        guard profileID == batch.profile, !batch.links.isEmpty else { return }
        let page = batch.page
        let lesson = SitePrivacy.rules(page,profileID)
        let taught = batch.links.contains { $0.taught == true } || lesson.media != nil
        let entry = PricoveryProfilePolicy.listingURL(page)
        let owner: URL
        if taught || lesson.previewMode != nil {
            guard let saved = rememberLesson(page,session:nil) else { return }
            owner = saved
        } else if let start = source {
            owner = start
        } else if let entry { owner = entry }
        else { return }
        let origin = owner.absoluteString
        guard enabledSource(origin) else { message = "Turn this source on in Sources to load it."; return }
        cancelRefill(owner)
        if taught {
            // Preserve the current and buffered posts during teaching.
            if loading {
                cancelRefills()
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
            let previews = Set(batch.links.flatMap { $0.previewURLs ?? [] })
            let corrected = Set(batch.links.filter { $0.taught == true }.map { $0.stableKey })
            let replaced = pending.filter {
                $0.accountSource == origin && (previews.contains($0.url) || corrected.contains($0.stableKey))
            }
            let ids = Set(replaced.map { $0.id })
            if !ids.isEmpty { pending.removeAll { ids.contains($0.id) } }
            for clip in replaced { seenIDs.remove(clip.id); stableIDs.remove(clip.stableKey) }
            applyConfirmedLink(batch.links,owner:origin)
        }
        correction = nil
        source = owner
        chosen = true
        reward(owner,"browser",1)
        reviewSites.removeAll { $0 == owner }
        cursors.removeValue(forKey:owner)?.close()
        cursorOrder.removeAll { $0 == owner }
        restarts.removeAll { $0 == owner }
        refillMisses[owner] = 0
        if automatic, entryURL(owner).scheme == "https" {
            let scanner = newScanner(owner)
            if let web = batch.live, isSessionEnabled(origin),
               page.host?.lowercased() == owner.host?.lowercased(),
               scanner.takeOver(web,page:page,profile:profileID,seed:batch.links) {
                retainCursor(scanner,for:owner)
                report(owner,.resumed)
            } else {
                // In public mode never reuse a signed-in browser or cookies.
                restarts.insert(owner,at:0)
                report(owner,.reopened)
            }
        } else if !automatic { report(owner,.disabled) }
        append(batch.links.map { item in
            var item = item
            item.accountSource = origin
            item.evidencePath = item.evidencePath ?? "Browser scan"
            return item
        })
        browserURL = nil
    }

    func setEnabled(_ value: Bool) {
        if !value && enabled { resumePaused = pausedID; dragLock = false }
        enabled = value
        if value {
            mute = prefs.bool(forKey:"pricovery.muted")
            if !automatic { endCursors() }
            activate(selected)
            pump()
        } else {
            cancelRefills()
            stop()
            releaseAudio()
        }
    }
    func stop(preservingPump: Bool = false) {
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
    func activate(_ id: String?, preservingPump: Bool = false) {
        guard enabled, let id else { return }
        if let position = pending.firstIndex(where:{ $0.id == id }) {
            let prefix = Array(pending.prefix(position + 1))
            pending.removeFirst(position + 1)
            clips.append(contentsOf:prefix)
            selectedByUser = id
        }
        guard let index = clips.firstIndex(where:{ $0.id == id }) else { return }
        if activeID == id { return }
        if selectedByUser != id { selectedByUser = nil }
        rejected.remove(id)
        stop(preservingPump: preservingPump)
        activeID = id
        playedSeconds = 0
        failedID = nil
        message = ""
        if index > 48 {
            for clip in clips.prefix(index - 24) { pinned[clip.id] = nil; playbackRoutes[clip.id] = nil }
            clips.removeFirst(index - 24)
        }
        let currentIndex = clips.firstIndex { $0.id == id } ?? 0
        let retain = Set([id] + PlaybackPolicy.upcoming(index: currentIndex, count: clips.count).map { clips[$0].id })
        pruneFiles(keeping: retain)
        players = players.filter { retain.contains($0.key) }
        images = images.filter { retain.contains($0.key) }
        let current = clips[currentIndex]
        waitingID = id
        if current.isImage { releaseAudio() }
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
        if let image { images[clip.id] = image }
        else if active { message = "Image unavailable or exceeds the preview limit." }
    }
    private let artworkCache: NSCache<NSString,UIImage> = {
        let cache = NSCache<NSString,UIImage>()
        cache.countLimit = 48
        cache.totalCostLimit = 24 * 1024 * 1024
        return cache
    }()
    private var frameRequests = 0
    // Use existing artwork first. No additional feed discovery, player, audio
    // session or browser is started just to draw a tile.
    func thumbnail(_ clip: PricoveryClip, allowVideoFrame: Bool) async -> UIImage? {
        let owner = profileID, stamp = generation
        let key = clip.url as NSString
        let size = CGSize(width:480,height:640)
        if let frame = images[clip.id]?.preview { return frame }
        if let cached = artworkCache.object(forKey:key) { return cached }
        var result: UIImage?
        if let link = clip.thumbnail ?? (clip.isImage ? clip.url : nil),
           let url = Self.webURL(link), !excluded(url), !Task.isCancelled {
            let photo = PricoveryClip(url:url.absoluteString,title:"",thumbnail:nil,kind:"image")
            if let bitmap = await loadImage(photo)?.preview, !Task.isCancelled {
                result = await bitmap.byPreparingThumbnail(ofSize:size)
            }
        }
        if result == nil, allowVideoFrame, !clip.isImage, clip.live != true,
           let url = downloadURL(clip), !excluded(url), !Task.isCancelled,
           owner == profileID, stamp == generation {
            // Cap frame extraction separately from the six playback slots.
            let limit = ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 2
            while frameRequests >= limit {
                do { try await Task.sleep(nanoseconds:60_000_000) } catch { return nil }
                guard owner == profileID, stamp == generation else { return nil }
            }
            guard !Task.isCancelled else { return nil }
            frameRequests += 1
            defer { frameRequests -= 1 }
            let asset = players[clip.id]?.currentItem?.asset ?? AVURLAsset(url:url)
            let generator = AVAssetImageGenerator(asset:asset)
            generator.maximumSize = size
            generator.appliesPreferredTrackTransform = true
            let time = CMTime(seconds:0.25,preferredTimescale:600)
            if let frame = try? await generator.image(at:time) { result = UIImage(cgImage:frame.image) }
        }
        guard let result, owner == profileID, stamp == generation, !Task.isCancelled else { return nil }
        if let pixels = result.cgImage {
            artworkCache.setObject(result,forKey:key,cost:pixels.bytesPerRow * pixels.height)
        }
        return result
    }
    private func loadImage(_ clip: PricoveryClip) async -> PricoveryImagePayload? {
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
    private func resolve(_ clip: PricoveryClip, file: URL? = nil) async -> PricoveryResponse? {
        let account = profileID
        let source = clip.accountSource ?? clip.sourceURL
        guard let page = Self.webURL(clip.url), !Task.isCancelled else { return nil }
        let cookies = await PricoverySessions.temporaryCookieFile(profileID: account, url: page,
            authorized: isSessionEnabled(source) && Self.webURL(source)?.host == page.host)
        defer { PricoverySessions.remove(cookies) }
        guard !Task.isCancelled, account == profileID else { return nil }
        guard await Self.acquirePython() else { return nil }
        defer { Self.pythonBusy = false }
        guard !Task.isCancelled, profileID == account else { return nil }
        let raw = await PythonFlowRunner.pricoveryDiscover(url: clip.url, resolve: true, cookieFilePath: cookies?.path, cachePath: file?.path ?? "")
        guard !Task.isCancelled, account == profileID else { return nil }
        return try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8))
    }
    private func validate(_ player: AVPlayer, clip: PricoveryClip, active: Bool) async -> Bool {
        let id = clip.id
        guard let item = player.currentItem else { return false }
        var started = false
        for _ in 0..<48 {
            guard !Task.isCancelled, enabled, !active || activeID == id else { return false }
            if item.status == .failed || player.status == .failed {
                Diagnostics.note("player.error", (item.error as NSError?)?.code ?? -1)
                return false
            }
            if item.status == .readyToPlay && player.status == .readyToPlay {
                if !active {
                    // HLS dimensions can remain unknown until the decoder starts.
                    if !started {
                        player.preroll(atRate: 1) { _ in }
                        started = true
                    }
                    if item.presentationSize.width > 0 && item.presentationSize.height > 0 {
                        players[id] = player
                        return true
                    }
                } else if !started {
                    players[id] = player
                    player.cancelPendingPrerolls()
                    enableAudio(player)
                    trackWatch(id, player: player)
                    if resumePaused == id {
                        player.pause()
                        pausedID = id
                    } else { player.playImmediately(atRate: 1) }
                    started = true
                }
                if active && (scrubbingID == id || pausedID == id || (player.timeControlStatus == .playing && player.currentTime().seconds > 0)) { return true }
            }
            do { try await Task.sleep(nanoseconds: 125_000_000) } catch { return false }
        }
        Diagnostics.note("player.timeout")
        return false
    }
    private func prepare(_ clip: PricoveryClip, active: Bool, directOnly: Bool = false) async -> AVPlayer? {
        let id = clip.id
        guard !Task.isCancelled else { return nil }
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
        var provenance = playbackRoutes[id] ?? "Direct stream"
        var urls: [URL]
        let profile = profileID
        let post = Self.webURL(clip.url)
        let origin = Self.webURL(clip.accountSource ?? clip.sourceURL)
        let canReadPost = !directOnly && pinned[id] == nil && clip.kind != "directVideo" &&
            PortraitScanner.sameSite(post?.host ?? "",origin?.host ?? "")
        let taughtFirst = canReadPost && (post.map { SitePrivacy.rules($0,profile).media?.hasPrefix("resource:") == true } ?? false)
        if let saved = pinned[id] { urls = [saved] }
        else if clip.kind == "directVideo" { urls = [post].compactMap { $0 } }
        else if taughtFirst { urls = [] }
        else {
            guard !directOnly else { return nil }
            let result = await resolve(clip)
            provenance = "yt-dlp"
            urls = (result?.streams ?? []).compactMap { Self.webURL($0) }.filter { clip.allowsPlayback($0) }
            if clip.linkedVideo == true { Diagnostics.note("preview.link.resolve",urls.count) }
        }
        guard !Task.isCancelled else { return nil }
        Diagnostics.note(active ? "variants" : "preload.variants", urls.count)
        let preferFile = score(clip, "mp4") > score(clip, "hls")
        for pass in 0...(canReadPost ? 1 : 0) {
            var variants = urls
            if pass == 1 && taughtFirst {
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                let fallback = await resolve(clip)
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                variants = (fallback?.streams ?? []).compactMap { Self.webURL($0) }.filter { clip.allowsPlayback($0) }
                urls += variants
                provenance = "yt-dlp"
            } else if pass == 1 || taughtFirst {
                guard !Task.isCancelled, profileID == profile, !active || activeID == id,
                      let page = post, let origin,
                      let a = page.host?.lowercased(), let b = origin.host?.lowercased(),
                      PortraitScanner.sameSite(a,b) else { break }
                let direct = await PortraitScanner.collect(page, profile:profile,
                    signedIn:a == b && isSessionEnabled(origin.absoluteString), singlePage:true)
                guard !Task.isCancelled, profileID == profile, !active || activeID == id else { return nil }
                variants = direct.filter { $0.kind == "directVideo" && (!taughtFirst || $0.taught == true) }
                    .compactMap { Self.webURL($0.url) }.filter { clip.allowsPlayback($0) }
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
                let player = AVPlayer(playerItem: item)
                player.isMuted = mute
                let route = url.pathExtension.lowercased() == "m3u8" ? "hls" : "mp4"
                let ok = await validate(player, clip: clip, active: active)
                guard !Task.isCancelled else { return nil }
                if active { record(clip, route, ok) }
                if ok {
                    pinned[id] = url
                    playbackRoutes[id] = provenance
                    if active { record(clip, "native", true) }
                    return player
                }
                player.pause()
                players.removeValue(forKey: id)
            }
        }
        guard !Task.isCancelled, !active || activeID == id else { return nil }
        if active { record(clip, "native", false) }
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

@MainActor
private struct PricoveryArtwork: View {
    let model: PricoveryFeedModel
    let clip: PricoveryClip
    var allowVideoFrame = false
    @State private var bitmap: UIImage?
    var body: some View {
        ZStack {
            Color(.secondarySystemBackground)
            if let picture = bitmap ?? model.images[clip.id]?.preview {
                Image(uiImage:picture).resizable().scaledToFill()
            } else {
                Image(systemName:clip.isImage ? "photo" : "play.rectangle").font(.title2).foregroundStyle(.secondary)
            }
        }
        .task(id:clip.url) {
            bitmap = nil
            let result = await model.thumbnail(clip,allowVideoFrame:allowVideoFrame)
            if !Task.isCancelled { bitmap = result }
        }
        .onDisappear { bitmap = nil }
    }
}

@MainActor
private struct PricoveryExplore: View {
    @ObservedObject var model: PricoveryFeedModel
    let play: () -> Void
    @State private var anchor: String?
    private var results: [PricoveryClip] {
        let term = model.exploreQuery.trimmingCharacters(in:.whitespacesAndNewlines)
            .trimmingCharacters(in:CharacterSet(charactersIn:"#@"))
        guard !term.isEmpty else { return model.pages }
        return model.pages.filter { item in
            item.displayTopics.contains { $0.localizedCaseInsensitiveContains(term) } ||
                item.creator?.localizedCaseInsensitiveContains(term) == true
        }
    }
    @FocusState private var searchFocused: Bool
    private let columns = [GridItem(.flexible(),spacing:2),GridItem(.flexible(),spacing:2)]
    private func tile(_ clip: PricoveryClip) -> some View {
        Button {
            searchFocused = false
            model.jump(clip.id)
            play()
        } label: {
            Rectangle().fill(.clear).aspectRatio(0.78,contentMode:.fit)
                .overlay { PricoveryArtwork(model:model,clip:clip,allowVideoFrame:true) }
                .clipped().contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(clip.title.isEmpty ? clip.formatName : clip.title)
        .accessibilityValue(clip.formatName + " · " + model.siteName(clip))
        .accessibilityHint("Open in Tapes")
    }
    private var searchField: some View {
        HStack(spacing:10) {
            Image(systemName:"magnifyingglass").foregroundStyle(.secondary)
            TextField("Search tags and creators",text:$model.exploreQuery)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .submitLabel(.search).focused($searchFocused)
                .onSubmit { searchFocused = false }
                .onAppear { searchFocused = true }
            Button {
                searchFocused = false
                model.exploreQuery = ""
                model.exploreSearchOpen = false
            } label: {
                Image(systemName:"xmark.circle.fill").frame(width:44,height:44)
            }.accessibilityLabel("Close search and clear filter")
        }
        .padding(.leading,16).background(.regularMaterial)
    }
    var body: some View {
        let items = results
        ScrollView {
            if items.isEmpty {
                ContentUnavailableView {
                    Label(model.exploreQuery.isEmpty ? "No posts yet" : "No matching tags",systemImage:"magnifyingglass")
                } description: { EmptyView() } actions: {
                    if !model.exploreQuery.isEmpty { Button("Clear search") { model.exploreQuery = "" } }
                    Button("Open Tapes") { play() }
                }.padding(.top,40)
            } else {
                LazyVGrid(columns:columns,spacing:2) {
                    ForEach(items) { clip in tile(clip).id(clip.id) }
                }.scrollTargetLayout()
            }
        }
        .scrollPosition(id:$anchor,anchor:.top)
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge:.top,spacing:0) {
            if model.exploreSearchOpen { searchField }
        }
        .overlay(alignment:.topTrailing) {
            if !model.exploreSearchOpen {
                Button { model.exploreSearchOpen = true } label: {
                    Image(systemName:"magnifyingglass").font(.body.weight(.semibold))
                        .foregroundStyle(.white).frame(width:44,height:44)
                        .background(.black.opacity(0.48),in:Circle())
                }.accessibilityLabel("Search tags and creators").padding(10)
            }
        }
        .onChange(of:model.exploreQuery) { _,_ in anchor = results.first?.id }
        .onDisappear { searchFocused = false }
    }
}


@MainActor
private struct PricoveryFeedView: View {
    let engineBusy: Bool
    let onDownload: (String) -> Void
    @ObservedObject var model: PricoveryFeedModel
    let onSearch: () -> Void
    @Environment(\.verticalSizeClass) private var verticalSize
    private var landscape: Bool { verticalSize == .compact }
    @EnvironmentObject private var bookmarks: PricoveryBookmarks
    @State private var fillOverride: Bool?
    @State private var peeking = false
    @State private var address = ""
    @State private var fullScreen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("pricovery.fullScreenTimeline") private var keepTimeline = true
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
    @State private var showProfiles = false
    @State private var tip: String?
    @State private var panel: DiscoverPanel?
    @State private var reload = false
    @AppStorage("pricovery.muted") private var muted = false
    @AppStorage("pricovery.continuous") private var continuous = true
    @State private var pendingShort: URL?
    @State private var pendingBrowse: URL?
    @State private var retrySite: URL?
    @State private var browserBatch: BrowserBatch?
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
                .onTapGesture(count: 2) { model.feedback(clip, delta: 3, toggle: false) }
                .onLongPressGesture(minimumDuration:0.32,maximumDistance:12,perform:{ peek(true,clip:clip) },onPressingChanged:{ down in
                    if !down { peek(false,clip:clip) }
                })
            } else if let player = model.players[clip.id] {
                Group {
                    if landscape && !clean {
                        VideoPlayer(player: player)
                    } else {
                        PricoveryPlayerSurface(player: player, tap: { tapPlayer(clip) },
                            hold: { down in model.hold(clip.id, down: down) },
                            like: { model.feedback(clip, delta: 3, toggle: false) },
                            peek: { down in peek(down,clip:clip) }, fill:fillOverride)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(clean ? "Show feed controls" : model.pausedID == clip.id ? "Play video" : "Pause video")
                            .accessibilityAction { tapPlayer(clip) }
                    }
                }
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
                if clip.thumbnail != nil {
                    PricoveryArtwork(model:model,clip:clip).scaledToFit().allowsHitTesting(false)
                }
                if clip.isImage && model.failedID != clip.id { ProgressView().tint(.white) }
            }
            if fullScreen && (clip.isImage || model.players[clip.id] == nil) {
                Button { showFullScreen(false) } label: { Color.clear.contentShape(Rectangle()) }
                    .buttonStyle(.plain).accessibilityLabel("Show feed controls")
            }
            if !clean && model.selected == clip.id && (!clip.isImage || model.failedID == clip.id) {
                if model.failedID == clip.id {
                    Button("Retry") { model.togglePlayback(clip) }.buttonStyle(.borderedProminent)
                } else if model.waitingID == clip.id {
                    ProgressView().tint(.white).allowsHitTesting(false)
                } else if model.players[clip.id] == nil || (!landscape && model.pausedID == clip.id) {
                    Button { model.togglePlayback(clip) } label: {
                        Image(systemName: "play.circle.fill").font(.system(size: 60)).foregroundStyle(.white)
                    }.accessibilityLabel("Play video")
                }
            }
        }
    }
    private var feedHeader: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Menu {
                    ForEach(model.profiles) { profile in
                        Button { model.selectProfile(profile.id); model.refresh(busy: engineBusy) } label: {
                            if model.chosen && model.profileID == profile.id { Label(profile.name, systemImage: "checkmark") }
                            else { Text(profile.name) }
                        }
                    }
                    Divider()
                    Button("Refresh feed",systemImage:"arrow.clockwise") { model.refresh(busy:engineBusy) }.disabled(engineBusy || model.loading)
                    Button("Sources",systemImage:"slider.horizontal.3") { panel = .order }
                    Button("Queue and media locations",systemImage:"list.bullet") { panel = .media }
                    Button("Source diagnostics",systemImage:"waveform.path.ecg") { panel = .diagnostics }
                    if model.withheld > 0 { Button("Show seen posts") { model.includeSeen() } }
                    Button("Suggest less",systemImage:"hand.thumbsdown") { panel = .less }
                    Button("Profiles and interests", systemImage: "person.crop.circle.badge.plus") { showProfiles = true }
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(model.pages.isEmpty ? "Pricovery" : "For You").font(.headline.bold()).lineLimit(1).minimumScaleFactor(0.7)
                        HStack(spacing: 4) {
                            Text(model.chosen ? model.activeProfile.name : "Choose profile").lineLimit(1)
                            Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold))
                        }.font(.caption).foregroundStyle(.secondary)
                    }
                }.tint(.primary).accessibilityLabel("Feed profile").accessibilityValue(model.activeProfile.name)
                Spacer()
                HStack(spacing:14) {
                    DiscoverTool(help:"Sources and priority",tip:$tip,perform:{ panel = .order }) {
                        Image(systemName:"line.3.horizontal.decrease")
                    }
                    DiscoverTool(help:"Search tags",tip:$tip,perform:onSearch) {
                        Image(systemName:"magnifyingglass")
                    }
                    DiscoverTool(help:"Add website",tip:$tip,perform:{ panel = .add }) {
                            Image(systemName:"globe")
                                .overlay(alignment:.bottomTrailing) {
                                    Image(systemName:"plus.circle.fill").font(.system(size:14,weight:.bold))
                                        .symbolRenderingMode(.palette).foregroundStyle(.black,.white)
                                        .background(.black,in:Circle()).offset(x:5,y:4)
                                }
                    }
                }.font(.system(size:22,weight:.medium)).foregroundStyle(.white).shadow(radius:3)
            }.padding(.horizontal, 16).padding(.vertical, 8)
            if let site = model.reviewSites.first, model.pages.isEmpty || showAddress {
                Button { model.openBrowser(site) } label: {
                    Label("Teach Tapes on " + (site.host ?? "website"), systemImage: "scope")
                        .font(.subheadline).padding(10)
                }.modifier(PricoveryGlassPanel())
            }
            if showAddress {
            HStack {
                Button { if let url = PricoveryFeedModel.sourceInputURL(address) { model.addSource(url); model.openBrowser(url); showBrowser = true } }
                label: { Image(systemName: "globe").font(.title2) }
                .accessibilityLabel("Browse website")
                .disabled(PricoveryFeedModel.sourceInputURL(address) == nil)
                TextField("Website or playlist URL", text: $address)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    .submitLabel(.go).onSubmit { submitSource() }
                Button { submitSource() } label: {
                    if model.loading { ProgressView() } else { Image(systemName: "arrow.right.circle.fill").font(.title2) }
                }.accessibilityLabel("Discover media").disabled(model.loading || engineBusy)
            }.padding(12).modifier(PricoveryGlassPanel()).padding(.horizontal, 12).padding(.bottom, 8)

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
    private func syncLibrary() {
        model.library = bookmarks
        bookmarks.sync(model.profiles,current:model.chosen ? model.profileID : nil)
    }
    private func bookmarkAction(_ clip: PricoveryClip) -> some View {
        let key = bookmarks.storedKey(clip,profile:model.profileID)
        return action(key == nil ? "bookmark" : "bookmark.fill",key == nil ? "Bookmark in Library" : "Remove bookmark") {
            if let key {
                model.message = bookmarks.remove(key) ? "Bookmark removed" : "Could not remove bookmark."
            } else {
                syncLibrary()
                let ok = bookmarks.add(clip,profile:model.profileID,actual:model.downloadURL(clip))
                model.message = ok ? "Bookmarked in Library" : "Could not save this link. Try again."
            }
        }
    }
    private func more(_ clip: PricoveryClip) -> some View {
        Menu {
            Button("Queue and media locations",systemImage:"list.bullet") { panel = .media }
            Menu("Correct this media",systemImage:"scope") {
                Section {
                    Button("This is an ad",systemImage:"minus.circle") { model.block(clip,domain:false) }
                    Button("This is a thumbnail",systemImage:"play.rectangle.on.rectangle") {
                        if model.canCorrect(clip,photo:false) { model.changeInterpretation(clip,photo:false) }
                        else { model.teach(clip,as:.thumbnail) }
                    }
                    if model.canCorrect(clip,photo:true) {
                        Button("This is a photo",systemImage:"photo") { model.changeInterpretation(clip,photo:true) }
                    }
                } header: { Text(model.routeSummary(clip)) }
                Section("Teach this website") {
                    Button("Teach full links",systemImage:"link") { model.teach(clip,as:.thumbnail) }
                    Button("Teach an ad layer",systemImage:"square.stack") { model.teach(clip,as:.ad) }
                }
            }
            Button("Download media",systemImage:"arrow.down.circle") {
                if let url = model.downloadURL(clip) { onDownload(url.absoluteString) }
                else { model.message = "No direct stream yet. Wait for playback or retry the video." }
            }
            if !clip.isImage {
                Button(muted ? "Unmute videos" : "Mute videos",systemImage:muted ? "speaker.wave.2" : "speaker.slash") { muted.toggle() }
            }
            Button(fillOverride == true ? "Fit media" : "Fill screen",systemImage:"arrow.up.left.and.down.right.magnifyingglass") { fillOverride = fillOverride != true }
            Divider()
            Button("Suggest less",systemImage:"hand.thumbsdown") { panel = .less }
            Button("Full description",systemImage:"text.alignleft") { panel = .details }
            Button("Open original website",systemImage:"safari") {
                if let url = PricoveryFeedModel.webURL(clip.sourceURL) { model.openBrowser(url) }
            }
            Button("Teach a media location",systemImage:"scope") {
                if let url = PricoveryFeedModel.webURL(clip.accountSource ?? clip.sourceURL) { model.openBrowser(url) }
            }
            Button("Source diagnostics",systemImage:"waveform.path.ecg") { panel = .diagnostics }
        } label: {
            Image(systemName:"ellipsis").font(.system(size:25,weight:.semibold)).frame(width:44,height:44)
                .foregroundStyle(.white).shadow(radius:4).contentShape(Rectangle())
        }.accessibilityLabel("More tools")
    }

    private func overlay(_ clip: PricoveryClip, bottom: CGFloat) -> some View {
        let liked = bookmarks.isLiked(clip,profile:model.profileID)
        let host = model.siteName(clip)
        return ZStack(alignment: .bottomLeading) {
            if !clean {
            LinearGradient(stops: [.init(color: .clear, location: 0.47), .init(color: .black.opacity(0.78), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing:6) {
                        Text(host.hasPrefix("www.") ? String(host.dropFirst(4)) : host)
                            .font(.subheadline.bold()).lineLimit(1)
                        if clip.isImage {
                            Text(clip.formatName).font(.caption2.weight(.bold)).padding(.horizontal,5).padding(.vertical,2)
                                .background(.white.opacity(0.22),in:RoundedRectangle(cornerRadius:4))
                        }
                        if let gallery = clip.gallery {
                            Text("\((clip.child ?? 0) + 1)/\(gallery.count)").font(.caption.monospacedDigit())
                        }
                    }
                    if !clip.title.isEmpty && clip.title != "/" {
                        Text(clip.title).font(.body.weight(.medium)).lineLimit(3)
                    }
                    let tags = clip.displayTopics
                    if !tags.isEmpty {
                        Text(tags.prefix(3).map { "#" + String($0.prefix(32)) }.joined(separator: "  "))
                            .font(.footnote.weight(.semibold)).lineLimit(1).foregroundStyle(.white.opacity(0.85))
                    }
                    if model.selected == clip.id && !model.message.isEmpty {
                        Text(model.message).font(.footnote.weight(.medium)).lineLimit(2)
                    }
                }
                .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { panel = .details }
                .accessibilityAddTraits(.isButton)
                VStack(spacing: 5) {
                    action(liked ? "heart.fill" : "heart",liked ? "Undo local like" : "More like this in Pricovery",
                           accent:liked ? .pink : .white) { model.feedback(clip,delta:3) }
                    action("minus.circle","Exclude this item") { model.block(clip,domain:false) }
                    bookmarkAction(clip)
                    action("arrow.up.left.and.arrow.down.right","Full screen · Tap the media to return") { showFullScreen(true) }
                    more(clip)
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
                            if !landscape || clean { overlay(clip, bottom: safe.safeAreaInsets.bottom) }
                        }.frame(width: proxy.size.width, height: proxy.size.height).clipped().id(clip.id)
                    }
                }.scrollTargetLayout()
            }.scrollIndicators(.hidden).scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollBounceBehavior(.always,axes:.vertical)
            .refreshable { await model.refreshFromTop(busy:engineBusy) }
            .accessibilityScrollAction { direction in
                guard let index = model.pages.firstIndex(where: { $0.id == model.selected }) else { return }
                let next = index + (direction == .bottom ? 1 : direction == .top ? -1 : 0)
                if model.pages.indices.contains(next) { model.selected = model.pages[next].id }
            }
            .scrollDisabled(model.scrubbingID != nil)
            .scrollPosition(id: $model.selected)
            .onChange(of:draggingFeed) { _, value in model.setDrag(value) }
            .simultaneousGesture(DragGesture(minimumDistance:24).updating($draggingFeed) { _, value, _ in
                value = true
            }.onEnded { value in
                if abs(value.translation.width) > max(45,abs(value.translation.height)*1.5),
                   model.scrubbingID == nil, let clip = model.pages.first(where:{ $0.id == model.selected }) {
                    model.selectChild(value.translation.width < 0 ? 1 : -1,of:clip)
                }
                Diagnostics.note("drag.vertical", Int(value.translation.height))
            })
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
                            Button("Browse \(url.host ?? "source")") { model.openBrowser(url) }
                        }
                    }
                }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                pager
            }

            if (!landscape && !clean) || model.pages.isEmpty {
                feedHeader.transition(reduceMotion ? .opacity : .move(edge:.top).combined(with:.opacity))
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
        .onChange(of:muted) { _,value in model.setMuted(value) }
        .onChange(of:continuous) { _,value in model.continuousChanged(value) }
        .toolbar((landscape || clean) && !model.pages.isEmpty ? .hidden : .automatic, for: .tabBar)
        .statusBarHidden((landscape || clean) && !model.pages.isEmpty)
        .onChange(of:model.pages.isEmpty) { _,empty in if empty { fullScreen = false } }
        .onChange(of:model.failedID) { _,failed in if clean && failed != nil { showFullScreen(false) } }
        .accessibilityAction(.escape) { if clean { showFullScreen(false) } }
        .ignoresSafeArea(.container, edges: landscape && !model.pages.isEmpty ? .all : [])
        .environment(\.colorScheme, .dark)
    }
    private var observedContent: some View {
        feedContent
        .onChange(of: model.loading) { _, busy in if busy { showAddress = false } }
        .onChange(of: model.profileID) { _,_ in address = ""; syncLibrary() }
        .onChange(of: model.chosen) { _,_ in syncLibrary() }
        .onChange(of: showProfiles) { _,open in if !open { syncLibrary() } }
        .onChange(of: landscape) { _, value in Diagnostics.note("landscape", value ? 1 : 0) }
        .onChange(of: model.selected) { old, id in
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
            model.setEnabled(panel == nil && visible && !busy && phase == .active && !showBrowser && !showProfiles)
            if panel == nil && visible && !busy && suggestion == nil && model.clips.isEmpty && !model.activeProfile.sources.isEmpty && !showBrowser && !showProfiles { model.refresh(busy: false) }
        }
        .onChange(of: phase) { _, value in model.setEnabled(panel == nil && visible && value == .active && !engineBusy && !showBrowser && !showProfiles) }
        .onChange(of: showBrowser) { _, open in model.setEnabled(browserBatch == nil && panel == nil && visible && !open && !engineBusy && phase == .active && !showProfiles) }
        .onChange(of: showProfiles) { _, open in model.setEnabled(panel == nil && visible && !open && !engineBusy && phase == .active && !showBrowser) }
        .onDisappear { self.visible = false; self.model.setEnabled(false) }
        .onAppear {
            visible = true
            syncLibrary()
            model.setEnabled(browserBatch == nil && panel == nil && visible && !engineBusy && phase == .active && !showBrowser && !showProfiles)
            if browserBatch == nil && !showBrowser && !model.hasCandidates && model.clips.isEmpty &&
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
            model.setEnabled(value == nil && visible && phase == .active && !engineBusy && !showBrowser && !showProfiles)
        }
        .sheet(item:$panel,onDismiss:{
            syncLibrary()
            let refresh = reload
            reload = false
            if let url = pendingShort { pendingShort = nil; model.discover(url.absoluteString,busy:engineBusy,focus:true) }
            else if let url = pendingBrowse { pendingBrowse = nil; model.openBrowser(url); showBrowser = true }
            else if refresh { model.refresh(busy:engineBusy) }
        }) { value in
            DiscoverOptions(model:model,panel:value,reload:$reload,browse:$pendingBrowse,shortURL:$pendingShort)
        }
        .sheet(isPresented: $showProfiles, onDismiss: {
            if model.pages.isEmpty && !model.activeProfile.sources.isEmpty { model.refresh(busy: engineBusy) }
        }) {
            PricoveryProfileSheet(model:model)
        }
        .fullScreenCover(isPresented: $showBrowser, onDismiss: {
            model.browserURL = nil
            if let batch = browserBatch {
                browserBatch = nil
                model.appendBrowserLinks(batch)
                model.setEnabled(visible && !engineBusy && phase == .active && !showProfiles && panel == nil)
            } else if let site = retrySite {
                retrySite = nil
                model.retryUsingSession(site, busy: engineBusy)
            }
        }) {
            if let url = model.browserURL {
                PricoveryBrowserView(url: url, profileID: model.profileID, correction:model.correction, onRemember: { model.addSource($0) }, onRetry: {
                    retrySite = model.browserOwner ?? url
                    showBrowser = false
                }, onLesson:{ page,allow in
                    model.rememberLesson(page,session:allow)
                }, sessionAllowed:{ model.browserSessionAllowed($0) }) { batch in
                    browserBatch = batch
                    showBrowser = false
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
            let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
            tap.require(toFail: press)
            let double = UITapGestureRecognizer(target: self, action: #selector(liked))
            double.numberOfTapsRequired = 2
            double.require(toFail: press)
            tap.require(toFail: double)
            addGestureRecognizer(double)
            addGestureRecognizer(press)
            addGestureRecognizer(tap)
        }
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            edgePress = PlaybackPolicy.edge(x:touch.location(in:self).x,width:bounds.width)
            return edgePress || peekAction != nil
        }
        @objc private func tapped() { tapAction?() }
        @objc private func liked() { likeAction?() }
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
    static let inventory = #"""
if (location.origin !== origin) return '';
const list=[], targets=[], byKey=new Map(), history=globalThis.__pricoveryEvidence || new Map();
const choosing=typeof actionIndex==='number', matching=typeof matchRule==='string' && matchRule.startsWith('resource:');
const ad='[data-ad],[data-ad-unit],[data-ad-slot],[data-sponsored],ins.adsbygoogle,[class*="advert" i],[aria-label="sponsored" i],[aria-label="advertisement" i],[data-pricovery-hidden]';
const pick=(q,n)=>Array.from(document.querySelectorAll(q)).slice(0,n);
const players=pick('video',40);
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
function add(node,via,raw,kind,channel='',destination=null){
  if(list.length>=140 || matches.length>=40)return;
  const u=asURL(raw);
  if(raw&&!u)return;
  const host=u?.hostname?.slice(0,100)||'';
  const ext=u?.pathname.match(/\.(mp4|mov|m4v|webm|m3u8|mpd|gif|webp|avif|jpeg|jpg|png)$/i)?.[1]?.toLowerCase()||'';
  const adMark=!!node?.closest?.(ad)||/(^|\.)(doubleclick\.net|googlesyndication\.com|exoclick\.com)$/i.test(host);
  const protect=!!node?.mediaKeys||(protectedPage && !node);
  if(u && (adMark||protect))blocked.add(u.href);
  const label=adMark?'Marked ad':protect?'Protected':u?.protocol==='blob:'?'Browser object':kind;
  const dest=asURL(destination);
  const openHost=!adMark && !protect && safe(dest) && dest.href!==location.href && !videoFile(dest)?dest.hostname:'';
  const fmt=videoFile(u) || (channel==='player' && !ext ? 'stream' : '');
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
  const key=via+' '+(u?u.origin+u.pathname:'')+' '+ancestry;
  targets[id]={node:node?new WeakRef(node):null,source:node?.currentSrc||node?.src||'',value:u?.href||'',
    link:openHost?dest.href:'',method,via};
  byKey.set(key,true);
  list.push({id,via,host,kind:label,format:ext,ancestry,covered,inView,openHost,canUse:!!method,changed:history.size>0&&!history.has(key)});
}
for(const n of players){
  if(n.poster && !matching)add(n,'video.poster',n.poster,'Poster','',n.closest('a[href]')?.href);
  const raw=n.currentSrc||n.src||n.querySelector('source')?.src||n.getAttribute('data-video-src')||n.getAttribute('data-src');
  add(n,n.currentSrc?'video.currentSrc':n.src?'video.src':raw?'Video source':'No resource yet',raw,raw?'Video':'Waiting for player','player');
  for(const src of Array.from(n.querySelectorAll?.('source')||[]).slice(0,8)){
    const alt=src.src||src.getAttribute('data-src');
    if(alt && alt!==raw)add(n,'Alternate source',alt,'Video','player');
  }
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
for(const entry of (document.defaultView?.performance?.getEntriesByType?.('resource')||[]).slice(-180).reverse()){
  if(/\.(mp4|mov|m4v|m3u8|webm|mpd)(?:[?#]|$)/i.test(entry.name))add(null,'Already requested',entry.name,'Media request','request');
  if(!matching && list.length>=140)break;
}
if(matching){
  globalThis.__pricoveryStreams={rule:matchRule,page:location.href,urls:matches.filter(u=>!blocked.has(u))};
  return '';
}
if(choosing){
  const old=globalThis.__pricoveryEvidenceTargets?.[actionIndex], now=targets[actionIndex];
  if(!now||!old||globalThis.__pricoveryEvidencePage!==location.href||old.value!==now.value||
     old.source!==now.source||old.method!==now.method||old.link!==now.link||old.via!==now.via||
     (old.node && (!old.node.deref()?.isConnected||old.node.deref()!==now.node?.deref())))return '';
  if(action==='open')return now.link;
  if(action==='use' && now.method && !blocked.has(now.value))return JSON.stringify({url:now.value,method:now.method});
  return '';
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
    }
    struct StreamChoice: Decodable {
        let url: URL
        let method: String
    }
    static func inspect(_ web: WKWebView, page: URL, profile: UUID) async -> [Evidence]? {
        guard web.url == page, key(page,profile) != nil, let host = page.host?.lowercased(),
              let json = await run(web, inventory, arguments:["origin":"https://" + host],as:String.self),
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

    struct Rules: Codable {
        var hidden: [String] = []
        var media: String?
        var enabled = true
        var previewMode: String? = nil
    }
    static func key(_ url: URL, _ profile: UUID) -> String? {
        guard url.scheme == "https", let host = url.host?.lowercased(), url.port == nil,
              url.user == nil, url.password == nil else { return nil }
        return "pricovery.privacy.v1." + profile.uuidString + "." + host
    }
    private struct Method: Codable {
        let media: String?
        let previewMode: String?
    }
    // Structural selectors only. Do not copy private URLs, account attributes
    // or browser state between profiles. Different listing layouts can coexist.
    private static func methodKey(_ page: URL, profile: UUID) -> String? {
        guard key(page,profile) != nil, let host = page.host?.lowercased() else { return nil }
        let segments = page.pathComponents.filter { $0 != "/" }
        let route = segments.map { value in
            let segment = value.lowercased()
            return ["feed","user","users","posts","video","videos","watch","gallery","galleries","shorts","reels","photos","browse","tag","search","explore","popular","trending","channel"].contains(segment) ? segment : "*"
        }
        let path = route.isEmpty ? "root" : route.prefix(5).joined(separator:"/")
        return "pricovery.method.v2." + host + "." + PricoveryBookmarks.fingerprint(path)
    }
    private static func safeMethod(_ method: Method) -> Bool {
        guard ["auto","linked","inline"].contains(method.previewMode ?? "auto") else { return false }
        guard let path = method.media else { return true }
        if path.hasPrefix("resource:") {
            return path.range(of:#"^resource:(player|request|attribute|metadata|link):(mp4|mov|m4v|m3u8|stream):[0-9a-f]{1,8}$"#, options:.regularExpression) != nil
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
        }
        return result
    }
    static func save(_ value: Rules, _ url: URL, _ profile: UUID, publishMethod: Bool = true) -> Bool {
        guard let id = key(url,profile), let scoped = methodKey(url,profile:profile) else { return false }
        let prefs = UserDefaults.standard
        var site = prefs.data(forKey:id).flatMap { try? JSONDecoder().decode(Rules.self,from:$0) } ?? Rules()
        site.hidden = value.hidden
        site.enabled = value.enabled
        if publishMethod {
            let method = Method(media:value.media,previewMode:value.previewMode)
            guard safeMethod(method), let bytes = try? JSONEncoder().encode(method) else { return false }
            prefs.set(bytes,forKey:scoped)
            guard prefs.data(forKey:scoped) == bytes else { return false }
            // Retire this profile's old host-wide fallback only on explicit teaching.
            site.media = nil
            site.previewMode = nil
        }
        guard let data = try? JSONEncoder().encode(site) else { return false }
        prefs.set(data,forKey:id)
        return prefs.data(forKey:id) == data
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
  const boxes=[...document.querySelectorAll(base+(specific?','+specific:''))].filter(visible).slice(0,24);
  const gates=/verify (?:your )?(?:age|identity)|age (?:gate|check|verification|restricted)|\b(?:18|21)\s*(?:\+|or (?:over|older)|years)|date of birth|captcha|prove you|human verification|sign in|log ?in|paywall|payment|subscribe to (?:read|watch|continue)|alters(?:prüfung|nachweis|verifikation)|volljährig|geburtsdatum|anmelden|年齡|年龄|成年|驗證|验证|登入|登录/i;
  const content=e=>(e.innerText||'').trim().slice(0,6000);
  const sensitive=e=>gates.test(content(e))||e.querySelector('input:not([type="hidden"]):not([type="checkbox"]):not([type="radio"]),iframe,video,[contenteditable="true"]');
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
const candidate=hit.closest('video,img,a[href]');
const e=chosen ? hit : media ? (candidate && !candidate.closest?.(guard) ? candidate :
  behind||hit.querySelector?.('a[href],video,img')||hit.closest?.('[data-href],[data-permalink],[data-video-src],[data-mp4]')||hit) : hit;
if(!e || e===document.body || e===document.documentElement || e.closest(guard) ||
   (!media && e.querySelector(guard))) return '';
globalThis.__pricoveryTarget=e;
let node=e, parts=[];
while(node && node!==document.body && parts.length<30){
  if(!/^[a-z][a-z0-9-]*$/.test(node.localName)) return '';
  let index=1;
  for(let prev=node.previousElementSibling;prev;prev=prev.previousElementSibling) if(prev.localName===node.localName) index++;
  parts.unshift(node.localName+':nth-of-type('+index+')');
  node=node.parentElement;
}
if(node!==document.body) return '';
if(media){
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
globalThis.__pricoveryMedia=media;
globalThis.__pricoveryMode=typeof previewMode==="string"?previewMode:"auto";
globalThis.__pricoveryDetail=typeof detail!=="undefined"&&detail===true;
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
    static func apply(_ web: WKWebView, url: URL, profile: UUID, detail: Bool = false, lesson: URL? = nil) async -> Int {
        var saved = rules(url, profile)
        if let lesson, key(lesson,profile) == key(url,profile) {
            let original = rules(lesson,profile)
            saved.media = original.media
            saved.previewMode = original.previewMode
        }
        if detail && saved.media?.hasPrefix("resource:") != true {
            saved.media = nil
            saved.previewMode = nil
        }
        guard let host = url.host?.lowercased(), key(url, profile) != nil,
              let current = web.url, key(current, profile) == key(url, profile) else { return 0 }
        let policy = "return " + overlayPolicy.trimmingCharacters(in:.whitespacesAndNewlines)
        let status = await run(web,policy,arguments:["filterEnabled":saved.enabled],as:Int.self) ?? 0
        if status != 0 { Diagnostics.note("privacy.overlay", status) }
        // An ambiguous cookie banner need not stop observation of the
        // existing public page. Never auto-accept it or override a real gate.
        let observe = status == 2 && inspecting(url,profile)
        guard status != 3 && (status != 2 || observe) else { return status }
        _ = await run(web, applyRules,
            arguments: ["origin":"https://" + host, "hidden":saved.enabled ? saved.hidden : [], "media":saved.media ?? "",
                        "previewMode":saved.previewMode ?? "auto","detail":detail],
            as: Bool.self)
        if let method = saved.media, method.hasPrefix("resource:"), web.url == current {
            _ = await run(web, inventory, arguments:["origin":"https://" + host,"matchRule":method],as:String.self)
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
        let items: [PricoveryClip]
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
  const adNodes=new Set(),repeated=new Set(),checked=new Set();
  const suppressed=e=>{
    if(!e)return false;
    if(checked.has(e))return adNodes.has(e);
    checked.add(e);
    if(!e.closest?.(adSelector))return false;
    adNodes.add(e);
    return true;
  };
  const observed=new Set();
  for(const e of Array.from(document.querySelectorAll("video,img,source,a[href]")).slice(0,1000)){
    if(!suppressed(e))continue;
    for(const src of [e.currentSrc,e.src,e.href])if(src) observed.add(src);
  }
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
    links.set(u.href, {url:u.href,title:String(title || document.title || u.hostname).slice(0,250),
      thumbnail:clean(thumbnail)?.href || null,kind,originalPage:kind ? page.href : u.href,
      width:Number.isSafeInteger(w)?w:null,height:Number.isSafeInteger(h)?h:null,portraitHint:hint,mediaEvidence:evidence,taught,tags,score});
  }
  // A listing tile can advertise a different resource on hover. Resolve the
  // link from the same card, never click site controls or guess from duration.
  const mode=globalThis.__pricoveryMode||'auto', detail=globalThis.__pricoveryDetail===true;
  const preferLinks=mode==='linked'&&!detail;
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
  function context(n,u,via){
    if(!u)return;
    const item=links.get(u.href);
    if(!item)return;
    item.evidencePath=via;
    const parent=n.closest?.('article,[data-post-id],[data-video-id],figure');
    const author=parent?.querySelector?.('[rel="author"],[itemprop="author"],[data-username]')?.textContent?.trim();
    if(author && author.length<=60)item.creator=author;
    const caption=parent?.querySelector?.('figcaption,[itemprop="description"],[data-caption]')?.textContent?.trim();
    if(caption)item.caption=caption.slice(0,3000);
    const perma=safeLink(n.getAttribute?.('data-permalink')||parent?.querySelector?.('a[rel="bookmark"]')?.href||n.closest?.('a[href]')?.href);
    if(perma && !isMovie(perma))item.postLink=perma.href;
    const labels=Array.from(parent?.querySelectorAll?.('a[rel="tag"],a[href*="/tag/"]')||[]).slice(0,16).map(el=>(el.textContent||'').trim()).filter(t=>t&&t.length<60);
    if(labels.length)item.tags=labels;
    if(n.closest?.('[data-live="true"],[data-is-live="true"],[aria-label="Live now" i]')||n.duration===Infinity)item.live=true;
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
  function card(node,taught=false,repeat=false){
    if(mode==='inline'||!node||node.mediaKeys||suppressed(node)||node.closest?.('[data-age-gate],form:has(input[type="password"]),[id*="captcha" i]'))return false;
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
    if(!target && !preferLinks)return false;
    if(isVideo && !preferLinks && !node.closest?.('a[href]') &&
       (node.controls || (queryPost(page) && videos.length===1 && !node.loop)))return false;
    const resources=[node.currentSrc,node.src,node.getAttribute?.('data-src'),node.getAttribute?.('data-preview'),
      node.getAttribute?.('data-video-src'),...Array.from(node.querySelectorAll?.('source')||[]).slice(0,12).map(n=>n.src||n.getAttribute?.('data-src'))].map(clean).filter(Boolean);
    const marker=!!node.closest?.('[data-preview],[data-preview-src],[data-hover-video],[class*="preview" i],[class*="thumb" i],[class*="teaser" i]') ||
      resources.some(u=>/(?:^|[\/_.-])(?:previews?|hover|thumbs?|teaser|trailer)(?:[\/_.-]|$)/i.test(u.pathname));
    const hint=isVideo && !node.controls && (node.loop || node.muted || node.autoplay);
    if(target && !preferLinks && !(isWatch(target)||isMovie(target)||marker||hint||(isVideo&&!node.controls&&node.closest?.('a[href]')))){
      const sized=(node.naturalWidth||node.clientWidth||0)>=120 && (node.naturalHeight||node.clientHeight||0)>=100;
      if(isVideo || !(taught || repeat || hasPlayerCue(node.parentElement) ||
         (sized && (opaquePost(target)||repeatedTile(node,target)))))return false;
    }
    if(!target && !(isVideo||marker))return false;
    if(target && resources.some(u=>u.href===target.href))return false;
    if(explicitSources && resources.some(u=>explicitSources.has(u.href)))return false;
    const suppressedURLs=[];
    for(const u of resources){
      observed.add(u.href);
      links.delete(u.href);
      suppressedURLs.push(u.href);
    }
    followed.add(node);
    if(!target||detail)return true;
    const w=node.videoWidth||node.naturalWidth||0, h=node.videoHeight||node.naturalHeight||0;
    const title=node.title||node.alt||node.closest?.('a[href]')?.title||node.textContent;
    const existing=links.get(target.href);
    const isTaught=taught||existing?.taught===true;
    add(target.href,title,node.poster||(!isVideo&&!isAnchor?node.src:null),isMovie(target)?'directVideo':null,w,h,isTaught?510:140,h>w||short.test(target.pathname),true,isTaught);
    const result=links.get(target.href);
    if(result){
      result.linkedVideo=true;
      context(node,target,isTaught?'Taught preview → Post link':'Preview → Post link');
      result.previewURLs=Array.from(new Set([...(existing?.previewURLs||[]),...suppressedURLs])).slice(0,16);
    }
    return true;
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
        const card=clean(picked.closest?.('a[href]')?.href||picked.getAttribute?.('data-permalink'));
        if(card && card.origin===page.origin && card.href!==page.href) add(card.href,picked.title,null,null,0,0,500,false,true,true);
        continue;
      }
      if(!u) continue;
      const video=/\.(mp4|mov|m4v|m3u8)$/i.test(u.pathname);
      const photo=/\.(avif|gif|webp|jpe?g|png|heic)$/i.test(u.pathname);
      if(type==='a' && !video && !photo && (u.href===page.href || u.origin!==page.origin || /logout|delete|remove|signout|unsubscribe/i.test(u.pathname))) continue;
      add(u.href,picked.alt||picked.title,null,hint||type==='video'||video?'directVideo':type==='img'||photo?'image':null,
        picked.naturalWidth||picked.videoWidth,picked.naturalHeight||picked.videoHeight,500,false,true,true);
      context(picked,u,hint?'Taught video attribute':'Taught '+type);
      if(type==='img'&&!hint)pendingVisual=true;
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
    if (direct) {
      add(direct.href,v.title,v.poster,'directVideo',w,h,vertical?110:92,vertical,true);
      context(v,direct,v.currentSrc?'video.currentSrc':'Video source');
    }
    else {
      const link=safeLink(v.closest('a[href]')?.href || v.getAttribute?.('data-permalink') ||
        v.closest('article,[data-video-id]')?.querySelector?.('a[rel="bookmark"],a[href*="/video/"],a[href*="/watch"]')?.href);
      if(link)add(link.href,v.title,v.poster,null,w,h,vertical?105:42);
    }
  }
  const currentPost=shortsHost?postURL(page.href)?.href:page.href;
  if(links.has(currentPost) && !links.get(currentPost).kind && !detail){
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
  }
  for(const group of galleries.values()){
    const items=[...group].filter(item=>links.has(item.url)).slice(0,20);
    if(items.length<2)continue;
    const first=items[0];
    first.gallery=items.map(x=>({...x}));
    first.galleryID=first.url;
    for(const item of items.slice(1))links.delete(item.url);
  }
  for(const raw of taughtURLs){
    const u=clean(raw);
    if(!u || u.protocol!=='https:')continue;
    add(u.href,document.title,null,'directVideo',0,0,530,false,true,true);
    const item=links.get(u.href);
    if(item)item.evidencePath='Taught video source';
  }
  const explicitMovie=item=>item.kind==='directVideo' &&
    (item.evidencePath==='Taught video attribute'||item.evidencePath==='Image with video attribute') &&
    !/(?:^|[\/_.-])(?:previews?|hover|thumbs?|teaser|trailer)(?:[\/_.-]|$)/i.test(clean(item.url)?.pathname||'');
  const items=[...links.values()].filter(item=>!preferLinks||item.linkedVideo||item.kind==="image"||explicitSources?.has(item.url)||explicitMovie(item)||(!item.kind&&safeLink(item.url))).sort((a,b)=>b.score-a.score).slice(0,40);
  // Only an explicit link to an original image is definitive. A bare JPG, GIF or WebP may still turn into video.
  const videoFeed=/\/(?:shorts|reels?|clips?|spotlight)(?:\/[^/]+)?\/?$/i.test(page.pathname) ||
      /\/videos?\/?$/i.test(page.pathname) && /[?&](?:id|vid|v|video_?id)=/i.test(page.search);
  if(videoFeed && !detail){
    for(let i=items.length-1;i>=0;i--){
      const row=items[i];
      if(row.kind==='image' && !row.taught && !confirmedPhotos.has(row.url) && !row.gallery && !row.postLink)items.splice(i,1);
    }
  }
  const ambiguous=item=>item.kind==="image"&&!confirmedPhotos.has(item.url);
  const needsVisualCheck=pendingVisual||items.some(x=>ambiguous(x)||x.gallery?.some(ambiguous));
  return JSON.stringify({needsVisualCheck,pendingVisual,matched:taughtNodes.size+taughtURLs.length,adCount:adNodes.size,duplicates:repeated.size,items,directories:[...directories.values()].slice(0,4)});
})()
"""#
    static func settleVisual(_ web: WKWebView, initial: Result?, page: URL, profile: UUID,
                             detail: Bool = false, lesson: URL? = nil, onGate: () -> Void) async -> Result? {
        guard web.url == page, !Task.isCancelled else { return nil }
        guard let start = initial, start.recheck else { return initial }
        var result = start
        let delays: [UInt64] = start.pendingVisual == true ? [300,650,950] : [350,550]
        for delay in delays {
            do { try await Task.sleep(nanoseconds:delay * 1_000_000) } catch { return nil }
            guard web.url == page, !Task.isCancelled else { return nil }
            let status = await SitePrivacy.apply(web, url:page, profile:profile, detail:detail, lesson:lesson)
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
            let parsed = try JSONDecoder().decode(Result.self, from: Data(json.utf8))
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
    static let advanceScript = #"""
(() => {
  const page=document.scrollingElement||document.documentElement;
  const roots=new Set(), candidates=[];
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
    if(!n || n.scrollHeight-n.clientHeight-n.scrollTop<2)continue;
    const was=n.scrollTop;
    const snap=getComputedStyle(n).scrollSnapType||'none';
    const step=Math.max(1,Math.floor(n.clientHeight*(snap==='none'?.87:1)));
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
    // An ambiguous photo elsewhere in the DOM should not delay a complete video.
    private func offerDirect(_ result: Result) {
        guard result.recheck, let onDirect else { return }
        let direct = result.items.filter { clip in
            clip.kind == "directVideo" && clip.mediaEvidence == true && clip.gallery == nil
                && clip.linkedVideo != true && !known.contains(clip.id)
                && ["video.currentSrc","Video source","Image with video attribute","Taught video attribute","Taught video"].contains(clip.evidencePath ?? "")
        }
        guard !direct.isEmpty else { return }
        Diagnostics.note("scan.direct.early",direct.count)
        onDirect(direct)
    }
    private var lesson: URL?
    private var visited = Set<URL>()
    private var pendingSeed: [PricoveryClip] = []
    private func record(_ result: Result) {
        if let matched = result.matched { observe?(.selectorMatches,matched) }
        if let ads = result.adCount, ads > 0 { observe?(.adMarks,ads) }
        if let seen = result.duplicates, seen > 0 { observe?(.seenBefore,seen) }
    }
    // Called after the browser has dismissed and only with session consent.
    func takeOver(_ web: WKWebView, page: URL, profile: UUID, seed: [PricoveryClip]) -> Bool {
        guard let host = page.host?.lowercased(), page.scheme == "https",
              web.url == page, web.superview == nil, !web.isLoading,
              SitePrivacy.key(page,profile) != nil else { return false }
        useSession = true
        allowedHost = host
        retainedPage = web
        listingProfile = profile
        web.navigationDelegate = self
        visited = [page]
        lesson = page
        pendingSeed = seed
        known.formUnion(seed.map(\.id))
        return true
    }
    private func advancePage(_ web: WKWebView, current: URL) async -> Bool {
        guard visited.count < 16,
              let next = await SitePrivacy.run(web,Self.nextPageScript,as:String.self),
              let target = URL(string:next), !next.isEmpty, target.scheme == "https",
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
        observe?(.nextPage,1)
        return true
    }

    private var retainedPage: WKWebView?
    private var known = Set<String>()
    private var stagnant = 0
    private var listingProfile: UUID?
    private var advancing = false
    var canAdvance: Bool { retainedPage != nil && stagnant < 6 }
    func close() {
        retainedPage?.navigationDelegate = nil
        retainedPage?.stopLoading()
        retainedPage = nil
        pendingSeed.removeAll()
        visited.removeAll()
        lesson = nil
        listingProfile = nil
        known.removeAll()
    }
    private func remember(_ items: [PricoveryClip], on web: WKWebView) async {
        var ids = Set<String>()
        for clip in items {
            ids.insert(clip.id)
            if clip.kind == "directVideo", let post = clip.postLink { ids.insert(post) }
            for child in clip.gallery ?? [] { ids.insert(child.url) }
        }
        known.formUnion(ids)
        _ = await SitePrivacy.run(web, """
        const seen=(globalThis.__pricoveryExclude??=new Set());
        for(const id of ids)seen.add(id);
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
    // app and an opaque shield. It cannot present UI, receive taps or play.
    private func renderListing(_ web: WKWebView) -> UIView? {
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
    private func settle(_ web: WKWebView) async {
        for delay in [80,140,220,350,500,700] {
            do { try await Task.sleep(nanoseconds:UInt64(delay)*1_000_000) } catch { return }
            if await SitePrivacy.run(web, "globalThis.__pricoveryMotion?.done===true", as:Bool.self) == true { return }
        }
        Diagnostics.note("scan.scroll.delayed")
    }
    func more(profile: UUID, goal: Int = 4, onGate: () -> Void) async -> [PricoveryClip] {
        guard !advancing, let web = retainedPage, listingProfile == profile, canAdvance else { return [] }
        advancing = true
        let backing = renderListing(web)
        defer {
            if let backing { web.removeFromSuperview(); backing.removeFromSuperview() }
            advancing = false
        }
        if !pendingSeed.isEmpty {
            await remember(pendingSeed,on:web)
            if Task.isCancelled { return [] }
            pendingSeed.removeAll()
        }
        var batch: [PricoveryClip] = []
        var movedAtLeastOnce = false
        var waitingAfterPage = false
        let hasLesson = lesson.flatMap { SitePrivacy.rules($0,profile).media } != nil
        var lastMatched: Int?
        // Capture the current DOM before moving, including any delayed insertions.
        var movedList = false
        for pass in 0..<14 {
            guard !Task.isCancelled, retainedPage === web else { return [] }
            if pass > 0 && !waitingAfterPage {
                let moved = await SitePrivacy.run(web, Self.advanceScript, as: Bool.self) == true
                movedList = moved
                if moved {
                    movedAtLeastOnce = true
                    observe?(.scroll,1)
                    await settle(web)
                } else { observe?(.noMovement,1) }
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
            let status = await SitePrivacy.apply(web, url:current, profile:profile, lesson:lesson)
            if status == 2 || status == 3 { onGate(); close(); return batch }
            if status == 1 { try? await Task.sleep(nanoseconds:500_000_000); continue }
            guard validRead() else { break }
            guard let result = await Self.read(web) else { observe?(.readFailed,1); continue }
            record(result)
            lastMatched = result.matched
            guard validRead() else { break }
            offerDirect(result)
            var fresh = result.items.filter { !known.contains($0.id) && (!$0.isImage || $0.mediaEvidence == true) }
            if (movedList && fresh.isEmpty && pass > 0) || result.recheck {
                // A lazy loader can swap the resource after the scroll event.
                do { try await Task.sleep(nanoseconds:470_000_000) } catch { return [] }
                guard validRead(), let visible = web.url else { break }
                let later = await SitePrivacy.apply(web, url:visible, profile:profile, lesson:lesson)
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
                        !known.contains($0.id) && (!$0.isImage || $0.mediaEvidence == true) && kept.insert($0.id).inserted
                    }
                }
            }
            guard !Task.isCancelled, retainedPage === web else { return [] }
            if !result.items.isEmpty || !fresh.isEmpty { await remember(result.items + fresh, on:web) }
            batch += fresh
            if !fresh.isEmpty { stagnant = 0; observe?(.newLinks,fresh.count) }
            else if pass > 0 { stagnant = movedList ? 0 : stagnant + 1 }
            if known.count >= 1200 { observe?(.limit,1); close(); break }
            if stagnant == 2, pass < 13, await advancePage(web,current:current) {
                stagnant = 0
                movedList = false
                waitingAfterPage = true
                continue
            }
            if stagnant >= 6 {
                if hasLesson && lastMatched == 0 { observe?(.noMatch,1) }
                else if visited.count >= 16 { observe?(.limit,1) }
                else { observe?(.exhausted,1) }
                close()
                break
            }
            if batch.count >= max(1,min(4,goal)) { break }
        }
        if batch.isEmpty && !Task.isCancelled && retainedPage != nil {
            if movedAtLeastOnce { observe?(.stalled,1) }
            else if !waitingAfterPage { observe?(.readFailed,1); close() }
        }
        Diagnostics.note("scan.refill",batch.count)
        return batch
    }

    static func collect(_ url: URL, profile: UUID, signedIn: Bool,
                        singlePage: Bool = false, onGate: () -> Void = {},
                        load: @MainActor (WKWebView, URL) -> Void = { web, target in
                            web.load(URLRequest(url: target, timeoutInterval: 5))
                        }) async -> [PricoveryClip] {
        // WKWebView keeps its delegate weakly. Own it across every suspension.
        let scanner = PortraitScanner()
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
        config.mediaTypesRequiringUserActionForPlayback = .all
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        let web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844), configuration: config)
        _ = await SitePrivacy.install(web, url: url, profile: profile)
        web.navigationDelegate = self
        defer { if retainedPage !== web { web.stopLoading(); web.navigationDelegate = nil } }
        let shield = renderListing(web)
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
            guard let landedHost = landed.host?.lowercased(), permits(landedHost) else {
                observe?(.navigationFailed,1); Diagnostics.note("scan.unexpected.origin"); break
            }
            let document = documentID
            let stillHere = { @MainActor in
                !Task.isCancelled && self.documentID == document &&
                Self.sameListing(landed,web.url,detail:singlePage)
            }
            var overlay = await SitePrivacy.apply(web, url: landed, profile: profile, detail: singlePage, lesson:lesson)
            if overlay == 1 {
                try? await Task.sleep(nanoseconds: 600_000_000)
                overlay = await SitePrivacy.apply(web, url: landed, profile: profile, detail: singlePage, lesson:lesson)
            }
            if overlay == 2 || overlay == 3 { observe?(.prompt,1); onGate(); return [] }
            var blocked = false
            let snapshot = await Self.read(web)
            guard stillHere() else { return [] }
            if retain, !singlePage, overlay == 0, let snapshot { offerDirect(snapshot) }
            var result = await Self.settleVisual(web,initial:snapshot,page:landed,profile:profile,
                                                 detail:singlePage,lesson:lesson) { blocked = true }
            if blocked { observe?(.prompt,1); onGate(); return [] }
            guard stillHere() else { return [] }
            if web.url != landed, let visible = web.url {
                let status = await SitePrivacy.apply(web,url:visible,profile:profile,detail:singlePage,lesson:lesson)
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
                let late = await SitePrivacy.apply(web, url: visible, profile: profile, detail: singlePage, lesson:lesson)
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
                if result.matched == 0 { observe?(.noMatch,1) }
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
            visited.insert(current)
            listingProfile = profile
            await remember(candidates, on:web)
            if candidates.isEmpty { candidates = await more(profile:profile, goal:1, onGate:onGate) }
        }
        var seen = Set<String>()
        return candidates.filter { seen.insert($0.id).inserted }
    }
}

@MainActor
private struct PricoveryBrowserView: View {
    let url: URL
    let onCollect: (BrowserBatch) -> Void
    let onLesson: (URL,Bool) -> Void
    let sessionAllowed: (URL) -> Bool
    @State private var correction: PricoveryFeedModel.Correction?
    @State private var teachWithSession = false
    @State private var collecting = false
    @State private var pendingPage: URL?
    @Environment(\.dismiss) private var dismiss
    @State private var scanned = false
    @State private var suggestedSection: PortraitScanner.SectionLink?
    @State private var pendingItems: [PricoveryClip] = []
    @State private var web: WKWebView
    let profileID: UUID
    let onRetry: () -> Void
    @State private var started = false
    @State private var picking: Bool?
    @State private var notice = ""
    @State private var showInspector = false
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
    private func inspect(prompt: Bool = false) {
        guard let page = web.url, let host = SitePrivacy.key(page,profileID),
              host == SitePrivacy.key(displayedURL,profileID) else { notice = "Open an HTTPS page first."; return }
        if displayedURL != page { showHost(page) }
        proposedStream = nil
        let version = UUID()
        inspectVersion = version
        evidence = []
        inspectMessage = "Reading this page…"
        showInspector = true
        Task { @MainActor in
            let rows = await SitePrivacy.inspect(web,page:page,profile:profileID)
            guard version == inspectVersion else { return }
            guard web.url == page else {
                inspectMessage = "The page moved. Rescan its current media."
                return
            }
            evidence = rows ?? []
            inspectMessage = rows == nil ? "This page changed or was unreadable. Rescan when it settles." :
                prompt ? "The site is displaying a prompt. These signals were already on the page. Complete any required verification in the browser." :
                "These are signals from the loaded page. A request can be a preview or an ad. Rescan after opening a post to see what changed."
        }
    }
    @State private var inspectorBusy = false
    @State private var openedPost: URL?
    @State private var parentListing: URL?
    @State private var proposedStream: SitePrivacy.Evidence?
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
                    inspectMessage = "Complete the website prompt before adding this video."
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
            var rules = SitePrivacy.rules(page,profileID)
            rules.media = choice.method
            rules.previewMode = "auto"
            guard SitePrivacy.save(rules,page,profileID) else {
                inspectMessage = "The method could not be saved."
                return
            }
            let parent = openedPost == page ? parentListing : nil
            let clip = PricoveryClip(url:choice.url.absoluteString,title:web.title ?? row.host,
                                     thumbnail:nil,kind:"directVideo",originalPage:page.absoluteString,
                                     mediaEvidence:true,taught:true,postLink:parent == nil ? nil : page.absoluteString,
                                     evidencePath:"Taught video source")
            let entry = parent ?? page
            onLesson(entry,sessionAllowed(entry))
            Diagnostics.note("inspect.teach")
            showInspector = false
            await deliver([clip],page:page,listing:parent)
        }
    }
    private func evidenceRow(_ row: SitePrivacy.Evidence) -> some View {
        VStack(alignment:.leading,spacing:6) {
            Text(String(row.id + 1) + " · " + row.kind + (row.format.isEmpty ? "" : " · " + row.format.uppercased())).font(.headline)
            Text(row.via + (row.host.isEmpty ? "" : " · " + row.host)).font(.subheadline)
            if !row.ancestry.isEmpty { Text(row.ancestry).font(.caption.monospaced()) }
            if row.changed { Text("Changed since previous scan").font(.caption).foregroundStyle(.blue) }
            if row.covered { Label("Covered by another layer",systemImage:"square.stack").font(.caption) }
            else if !row.inView && !row.ancestry.isEmpty { Text("Outside the viewport or hidden").font(.caption) }
            if !row.openHost.isEmpty {
                Button("Open link · " + row.openHost,systemImage:"arrow.right.circle") {
                    actOnEvidence(row,open:true)
                }
            }
            if row.canUse {
                Button("Use as video source",systemImage:"play.rectangle") { proposedStream = row }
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

    private var browserInspector: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Inspect behind popups",isOn:inspectBinding)
                    Text("On opens this report if a prompt interrupts Add media. Off waits for you to finish. You can always inspect this page manually.").font(.footnote)
                    Text(inspectMessage).font(.footnote).foregroundStyle(.secondary)
                    Button("Rescan this page",systemImage:"arrow.clockwise") { inspect() }.disabled(inspectorBusy)
                    if inspectorBusy { ProgressView("Checking the selected item…") }
                } footer: {
                    Text("Rescanning reads the current page locally. Open link visits the destination in this browser. Only counts go to Console.")
                }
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
            .confirmationDialog("Teach this video source?",isPresented:Binding(
                get:{ proposedStream != nil },set:{ if !$0 { proposedStream = nil } }
            ),titleVisibility:.visible,presenting:proposedStream) { row in
                Button("Save method and add video") { actOnEvidence(row,open:false) }
                Button("Cancel",role:.cancel) {}
            } message: { row in
                Text("Use " + (row.format.isEmpty ? "streams" : row.format.uppercased()) + " from " + row.host + " found the same way. This replaces the method for this site layout across profiles. Account sessions remain separate.")
            }
            .onDisappear { inspectVersion = UUID(); proposedStream = nil; evidence = [] }
            .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { showInspector = false } } }
        }
    }

    @State private var confirmRetry = false
    @State private var protection: Bool
    @State private var displayedURL: URL
    @State private var confirmPage = false
    @State private var canUndoHide = false
    @State private var hasLesson = false
    @State private var previewMode = "auto"
    @State private var teachingMode = "auto"
    let onRemember: (URL) -> Void
    init(url: URL, profileID: UUID, correction: PricoveryFeedModel.Correction? = nil, onRemember: @escaping (URL) -> Void, onRetry: @escaping () -> Void,
         onLesson: @escaping (URL,Bool) -> Void, sessionAllowed: @escaping (URL) -> Bool,
         onCollect: @escaping (BrowserBatch) -> Void) {
        _correction = State(initialValue:correction)
        self.onLesson = onLesson
        self.sessionAllowed = sessionAllowed
        self.url = url
        self.profileID = profileID
        self.onRemember = onRemember
        _displayedURL = State(initialValue: url)
        self.onRetry = onRetry
        self.onCollect = onCollect
        let config = WKWebViewConfiguration()
        config.websiteDataStore = PricoverySessions.store(profileID: profileID)
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .all
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        _web = State(initialValue: WKWebView(frame: .zero, configuration: config))
        _throughPrompts = State(initialValue:SitePrivacy.inspecting(url,profileID))
        _protection = State(initialValue: SitePrivacy.rules(url, profileID).enabled)
    }
    private func showHost(_ current: URL) {
        visualMode = false
        visualBusy = false
        mediaHandoff = nil
        if current != openedPost { openedPost = nil; parentListing = nil }
        let rules = SitePrivacy.rules(current, profileID)
        if current != displayedURL {
            evidence = []
            inspectVersion = UUID()
            showInspector = false
        }
        displayedURL = current
        throughPrompts = SitePrivacy.inspecting(current,profileID)
        protection = rules.enabled
        canUndoHide = !rules.hidden.isEmpty
        hasLesson = rules.media != nil
        previewMode = rules.previewMode ?? "auto"
        scanned = false
        clearPick()
        picking = nil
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
        let edited = rules.media != before.media || rules.previewMode != before.previewMode
        guard SitePrivacy.save(rules, current, profileID,publishMethod:edited) else { notice = "Could not save this rule."; return }
        showHost(current)
        Task {
            let ready = await SitePrivacy.install(web, url: current, profile: profileID)
            guard web.url == current else { return }
            notice = ready ? (edited ? "Playback method saved for this site layout." : "Saved for this site and profile.") : "Some network filters are unavailable."
            web.reload()
        }
    }
    private var privacyMenu: some View {
        Menu {
            Section("Inspect this site") {
                Button("Hide Distracting Items",systemImage:"eye.slash") { startVisualPicker() }
                Toggle("Inspect behind popups",isOn:inspectBinding)
                Button("Media inspector",systemImage:"waveform.path.ecg") { inspect() }
                Button("Show Hidden Items",systemImage:"arrow.counterclockwise") { reveal("restore") }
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
                    Button("Forget media location", systemImage: "xmark.circle") { changeRules { $0.media = nil } }
                }
                Button("Save this page as a source", systemImage: "bookmark") {
                    guard let page = web.url, PricoveryProfilePolicy.listingURL(page) != nil else {
                        notice = "Choose a standard HTTPS page to save its address."
                        return
                    }
                    showHost(page)
                    confirmPage = true
                }
                Button("Use session and retry discovery", systemImage: "arrow.clockwise") { confirmRetry = true }
                    .disabled(SitePrivacy.key(url, profileID) == nil || SitePrivacy.key(url, profileID) != SitePrivacy.key(displayedURL, profileID))
            }
            Section(SitePrivacy.filterLabel) {
                Button("Always hide an element", systemImage: "shield.slash") { beginPick(false) }
                if canUndoHide {
                    Button("Undo last hide", systemImage: "arrow.uturn.backward") {
                        changeRules { if !$0.hidden.isEmpty { $0.hidden.removeLast() } }
                    }
                }
                if hasLesson || canUndoHide || previewMode != "auto" {
                    Button("Reset element choices", systemImage: "eraser") {
                        changeRules { $0.hidden = []; $0.media = nil; $0.previewMode = nil }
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
        scanned = false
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
                Button("Media list",systemImage:"list.bullet") {
                    finishVisualPicker()
                    inspect()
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

    private var selectionControls: some View {
        VStack(spacing:4) {
            if let box = selectedBox {
                let name = picking == true ? "Media" : "Hide"
                Text("\(name) · \(box.tag) · \(Int(pickLevel) + 1) of \(choices.count)").font(.footnote.weight(.semibold))
            } else { Text(notice).font(.footnote).lineLimit(2) }
            if picking == true {
                Picker("Video thumbnails",selection:$teachingMode) {
                    Text("Auto").tag("auto")
                    Text("Full links").tag("linked")
                    Text("Inline").tag("inline")
                }.pickerStyle(.segmented).disabled(savingPick)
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
            guard let box = selectedBox, picking == true else { return }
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
                    clearPick()
                    notice = "Tap the target again."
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
    private func beginPick(_ media: Bool) {
        guard let current = web.url, SitePrivacy.key(current, profileID) != nil else {
            notice = "Open a standard HTTPS page to teach this profile."
            return
        }
        showHost(current)
        teachWithSession = sessionAllowed(current)
        teachingMode = SitePrivacy.rules(current,profileID).previewMode ?? "auto"
        lastPoint = nil
        layerTotal = 0
        targetLayer = 0
        temporaryHide = !protection
        picking = media
        notice = media ? "Tap a video, image or media link." : "Tap an ad, then adjust the highlighted area."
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
                                  "origin":"https://" + host, "media":media,"targetDepth":depth,"evidenceIndex":evidenceIndex,"visualID":visualID]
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
        example = count.map { $0 > 0 ? "\($0) media matches · " + box.tag : "No usable matches yet. Try another layer or mode." } ?? "Could not read the selection."
    }
    private func confirmPick() {
        guard !savingPick, let media = picking, let box = selectedBox, let current = web.url,
              let host = current.host?.lowercased(), SitePrivacy.key(current,profileID) != nil else { return }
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
                    example = rules.media == nil ? "No media matched. Pick another layer or play a video first." : "No matches. The previous working rule was kept."
                    return
                }
                rules.media = path
                rules.previewMode = teachingMode
            }
            else if !rules.hidden.contains(path) { rules.hidden = Array((rules.hidden + [path]).suffix(24)) }
            guard SitePrivacy.save(rules, current, profileID,publishMethod:media) else { notice = "Could not save this selection."; return }
            if media { onLesson(current,teachWithSession) }
            showHost(current)
            Diagnostics.note(media ? "privacy.media" : "privacy.hide")
            let status = await SitePrivacy.apply(web, url: current, profile: profileID)
            guard status != 3 && status != 2 else {
                notice = "Selection saved. Complete the website prompt to continue."
                if throughPrompts { inspect(prompt:true) }
                return
            }
            guard media else { notice = "Hidden on this site. Undo from the shield."; return }
            let resultPage = await PortraitScanner.read(web)
            guard web.url == current else { return }
            let count = resultPage?.items.filter { $0.taught == true }.count ?? 0
            notice = count == 0 ? (teachingMode == "linked" ? "No full video link here. Teach the linked title or open the full video." : "Location saved. Start the media, then tap Add media.") :
                "Saved this page and method. \(count) matches. Tap Add media."
        }
    }
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if started {
                    PricoveryWebSurface(web: web, url: url, profile: profileID, onVisit: showHost)
                        .overlay { pickOverlay }
                } else { ProgressView() }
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
                else if let lesson = correction, displayedURL.host?.lowercased() == url.host?.lowercased() {
                    VStack(spacing:4) {
                        Text(lesson == .thumbnail ? "Find a preview, then select its card or full link." : "Find the ad, then select the layer to hide in this profile.")
                            .font(.footnote).multilineTextAlignment(.center)
                        HStack {
                            Button("Cancel") { correction = nil }
                            Spacer()
                            Button(lesson == .thumbnail ? "Pick full link" : "Pick ad layer") {
                                guard let page = web.url, page == displayedURL, SitePrivacy.key(page,profileID) != nil else {
                                    notice = "Wait for the original HTTPS page to finish loading."
                                    return
                                }
                                beginPick(lesson == .thumbnail)
                                if lesson == .thumbnail { teachingMode = "linked" }
                                correction = nil
                            }.buttonStyle(.borderedProminent)
                        }
                        if !notice.isEmpty { Text(notice).font(.footnote) }
                    }.padding(.horizontal)
                }
                else if !notice.isEmpty { Text(notice).font(.footnote).padding(6) }
                if scanned { Text("No candidate media on this page. Navigate to a media page or playlist.").font(.footnote).padding(8) }
            }
            .task {
                guard !started else { return }
                if !(await SitePrivacy.install(web, url: url, profile: profileID)) { notice = "Network ad blocking unavailable." }
                started = true
            }
            .confirmationDialog("Save " + (PricoveryProfilePolicy.listingURL(displayedURL)?.absoluteString ?? "this page") + " to this profile?", isPresented: $confirmPage, titleVisibility: .visible) {
                Button("Save page") {
                    guard displayedURL == web.url, let clean = PricoveryProfilePolicy.listingURL(displayedURL) else { return }
                    onRemember(clean)
                    notice = "Page saved. Tapes will rescan it on refresh."
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Use this profile’s website session for extraction from " + (url.host ?? "this website") + "?", isPresented: $confirmRetry, titleVisibility: .visible) {
                Button("Enable session and retry") { onRetry() }
                Button("Cancel", role: .cancel) {}
            }
            .alert(item: $suggestedSection) { section in
                Alert(title: Text("Explore \(section.name)?"),
                      message: Text("This site links to a possible short-video section."),
                      primaryButton: .default(Text("Open section")) {
                          if let url = URL(string: section.url) { web.load(URLRequest(url: url)) }
                      },
                      secondaryButton: .cancel(Text("Stay here")) {
                          if !pendingItems.isEmpty, let page = pendingPage {
                              Task { await deliver(pendingItems,page:page) }
                          } else { scanned = true }
                      })
            }
            .sheet(isPresented:$showInspector) { browserInspector }
            .navigationTitle(displayedURL.host ?? "Browse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .primaryAction) { privacyMenu.disabled(visualBusy || savingPick) }
                ToolbarItemGroup(placement: .bottomBar) {
                    if visualMode {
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
                            .accessibilityLabel(mode ? "Save media location" : "Confirm block")
                            .disabled(selectedBox == nil || savingPick)
                    } else {
                    Button { web.goBack() } label: { Image(systemName: "chevron.left") }.accessibilityLabel("Back")
                    Spacer()
                    Button { startVisualPicker() } label: { Image(systemName:"eye.slash") }
                        .accessibilityLabel("Hide Distracting Items")
                        .disabled(collecting)
                    Spacer()
                    Button("Add media") { scan() }.fontWeight(.semibold).disabled(collecting)
                    Spacer()
                    Button { web.reload() } label: { Image(systemName: "arrow.clockwise") }.accessibilityLabel("Reload")
                    }
                }
            }
        }
    }
    private func deliver(_ links: [PricoveryClip], page: URL, listing: URL? = nil) async {
        guard web.url == page else { notice = "The page changed. Tap Add media again."; return }
        let keep = listing == nil && sessionAllowed(page) && (UserDefaults.standard.object(forKey:"pricovery.continuous") as? Bool ?? true)
        if keep { await web.setAllMediaPlaybackSuspended(true) }
        guard !Task.isCancelled, web.url == page else {
            if keep { await web.setAllMediaPlaybackSuspended(false) }
            notice = "The page changed. Tap Add media again."
            return
        }
        onCollect(BrowserBatch(page:listing ?? page,links:links,profile:profileID,live:keep ? web : nil))
    }
    private func scan() {
        guard !collecting, let current = web.url else { return }
        collecting = true
        Task { @MainActor in
            defer { collecting = false }
            let status = await SitePrivacy.apply(web, url:current, profile:profileID)
            if status == 2 || status == 3 {
                if SitePrivacy.inspecting(current,profileID) { inspect(prompt:true) }
                else { notice = "Website prompt detected. Use the shield to inspect loaded media or complete the prompt." }
                return
            }
            guard !Task.isCancelled, web.url == current else { return }
            let initial = await PortraitScanner.read(web)
            var blocked = false
            let result = await PortraitScanner.settleVisual(web,initial:initial,page:current,profile:profileID) { blocked = true }
            if blocked {
                if SitePrivacy.inspecting(current,profileID) { inspect(prompt:true) }
                else { notice = "A prompt appeared while loading. Check the website and scan again." }
                return
            }
            guard web.url == current, !Task.isCancelled else { return }
            let links = (result?.items ?? []).filter { !$0.isImage || $0.mediaEvidence == true }
            let learned = links.filter { $0.taught == true }
            if !learned.isEmpty {
                await deliver(learned + links.filter { $0.taught != true && $0.mediaEvidence == true },page:current)
                return
            }
            if let directory = result?.directories.first, !links.contains(where: { !$0.isImage && $0.portraitRank == 0 }) {
                suggestedSection = directory
                pendingItems = links
                pendingPage = current
                return
            }
            if links.isEmpty { scanned = true } else { await deliver(links,page:current) }
        }
    }
}
@MainActor
private struct PricoveryWebSurface: UIViewRepresentable {
    let web: WKWebView
    let url: URL
    let profile: UUID
    let onVisit: (URL) -> Void
    final class Coordinator: NSObject, WKNavigationDelegate {
        let url: URL
        let profile: UUID
        var check: Task<Void, Never>?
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
        web.navigationDelegate = context.coordinator
        web.load(URLRequest(url: url))
        return web
    }
    static func dismantleUIView(_ web: WKWebView, coordinator: Coordinator) {
        coordinator.check?.cancel()
        if web.navigationDelegate === coordinator {
            web.stopLoading()
            web.navigationDelegate = nil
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
private struct PricoveryGlassPanel: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: 18))
        } else {
            content.background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

@MainActor
private struct PricoveryProfileSheet: View {
    @ObservedObject var model: PricoveryFeedModel
    @Environment(\.dismiss) private var dismiss
    @State private var profileName = ""
    @State private var interestTag = ""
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
                Section("Feed profiles") {
                    ForEach(model.profiles) { profile in
                        Button {
                            model.selectProfile(profile.id)
                        } label: {
                            HStack {
                                Text(profile.name).foregroundStyle(.primary)
                                Spacer()
                                Text("\(profile.sources.count)").font(.caption).foregroundStyle(.secondary)
                                if model.chosen && model.profileID == profile.id { Image(systemName: "checkmark") }
                            }
                        }
                    }
                    HStack {
                        TextField("New profile name", text: $profileName)
                        Button { model.createProfile(profileName); profileName = "" }
                        label: { Image(systemName: "plus.circle.fill").font(.title2) }
                        .accessibilityLabel("Create profile")
                        .disabled(profileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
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
                        Button { model.addInterest(interestTag); interestTag = "" }
                        label: { Image(systemName: "plus.circle.fill").font(.title2) }
                        .accessibilityLabel("Add interest tag")
                    }
                    ForEach(model.activeProfile.preferredTags, id: \.self) { tag in
                        HStack {
                            Text(tag)
                            Spacer()
                            Button(role: .destructive) { model.removeInterest(tag) }
                            label: { Image(systemName: "minus.circle") }.buttonStyle(.borderless)
                            .accessibilityLabel("Remove \(tag)")
                        }
                    }
                    ForEach(Array(model.activeProfile.learnedTags.keys.sorted { a, b in
                        let left = abs(model.activeProfile.learnedTags[a] ?? 0), right = abs(model.activeProfile.learnedTags[b] ?? 0)
                        return left == right ? a < b : left > right
                    }.prefix(12)), id: \.self) { tag in
                        let value = model.activeProfile.learnedTags[tag] ?? 0
                        HStack {
                            Text(tag).lineLimit(1)
                            Spacer()
                            Text(value > 0 ? "+\(value)" : "\(value)").monospacedDigit().foregroundStyle(value > 0 ? Color.green : Color.secondary)
                        }.font(.subheadline)
                    }
                    if !model.activeProfile.learnedTags.isEmpty {
                        Button("Reset learned interests", role: .destructive) { model.clearLearnedInterests() }
                    }
                    Text("Likes and watch time use topics from titles and metadata. Pricovery ignores URLs and site labels. Tags you add yourself stay separate. Like trains this profile. Exclude hides the post. Undo exclusions in Queue and media locations. Playing past 2.5 seconds and longer watches add weight. A quick swipe after playback starts lowers it. Pauses and stalls do not count. Nothing is posted to the site.").font(.footnote).foregroundStyle(.secondary)
                }
                Section {
                    Text("Each profile has its own persistent browser sessions. Sign in normally on a website, then enable session use for that source if desired. Websites can still expire or reject sessions.").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Profiles")
            .navigationBarTitleDisplayMode(.inline)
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

struct PricoveryPreferences: View {
    @EnvironmentObject private var library: PricoveryBookmarks
    @State private var clearHistory = false
    @AppStorage("pricovery.hideSeen") private var hideSeen = true
    @AppStorage("pricovery.muted") private var muted = false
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
                Text("In Tapes, tap Sources to reorder or pause sites. Search tags in Explore. Likes and bookmarks belong to the current profile. More → Suggest less adjusts topics, creators and sites.")
            }
            Section {
                Toggle("Mute videos",isOn:$muted)
                Toggle("Preload scrub previews",isOn:$thumbnails)
                Toggle("Keep timeline in full screen",isOn:$keepTimeline)
                Toggle("Show help on long press",isOn:$hints)
            } header: { Text("Playback") } footer: {
                Text("Bookmark saves a post to Library. Download media is in More. Hold the center for a clean view or tap Full screen, then tap to return. Hold either video edge for 2× speed. Drag the timeline to preview and release to seek. Some streams provide time only. Preview frames use extra data and stay in memory.")
            }
            Section {
                Toggle("Filter ads on new sites",isOn:$adRules)
                Label(SitePrivacy.filterLabel,systemImage:"shield.lefthalf.filled").font(.footnote)
            } header: { Text("Browser and discovery") } footer: {
                Text("Open More → Correct this media to hide an ad or follow a thumbnail. Teach a full link to reuse the method across profiles on this site layout. Hidden layers, exclusions, sessions and Inspect behind popups stay in this profile. The shield shows loaded media. Complete verification on the website.")
            }
        }.navigationTitle("Tapes and Explore").navigationBarTitleDisplayMode(.inline)
    }
}



private enum DiscoverPanel: String, Identifiable {
    case order, add, media, details, less, diagnostics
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
        return type + taught + " · " + host(clip)
    }
    @Binding var browse: URL?
    @Binding var shortURL: URL?
    @State private var address = ""
    @FocusState private var adding: Bool
    @State private var removed: [(Int,PricoverySource)] = []
    private var current: PricoveryClip? { model.pages.first { $0.id == model.selected } }
    private func open(_ source: PricoverySource) {
        browse = PricoveryFeedModel.webURL(source.url)
        dismiss()
    }
    private func add(_ url: URL, show: Bool) {
        model.addSource(url)
        address = ""
        reload = true
        if show { browse = url; dismiss() }
    }
    private func sourceRow(_ source: PricoverySource) -> some View {
        VStack(alignment:.leading,spacing:9) {
            let url = URL(string:source.url)
            Toggle(isOn:Binding(get:{source.isEnabled},set:{ value in model.setSourceEnabled(value,source:source); reload = true })) {
                Text(url?.host ?? "Website").font(.headline)
                Text(url?.path.isEmpty == false ? url?.path ?? "/" : "/").font(.caption).lineLimit(1)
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
            Toggle("Use signed-in session for extraction",isOn:Binding(
                get:{ model.isSessionEnabled(source.url) },
                set:{ model.setSession($0,source:source); reload = true }
            )).font(.subheadline)
            HStack {
                Button("Browse and teach",systemImage:"safari") { open(source) }
                Spacer()
                if let url, let choice = ShortDestination.match(url) {
                    Button(choice.name) { shortURL = URL(string:choice.address); dismiss() }
                }
            }.font(.subheadline).buttonStyle(.borderless)
        }.padding(.vertical,4)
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
                Button("Open in browser to teach",systemImage:"scope") {
                    if let url = PricoveryFeedModel.sourceInputURL(address) { add(url,show:true) }
                }.disabled(PricoveryFeedModel.sourceInputURL(address) == nil)
            }
            Section {
                ForEach(model.activeProfile.sources) { source in sourceRow(source) }
                    .onMove { from,to in model.moveSources(from,to:to); reload = true }
                    .onDelete { offsets in
                        let list = model.activeProfile.sources
                        removed = offsets.sorted().map { ($0,list[$0]) }
                        for (_,source) in removed { model.removeSource(source) }
                        reload = true
                    }
            } header: { Text("Source priority · " + model.activeProfile.name) } footer: {
                Text("Edit to reorder. Swipe left to remove. A disabled site keeps its settings. Changes apply when you close Sources.")
            }
            if !removed.isEmpty {
                Button("Undo removal") {
                    for (i,source) in removed { model.restoreSource(source,at:i) }
                    removed = []
                    reload = true
                }
            }
        }.onAppear { adding = panel == .add }
    }
    private var diagnostics: some View {
        List {
            ForEach(model.activeProfile.sources) { source in
                Section(URL(string:source.url)?.host ?? "Website") {
                    if let info = model.activity[source.url] {
                        Text(source.isEnabled ? info.status : "Site paused")
                        if let matches = info.matches { LabeledContent("Last selector matches",value:String(matches)) }
                        let n = info.counts
                        LabeledContent("New links / duplicates",value:"\(n[.newLinks,default:0]) / \(n[.seenBefore,default:0])")
                        LabeledContent("Queued / playable",value:"\(n[.queued,default:0]) / \(n[.playable,default:0])")
                        LabeledContent("Rejected / excluded",value:"\(n[.rejected,default:0]) / \(n[.excluded,default:0])")
                        if n[.imageAuth] != nil || n[.imageType] != nil || n[.imageSize] != nil || n[.imageDecode] != nil {
                            LabeledContent("Images denied / wrong type",value:"\(n[.imageAuth,default:0]) / \(n[.imageType,default:0])")
                            LabeledContent("Too large / decode failed",value:"\(n[.imageSize,default:0]) / \(n[.imageDecode,default:0])")
                        }
                        LabeledContent("Scrolls / stalled",value:"\(n[.scroll,default:0]) / \(n[.noMovement,default:0])")
                        LabeledContent("Ad markers / next pages",value:"\(n[.adMarks,default:0]) / \(n[.nextPage,default:0])")
                    } else { Text(source.isEnabled ? "No scan yet" : "Site paused") }
                    if source.isEnabled, let url = PricoveryFeedModel.webURL(source.url) {
                        Button("Retry this site") { model.retryListing(url); dismiss() }
                    }
                    Button("Browse and inspect") { open(source) }
                }
            }
            Text("In the browser, open the shield and select Media inspector to check a covered video or ad. Export a diagnostic file in Settings → Console.").font(.footnote)
        }
    }
    private var details: some View {
        List {
            if let clip = current {
                Section(model.siteName(clip)) {
                    Text(clip.title).font(.headline)
                    if let caption = clip.caption, caption != clip.title { Text(caption) }
                    if let creator = clip.creator { LabeledContent("Creator",value:creator) }
                    if !clip.displayTopics.isEmpty { Text(clip.displayTopics.map { "#" + $0 }.joined(separator:"  ")) }
                    if let url = PricoveryFeedModel.webURL(clip.sourceURL) {
                        Button("Open original website",systemImage:"safari") { browse = url; dismiss() }
                    }
                }.textSelection(.enabled)
                Section("Media") {
                    Text(description(clip))
                    LabeledContent("How it loaded",value:model.routeSummary(clip))
                }
            }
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
        case .media: return "Queue and media locations"
        case .diagnostics: return "Source diagnostics"
        case .details: return "Description"
        case .less: return "Suggest less"
        }
    }

    @ViewBuilder private func entry(_ item: PricoveryClip) -> some View {
        HStack {
            Button { model.jump(item.id); dismiss() } label: {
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
                Text(model.routeSummary(item)).font(.caption2).lineLimit(2)
            }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
            }.buttonStyle(.plain)
            Menu {
                if model.canCorrect(item,photo:false) {
                    Button("This is a thumbnail") { model.jump(item.id); model.changeInterpretation(item,photo:false); dismiss() }
                }
                if model.canCorrect(item,photo:true) {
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
            Text("Hide all posts under " + option.label + " in this profile, including subfolders. Undo in Queue and media locations.")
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
                case .details: details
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
    func clearHistory() { edit { $0.history = [] } }
    func createList(_ value: String) {
        let name = String(value.trimmingCharacters(in:.whitespacesAndNewlines).prefix(70))
        guard !name.isEmpty else { return }
        edit { $0.playlists.append(Playlist(name:name)) }
    }
    func deleteList(_ id: UUID) { edit { $0.playlists.removeAll { $0.id == id } } }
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
    static func fingerprint(_ text: String) -> String {
        Data(SHA256.hash(data:Data(text.utf8))).base64EncodedString()
    }
    func sync(_ known: [PricoveryProfile], current: UUID?) {
        profiles = known
        if current != owner { select(current) }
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
            sourceKey:clip.accountSource.map { Self.fingerprint($0) },linked:clip.linkedVideo == true,saved:Date(),post:clip.postLink,child:clip.child ?? (clip.gallery == nil ? nil : 0))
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
            Image(systemName:entry.kind == "image" ? "photo" : "play.circle.fill").font(.title2).frame(width:30)
            VStack(alignment:.leading,spacing:4) {
                Text(entry.title).font(.body.weight(.medium)).lineLimit(2)
                Text(URL(string:entry.post ?? entry.target)?.host ?? "Website").lineLimit(1)
                    .font(.caption).foregroundStyle(.secondary)
                Text(entry.saved,style:.date).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
        }.contentShape(Rectangle())
    }
    @ViewBuilder private func entryRow(_ entry: PricoveryBookmarks.Entry) -> some View {
        if section == "History" {
            row(entry).accessibilityElement(children:.combine)
        } else {
            HStack {
                Button { replay = entry } label: { row(entry) }.buttonStyle(.plain)
                Menu {
                    if let link = entry.post.flatMap({ URL(string:$0) }), link.query == nil && link.fragment == nil {
                        ShareLink(item:link) { Label("Share original link",systemImage:"square.and.arrow.up") }
                    }
                    ForEach(store.collections.playlists) { list in
                        Button("Add to " + list.name,systemImage:"text.badge.plus") { store.place(entry,in:list.id) }
                    }
                    Button("Organize playlists",systemImage:"folder.badge.plus") { section = "Playlists" }
                    if section == "Bookmarks" {
                        Button("Remove bookmark",role:.destructive) { store.remove(entry.id) }
                    } else if section == "Playlists", let id = listID {
                        Button("Remove from playlist",role:.destructive) { store.place(entry,in:id,remove:true) }
                    }
                } label: { Image(systemName:"ellipsis.circle").frame(width:44,height:44) }
                .accessibilityLabel("Organize saved post")
            }
        }
    }
    var body: some View {
        List {
            Section {
                Label(store.profiles.first(where:{ $0.id == store.owner })?.name ?? "Choose a profile in Tapes",systemImage:"person.crop.circle")
                Picker("Collection",selection:$section) {
                    ForEach(["Bookmarks","Liked","History","Playlists"],id:\.self) { Text($0).tag($0) }
                }.pickerStyle(.segmented)
            }
            if let error = store.error { Text(error).foregroundStyle(.secondary) }
            if section == "Playlists" {
                Section {
                    HStack {
                        TextField("New playlist",text:$name)
                        Button("Create") {
                            store.createList(name)
                            listID = store.collections.playlists.last?.id
                            name = ""
                        }.disabled(name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
                    }
                    ForEach(store.collections.playlists) { list in
                        Button { listID = list.id } label: {
                            HStack {
                                Label(list.name,systemImage:"folder")
                                Spacer()
                                Text("\(list.entries.count)")
                                if listID == list.id { Image(systemName:"checkmark") }
                            }
                        }.swipeActions(allowsFullSwipe:false) {
                            Button("Delete playlist",role:.destructive) { store.deleteList(list.id) }
                        }
                    }
                } footer: { Text("Use ••• beside a bookmark or like to add it. Deleting a playlist keeps the original items.") }
            }
            Section {
                if entries.isEmpty { Text("No posts here yet.").foregroundStyle(.secondary) }
                if section == "Playlists", let id = listID {
                    ForEach(entries) { entry in entryRow(entry) }
                        .onMove { from,to in store.move(from,to:to,in:id) }
                } else {
                    ForEach(entries) { entry in entryRow(entry) }
                }
            } header: {
                HStack {
                    Text(section == "Playlists" ? currentList?.name ?? "Select a playlist" : section)
                    Spacer()
                    if section == "Playlists", currentList != nil { EditButton() }
                }
            } footer: {
                if section == "History" { Text("Read-only viewing history for this profile. Clear it in Settings.") }
                else { Text("Replay uses the original site or saved stream. Some links expire.") }
            }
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

