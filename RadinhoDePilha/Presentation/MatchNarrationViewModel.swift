import Foundation
import Observation

/// Drives the narration screen.
///
/// Owns the match being followed, the narration produced from it, and what has already been
/// spoken. Isolated to the main actor because it feeds SwiftUI directly; the work it delegates to
/// (data access, speech) lives off the main actor in its own types.
///
/// Dependencies arrive by injection so the screen can be driven by in-memory data during
/// development and by a recording double in tests, without a synthesiser or a network.
///
/// ## Why pressing play does not recite the match
///
/// It used to. Everything known was queued at once, and because the speech queue orders by
/// priority, the listener heard every goal first and "Começa o jogo" last. Worse, the sentences
/// carry the score inside them, so the app announced 2×1 and then announced 0×1, for someone
/// who cannot see the screen, plain misinformation with no way to catch it.
///
/// Play now behaves like switching a radio on mid-match: what already happened is marked as heard
/// without being spoken, and narration follows the match from that instant. A listener who wants
/// the background asks for it, through ``speakSummary()``.
///
/// Priority still governs speech, but only where it was meant to: among events that arrive within
/// the same polling cycle, so a goal is not held up behind a substitution.
@MainActor
@Observable
final class MatchNarrationViewModel {
    // MARK: - State

    private(set) var match: Match?

    /// Narration for every known event, oldest first.
    ///
    /// Chronological rather than by priority: this list is what the screen shows, and a listener
    /// scrolling back through the match expects it in the order things happened. Priority governs
    /// the order of *speech*, which is the speech queue's business.
    private(set) var narrations: [Narration] = []

    private(set) var isNarrating = false
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    /// Identifiers already spoken, or deliberately skipped as backlog.
    private var spokenIDs: Set<String> = []

    /// Consecutive failed polls, to tell a blip apart from a real outage.
    private var consecutiveFailures = 0

    /// Where the listener is while stepping back through the match, or `nil` when they are not.
    private var browseIndex: Int?

    private let briefing = PreMatchBriefing()

    /// The polling loop, while one is running.
    ///
    /// Not cancelled from `deinit`, which is nonisolated and cannot touch main-actor state. The
    /// loop captures `self` weakly and returns on the first iteration after deallocation, so it
    /// ends on its own. Screens should still call ``suspend()`` when they disappear, to stop
    /// polling immediately rather than one interval later.
    private var liveTask: Task<Void, Never>?

    // MARK: - Dependencies

    private let provider: MatchDataProvider
    private let speech: any SpeechService

    /// Not `let`, because the listener can change persona mid-match.
    private var engine: any NarrationEngine

    /// Gap between polls.
    ///
    /// Injected because the right value differs by provider: the simulated provider needs a short
    /// gap for the match to be heard moving, while API-Football bills per request.
    ///
    /// The default follows the vendor's own guidance, one call per minute for fixtures in
    /// progress, rather than a guess. Their data refreshes every fifteen seconds, so polling
    /// faster buys little and risks the firewall: exceeding the per-minute rate can get an account
    /// blocked without notice.
    private let pollInterval: Duration

    /// When the current run of failed polls began, or `nil` while polls are succeeding.
    private var outageStartedAt: ContinuousClock.Instant?

    /// How long polls may keep failing before the loop gives up.
    private let outageLimit: Duration = .seconds(600)

    /// Written record of what was narrated live, kept only while a vendor is being evaluated.
    private let log: MatchTimelineLog?

    init(
        provider: MatchDataProvider,
        engine: any NarrationEngine = TemplateNarrationEngine(),
        speech: any SpeechService,
        pollInterval: Duration = .seconds(60),
        log: MatchTimelineLog? = nil
    ) {
        self.provider = provider
        self.engine = engine
        self.speech = speech
        self.pollInterval = pollInterval
        self.log = log
    }

    // MARK: - Loading

    /// Whether the next successful load should start narration by itself.
    ///
    /// One shot, cleared as soon as it is used. The screen reloads every time its tab reappears,
    /// so a standing "start on load" would restart narration the listener had deliberately stopped.
    private var startsAfterNextLoad = false

