import Foundation

extension ContentView {
    var formatPickerEmbedsThumbnail: Bool {
        if let itemID = pendingPerLinkQualityItemID,
           let item = downloadQueue.items.first(where: { $0.id == itemID }) {
            return item.configuration.embedThumbnail
        }
        if pendingBatchRepickItemID != nil {
            return downloadQueue.pendingItems.contains { $0.configuration.embedThumbnail }
        }
        return embedThumbnail
    }

    func makeQueuedDownloadConfiguration(presetOverride: DownloadPreset? = nil, singleMedia: Bool = false) -> QueuedDownloadConfiguration {
        QueuedDownloadConfiguration(
            presetRawValue: (presetOverride ?? selectedPreset).rawValue,
            presetArgumentsJSON: buildPresetArgumentsJSON(),
            extraArguments: singleMedia ? "" : extraArgsText.trimmingCharacters(in: .whitespacesAndNewlines),
            downloadPlaylist: singleMedia ? false : downloadPlaylist,
            downloadSubtitles: downloadSubtitles,
            embedThumbnail: embedThumbnail,
            autoRetryFailedDownloads: autoRetryFailedDownloads,
            subtitleLanguagePattern: resolvedSubtitleLanguagePattern,
            useCookies: singleMedia ? false : useCookies,
            cookieFileName: singleMedia ? "" : selectedCookieFileName,
            afterDownloadBehaviorRawValue: afterDownloadBehavior.rawValue,
            postProcessing: PostProcessingPreferences.load(),
            filenameExportPreset: filenameExportPreset,
            customFilenameTemplate: customFilenameTemplate,
            removeSponsorSegments: removeSponsorSegments,
            embedSubtitles: embedSubtitles
        )
    }

    @discardableResult
    func addLinksToDownloadQueue(_ linksText: String) -> Int {
        guard selectedPreset != .images else { return 0 }
        let added = downloadQueue.append(
            linksText: linksText,
            configuration: makeQueuedDownloadConfiguration()
        )
        persistDownloadQueue()
        return added.count
    }

