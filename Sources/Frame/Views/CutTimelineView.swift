import SwiftUI

struct CutTimelineView: View {
    @Bindable var studio: StudioViewModel
    let media: InspectedMedia
    @Environment(\.colorScheme) private var colorScheme

    @ViewState private var dragStartInitialStart: Double? = nil
    @ViewState private var dragStartInitialEnd: Double? = nil
    @ViewState private var draggingLabel: String? = nil
    @ViewState private var hoveredChapter: MediaChapter? = nil

    private var lang: AppLanguage { studio.language }

    private var duration: Double {
        max(1.0, studio.effectiveDuration)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Zoomable horizontal timeline container — strictly LTR so time always flows [00:00 -> duration]
            GeometryReader { outerGeo in
                let baseWidth = max(1, outerGeo.size.width)
                let contentWidth = max(baseWidth, baseWidth * CGFloat(studio.timelineZoom))
                let trackHeight: CGFloat = 44

                ScrollView(.horizontal, showsIndicators: studio.timelineZoom > 1.05) {
                    VStack(alignment: .leading, spacing: 5) {
                        if !media.chapters.isEmpty {
                            chapterRail(width: contentWidth)
                        }

                        timelineTrack(width: contentWidth, trackHeight: trackHeight)
                    }
                    .frame(width: contentWidth)
                }
            }
            .frame(height: media.chapters.isEmpty ? 50 : 62)
            .environment(\.layoutDirection, .leftToRight)

            // Quiet timecode ruler strip (LTR timecodes at start & end, centered status/hint)
            HStack {
                Text("00:00")
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.tertiary)
                Spacer()
                if let draggingLabel {
                    Text(draggingLabel)
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        .foregroundStyle(FramePalette.accent)
                } else if let hoveredChapter {
                    Text("\(hoveredChapter.title)  ·  \(Timecode.format(hoveredChapter.startTime)) – \(Timecode.format(hoveredChapter.endTime))")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    Text(L10n.t(
                        studio.downloadMode == .cuts ? .timelineHintTrimMode : .timelineHintFullMode,
                        language: lang
                    ))
                    .font(.system(size: 10.5))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                }
                Spacer()
                Text(Timecode.format(duration))
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    private func timelineTrack(width: CGFloat, trackHeight: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            // 1. Minimalist neutral track with rhythmic film ticks
            trackBackground(width: width, height: trackHeight)

            // 2. Inactive cuts in multi-cut mode
            if studio.downloadMode == .cuts {
                ForEach(studio.cuts) { seg in
                    if seg.id != studio.activeCut?.id {
                        let x0 = xPos(for: seg.startTime, width: width)
                        let x1 = xPos(for: seg.endTime, width: width)
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Color.primary.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .strokeBorder(Color.primary.opacity(0.28), lineWidth: 1)
                            )
                            .frame(width: max(8, x1 - x0), height: trackHeight - 8)
                            .offset(x: x0)
                            .onTapGesture {
                                studio.selectCut(seg)
                            }
                    }
                }
            }

            // 3. Active Trim Bracket
            if let active = studio.activeCut {
                let x0 = xPos(for: active.startTime, width: width)
                let x1 = xPos(for: active.endTime, width: width)
                let spanW = max(16, x1 - x0)
                let isCutMode = studio.downloadMode == .cuts

                let dimColor = colorScheme == .dark ? Color.black.opacity(0.42) : Color.black.opacity(0.18)
                if isCutMode {
                    Rectangle()
                        .fill(dimColor)
                        .frame(width: max(0, x0), height: trackHeight)
                        .allowsHitTesting(false)
                    Rectangle()
                        .fill(dimColor)
                        .frame(width: max(0, width - x1), height: trackHeight)
                        .offset(x: x1)
                        .allowsHitTesting(false)
                }

                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(isCutMode ? FramePalette.accent.opacity(0.14) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(
                                isCutMode ? FramePalette.accent : Color.primary.opacity(0.14),
                                lineWidth: isCutMode ? 2.2 : 1
                            )
                    )
                    .frame(width: spanW, height: trackHeight - 2)
                    .offset(x: x0)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 2)
                            .onChanged { value in
                                if dragStartInitialStart == nil {
                                    dragStartInitialStart = active.startTime
                                    dragStartInitialEnd = active.endTime
                                    studio.beginScrubbing()
                                }
                                let deltaSec = (value.translation.width / width) * duration
                                let origS = dragStartInitialStart ?? active.startTime
                                let origE = dragStartInitialEnd ?? active.endTime
                                let span = origE - origS
                                let newS = min(max(0, origS + deltaSec), max(0, duration - span))
                                let newE = min(duration, newS + span)
                                studio.updateActiveCut(start: newS, end: newE)
                                studio.seek(to: newS)
                                draggingLabel = "\(Timecode.format(newS)) – \(Timecode.format(newE))"
                            }
                            .onEnded { _ in
                                dragStartInitialStart = nil
                                dragStartInitialEnd = nil
                                draggingLabel = nil
                                studio.endScrubbing(at: studio.activeCut?.startTime ?? studio.currentTime)
                            }
                    )