    /// Spoken ahead of the opening line when narration starts after loading.
    private var introductionAfterLoad: String?

    /// Starts narrating as soon as the match finishes loading.
    ///
    /// Used when the listener asked for a live match from another screen: they pressed a button to
    /// hear it, so making them find and press play as well would be a second request for the same
    /// thing.
    ///
    /// - Parameter introduction: said first, in the same utterance as the opening line. Joining them
    ///   matters: said separately, the opening would interrupt the introduction, because both are
    ///   answers the listener is owed at once.
    func startAfterLoading(introduction: String? = nil) {
        startsAfterNextLoad = true
        introductionAfterLoad = introduction
    }

    func load(matchID: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let loaded = try await provider.match(withID: matchID)
            apply(loaded)
        } catch let error as MatchDataError {
            errorMessage = error.userFacingMessage
        } catch {
            errorMessage = "Não foi possível carregar a partida."
        }

        isLoading = false

        guard startsAfterNextLoad, match != nil else { return }

        startsAfterNextLoad = false
        let introduction = introductionAfterLoad
        introductionAfterLoad = nil

        await startNarrating(introduction: introduction)
    }

    /// Stores a freshly fetched match and rebuilds the narration list from it.
    ///
    /// Rebuilding wholesale rather than appending is deliberate: providers restate the full event
    /// list on every call, and an event's wording can legitimately change once later events are
    /// known. Identity lives in the event id, so nothing already spoken is spoken twice.
    private func apply(_ loaded: Match) {
        match = loaded
        // Events arrive chronologically, so mapping preserves that order. No sorting here:
        // priority ordering belongs to speech, not to the list on screen.
        narrations = loaded.events.compactMap { engine.narrate($0, in: loaded) }
    }

    // MARK: - Live narration

    /// Starts following the match from this moment on.
    ///
    /// - Parameter introduction: spoken before the opening line, such as "A partida começou".
    func startNarrating(introduction: String? = nil) async {
        guard !isNarrating else { return }
        guard let match else { return }

        // Everything already on screen counts as heard. This is the whole fix: the backlog is
        // acknowledged silently instead of being recited out of order.
        spokenIDs.formUnion(narrations.map(\.id))

        guard match.isLive else {
            // Cuts off whatever is queued. Hearing "esta partida já terminou" only after the
            // remaining commentary drains makes the button look broken: the answer has to arrive
            // while the listener still connects it to the tap.
            await announceNotLive(match)
            return
        }

        isNarrating = true

        // Confirming out loud is not decoration. Play that produces silence until the next event
        // is indistinguishable from a frozen app for someone who cannot see the button change.
        //
        // Names the teams, because this is also the answer to "reproduzir partida ao vivo": after
        // pressing it, hearing which match was found is what confirms the right one was.
        let opening = "Narração ao vivo, \(match.homeTeam.shortName) e \(match.awayTeam.shortName)."
        await speech.speakNow(
            [introduction, opening].compactMap(\.self).joined(separator: " "),
            priority: .normal
        )

        // Then the latest moment, so resuming lands the listener in the present instead of in
        // silence. Reported from use: pausing and resuming with no new event in between left the
        // narrator mute, which reads as broken rather than as "nothing has happened yet".
        //
        // Only the most recent one. Reciting the backlog is the defect this whole design avoids.
        if let latest = narrations.last {
            await speech.speak(latest)
        }

        startLiveLoop(matchID: match.id)
    }

    /// Stops narration.
    ///
    /// - Parameter announces: Whether to say so. The listener pressing Parar needs to hear it:
    ///   cutting the voice off mid-sentence, with nothing after it, sounds the same as the app
    ///   failing (Acc-MobileCheck, item O8). The app switching matches on its own says nothing,
    ///   because the next match announces itself.
    func stopNarrating(announces: Bool = true) async {
        let wasNarrating = isNarrating

        isNarrating = false
        liveTask?.cancel()
        liveTask = nil
        await speech.stopAll()

        if announces, wasNarrating {
            await speech.speakNow("Narração interrompida.", priority: .high)
        }
    }

    /// Picks narration back up after the listener left the app and came back.
    ///
    /// Narration runs only in the foreground, so time away is time not heard. Saying where the
    /// match stands is what lets the listener rejoin it: the moments that came in meanwhile are
    /// already on the list, and without the score they would not know what they missed.
    func returnedToForeground() async {
        await speech.recoverAfterInterruption()

        guard isNarrating, let match else { return }

        await speech.speakNow("Narração retomada. \(scoreLine(for: match))", priority: .high)
    }

    /// Stops the loop without speaking, for when the screen goes away.
    func suspend() {
        isNarrating = false
        liveTask?.cancel()
        liveTask = nil
    }

    private func startLiveLoop(matchID: String) {
        liveTask?.cancel()

        liveTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }

                do {
                    try await Task.sleep(for: self.pollInterval)
                } catch {
                    return  // Cancelled while waiting.
                }

                guard !Task.isCancelled else { return }
                await self.poll(matchID: matchID)
            }
        }
    }

    /// One polling cycle: fetch, work out what is new, speak it.
    private func poll(matchID: String) async {
        do {
            let fresh = try await provider.match(withID: matchID)
            await recoverIfNeeded()
            await narrateNewEvents(in: fresh)
        } catch {
            await handlePollFailure()
        }
    }

    private func narrateNewEvents(in fresh: Match) async {
        let previous = match
        apply(fresh)

        let newEvents = fresh.events.filter { !spokenIDs.contains($0.id) }

        // Chronological, one after another. Events arrive from the mapper in the order they
        // happened, and that order is preserved all the way to the synthesiser: the sentences
        // carry the running score inside them, so speaking a later goal before an earlier booking
        // makes the score appear to move backwards.
        for event in newEvents {
            guard let narration = engine.narrate(event, in: fresh) else { continue }

            spokenIDs.insert(narration.id)
            log?.narrated(
                narration.text,
                minute: event.minute,
                stoppageMinute: event.stoppageMinute,
                kind: event.kind.rawValue,
                matchID: fresh.id
            )
            await speech.speak(narration)
        }

        if previous?.isLive == true, !fresh.isLive {
            await finishLiveNarration()
        }
    }

    /// Ends the session once the match is over.
    ///
    /// The final whistle is already narrated as an event; this only stops the loop and says that
    /// the app has stopped listening, so the silence that follows is explained rather than
    /// ambiguous.
    private func finishLiveNarration() async {
        suspend()
        await speech.speak("Fim da transmissão. Encerro a narração por aqui.", priority: .normal)
    }

    // MARK: - Exception states

    private func announceNotLive(_ match: Match) async {
        let message = switch match.status {
        case .scheduled:
            "A partida ainda não começou."
        case .finished:
            "Esta partida já terminou."
        case .abandoned:
            "Esta partida foi abandonada e não será concluída."
        case .awarded:
            "Esta partida foi decidida fora de campo, sem ser jogada até o fim."
        case .postponed:
            "Esta partida foi adiada."
        case .cancelled:
            "Esta partida foi cancelada."
        default:
            "A partida não está em andamento."
        }

        errorMessage = nil
        await speech.speakNow(message, priority: .high)
    }

    private func handlePollFailure() async {
        consecutiveFailures += 1

        if consecutiveFailures == 1 {
            outageStartedAt = .now

            // Said once, on the first failure. Repeating it every cycle would talk over the match
            // the listener is trying to follow.
            await speech.speak(
                "Perdi o contato com os dados da partida. Continuo tentando.",
                priority: .high
            )
            return
        }

        // Measured in time, not in attempts. With a poll every few seconds, a fixed number of
        // attempts gave up after ten seconds without signal, and a crowded stadium loses signal
        // for longer than that as a matter of course. Reported from the first test at a ground.
        guard let outageStartedAt, ContinuousClock.now - outageStartedAt >= outageLimit else {
            return
        }

        errorMessage = "Não foi possível continuar acompanhando a partida."
        suspend()
        await speech.speak(
            "Não consegui recuperar os dados da partida. Narração interrompida.",
            priority: .high
        )
    }

    private func recoverIfNeeded() async {
        guard consecutiveFailures > 0 else { return }

        consecutiveFailures = 0
        outageStartedAt = nil
        errorMessage = nil
        await speech.speak("Contato restabelecido.", priority: .normal)
    }

    // MARK: - On demand

    /// Speaks where the match stands, for someone who has just tuned in.
    ///
    /// Separate from play on purpose: catching up is a question the listener asks, not something
    /// imposed on them every time narration starts.
    func speakSummary() async {
        guard let match else { return }

        await speech.speakNow(engine.summary(of: match))
    }

    // MARK: - Progressive disclosure
    //
    // The same match, at three depths the listener chooses between: the score, the last couple of
    // moments, the full summary. Each answers a different question, and letting the listener pick
    // spares them a long passage when all they wanted was the score.

    /// First layer: the score and the stage of the match, and nothing else.
    func speakScore() async {
        guard let match else { return }

        await speech.speakNow(scoreLine(for: match), priority: .high)
    }

    /// Second layer: the most recent moments, newest first.
    func speakRecentMoments() async {
        guard let latest = narrations.last else {
            await speech.speakNow("Ainda não houve lances nesta partida.", priority: .high)
            return
        }

        var passage = "Último lance. \(latest.text)"

        if narrations.count > 1 {
            passage += " Antes disso. \(narrations[narrations.count - 2].text)"
        }

        await speech.speakNow(passage, priority: .high)
    }

    /// Steps one moment back through the match and speaks it.
    func speakPreviousMoment() async {
        guard !narrations.isEmpty else {
            await speech.speakNow("Ainda não houve lances nesta partida.", priority: .high)
            return
        }

        let current = min(browseIndex ?? narrations.count, narrations.count)

        guard current > 0 else {
            // Said rather than ignored: a swipe that does nothing gives no sign it was noticed.
            await speech.speakNow("Este é o primeiro lance da partida.", priority: .high)
            return
        }

        browseIndex = current - 1
        await speech.speakNow(narrations[current - 1])
    }

    /// Steps one moment forward, towards the present.
    func speakNextMoment() async {
        guard let current = browseIndex, current + 1 < narrations.count else {
            browseIndex = nil
            await speech.speakNow("Este é o lance mais recente.", priority: .high)
            return
        }

        browseIndex = current + 1
        await speech.speakNow(narrations[current + 1])
    }

    private func scoreLine(for match: Match) -> String {
        var line = """
        \(match.homeTeam.shortName) \(match.score.home), \
        \(match.awayTeam.shortName) \(match.score.away). \
        \(match.status.spokenDescription)
        """

        if let minutes = match.elapsedMinutes, match.isLive {
            let counted = MatchPeriod.containing(minute: minutes).countedMinute(minutes)
            line += ", \(counted) minutos"
        }

        return line + "."
    }

    // MARK: - Before kick-off

    /// Says who plays whom, where and when, for a match that has not started.
    func speakPreview() async {
        guard let match else { return }

        await speech.speakNow(briefing.text(for: match), priority: .high)
    }

    /// Speaks one narration again, on demand.
    ///
    /// Does not consult ``spokenIDs``: replay exists precisely to repeat something already heard.
    ///
    /// Interrupts whatever is being said. Tapping a moment and then waiting through the previous
    /// sentence, or through every sentence tapped before it, makes the list feel unresponsive,
    /// and on a screen the listener cannot see, an unanswered tap gives no sign that it landed.
    func replay(_ narration: Narration) async {
        await speech.speakNow(narration)
    }

    /// Whether a narration has already been spoken, for the interface to mark it.
    func wasSpoken(_ narration: Narration) -> Bool {
        spokenIDs.contains(narration.id)
    }

    // MARK: - Persona

    /// Switches the narrating persona and rewords what is on screen.
    ///
    /// Re-narrating the existing events is the point: a listener who changes persona expects the
    /// match they are reading to be phrased the new way, not only the events still to come.
    ///
    /// ``spokenIDs`` is left untouched. The events already happened and were already heard 
    /// rewording them is not a reason to say them again, and re-speaking a match on a settings
    /// change would be the same defect that made play recite the backlog.
    func setPersona(_ persona: NarratorPersona) {
        engine = TemplateNarrationEngine(persona: persona)

        guard let match else { return }
        narrations = match.events.compactMap { engine.narrate($0, in: match) }
    }
}
