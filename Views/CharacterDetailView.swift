import SwiftUI

struct CharacterDetailView: View {

    let characterName: String
    @StateObject private var viewModel: CharacterDetailViewModel
    @State private var showFullImage = false

    @State private var zoomScale: CGFloat = 1
    @State private var lastZoomScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero   

    init(characterName: String, repository: CharacterRepositoryProtocol) {
        self.characterName = characterName
        _viewModel = StateObject(wrappedValue: CharacterDetailViewModel(
            characterName: characterName,
            repository: repository
        ))
    }

    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadDetail()
            }
            .sheet(isPresented: $showFullImage) {
                if let detail = viewModel.detail {
                    fullImageSheet(detail: detail)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            loadingView
        } else if let error = viewModel.errorMessage {
            errorView(message: error)
        } else if let detail = viewModel.detail {
            detailView(detail: detail)
        } else {
            loadingView
        }
    }

    private func detailView(detail: CharacterDetail) -> some View {
        ScrollView {
            VStack(spacing: 0) {

                Button {
                    showFullImage = true
                } label: {
                    AsyncImage(url: detail.imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure, .empty:
                            placeholderHero
                        @unknown default:
                            placeholderHero
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 460)
                    .clipped()
                    .overlay(alignment: .bottom) {
                        ZStack(alignment: .bottom) {
                            LinearGradient(
                                colors: [.clear, .clear, .black.opacity(0.75)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            VStack(alignment: .leading, spacing: 6) {
                                if let house = detail.house, !house.isEmpty {
                                    Text(house.uppercased())
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white.opacity(0.7))
                                        .kerning(2)
                                }
                                Text(detail.name)
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        }
                    }
                }
                .buttonStyle(.plain)

                VStack(spacing: 12) {
                    infoCard {
                        infoRow(label: "Status",
                                value: detail.status.label,
                                systemImage: detail.status.systemImage,
                                imageColor: detail.status.color)
                        Divider()
                        infoRow(label: "Species", value: detail.species)
                        Divider()
                        infoRow(label: "Gender", value: detail.gender.label)
                    }

                    let optionals = optionalRows(detail: detail)
                    if !optionals.isEmpty {
                        infoCard {
                            ForEach(Array(optionals.enumerated()), id: \.offset) { index, row in
                                if index > 0 { Divider() }
                                infoRow(label: row.label, value: row.value)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private func fullImageSheet(detail: CharacterDetail) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let url = detail.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(zoomScale)
                            .offset(offset)
                            .gesture(
                                MagnificationGesture()
                                    .onChanged { value in zoomScale = lastZoomScale * value }
                                    .onEnded { _ in lastZoomScale = zoomScale }
                            )
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        offset = CGSize(
                                            width: lastOffset.width + value.translation.width,
                                            height: lastOffset.height + value.translation.height
                                        )
                                    }
                                    .onEnded { _ in lastOffset = offset }
                            )
                            .onTapGesture(count: 2) {
                                if zoomScale > 1 {
                                    zoomScale = 1; lastZoomScale = 1
                                    offset = .zero; lastOffset = .zero
                                } else {
                                    zoomScale = 2; lastZoomScale = 2
                                }
                            }
                    default:
                        placeholderHero
                    }
                }
            } else {
                placeholderHero
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                showFullImage = false
                zoomScale = 1; lastZoomScale = 1
                offset = .zero; lastOffset = .zero
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
                    .padding(20)
            }
        }
    }

    private struct InfoRow {
        let label: String
        let value: String
    }

    private func optionalRows(detail: CharacterDetail) -> [InfoRow] {
        var rows: [InfoRow] = []
        if let house    = detail.house,       !house.isEmpty    { rows.append(.init(label: "House",    value: house)) }
        if let dob      = detail.dateOfBirth, !dob.isEmpty      { rows.append(.init(label: "Born",     value: dob)) }
        if let patronus = detail.patronus,    !patronus.isEmpty { rows.append(.init(label: "Patronus", value: patronus)) }
        if let actor    = detail.actor,       !actor.isEmpty    { rows.append(.init(label: "Actor",    value: actor)) }
        if let ancestry = detail.ancestry,    !ancestry.isEmpty { rows.append(.init(label: "Ancestry", value: ancestry)) }
        if let wand     = detail.wand, wand.isKnown             { rows.append(.init(label: "Wand",     value: wand.description)) }
        return rows
    }

    private func infoCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 12) { content() }
            .padding(16)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func infoRow(
        label: String,
        value: String,
        systemImage: String? = nil,
        imageColor: Color = .primary
    ) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(imageColor)
                        .font(.subheadline)
                }
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    private var placeholderHero: some View {
        ZStack {
            Color(.systemGray5)
            Image(systemName: "person.fill")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView().scaleEffect(1.5)
            Text("Loading...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundStyle(.orange)
            Text("Something went wrong").font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button {
                Task { await viewModel.retry() }
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        CharacterDetailView(
            characterName: "Harry Potter",
            repository: CharacterRepository()
        )
    }
}
