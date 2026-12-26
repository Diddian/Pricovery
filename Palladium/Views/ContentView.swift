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
        subsystem: Bundle.main.bundleIdentifier ?? "com.tfourj.Palladium",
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
        _urlText = State(initialValue: Self.isDebuggerAttached() ? "https://www.youtube.com/watch?v=jNQXAC9IVRw" : "")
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
                })
                .tabItem { Label("Discover", systemImage: "play.rectangle") }
                .tag(AppTab.discover)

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
                    Label(String(localized: "tab.downloads", bundle: .app), systemImage: "tray.and.arrow.down")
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

                ConsoleTabView(logStore: consoleLogStore)
                    .tabItem {
                        Label(String(localized: "tab.console", bundle: .app), systemImage: "terminal")
                    }
                    .tag(AppTab.console)
            }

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
            syncIdleTimerDisabled()
            BackgroundShortcutDownloader.shared.isAppBusy = isRunning || isPackageRunning
        }
        .onChange(of: isPackageRunning, initial: true) { _, _ in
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


// MARK: - Pricovery · Build 1
private struct PricoveryClip: Codable, Identifiable, Hashable {
    let url: String
    let title: String
    let thumbnail: String?
    var kind: String? = nil
    var originalPage: String? = nil
    var width: Int? = nil
    var height: Int? = nil
    var portraitRank: Int {
        if let width, let height, width > 0, height > 0 { return height > width ? 0 : (height == width ? 1 : 2) }
        let link = URL(string: url)
        let path = link?.path.lowercased() ?? ""
        if path.contains("/shorts/") || path.contains("/reel/") || path.contains("/reels/") { return 0 }
        let host = link?.host?.lowercased() ?? ""
        if (host == "tiktok.com" || host.hasSuffix(".tiktok.com")) && path.contains("/video/") { return 0 }
        return 1
    }
    var id: String { url }
    var isImage: Bool { kind == "image" || ["jpg", "jpeg", "png", "gif", "webp", "heic", "avif"].contains(URL(string: url)?.pathExtension.lowercased() ?? "") }
    var sourceURL: String { originalPage ?? url }
}
private struct PricoveryImagePayload {
    let data: Data
    let mime: String
}
private struct PricoveryResponse: Decodable {
    let items: [PricoveryClip]?
    let stream: String?
    let error: String?
}

@MainActor
private final class PricoveryFeedModel: ObservableObject {
    @Published var clips: [PricoveryClip] = []
    @Published var players: [String: AVPlayer] = [:]
    @Published var images: [String: PricoveryImagePayload] = [:]
    @Published var message = ""
    @Published var loading = false
    @Published var selected: String?
    @Published var browserURL: URL?
    var preferVertical = true
    private var discoveryTask: Task<Void, Never>?
    private var playbackTask: Task<Void, Never>?
    private var generation = UUID()
    private var activeID: String?
    private var enabled = false
    private var source: URL?
    private let prefs = UserDefaults.standard
    private let mediaSession = URLSession(configuration: .ephemeral)
    private func key(_ url: URL, _ route: String) -> String {
        "pricovery.route." + (url.host?.lowercased() ?? "unknown") + "." + route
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
    func openBrowser(_ url: URL) {
        source = url
        browserURL = url
    }
    func discover(_ text: String, busy: Bool) {
        guard !busy else { message = "Wait for the current download or package update."; return }
        guard let url = Self.webURL(text) else { message = "Enter a complete website or playlist URL."; return }
        source = url
        discoveryTask?.cancel()
        let token = UUID()
        generation = token
        let direct = PricoveryClip(url: url.absoluteString, title: url.lastPathComponent, thumbnail: nil)
        if direct.isImage { loading = false; replace([direct]); return }
        let extractScore = prefs.integer(forKey: key(url, "extractor"))
        let galleryScore = prefs.integer(forKey: key(url, "gallery"))
        let browserScore = prefs.integer(forKey: key(url, "browser"))
        if browserScore > max(extractScore, galleryScore) {
            openBrowser(url)
            message = "This site previously worked better through browsing."
            loading = false
            return
        }
        let routes = galleryScore > extractScore ? ["gallery", "extractor"] : ["extractor", "gallery"]
        loading = true
        message = ""
        discoveryTask = Task {
            for route in routes {
                var items: [PricoveryClip] = []
                if route == "extractor" {
                    let raw = await PythonFlowRunner.pricoveryDiscover(url: url.absoluteString, resolve: false)
                    items = (try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8)))?.items ?? []
                } else {
                    let gallery = await PythonFlowRunner.resolveGallery(url: url.absoluteString, cookieFilePath: nil, packageSourceJSON: "{}", liveLogFD: nil)
                    items = gallery.items.filter { $0.mediaType == .image || $0.mediaType == .video }.prefix(40).map {
                        PricoveryClip(url: $0.url, title: $0.title, thumbnail: $0.thumbnailURL, kind: $0.mediaType == .image ? "image" : "directVideo", originalPage: url.absoluteString)
                    }
                }
                guard !Task.isCancelled, generation == token else { return }
                let valid = items.filter { Self.webURL($0.url) != nil }
                reward(url, route, valid.isEmpty ? -1 : 1)
                if !valid.isEmpty { loading = false; replace(valid); return }
            }
            loading = false
            message = "No media found. Browse this website."
            browserURL = url
        }
    }
    func replace(_ items: [PricoveryClip]) {
        var seen = Set<String>()
        let clean = items.filter { Self.webURL($0.url) != nil && seen.insert($0.id).inserted }
        guard !clean.isEmpty else { message = "No new video links found. Your current feed is kept."; return }
        stop()
        players.removeAll()
        images.removeAll()
        if preferVertical {
            // Stable sorting: retain discovery order within equal aspect groups.
            clips = Array(clean.enumerated().sorted { a, b in
                a.element.portraitRank == b.element.portraitRank ? a.offset < b.offset : a.element.portraitRank < b.element.portraitRank
            }.prefix(40).map { $0.element })
        } else { clips = Array(clean.prefix(40)) }
        selected = clips.first?.id
        activate(selected)
    }
    func appendBrowserLinks(_ links: [PricoveryClip]) {
        if let source { reward(source, "browser", links.isEmpty ? -1 : 1) }
        replace(links)
        browserURL = nil
    }
    func setEnabled(_ value: Bool) {
        enabled = value
        if value { activate(selected) } else { stop() }
    }
    func stop() {
        playbackTask?.cancel()
        playbackTask = nil
        for player in players.values { player.pause(); player.cancelPendingPrerolls() }
        activeID = nil
    }
    func activate(_ id: String?) {
        guard enabled, let id, let index = clips.firstIndex(where: { $0.id == id }) else { return }
        if activeID == id { return }
        stop()
        activeID = id
        message = ""
        let next = index + 1 < clips.count ? clips[index + 1] : nil
        let retain = Set([id, next?.id].compactMap { $0 })
        players = players.filter { retain.contains($0.key) }
        images = images.filter { retain.contains($0.key) }
        let current = clips[index]
        playbackTask = Task {
            if current.isImage { await prepareImage(current, active: true) }
            else if let player = await prepare(current, active: true), !Task.isCancelled, activeID == id {
                player.cancelPendingPrerolls()
                player.play()
            }
            guard !Task.isCancelled, activeID == id else { return }
            if let next {
                if next.isImage { await prepareImage(next, active: false) }
                else { _ = await prepare(next, active: false) }
            }
        }
    }
    private func prepareImage(_ clip: PricoveryClip, active: Bool) async {
        guard images[clip.id] == nil, let url = Self.webURL(clip.url) else { return }
        do {
            let (file, response) = try await mediaSession.download(for: URLRequest(url: url, timeoutInterval: 15))
            defer { try? FileManager.default.removeItem(at: file) }
            guard !Task.isCancelled,
                  let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
                  let mime = response.mimeType?.lowercased(),
                  ["image/jpeg", "image/png", "image/gif", "image/webp", "image/heic", "image/avif"].contains(mime),
                  let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0, size <= 12 * 1024 * 1024
            else { if active { message = "Image unavailable or exceeds the preview limit." }; return }
            let data = try Data(contentsOf: file)
            guard !Task.isCancelled else { return }
            images[clip.id] = PricoveryImagePayload(data: data, mime: mime)
        } catch { if active && !Task.isCancelled { message = "Could not load this image." } }
    }
    private func prepare(_ clip: PricoveryClip, active: Bool) async -> AVPlayer? {
        if let player = players[clip.id] { return player }
        let result: PricoveryResponse?
        if clip.kind == "directVideo" {
            result = PricoveryResponse(items: nil, stream: clip.url, error: nil)
        } else {
            let raw = await PythonFlowRunner.pricoveryDiscover(url: clip.url, resolve: true)
            result = try? JSONDecoder().decode(PricoveryResponse.self, from: Data(raw.utf8))
        }
        guard !Task.isCancelled else { return nil }
        guard let stream = result?.stream, let url = Self.webURL(stream) else {
            if active { message = result?.error ?? "Stream unavailable. Open the source instead." }
            return nil
        }
        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5
        let player = AVPlayer(playerItem: item)
        player.automaticallyWaitsToMinimizeStalling = true
        players[clip.id] = player
        if !active {
            // Warm at most one future player. AVFoundation manages actual bytes.
            for _ in 0..<40 {
                if Task.isCancelled { player.cancelPendingPrerolls(); return nil }
                if player.status == .readyToPlay { break }
                if player.status == .failed || item.status == .failed {
                    players.removeValue(forKey: clip.id)
                    return nil
                }
                try? await Task.sleep(nanoseconds: 125_000_000)
            }
            if player.status == .readyToPlay && !Task.isCancelled {
                player.preroll(atRate: 1) { _ in }
            }
        }
        return player
    }
}

