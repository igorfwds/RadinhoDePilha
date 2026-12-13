import SwiftUI

/// The narration screen.
///
/// Built for someone who may not see it at all. Three consequences shape every choice here:
/// text is large by default and scales with Dynamic Type, colour never carries meaning on its own,
/// and every control states out loud what it does and what will happen.
///
/// ## Live narration outlives this screen
///
/// The polling loop is deliberately **not** stopped when this view goes away. A tab bar dismisses
/// the previous tab, so suspending here meant that visiting Ajustes silenced the match, which is
/// exactly backwards: someone adjusting the voice mid-match is adjusting it *because* they are
/// listening. Narration stops when the listener stops it, and not before.
///
/// ## Glass and low vision
///
/// The surfaces use the platform's Liquid Glass material, which is translucent by nature, and
/// translucency lowers contrast, which is the opposite of what this audience needs. The two are
/// reconciled by ``AdaptiveGlass``: glass when the system allows it, an opaque bordered surface
/// when the listener has asked to reduce transparency or raise contrast. Legibility wins whenever
/// the two are in conflict.
struct MatchNarrationView: View {
    @State private var viewModel: MatchNarrationViewModel

    /// Shared preferences, so the speed control here and the one in Ajustes are the same setting.
    ///
    /// They used to be two: this screen held its own rate and the settings screen held another,
    /// each pushing to the speech service. Whichever was touched last won, and the two pickers
    /// disagreed on screen.
    @Bindable var settings: AppSettings

    private let matchID: String

    @Namespace private var glassNamespace

    /// Fill of the main button, dark enough for a white label to pass WCAG 1.4.3.
    private static let actionBlue = Color(red: 0, green: 64 / 255, blue: 221 / 255)

    @Environment(\.scenePhase) private var scenePhase

    /// Whether the app went all the way to the background, not merely inactive.
    ///
    /// Pulling down Control Centre also makes the app inactive, and speech carries on through it;
    /// announcing "narração retomada" after that would be noise.
    @State private var leftForeground = false

