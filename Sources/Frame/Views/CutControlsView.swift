import SwiftUI

struct CutControlsView: View {
    @Bindable var studio: StudioViewModel
    let media: InspectedMedia

    @ViewState private var startText: String = "00:00"
    @ViewState private var endText: String = "00:30"
    @ViewState private var isEditingStart = false
    @ViewState private var isEditingEnd = false

    private var lang: AppLanguage { studio.language }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !studio.canTrim {
                HStack(spacing: 8) {
                    Circle()
                        .fill(studio.isLiveMedia ? FramePalette.errorRed : Color.secondary.opacity(0.5))
                        .frame(width: 7, height: 7)
                    Text(studio.isLiveMedia
                         ? "\(L10n.t(.liveStream, language: lang)) · \(L10n.t(.modeFullVideo, language: lang))"
                         : L10n.t(.modeFullVideo, language: lang))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(FramePalette.hairline, lineWidth: 0.6)
                )
            } else {
                // Mode Switcher + Chapters + Cut Precision
                HStack(spacing: 10) {
                    Picker(L10n.t(.modePickerLabel, language: lang), selection: $studio.downloadMode) {
                        ForEach(StudioDownloadMode.allCases) { mode in
                            Text(L10n.studioModeLabel(mode, cutCount: studio.cuts.count, language: lang))
                                .tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(minWidth: 184, maxWidth: 230)

                    Spacer()

                    if !media.chapters.isEmpty {
                        Menu {
                            Button {
                                studio.importAllChapters()
                            } label: {
                                Label(
                                    L10n.splitAllChapters(count: media.chapters.count, language: lang),
                                    systemImage: "square.stack.3d.up"
                                )
                            }
                            Divider()
                            ForEach(media.chapters) { ch in
                                Button {
                                    studio.addChapterAsCut(ch)
                                } label: {
                                    Text("\(Timecode.format(ch.startTime))  \(ch.title)")
                                }
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 11))
                                Text(L10n.chapters(count: media.chapters.count, language: lang))
                                    .font(.system(size: 11.5, weight: .medium))
                            }
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4.5)
                            .background(Color.primary.opacity(0.05), in: Capsule())
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                    }

                    if studio.downloadMode == .cuts {
                        // Compact timeline zoom control (click readout to reset to 1×)
                        HStack(spacing: 4) {
                            Button {
                                withAnimation(.easeOut(duration: 0.15)) {
                                    studio.timelineZoom = max(1.0, studio.timelineZoom / 1.5)
                                }
                            } label: {
                                Image(systemName: "minus.magnifyingglass")
                                    .font(.system(size: 10.5))
                            }
                            .buttonStyle(.plain)
                            .disabled(studio.timelineZoom <= 1.01)
                            .accessibilityLabel(L10n.t(.zoomOut, language: lang))

                            Button {
                                withAnimation(.easeOut(duration: 0.15)) {
                                    studio.resetTimelineZoom()
                                }
                            } label: {
                                Text("\(Int(studio.timelineZoom.rounded()))×")
                                    .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                                    .foregroundStyle(studio.timelineZoom > 1.05 ? FramePalette.accent : .secondary)
                                    .frame(minWidth: 22)
                            }
                            .buttonStyle(.plain)
                            .disabled(studio.timelineZoom <= 1.05)
                            .help(L10n.t(.timelineZoomHelp, language: lang))
                            .accessibilityLabel(L10n.t(.timelineZoomHelp, language: lang))
                            .accessibilityValue("\(Int(studio.timelineZoom.rounded()))x")

                            Button {
                                withAnimation(.easeOut(duration: 0.15)) {
                                    studio.timelineZoom = min(10.0, studio.timelineZoom * 1.5)
                                }
                            } label: {
                                Image(systemName: "plus.magnifyingglass")
                                    .font(.system(size: 10.5))
                            }
                            .buttonStyle(.plain)
                            .disabled(studio.timelineZoom >= 9.9)
                            .accessibilityLabel(L10n.t(.zoomIn, language: lang))
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4.5)
                        .background(Color.primary.opacity(0.05), in: Capsule())
                        .help(L10n.t(.timelineZoomHelp, language: lang))

                        Menu {
                            ForEach(CutPrecision.allCases) { prec in
                                Button {
                                    studio.cutPrecision = prec
                                } label: {
                                    HStack {
                                        Text(prec.label(in: lang))
                                        if studio.cutPrecision == prec {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(studio.cutPrecision.label(in: lang))
                                    .font(.system(size: 11.5, weight: .medium))
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4.5)
                            .background(Color.primary.opacity(0.05), in: Capsule())
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help(studio.cutPrecision.hint(in: lang))
                    }
                }

                // Precision visual timeline
                CutTimelineView(studio: studio, media: media)

                // Refined Trim Controls Strip (adapts gracefully at narrow widths when sidebar is open)
                if studio.downloadMode == .cuts {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            inOutCapsule
                            markPlayheadButtons
                            loopToggleButton
                            Spacer(minLength: 4)
                            addClipButton
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                inOutCapsule
                                Spacer(minLength: 4)
                                addClipButton
                            }
                            HStack(spacing: 6) {
                                markPlayheadButtons
                                loopToggleButton
                                Spacer()
                            }
                        }
                    }

                    // Multi-cut clip pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(studio.cuts) { seg in
                                clipPill(seg)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .onAppear { syncTimeFields() }
        .onChange(of: studio.activeCut) { _, _ in
            if !isEditingStart && !isEditingEnd {
                syncTimeFields()
            }
        }
    }

    private var inOutCapsule: some View {
        HStack(spacing: 6) {
            timeField(label: L10n.t(.trimInShort, language: lang), text: $startText, isEditing: $isEditingStart) {
                commitStartText()
            }
            Text("–")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
            timeField(label: L10n.t(.trimOutShort, language: lang), text: $endText, isEditing: $isEditingEnd) {
                commitEndText()
            }
            if let cut = studio.activeCut {
                Text(Timecode.format(cut.duration))
                    .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 2)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.primary.opacity(0.045), in: Capsule(style: .continuous))
        .overlay(Capsule().strokeBorder(FramePalette.hairline, lineWidth: 0.6))
        .fixedSize()
    }

    private var markPlayheadButtons: some View {
        HStack(spacing: 4) {
            Button(L10n.t(.setIn, language: lang)) { studio.setInAtPlayhead() }
                .help(L10n.t(.setInHelp, language: lang))
            Button(L10n.t(.setOut, language: lang)) { studio.setOutAtPlayhead() }
                .help(L10n.t(.setOutHelp, language: lang))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .fixedSize()
    }

    private var loopToggleButton: some View {
        Toggle(isOn: $studio.loopActiveCut) {
            Image(systemName: "repeat")
                .font(.system(size: 11, weight: .medium))
        }
        .toggleStyle(.button)
        .controlSize(.small)
        .help(L10n.t(.loopActiveClipHelp, language: lang))
        .accessibilityLabel(L10n.t(.loopActiveClipHelp, language: lang))
    }

    private var addClipButton: some View {
        Button {
            studio.addNewCut()
        } label: {
            Label(L10n.t(.addClip, language: lang), systemImage: "plus")
                .font(.system(size: 11.5, weight: .medium))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .fixedSize()
        .help(L10n.t(.addClipHelp, language: lang))
    }

    private func timeField(
        label: String,
        text: Binding<String>,
        isEditing: Binding<Bool>,
        onCommit: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.tertiary)
            TextField("00:00", text: text, onEditingChanged: { editing in
                isEditing.wrappedValue = editing
                if !editing { onCommit() }
            }, onCommit: onCommit)
            .textFieldStyle(.plain)
            .font(.system(size: 11.5, weight: .medium, design: .monospaced))
            .frame(width: 56)
        }
    }

    private func clipPill(_ seg: CutSegment) -> some View {
        let isSelected = seg.id == studio.activeCut?.id
        return HStack(spacing: 7) {
            Circle()
                .fill(isSelected ? FramePalette.accent : Color.primary.opacity(0.22))
                .frame(width: 6, height: 6)

            VStack(alignment: .leading, spacing: 1) {
                TextField(
                    L10n.t(.clipNamePlaceholder, language: lang),
                    text: Binding(
                        get: { seg.label },
                        set: { newLabel in
                            if let idx = studio.cuts.firstIndex(where: { $0.id == seg.id }) {
                                studio.cuts[idx].label = newLabel
                            }
                        }
                    )
                )
                .textFieldStyle(.plain)
                .font(.system(size: 11.5, weight: .medium))
                .frame(minWidth: 48, maxWidth: 118)

                Text(seg.formattedRange)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .environment(\.layoutDirection, .leftToRight)
            }

            if studio.cuts.count > 1 {
                Button {
                    studio.removeCut(id: seg.id)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.tertiary)
                        .frame(width: 18, height: 18)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.removeClip, language: lang))
                .accessibilityLabel(L10n.t(.removeClip, language: lang))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isSelected ? FramePalette.accent.opacity(0.10) : Color.primary.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(isSelected ? FramePalette.accent.opacity(0.45) : FramePalette.hairline, lineWidth: 0.75)
        )
        .onTapGesture {
            studio.selectCut(seg)
        }
    }

    private func syncTimeFields() {
        guard let cut = studio.activeCut else { return }
        startText = Timecode.format(cut.startTime, includeTenths: false)
        endText = Timecode.format(cut.endTime, includeTenths: false)
    }

    private func commitStartText() {
        if let parsed = Timecode.parse(startText) {
            studio.updateActiveCut(start: parsed)
            studio.seek(to: parsed)
        }
        syncTimeFields()
    }

    private func commitEndText() {
        if let parsed = Timecode.parse(endText) {
            studio.updateActiveCut(end: parsed)
            studio.seek(to: parsed)
        }
        syncTimeFields()
    }
}