@MainActor
private struct PricoveryFeedView: View {
    let engineBusy: Bool
    let onDownload: (String) -> Void
    @StateObject private var model = PricoveryFeedModel()
    @State private var address = ""
    @AppStorage("pricovery.preferVertical") private var preferVertical = true
    @State private var showBrowser = false
    @Environment(\.scenePhase) private var phase
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "play.square.stack").font(.title2)
                VStack(alignment: .leading, spacing: 0) {
                    Text("Pricovery").font(.headline)
                    Text("Private Discovery · Build 1").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Button { preferVertical.toggle() } label: { Image(systemName: preferVertical ? "rectangle.portrait.fill" : "rectangle.portrait").font(.title2) }
                    .accessibilityLabel("Prefer vertical content")
                    .accessibilityValue(preferVertical ? "On" : "Off")
                    .tint(preferVertical ? .primary : .secondary)
                Button { if let url = PricoveryFeedModel.webURL(address) { model.openBrowser(url); showBrowser = true } }
                label: { Image(systemName: "globe").font(.title2) }
                .accessibilityLabel("Browse website")
                .disabled(PricoveryFeedModel.webURL(address) == nil)
            }.padding(.horizontal, 16).padding(.vertical, 8)
            HStack {
                TextField("Website or playlist URL", text: $address)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    .submitLabel(.go).onSubmit { model.discover(address, busy: engineBusy) }
                Button { model.discover(address, busy: engineBusy) } label: {
                    if model.loading { ProgressView() } else { Image(systemName: "arrow.right.circle.fill").font(.title2) }
                }.accessibilityLabel("Discover media").disabled(model.loading || engineBusy)
            }.padding(12).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16)).padding(.horizontal, 12).padding(.bottom, 8)
            if model.clips.isEmpty {
                Spacer()
                Image(systemName: "film.stack").font(.system(size: 48, weight: .light)).foregroundStyle(.secondary)
                Text("Find your next discovery").font(.title3.bold()).padding(.top, 12)
                Text("Paste a page, creator, media or playlist link.").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
            } else {
                GeometryReader { proxy in
                    ScrollView(.vertical) {
                        LazyVStack(spacing: 0) {
                            ForEach(model.clips) { clip in
                                ZStack(alignment: .bottomLeading) {
                                    Rectangle().fill(.black)
                                    if let image = model.images[clip.id] {
                                        PricoveryImageSurface(image: image).allowsHitTesting(false)
                                    } else if let player = model.players[clip.id] {
                                        PricoveryPlayerSurface(player: player)
                                            .onTapGesture {
                                                if player.timeControlStatus == .playing { player.pause() }
                                                else { player.play() }
                                            }
                                    } else if let thumbnail = clip.thumbnail, let u = PricoveryFeedModel.webURL(thumbnail) {
                                        AsyncImage(url: u) { image in image.resizable().scaledToFit() }
                                            placeholder: { ProgressView().tint(.white) }
                                    } else {
                                        Image(systemName: "play.rectangle").font(.system(size: 54)).foregroundStyle(.white.opacity(0.35)).frame(maxWidth: .infinity, maxHeight: .infinity)
                                    }
                                    LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom).allowsHitTesting(false)
                                    HStack(alignment: .bottom) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(clip.title).font(.headline).lineLimit(3)
                                            Text(URL(string: clip.sourceURL)?.host ?? "Website").font(.caption).foregroundStyle(.white.opacity(0.7))
                                            if model.selected == clip.id && !model.message.isEmpty {
                                                Text(model.message).font(.caption).foregroundStyle(.white)
                                            }
                                        }.frame(maxWidth: .infinity, alignment: .leading)
                                        VStack(spacing: 20) {
                                            Button { if let u = URL(string: clip.sourceURL) { model.openBrowser(u); showBrowser = true } }
                                            label: { Image(systemName: "safari").font(.title2) }.accessibilityLabel("Open original website")
                                            Button { onDownload(clip.sourceURL) } label: { Image(systemName: "arrow.down.circle").font(.title2) }.accessibilityLabel("Open download options")
                                        }.buttonStyle(.plain)
                                    }.foregroundStyle(.white).padding(20)
                                }.frame(width: proxy.size.width, height: proxy.size.height).clipped().id(clip.id)
                            }
                        }.scrollTargetLayout()
                    }.scrollIndicators(.hidden).scrollTargetBehavior(.paging)
                    .scrollPosition(id: $model.selected)
                }
            }
            if model.clips.isEmpty && !model.message.isEmpty {
                Text(model.message).font(.footnote).foregroundStyle(.secondary).padding(12)
            }
        }
        .onChange(of: preferVertical) { _, value in model.preferVertical = value }
        .onChange(of: model.selected) { _, id in if !engineBusy { model.activate(id) } }
        .onChange(of: model.browserURL) { _, url in if url != nil { showBrowser = true } }
        .onChange(of: engineBusy) { _, busy in model.setEnabled(!busy && phase == .active && !showBrowser) }
        .onChange(of: phase) { _, value in model.setEnabled(value == .active && !engineBusy && !showBrowser) }
        .onChange(of: showBrowser) { _, open in model.setEnabled(!open && !engineBusy && phase == .active) }
        .onDisappear { model.setEnabled(false) }
        .onAppear { model.preferVertical = preferVertical; model.setEnabled(!engineBusy && phase == .active && !showBrowser) }
        .sheet(isPresented: $showBrowser, onDismiss: { model.browserURL = nil }) {
            if let url = model.browserURL {
                PricoveryBrowserView(url: url) { links in
                    model.appendBrowserLinks(links)
                    showBrowser = false
                }
            }
        }
    }
}