    /// Landscape on a phone, where the height left over is too short to stack everything.
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    init(viewModel: MatchNarrationViewModel, settings: AppSettings, matchID: String) {
        self.viewModel = viewModel
        self.settings = settings
        self.matchID = matchID
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Radinho de Pilha")
                .background { backdrop }
                // Keyed on the identifier so that switching matches, which the live lookup does
                // from another tab, reloads instead of leaving the previous match on screen.
                .task(id: matchID) { await viewModel.load(matchID: matchID) }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                leftForeground = true
            case .active where leftForeground:
                leftForeground = false
                Task { await viewModel.returnedToForeground() }
            default:
                break
            }
        }
    }

    /// Something for the glass to refract.
    ///
    /// Glass over a flat fill reads as a grey rectangle. The gradient is built from the accent
    /// colour rather than from fixed colours so it follows light and dark appearance instead of
    /// forcing one of them.
    private var backdrop: some View {
        LinearGradient(
            colors: [
                Color.accentColor.opacity(0.30),
                Color.accentColor.opacity(0.06),
                Color(.systemBackground)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView("Carregando a partida")
                .accessibilityLabel("Carregando a partida")
        } else if let message = viewModel.errorMessage {
            errorState(message)
        } else if let match = viewModel.match {
            loaded(match)
        } else {
            ContentUnavailableView(
                "Nenhuma partida",
                systemImage: "sportscourt",
                description: Text("Nenhuma partida foi carregada.")
            )
        }
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                // Decorative: the message right below says the same thing, and VoiceOver
                // announcing "warning triangle" before it would only add noise.
                .accessibilityHidden(true)

            Text(message)
                .font(.title3)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .modifier(AdaptiveGlass(cornerRadius: 28))
        .padding()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func loaded(_ match: Match) -> some View {
        if verticalSizeClass == .compact {
            // Side by side in landscape. Stacked, the scoreboard and the controls took the whole
            // height and the list of moments was squeezed to nothing, while the voice went on
            // narrating moments the screen no longer showed (Acc-MobileCheck, items P3 and A3).
            //
            // The speed picker moves under the list, so the left column fits above the tab bar
            // instead of running underneath it. The left column only scrolls when it still does
            // not fit, as with large text, so the controls are never pushed off screen.
            HStack(alignment: .top, spacing: 0) {
                ViewThatFits(in: .vertical) {
                    VStack(spacing: 0) {
                        scoreboard(match)
                        actionButtons
                            .padding(.horizontal)
                        Spacer(minLength: 0)
                    }

                    ScrollView {
                        VStack(spacing: 0) {
                            scoreboard(match)
                            actionButtons
                                .padding()
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 0) {
                    eventList
                    ratePicker
                        .padding([.horizontal, .bottom])
                }
                .frame(maxWidth: .infinity)
            }
        } else {
            VStack(spacing: 0) {
                scoreboard(match)
                eventList
                controls
            }
        }
    }

    // MARK: - Scoreboard

    private func scoreboard(_ match: Match) -> some View {
        VStack(spacing: 8) {
            // Primary rather than secondary: over glass, secondary text failed the contrast audit
            // in the default configuration (Accessibility Inspector, A2), and the competition
            // and the state of the match are read, not decoration. Hierarchy comes from size.
            Text(match.competition.displayName)
                .font(.subheadline)
                .foregroundStyle(.primary)

            // Side by side while it fits, stacked once it does not. A club name hyphenated across
            // two lines ("Náuti-co") is the first thing Dynamic Type breaks here, and this
            // audience is the one most likely to be running the largest sizes.
            ViewThatFits(in: .horizontal) {
                inlineScore(match)
                stackedScore(match)
            }

            HStack(spacing: 8) {
                if viewModel.isNarrating {
                    liveIndicator
                }

                Text(statusLine(match))
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
        }
        .padding(verticalSizeClass == .compact ? 12 : 20)
        .modifier(AdaptiveGlass(cornerRadius: 28))
        .modifier(DisclosureGestures(viewModel: viewModel))
        .padding(.horizontal)
        .padding(.bottom, 8)
        // One element instead of five. Swiping through "Náutico", "2", "×", "1", "CRB" separately
        // forces the listener to assemble the score themselves.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(scoreboardAnnouncement(match))
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint("Abra as ações para ouvir o placar, os lances recentes ou o resumo")
        // The same layers the gestures reach, for a screen reader, which takes over taps and
        // swipes and would otherwise leave them unreachable.
        .accessibilityAction(named: "Dizer o placar") {
            Task { await viewModel.speakScore() }
        }
        .accessibilityAction(named: "Dizer os lances recentes") {
            Task { await viewModel.speakRecentMoments() }
        }
        .accessibilityAction(named: "Dizer o resumo completo") {
            Task { await viewModel.speakSummary() }
        }
        .accessibilityAction(named: "Lance anterior") {
            Task { await viewModel.speakPreviousMoment() }
        }
        .accessibilityAction(named: "Próximo lance") {
            Task { await viewModel.speakNextMoment() }
        }
    }

    /// Score on one line: home, scoreline, away.
    private func inlineScore(_ match: Match) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(match.homeTeam.shortName)
                .lineLimit(1)

            Text("\(match.score.home) × \(match.score.away)")
                .fontWeight(.bold)
                .monospacedDigit()
                .lineLimit(1)

            Text(match.awayTeam.shortName)
                .lineLimit(1)
        }
        .font(.largeTitle)
    }

    /// Score as one row per side, for when the names no longer fit beside each other.
    private func stackedScore(_ match: Match) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            scoreRow(name: match.homeTeam.shortName, goals: match.score.home)
            scoreRow(name: match.awayTeam.shortName, goals: match.score.away)
        }
        .font(.largeTitle)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scoreRow(name: String, goals: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(name)

            Spacer(minLength: 12)

            Text("\(goals)")
                .fontWeight(.bold)
                .monospacedDigit()
        }
    }

    /// Marks live narration with a shape as well as a colour.
    ///
    /// A red dot alone would carry the meaning in colour only, which fails for the many low-vision
    /// users with colour deficiency. The word next to it is what actually states it.
    private var liveIndicator: some View {
        HStack(spacing: 5) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.caption)
            Text("AO VIVO")
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(.red)
        .accessibilityHidden(true)
    }

    private func statusLine(_ match: Match) -> String {
        guard let minutes = match.elapsedMinutes, match.isLive else {
            return match.status.spokenDescription
        }
        let counted = MatchPeriod.containing(minute: minutes).countedMinute(minutes)
        return "\(match.status.spokenDescription), \(counted) minutos"
    }

    /// Scoreboard as a single spoken sentence.
    private func scoreboardAnnouncement(_ match: Match) -> String {
        """
        \(match.competition.displayName). \
        \(match.homeTeam.shortName) \(match.score.home), \
        \(match.awayTeam.shortName) \(match.score.away). \
        \(statusLine(match)).\
        \(viewModel.isNarrating ? " Narrando ao vivo." : "")
        """
    }

    // MARK: - Events

    private var eventList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.narrations) { narration in
                        narrationRow(narration)
                            .id(narration.id)
                    }
                }
                .padding()
            }
            .accessibilityLabel("Lances da partida")
            // Follows the match as it happens. Scrolling is not announced, so a screen-reader
            // user is unaffected; this serves whoever is watching the screen alongside.
            .onChange(of: viewModel.narrations.count) {
                guard let last = viewModel.narrations.last else { return }

                withAnimation {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private func narrationRow(_ narration: Narration) -> some View {
        Button {
            Task { await viewModel.replay(narration) }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(minuteLabel(narration))
                    .font(.headline)
                    .monospacedDigit()
                    .frame(minWidth: 56, alignment: .leading)

                Text(narration.text)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(narration.text)
        // The hint states the outcome of the action, which is what a listener needs before
        // deciding to activate it.
        .accessibilityHint("Toque duas vezes para ouvir este lance novamente")
        .accessibilityAddTraits(.isButton)
    }

    private func minuteLabel(_ narration: Narration) -> String {
        if let stoppage = narration.stoppageMinute, stoppage > 0 {
            return "\(narration.minute)+\(stoppage)'"
        }
        return "\(narration.minute)'"
    }

    // MARK: - Controls

    private var controls: some View {
        VStack(spacing: 16) {
            actionButtons
            ratePicker
        }
        .padding()
    }

    private var actionButtons: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                playButton

                // Offered only before kick-off, when there is nothing to summarise yet and
                // the useful thing to hear is who plays whom and when.
                if viewModel.match?.status == .scheduled {
                    previewButton
                }

                summaryButton
            }
        }
    }

    private var ratePicker: some View {
        Picker("Velocidade da narração", selection: $settings.rate) {
            ForEach(SpeechRate.allCases, id: \.self) { rate in
                Text(rate.displayName).tag(rate)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityHint("Ajusta a velocidade da voz")
    }

    private var playButton: some View {
        Button {
            Task {
                if viewModel.isNarrating {
                    await viewModel.stopNarrating()
                } else {
                    await viewModel.startNarrating()
                }
            }
        } label: {
            Label(
                viewModel.isNarrating ? "Parar" : "Narrar ao vivo",
                systemImage: viewModel.isNarrating ? "stop.fill" : "play.fill"
            )
            .font(.title3)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
        .modifier(ProminentAction(tint: Self.actionBlue))
        .glassEffectID("play", in: glassNamespace)
        // States the outcome, and states that live narration does not recount what already
        // happened, otherwise a listener joining at half-time would expect a recap and get
        // silence until the next event.
        .accessibilityHint(
            viewModel.isNarrating
                ? "Interrompe a narração em andamento"
                : "Passa a narrar os lances a partir de agora"
        )
    }

    private var previewButton: some View {
        Button {
            Task { await viewModel.speakPreview() }
        } label: {
            Label("Pré-jogo", systemImage: "clock")
                .font(.title3)
                .labelStyle(.iconOnly)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
        }
        .buttonStyle(.glass)
        .glassEffectID("preview", in: glassNamespace)
        .accessibilityLabel("Pré-jogo")
        .accessibilityHint("Diz quem joga, quem é o mandante e quando a partida começa")
    }

    private var summaryButton: some View {
        Button {
            Task { await viewModel.speakSummary() }
        } label: {
            Label("Resumo", systemImage: "list.bullet.rectangle")
                .font(.title3)
                .labelStyle(.iconOnly)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
        }
        .buttonStyle(.glass)
        .glassEffectID("summary", in: glassNamespace)
        .accessibilityLabel("Resumo da partida")
        .accessibilityHint("Diz o placar, o tempo de jogo e quem marcou")
    }
}

// MARK: - Progressive disclosure

/// Gestures on the scoreboard that reveal the match at increasing depth.
///
/// One tap says the score, two taps say the latest moments, and a long press gives the full
/// summary. Swiping sideways steps through the moments one at a time: to the right goes back,
/// to the left returns towards the present.
///
/// The listener chooses how much to hear instead of being handed everything at once, which matters
/// more in audio than on screen: a sentence cannot be skimmed.
private struct DisclosureGestures: ViewModifier {
    let viewModel: MatchNarrationViewModel

    /// Shorter than this, a drag is treated as an unsteady tap rather than a swipe.
    private let swipeDistance: CGFloat = 40

    func body(content: Content) -> some View {
        content
            .contentShape(.rect)
            // Declared before the single tap so that a double tap is not first read as two taps.
            .onTapGesture(count: 2) {
                Task { await viewModel.speakRecentMoments() }
            }
            .onTapGesture {
                Task { await viewModel.speakScore() }
            }
            .onLongPressGesture {
                Task { await viewModel.speakSummary() }
            }
            .gesture(
                DragGesture(minimumDistance: swipeDistance)
                    .onEnded { value in
                        let horizontal = value.translation.width

                        // Mostly sideways, so a vertical scroll that starts here is not hijacked.
                        guard abs(horizontal) > abs(value.translation.height) else { return }

                        Task {
                            if horizontal > 0 {
                                await viewModel.speakPreviousMoment()
                            } else {
                                await viewModel.speakNextMoment()
                            }
                        }
                    }
            )
    }
}

// MARK: - Adaptive surface

/// Liquid Glass, unless the listener has asked for more contrast.
///
/// `glassEffect` is translucent by design, and the system already tones it down under Reduce
/// Transparency. That is not enough here: this app's audience is defined by low vision, so the
/// fallback is an opaque surface with a visible border rather than a subtler glass. Increase
/// Contrast is honoured for the same reason.
/// The main button's surface: prominent glass normally, a solid fill under Increase Contrast.
///
/// White on the system blue is about 4:1, under the 4.5:1 the label needs at this size, so the
/// fill is a darker blue, about 7.6:1 (Accessibility Inspector, A1). Under Increase Contrast the
/// glass is drawn lighter and the label failed the audit again, so that mode gets the same blue as
/// an opaque fill, which is what the setting asks for.
private struct ProminentAction: ViewModifier {
    let tint: Color

    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        if contrast == .increased {
            content
                .buttonStyle(.borderedProminent)
                .tint(tint)
        } else {
            content
                .buttonStyle(.glassProminent)
                .tint(tint)
        }
    }
}

private struct AdaptiveGlass: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    let cornerRadius: CGFloat

    private var wantsOpaqueSurface: Bool {
        reduceTransparency || contrast == .increased
    }

    func body(content: Content) -> some View {
        if wantsOpaqueSurface {
            content
                .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: cornerRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .strokeBorder(.primary, lineWidth: 2)
                }
        } else {
            content.glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        }
    }
}

// MARK: - Spoken descriptions

extension MatchStatus {
    /// Status phrased for speech, in Brazilian Portuguese.
    var spokenDescription: String {
        switch self {
        case .scheduled: "A começar"
        case .firstHalf: "Primeiro tempo"
        case .halfTime: "Intervalo"
        case .secondHalf: "Segundo tempo"
        case .extraTime: "Prorrogação"
        case .breakTime: "Intervalo da prorrogação"
        case .penaltyShootout: "Disputa de pênaltis"
        case .inProgress: "Em andamento"
        case .interrupted: "Jogo interrompido"
        case .suspended: "Jogo suspenso"
        case .finished: "Encerrada"
        case .abandoned: "Abandonada"
        case .awarded: "Decidida fora de campo"
        case .postponed: "Adiada"
        case .cancelled: "Cancelada"
        case .unknown: "Situação indefinida"
        }
    }
}

#Preview("Partida ao vivo") {
    MatchNarrationView(
        viewModel: MatchNarrationViewModel(
            provider: SimulatedLiveMatchProvider(base: SampleMatches.liveComeback),
            speech: AVSpeechService(),
            pollInterval: .seconds(2)
        ),
        settings: AppSettings(),
        matchID: SampleMatches.liveComeback.id
    )
}