                // Left (IN) handle
                TrimHandleView(
                    isStart: true,
                    active: isCutMode,
                    helpText: L10n.t(.trimHandleStartHelp, language: lang)
                )
                    .offset(x: max(0, min(width - 13, x0 - 6.5)))
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .named("frameTimelineTrack"))
                            .onChanged { value in
                                if dragStartInitialStart == nil {
                                    dragStartInitialStart = active.startTime
                                    studio.beginScrubbing()
                                }
                                let newTime = time(forX: value.location.x, width: width)
                                let clamped = min(newTime, max(0, active.endTime - 0.5))
                                studio.updateActiveCut(start: clamped)
                                studio.seek(to: clamped)
                                draggingLabel = L10n.trimInLabel(
                                    timecode: Timecode.format(clamped, includeTenths: true),
                                    language: lang
                                )
                            }
                            .onEnded { _ in
                                dragStartInitialStart = nil
                                draggingLabel = nil
                                studio.endScrubbing(at: studio.activeCut?.startTime ?? studio.currentTime)
                            }
                    )

                // Right (OUT) handle
                TrimHandleView(
                    isStart: false,
                    active: isCutMode,
                    helpText: L10n.t(.trimHandleEndHelp, language: lang)
                )
                    .offset(x: max(0, min(width - 13, x1 - 6.5)))
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .named("frameTimelineTrack"))
                            .onChanged { value in
                                if dragStartInitialEnd == nil {
                                    dragStartInitialEnd = active.endTime
                                    studio.beginScrubbing()
                                }
                                let newTime = time(forX: value.location.x, width: width)
                                let clamped = max(newTime, min(duration, active.startTime + 0.5))
                                studio.updateActiveCut(end: clamped)
                                studio.seek(to: clamped)
                                draggingLabel = L10n.trimOutLabel(
                                    timecode: Timecode.format(clamped, includeTenths: true),
                                    language: lang
                                )
                            }
                            .onEnded { _ in
                                dragStartInitialEnd = nil
                                draggingLabel = nil
                                studio.endScrubbing(at: studio.activeCut?.endTime ?? studio.currentTime)
                            }
                    )
            }

            // 4. Precision vertical playhead needle
            let px = xPos(for: studio.currentTime, width: width)
            Rectangle()
                .fill(Color.primary)
                .frame(width: 2, height: trackHeight)
                .shadow(color: .black.opacity(0.35), radius: 2)
                .offset(x: max(0, min(width - 2, px - 1)))
                .allowsHitTesting(false)
        }
        .coordinateSpace(name: "frameTimelineTrack")
        .frame(width: width, height: trackHeight)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(FramePalette.hairlineStrong, lineWidth: 0.75)
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("frameTimelineTrack"))
                .onChanged { value in
                    studio.beginScrubbing()
                    let t = time(forX: value.location.x, width: width)
                    studio.seek(to: t)
                    draggingLabel = Timecode.format(t, includeTenths: true)
                }
                .onEnded { value in
                    let t = time(forX: value.location.x, width: width)
                    draggingLabel = nil
                    studio.endScrubbing(at: t)
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.t(.modeTrim, language: lang))
    }

    private func chapterRail(width: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            ForEach(Array(media.chapters.enumerated()), id: \.element.id) { idx, ch in
                let x0 = xPos(for: ch.startTime, width: width)
                let x1 = xPos(for: ch.endTime, width: width)
                let segW = max(3, x1 - x0 - 2)
                let isHovered = hoveredChapter?.id == ch.id

                Capsule(style: .continuous)
                    .fill(isHovered ? FramePalette.accent : Color.primary.opacity(idx.isMultiple(of: 2) ? 0.14 : 0.08))
                    .frame(width: segW, height: 5)
                    .offset(x: x0)
                    .onHover { over in
                        hoveredChapter = over ? ch : (hoveredChapter?.id == ch.id ? nil : hoveredChapter)
                    }
                    .onTapGesture {
                        studio.addChapterAsCut(ch)
                    }
                    .help(L10n.trimToChapter(title: ch.title, language: lang))
            }
        }
        .frame(width: width, height: 6)
    }

    private func trackBackground(width: CGFloat, height: CGFloat) -> some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color.primary.opacity(0.045)))

            let tickCount = max(16, Int(size.width / 12))
            for i in 1..<tickCount {
                let x = (CGFloat(i) / CGFloat(tickCount)) * size.width
                let isMajor = i.isMultiple(of: 5)
                let h: CGFloat = isMajor ? 14 : 7
                var path = Path()
                path.move(to: CGPoint(x: x, y: (size.height - h) / 2))
                path.addLine(to: CGPoint(x: x, y: (size.height + h) / 2))
                ctx.stroke(path, with: .color(Color.primary.opacity(isMajor ? 0.16 : 0.08)), lineWidth: 1)
            }

            for ch in media.chapters where ch.startTime > 0 {
                let cx = CGFloat(ch.startTime / duration) * size.width
                var path = Path()
                path.move(to: CGPoint(x: cx, y: 0))
                path.addLine(to: CGPoint(x: cx, y: size.height))
                ctx.stroke(path, with: .color(FramePalette.warnAmber.opacity(0.45)), lineWidth: 1)
            }
        }
        .frame(width: width, height: height)
    }

    private func xPos(for seconds: Double, width: CGFloat) -> CGFloat {
        guard duration > 0 else { return 0 }
        return CGFloat(min(1, max(0, seconds / duration))) * width
    }

    private func time(forX x: CGFloat, width: CGFloat) -> Double {
        guard width > 0 else { return 0 }
        return min(1, max(0, Double(x / width))) * duration
    }
}

private struct TrimHandleView: View {
    let isStart: Bool
    let active: Bool
    let helpText: String

    @ViewState private var isCursorPushed = false

    var body: some View {
        RoundedRectangle(cornerRadius: 4.5, style: .continuous)
            .fill(active ? FramePalette.accent : Color.primary.opacity(0.28))
            .frame(width: 13, height: 42)
            .overlay {
                Capsule()
                    .fill(Color.white.opacity(0.92))
                    .frame(width: 2.2, height: 14)
            }
            .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
            .help(helpText)
            .accessibilityLabel(helpText)
            .onHover { inside in
                if inside && !isCursorPushed {
                    NSCursor.resizeLeftRight.push()
                    isCursorPushed = true
                } else if !inside && isCursorPushed {
                    NSCursor.pop()
                    isCursorPushed = false
                }
            }
            .onDisappear {
                if isCursorPushed {
                    NSCursor.pop()
                    isCursorPushed = false
                }
            }
    }
}