@MainActor
private struct PricoveryPlayerSurface: UIViewRepresentable {
    let player: AVPlayer
    final class Surface: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
    }
    func makeUIView(context: Context) -> Surface {
        let v = Surface()
        let layer = v.layer as! AVPlayerLayer
        layer.videoGravity = .resizeAspect
        layer.player = player
        return v
    }
    func updateUIView(_ uiView: Surface, context: Context) {
        (uiView.layer as! AVPlayerLayer).player = player
    }
}

@MainActor
private struct PricoveryBrowserView: View {
    let url: URL
    let onCollect: ([PricoveryClip]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var scanned = false
    @State private var web = WKWebView(frame: .zero, configuration: {
        let c = WKWebViewConfiguration()
        c.websiteDataStore = .nonPersistent()
        return c
    }())
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                PricoveryWebSurface(web: web, url: url)
                if scanned { Text("No candidate media on this page. Navigate to a media page or playlist.").font(.footnote).padding(8) }
            }
            .navigationTitle("Browse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button { web.goBack() } label: { Image(systemName: "chevron.left") }.accessibilityLabel("Back")
                    Spacer()
                    Button("Add media") { scan() }.fontWeight(.semibold)
                    Spacer()
                    Button { web.reload() } label: { Image(systemName: "arrow.clockwise") }.accessibilityLabel("Reload")
                }
            }
        }
    }
    private func scan() {
        // Only observe media and public links in the page which the user chose.
        let js = """
        (() => {
          const links = new Map();
          const add = (url, title, thumbnail, kind, width, height) => {
            try {
              const u = new URL(url, location.href);
              if (!['https:', 'http:'].includes(u.protocol) || u.username || u.password) return;
              if (!links.has(u.href) && links.size < 40) links.set(u.href, {url:u.href,title:String(title || document.title || u.hostname).slice(0,250),thumbnail:thumbnail || null,kind:kind || null,originalPage:kind ? location.href : u.href,width:width || null,height:height || null});
            } catch (_) {}
          };
          [...document.querySelectorAll('video')].forEach(v => {
            add(location.href, document.title, v.poster, null, v.videoWidth, v.videoHeight);
            if (v.currentSrc && !v.currentSrc.startsWith('blob:')) add(v.currentSrc, document.title, v.poster, "directVideo", v.videoWidth, v.videoHeight);
          });
          [...document.querySelectorAll('img')].forEach(img => {
            if (img.naturalWidth >= 240 && img.naturalHeight >= 120) add(img.currentSrc || img.src, img.alt || document.title, null, 'image', img.naturalWidth, img.naturalHeight);
          });
          [...document.querySelectorAll('a[href]')].forEach(a => {
            if (/\\/(watch|video|videos|shorts|reels?|clip|clips|playlist)(\\/|\\?|$)|\\.(mp4|m3u8)(\\?|$)/i.test(a.href))
              add(a.href, a.innerText || a.getAttribute('aria-label'), a.querySelector('img')?.src);
          });
          return JSON.stringify([...links.values()]);
        })()
        """
        Task { @MainActor in
            let value = try? await web.evaluateJavaScript(js)
            let data = (value as? String ?? "[]").data(using: .utf8) ?? Data()
            let links = (try? JSONDecoder().decode([PricoveryClip].self, from: data)) ?? []
            if links.isEmpty { scanned = true } else { onCollect(links) }
        }
    }
}
@MainActor
private struct PricoveryWebSurface: UIViewRepresentable {
    let web: WKWebView
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        web.load(URLRequest(url: url))
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}


@MainActor
private struct PricoveryImageSurface: UIViewRepresentable {
    let image: PricoveryImagePayload
    final class Coordinator { var loaded: Data? }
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
        guard context.coordinator.loaded != image.data else { return }
        context.coordinator.loaded = image.data
        // Render GIF/WebP animation using WebKit, without remote HTML or scripts.
        let encoded = image.data.base64EncodedString()
        web.loadHTMLString("""
        <!doctype html><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
        <style>html,body{margin:0;width:100%;height:100%;background:#000;overflow:hidden}img{width:100%;height:100%;object-fit:contain;display:block}</style>
        <img alt="" src="data:\(image.mime);base64,\(encoded)">
        """, baseURL: nil)
    }
}
