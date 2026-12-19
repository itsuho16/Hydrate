//
//  WorkListView.swift
//  Hydrate
//
//  Created by Mark Chan on 2025/5/3.
//

import SwiftUI

struct WorkListView: View {
    var works: [Work]
    private var style: WorkListViewStyle = .horizontalScroll
    private var onLastItemAppear: (() -> Void)?
    @Namespace private var navigationNamespace
    @Environment(SceneDelegate.self) private var sceneDelegate
    @State private var gridWidth: CGFloat = 0
    
    init(works: [Work]) {
        self.works = works
    }
    
    var body: some View {
        switch style {
        case .horizontalScroll:
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    cards(size: 150, placeholderCount: 6)
                }
                .scrollTargetLayout()
                .scrollTransition { content, _ in
                    content.offset(x: 14)
                }
                .padding(.trailing, 28)
            }
            .scrollIndicators(.never)
            .scrollTargetBehavior(.viewAligned)
            .padding(.horizontal, -16)
        case .grid:
            // iPhone Duo: the window resizes between the outer and inner
            // displays, so derive the column count from the live width
            // instead of assuming a phone-width two-column grid.
            let columns = min(5, max(2, Int(gridWidth / 210)))
            let cardSize = gridWidth > 0
                ? max(0, (gridWidth - CGFloat(columns - 1) * 6) / CGFloat(columns))
                : 150
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: columns),
                spacing: 6
            ) {
                cards(size: cardSize, placeholderCount: 10)
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                gridWidth = width
            }
        case .plain:
            ForEach(works) { work in
                NavigationLink { WorkDetailView(id: work.id) } label: {
                    HStack {
                        RemoteImage(url: URL(string: work.mainCoverUrl))
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipped()
                            .cornerRadius(6)
                        VStack(alignment: .leading) {
                            Text(work.title)
                                .font(.system(size: 13))
                                .lineLimit(1)
                                .foregroundStyle(Color.primary)
                            Text(work.artistNames)
                                .font(.system(size: 12))
                                .lineLimit(1)
                                .foregroundStyle(.gray)
                            Text(work.tags.map(\.name).joined(separator: "·"))
                                .font(.system(size: 12))
                                .lineLimit(1)
                                .foregroundStyle(.gray)
                        }
                    }
                }
                .contextMenu {
                    work.contextActions
                } preview: {
                    work.previewView
                }
                .onAppear {
                    if work.id == works.last?.id {
                        onLastItemAppear?()
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func cards(size: CGFloat, placeholderCount: Int) -> some View {
        if works.isEmpty {
            ForEach(0..<placeholderCount, id: \.self) { _ in
                card(for: nil, size: size)
                    .redacted(reason: .placeholder)
            }
        } else {
            ForEach(works) { work in
                NavigationLink {
                    WorkDetailView(id: work.id)
                        .navigationTransition(.zoom(sourceID: work.id, in: navigationNamespace))
                } label: {
                    card(for: work, size: size)
                }
                .contextMenu {
                    work.contextActions
                } preview: {
                    work.previewView
                }
                .onAppear {
                    if work.id == works.last?.id {
                        onLastItemAppear?()
                    }
                }
            }
        }
    }
    
    private func card(for work: Work?, size: CGFloat) -> some View {
        VStack(alignment: .leading) {
            let cover = RemoteImage(url: work.flatMap { URL(string: $0.mainCoverUrl) })
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(.rect(cornerRadius: 7))
                .overlay {
                    if style == .grid {
                        RoundedRectangle(cornerRadius: 7).strokeBorder(Color.gray.opacity(0.6))
                    }
                }
            if let work {
                cover.matchedTransitionSource(id: work.id, in: navigationNamespace)
            } else {
                cover
            }
            Text(work?.title ?? "Title")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.primary)
            Text(work?.artistNames ?? "Placeholder")
                .font(.system(size: 12))
                .foregroundStyle(.gray)
        }
        .lineLimit(1)
        .frame(width: style == .horizontalScroll ? size : nil, alignment: .leading)
        .padding(.horizontal, style == .horizontalScroll ? 5 : 0)
    }
    
    enum WorkListViewStyle {
        case horizontalScroll
        case grid
        case plain
    }
}
extension WorkListView {
    func workListStyle(_ style: WorkListViewStyle) -> Self {
        var mutableCopy = self
        mutableCopy.style = style
        return mutableCopy
    }
    func onLastItemAppear(perform action: (() -> Void)?) -> Self {
        var mutableCopy = self
        mutableCopy.onLastItemAppear = action
        return mutableCopy
    }
}