    // Tapes delegates into the same persisted queue and runner as Download.
    // Keep an existing active item and FIFO order; do not overwrite its URL.
    func enqueueTapesMedia(_ address: String, image: Bool, identity: TapesDownloadIdentity? = nil, navigate: Bool = true) {
        guard let url = URLComponents(string: address), let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme), url.host != nil,
              url.user == nil, url.password == nil, let target = url.url?.absoluteString else {
            downloadErrorText = "Media URL is unavailable. Retry from Tapes."
            if navigate { selectedTab = .download } else {showTemporaryToast("Media URL is unavailable.")}
            return
        }
        let preset: DownloadPreset = image ? .images : .autoVideo
        var configuration = makeQueuedDownloadConfiguration(presetOverride:preset, singleMedia:true)
        // Tapes requests the original media type. Audio extraction and custom
        // yt-dlp switches remain available through the Download tab.
        configuration.tapesMedia = true
        configuration.tapesDirectImage = image ? true : nil
        configuration.tapesIdentity=identity
        let duplicate=downloadQueue.items.contains { item in
            item.status.isOutstanding && item.configuration.tapesMedia == true &&
            item.configuration.tapesDirectImage == configuration.tapesDirectImage &&
            item.configuration.afterDownloadBehaviorRawValue == configuration.afterDownloadBehaviorRawValue &&
            (identity == nil ? item.configuration.tapesIdentity == nil && item.url == target : item.configuration.tapesIdentity == identity)
        }
        let wasPaused = downloadQueue.hasPendingItems && !downloadQueue.isActive
        var next = downloadQueue
        if !duplicate {
            guard !next.append(linksText:target,configuration:configuration).isEmpty,
                  DownloadQueuePersistence.save(next) else {
                downloadErrorText = "Could not save this media to the download queue."
                if navigate { selectedTab = .download } else {showTemporaryToast("Could not save download request.")}
                return
            }
            downloadQueue = next
        }
        if navigate { selectedTab = .download }
        else { showTemporaryToast(duplicate ? "Media already queued" : "Media added to Download") }
        if wasPaused {
            progressText = duplicate ? "This media is already in the paused queue." : "Media added to the paused queue."
            return
        }
        if !isRunning && !isPackageRunning && completedDownloadResult == nil && !BackgroundShortcutDownloader.shared.isRunning {
            if downloadQueue.currentItem == nil {
                if downloadQueue.isActive { runNextQueuedDownloadIfNeeded() }
                else { startDownloadQueue() }
            }
        } else {
            // The existing active item owns progress; enqueue without replacing it.
            // Start when the engine becomes idle unless the user pauses the queue.
            if downloadQueue.hasPendingItems { downloadQueue.start(); persistDownloadQueue() }
            if downloadQueue.currentItem == nil && !isRunning {
                progressText = "Queued media. Waiting for the current operation."
            }
        }
        if !isRunning && downloadQueue.currentItem == nil { urlText = target }
    }

    func startDownloadQueue() {
        guard !isRunning,
              !isPackageRunning,
              completedDownloadResult == nil,
              !BackgroundShortcutDownloader.shared.isRunning,
              downloadQueue.currentItem == nil,
              downloadQueue.hasPendingItems else {
            return
        }

        if !queueConsoleInitialized {
            consoleLogStore.clearAll()
            queueConsoleInitialized = true
        }
        downloadErrorText = nil
        playlistProgress = nil
        perLinkQualityActive = false
        pendingPerLinkQualityItemID = nil
        downloadQueue.start()
        persistDownloadQueue()
        runNextQueuedDownloadIfNeeded()
    }

    func startQueueWithPerLinkQuality() {
        guard !isRunning,
              !isPackageRunning,
              completedDownloadResult == nil,
              downloadQueue.hasPendingItems else {
            return
        }

        if !queueConsoleInitialized {
            consoleLogStore.clearAll()
            queueConsoleInitialized = true
        }
        downloadErrorText = nil
        playlistProgress = nil
        perLinkQualityActive = true
        pendingPerLinkQualityItemID = nil
        downloadQueue.clearBatchQualityFromPending()
        downloadQueue.start()
        persistDownloadQueue()
        runNextQueuedDownloadIfNeeded()
    }

    func pauseDownloadQueue() {
        downloadQueue.pause()
        persistDownloadQueue()
    }

    func handlePickQualityAndStart() {
        guard !isResolvingQueueQuality,
              !isRunning,
              !isPackageRunning,
              downloadQueue.hasPendingItems else {
            return
        }

        if QueuedQualityPreferences.load().selectionMode == .choosePerLink {
            startQueueWithPerLinkQuality()
        } else {
            resolveQueueStartQuality()
        }
    }

    func resolveQueueStartQuality() {
        guard !isResolvingQueueQuality,
              !isRunning,
              !isPackageRunning,
              let firstPendingItem = downloadQueue.pendingItems.first else {
            return
        }

        isResolvingQueueQuality = true
        let cookiePath = useCookies ? resolvedSelectedCookieFilePath() : nil
        appendConsoleText("[palladium][queue] resolving quality options for \(firstPendingItem.url)\n")
        Task {
            let resolution = await PythonFlowRunner.resolveFormats(
                url: firstPendingItem.url,
                cookieFilePath: cookiePath
            )
            await MainActor.run {
                isResolvingQueueQuality = false
                guard !isRunning, !isPackageRunning else { return }
                if resolution.success, !resolution.formats.isEmpty {
                    queueQualityFormats = resolution.formats
                    queueQualityPickerTitle = String(localized: "queue.quality.picker.title", bundle: .app)
                    showQueueQualityPicker = true
                } else {
                    alertMessage = resolution.errorMessage ?? String(localized: "download.formats.empty", bundle: .app)
                    showAlert = true
                    if !resolution.outputText.isEmpty {
                        appendConsoleText(resolution.outputText)
                    }
                }
            }
        }
    }

    func applyQueueStartQuality(_ format: YTDLPFormat) {
        let selection = BatchQualitySelection(from: format)
        downloadQueue.applyBatchQualityToPending(selection)
        persistDownloadQueue()
        appendConsoleText("[palladium][queue] batch quality applied: \(selection.label)\n")
        startDownloadQueue()
    }

    func handleDownloadFormatSelection(_ format: YTDLPFormat) {
        if pendingPerLinkQualityItemID != nil {
            startQueuedDownloadWithSelectedFormat(format)
            return
        }

        if pendingBatchRepickItemID == nil {
            runDownloadFlow(formatOverride: format)
            return
        }

        pendingBatchRepickItemID = nil
        let selection = BatchQualitySelection(from: format)
        downloadQueue.applyBatchQualityToPending(selection)
        persistDownloadQueue()
        appendConsoleText("[palladium][queue] batch quality re-selected: \(selection.label)\n")
        startDownloadQueue()
    }

    func startQueuedDownloadWithSelectedFormat(_ format: YTDLPFormat) {
        guard let itemID = pendingPerLinkQualityItemID,
              let item = downloadQueue.items.first(where: { $0.id == itemID }) else {
            pendingPerLinkQualityItemID = nil
            return
        }

        pendingPerLinkQualityItemID = nil
        downloadQueue.markRunning(itemID)
        persistDownloadQueue()
        appendConsoleText(
            "[palladium][queue] quality selected for \(item.url): \(format.qualityHeading)\n"
        )
        selectedTab = .download
        urlText = item.url
        runDownloadFlow(
            urlOverride: item.url,
            presetOverride: item.configuration.preset,
            formatOverride: format,
            queuedItemID: item.id,
            queuedConfiguration: item.configuration,
            shouldClearConsole: false
        )
    }

    func offerPerLinkQuality(for item: DownloadQueueItem) {
        guard !isResolvingQueueQuality,
              !isResolvingFormats,
              pendingBatchRepickItemID == nil else {
            return
        }

        pendingPerLinkQualityItemID = item.id
        isResolvingQueueQuality = true
        progressText = String(localized: "download.formats.loading", bundle: .app)
        let cookiePath = useCookies ? resolvedSelectedCookieFilePath() : nil
        appendConsoleText("[palladium][queue] resolving quality options for \(item.url)\n")
        Task {
            let resolution = await PythonFlowRunner.resolveFormats(url: item.url, cookieFilePath: cookiePath)
            await MainActor.run {
                isResolvingQueueQuality = false
                progressText = String(localized: "download.prompt.idle", bundle: .app)
                guard !isRunning,
                      !isPackageRunning,
                      pendingPerLinkQualityItemID == item.id,
                      !isResolvingFormats else {
                    pendingPerLinkQualityItemID = nil
                    return
                }
                if resolution.success, !resolution.formats.isEmpty {
                    availableFormats = resolution.formats
                    formatPickerTitle = String(localized: "queue.quality.per_link.picker.title", bundle: .app)
                    showDownloadQueueSheet = false
                    selectedTab = .download
                    urlText = item.url
                    showFormatPicker = true
                } else {
                    pendingPerLinkQualityItemID = nil
                    downloadQueue.pause()
                    persistDownloadQueue()
                    downloadErrorText = resolution.errorMessage
                        ?? String(localized: "download.formats.empty", bundle: .app)
                    if !resolution.outputText.isEmpty {
                        appendConsoleText(resolution.outputText)
                    }
                }
            }
        }
    }

    func handleQueuedQualityUnavailable(itemID: UUID, url: String) {
        downloadQueue.requeue(itemID)
        downloadQueue.pause()
        persistDownloadQueue()
        appendConsoleText(
            "[palladium][queue] requested quality unavailable for \(url); pausing for re-selection\n"
        )
        showDownloadQueueSheet = false
        selectedTab = .download
        urlText = url
        pendingBatchRepickItemID = itemID
        resolveQueuedQualityRepick(url: url)
    }

    func resolveQueuedQualityRepick(url: String) {
        guard !isResolvingQueueQuality, !isResolvingFormats else {
            pendingBatchRepickItemID = nil
            return
        }

        isResolvingQueueQuality = true
        downloadErrorText = nil
        progressText = String(localized: "download.formats.loading", bundle: .app)
        let cookiePath = useCookies ? resolvedSelectedCookieFilePath() : nil
        Task {
            let resolution = await PythonFlowRunner.resolveFormats(url: url, cookieFilePath: cookiePath)
            await MainActor.run {
                isResolvingQueueQuality = false
                progressText = String(localized: "download.prompt.idle", bundle: .app)
                guard !isRunning,
                      !isPackageRunning,
                      !isResolvingFormats else {
                    pendingBatchRepickItemID = nil
                    return
                }
                if resolution.success, !resolution.formats.isEmpty {
                    availableFormats = resolution.formats
                    formatPickerTitle = String(localized: "queue.quality.repick.title", bundle: .app)
                    showFormatPicker = true
                } else {
                    pendingBatchRepickItemID = nil
                    downloadErrorText = resolution.errorMessage
                        ?? String(localized: "download.formats.empty", bundle: .app)
                    if !resolution.outputText.isEmpty {
                        appendConsoleText(resolution.outputText)
                    }
                }
            }
        }
    }

    func retryDownloadQueueItem(_ id: UUID) {
        if downloadQueue.currentItem?.id==id && downloadQueue.currentItem?.status == .awaitingAction {
            selectedTab = .download;showDownloadQueueSheet=false;restoreAwaitingQueueExport();return
        }
        guard !isRunning,
              !isPackageRunning,
              awaitingQueueItemID == nil,
              completedDownloadResult == nil,
              let item = downloadQueue.restart(id) else {
            return
        }

        if !queueConsoleInitialized {
            consoleLogStore.clearAll()
            queueConsoleInitialized = true
        }
        downloadErrorText = nil
        playlistProgress = nil
        persistDownloadQueue()
        runQueuedDownload(item, logAction: "retrying")
    }

    func removeDownloadQueueItem(_ id: UUID) {
        downloadQueue.remove(id)
        persistDownloadQueue()
        if downloadQueue.items.isEmpty {
            queueConsoleInitialized = false
        }
    }

    func clearFinishedDownloadQueueItems() {
        downloadQueue.clearTerminalItems()
        persistDownloadQueue()
        if downloadQueue.items.isEmpty {
            queueConsoleInitialized = false
        }
    }

    func movePendingDownloadQueueItems(fromOffsets source: IndexSet, toOffset destination: Int) {
        downloadQueue.movePending(fromOffsets: source, toOffset: destination)
        persistDownloadQueue()
    }

    func runNextQueuedDownloadIfNeeded() {
        guard downloadQueue.isActive,
              !isRunning,
              !isPackageRunning,
              awaitingQueueItemID == nil,
              completedDownloadResult == nil,
              !BackgroundShortcutDownloader.shared.isRunning,
              downloadQueue.currentItem == nil,
              let nextItem = downloadQueue.nextPendingItem else {
            return
        }

        if perLinkQualityActive && nextItem.configuration.tapesMedia != true {
            offerPerLinkQuality(for: nextItem)
            return
        }

        downloadQueue.markRunning(nextItem.id)
        persistDownloadQueue()
        runQueuedDownload(nextItem, logAction: "starting")
    }

    private func runQueuedDownload(_ item: DownloadQueueItem, logAction: String) {
        if selectedTab == .download { urlText = item.url }
        let displayAddress=item.configuration.tapesMedia==true ? (URL(string:item.url)?.host ?? "saved media") : item.url
        appendConsoleText("\n[palladium][queue] \(logAction) \(displayAddress) preset=\(item.configuration.presetRawValue)\n")
        runDownloadFlow(
            urlOverride: item.url,
            presetOverride: item.configuration.preset,
            gallerySelectionOverride: item.configuration.tapesDirectImage == true ? [1] : nil,
            queuedItemID: item.id,
            queuedConfiguration: item.configuration,
            shouldClearConsole: false
        )
    }

    func queuedDownloadAwaitingAction(
        itemID: UUID,
        title: String?,
        partial: Bool,
        result: CompletedDownloadResult
    ) async -> Bool {
        showDownloadQueueSheet = false
        let base=try? downloadsDirectoryURL()
        let paths=result.items
        let files=await Task.detached(priority:.utility) {
            base.map { root in paths.compactMap { DownloadFileEvidence.capture($0,root:root) } } ?? []
        }.value
        guard downloadQueue.currentItem?.id==itemID else {return false}
        let prepared=files.count==paths.count && !files.isEmpty ? DownloadPreparedExport(files:files,primaryIndex:result.primaryMediaURL.flatMap { paths.firstIndex(of:$0) },title:title,partial:partial,sourceHost:result.sourceURL?.host) : nil
        var next=downloadQueue;next.markAwaitingAction(itemID,title:title,prepared:prepared)
        awaitingQueueItemID=itemID;awaitingQueueItemWasPartial=partial
        let saved=DownloadQueuePersistence.save(next);downloadQueue=next
        guard saved,prepared != nil else { downloadErrorText="Downloaded bytes could not be checkpointed. Files kept; export not started.";downloadQueue.pause();return false }
        return true
    }

    func restoreAwaitingQueueExport() {
        guard selectedTab == .download, !showDownloadQueueSheet, queueExportBusyID == nil, let item=downloadQueue.currentItem,item.status == .awaitingAction else { return }
        awaitingQueueItemID=item.id;awaitingQueueItemWasPartial=item.preparedExport?.partial ?? false
        if item.destinationReceipt != nil { completeAwaitingDownloadQueueItem();return }
        if item.exportInFlight != nil { downloadErrorText="Export was interrupted. Check the destination before retrying; original files kept." }
        guard let prepared=item.preparedExport, let base=try? downloadsDirectoryURL() else { downloadErrorText="Original files cannot be verified. No automatic re-download.";return }
        if completedDownloadResult != nil && awaitingQueueItemID==item.id {
            showDownloadActionSheet=true;return
        }
        progressText="Checking downloaded files…"
        Task { @MainActor in
            let files=await Task.detached(priority:.utility) { prepared.files.compactMap { $0.verifiedURL(root:base) } }.value
            guard selectedTab == .download,downloadQueue.currentItem?.id==item.id,completedDownloadResult==nil else{return}
            guard files.count==prepared.files.count,!files.isEmpty else { downloadErrorText="Original files are missing or changed. No automatic re-download.";return }
            let primary=prepared.primaryIndex.flatMap { files.indices.contains($0) ? files[$0] : nil } ?? files.first
            let result=CompletedDownloadResult(items:files,primaryMediaURL:primary,folderURL:nil,titleHint:prepared.title,sourceURL:URL(string:item.url).flatMap { $0.host != nil ? $0 : nil } ?? prepared.sourceHost.flatMap { URL(string:"https://"+$0) },cleansTemporarySourceAfterSave:false)
            progressText="Download ready to save"
            beginPostDownloadPromptSequence(with:[result])
        }
    }

    func acknowledgeInterruptedExport() {
        guard let id=awaitingQueueItemID else{return}
        var next=downloadQueue;next.clearExportAttempt(id)
        guard DownloadQueuePersistence.save(next) else { downloadErrorText="Could not save your decision.";return }
        downloadQueue=next
        downloadErrorText=nil
    }
    func beginQueueExport(_ destination:DownloadDestinationReceipt.Destination) -> Bool {
        guard let id=awaitingQueueItemID else {return true}
        guard queueExportBusyID == nil else { return false }
        if let attempt=downloadQueue.currentItem?.exportInFlight, attempt != .applicationFolder {
            downloadErrorText="Previous export may already exist. Check the destination and confirm retry.";return false
        }
        var next=downloadQueue;next.beginExport(id,destination:destination)
        guard DownloadQueuePersistence.save(next) else {downloadErrorText="Could not checkpoint export. Original files kept.";return false}
        downloadQueue=next;queueExportBusyID=id;return true
    }
    func recordQueueDestination(_ destination:DownloadDestinationReceipt.Destination,files:[DownloadFileEvidence]=[],count:Int,rootKey:String?=nil) -> Bool {
        guard let id=awaitingQueueItemID else {return true}
        guard count>0, destination != .applicationFolder || files.count==count else {return false}
        var next=downloadQueue;next.recordDestination(.init(itemID:id,destination:destination,files:files,count:count,rootKey:rootKey,completedAt:Date()))
        guard DownloadQueuePersistence.save(next) else {downloadErrorText="Destination changed but receipt could not be saved. Check it before retrying.";return false}
        downloadQueue=next;return true
    }

    func queuedDownloadFailed(itemID: UUID, errorMessage: String?) {
        downloadQueue.markFailed(itemID, errorMessage: errorMessage)
        persistDownloadQueue()
        appendConsoleText("[palladium][queue] item failed\n")
        scheduleNextQueuedDownload()
    }

    func queuedDownloadCancelled(itemID: UUID) {
        downloadQueue.markCancelled(itemID)
        persistDownloadQueue()
        appendConsoleText("[palladium][queue] item cancelled; queue paused\n")
    }

    func handleQueuePostDownloadActionCompletion(_ succeeded: Bool) {
        guard awaitingQueueItemID != nil else { return }
        queueExportBusyID=nil

        guard succeeded else {
            downloadQueue.pause()
            persistDownloadQueue()
            reopenDownloadActionAfterAlert = true
            if !showAlert && selectedTab == .download {
                showDownloadActionSheet = true
            }
            return
        }

        completeAwaitingDownloadQueueItem()
    }

    func completeAwaitingDownloadQueueItem() {
        guard let itemID = awaitingQueueItemID, downloadQueue.items.first(where:{$0.id==itemID})?.destinationReceipt != nil else { downloadErrorText="Export is not verified. Original files kept.";return }

        var next=downloadQueue
        next.markCompleted(itemID,partial:awaitingQueueItemWasPartial,title:completedResultDisplayTitle)
        guard DownloadQueuePersistence.save(next) else { downloadErrorText="Export receipt saved but queue completion needs retry.";return }
        downloadQueue=next
        awaitingQueueItemID = nil
        queueExportBusyID=nil
        awaitingQueueItemWasPartial = false
        completedDownloadResult = nil
        completedDownloadAllowsSaveToApplicationFolder = true
        completedPhotosCompatibility = .checking
        persistDownloadQueue()
        appendConsoleText("[palladium][queue] item completed\n")
        scheduleNextQueuedDownload()
    }

    func handleShareSheetDismissal() {
        // Dismissal alone never proves export. UIKit completion owns acknowledgment.
        guard advancePostDownloadAfterSharing else { return }
        advancePostDownloadAfterSharing = false
        advancePostDownloadPromptSequence()
    }

    func persistDownloadQueue() {
        DownloadQueuePersistence.save(downloadQueue)
    }

    private func scheduleNextQueuedDownload() {
        DispatchQueue.main.async {
            runNextQueuedDownloadIfNeeded()
        }
    }
}
