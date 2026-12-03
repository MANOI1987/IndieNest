//
//  ExploreView.swift
//  IndieNest
//
//  หน้า Explore: ค้นหาชื่อเกม + กรองตามประเภท + เรียงลำดับ
//  ทุกครั้งที่พิมพ์/เปลี่ยนตัวกรอง จะเรียก DatabaseManager.searchGames ใหม่
//

import SwiftUI

struct ExploreView: View {

    // ตัวเลือกการเรียง (ต้องตรงกับค่าที่ searchGames รับ: "Latest" / "Highest Rated")
    private let sortOptions = ["Latest", "Highest Rated"]

    @State private var searchText = ""
    @State private var selectedGenre: String? = nil     // nil = ทุกประเภท (All)
    @State private var sort = "Latest"
    @State private var games: [GameSummary] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                genreChips
                sortPicker
                resultList
            }
            .padding()
        }
        .background(AppTheme.surface)
        .navigationTitle("Explore")
        .searchable(text: $searchText, prompt: "ค้นหาชื่อเกม")
        // ค่าใดค่าหนึ่งเปลี่ยน → ค้นหาใหม่
        .onChange(of: searchText) { search() }
        .onChange(of: selectedGenre) { search() }
        .onChange(of: sort) { search() }
        .onAppear(perform: search)
    }

    // MARK: - ปุ่มเลือกประเภท (All + ทุก genre)

    private var genreChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", isSelected: selectedGenre == nil) { selectedGenre = nil }
                ForEach(GameGenre.allCases.map(\.rawValue), id: \.self) { genre in
                    chip(title: genre, isSelected: selectedGenre == genre) { selectedGenre = genre }
                }
            }
        }
    }

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(isSelected ? AppTheme.primary : AppTheme.cardBackground)
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
    }

    // MARK: - ตัวเลือกการเรียง

    private var sortPicker: some View {
        Picker("เรียงตาม", selection: $sort) {
            ForEach(sortOptions, id: \.self) { Text($0) }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - ผลลัพธ์

    @ViewBuilder
    private var resultList: some View {
        if games.isEmpty {
            if searchText.isEmpty {
                // ไม่ได้พิมพ์ค้นหา แต่ประเภทนี้ยังไม่มีเกม
                ContentUnavailableView("ยังไม่มีเกมประเภทนี้", systemImage: "gamecontroller")
            } else {
                ContentUnavailableView.search(text: searchText)
            }
        } else {
            Text("พบ \(games.count) เกม")
                .font(.caption)
                .foregroundStyle(.secondary)
            LazyVStack(spacing: 12) {
                ForEach(games) { game in
                    NavigationLink {
                        GameDetailView(gameId: game.id)
                    } label: {
                        GameCardView(game: game)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // ส่งคำค้น + ประเภท + การเรียง ไปให้ DatabaseManager สร้าง SQL (WHERE / ORDER BY) ให้
    private func search() {
        games = (try? DatabaseManager.shared.searchGames(text: searchText,
                                                         genre: selectedGenre,
                                                         sort: sort)) ?? []
    }
}

#Preview {
    NavigationStack { ExploreView() }
        .environment(previewAuth("player1"))
}
