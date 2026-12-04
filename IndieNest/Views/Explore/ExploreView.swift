//
//  ExploreView.swift
//  IndieNest
//
//  หน้า Explore: สลับค้นหาได้ทั้ง Games และ Developers
//  - โหมด Games: ค้นหาชื่อเกม + กรองตามประเภท + เรียงลำดับ
//  - โหมด Developers (Explore Dev): ค้นหาชื่อ Dev + แสดงการ์ด Dev และกดเข้าไปดูเกมทั้งหมดของ Dev ได้
//  ทุกครั้งที่พิมพ์/เปลี่ยนโหมด/เปลี่ยนตัวกรอง จะเรียก DatabaseManager ให้ค้นหาใหม่
//

import SwiftUI

struct ExploreView: View {

    // โหมดการค้นหาในหน้า Explore (สลับระหว่างค้นหาเกม กับ ค้นหา Dev)
    private enum ExploreTab: String, CaseIterable {
        case games = "Games"
        case developers = "Developers"
    }

    // ตัวเลือกการเรียง (ต้องตรงกับค่าที่ searchGames รับ: "Latest" / "Highest Rated")
    private let sortOptions = ["Latest", "Highest Rated"]

    @State private var selectedTab: ExploreTab = .games
    @State private var searchText = ""
    @State private var selectedGenre: String? = nil     // nil = ทุกประเภท (All)
    @State private var sort = "Latest"
    @State private var games: [GameSummary] = []
    @State private var developers: [DeveloperSummary] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                modePicker

                // แสดงเนื้อหาตามโหมดที่เลือก (Games หรือ Developers)
                if selectedTab == .games {
                    genreChips
                    sortPicker
                    gameResultList
                } else {
                    developerResultList
                }
            }
            .padding()
        }
        .background(AppTheme.surface)
        .navigationTitle("Explore")
        .searchable(text: $searchText,
                    prompt: selectedTab == .games ? "ค้นหาชื่อเกม" : "ค้นหาชื่อ Dev")
        // ค่าใดค่าหนึ่งเปลี่ยน → ค้นหาใหม่
        .onChange(of: selectedTab) { search() }
        .onChange(of: searchText) { search() }
        .onChange(of: selectedGenre) { search() }
        .onChange(of: sort) { search() }
        .onAppear(perform: search)
    }

    // MARK: - ปุ่มสลับโหมดค้นหา (Games / Developers)

    private var modePicker: some View {
        Picker("โหมดค้นหา", selection: $selectedTab) {
            ForEach(ExploreTab.allCases, id: \.self) { tab in
                Text(tab.rawValue)
            }
        }
        .pickerStyle(.segmented)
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

    // MARK: - ผลลัพธ์เกม

    @ViewBuilder
    private var gameResultList: some View {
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

    // MARK: - ผลลัพธ์ Developer (Explore Dev)

    @ViewBuilder
    private var developerResultList: some View {
        if developers.isEmpty {
            if searchText.isEmpty {
                ContentUnavailableView("ยังไม่มี Developer", systemImage: "person.2")
            } else {
                ContentUnavailableView.search(text: searchText)
            }
        } else {
            Text("พบ \(developers.count) Dev")
                .font(.caption)
                .foregroundStyle(.secondary)
            LazyVStack(spacing: 12) {
                ForEach(developers) { dev in
                    // กดการ์ด Dev → เปิดหน้ารวมผลงานเกมของ Dev คนนี้
                    NavigationLink {
                        DeveloperDetailView(developer: dev)
                    } label: {
                        DeveloperCardView(developer: dev)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // เรียก DatabaseManager ตามโหมดที่เลือกอยู่ (Games หรือ Developers)
    private func search() {
        if selectedTab == .games {
            games = (try? DatabaseManager.shared.searchGames(text: searchText,
                                                             genre: selectedGenre,
                                                             sort: sort)) ?? []
        } else {
            developers = (try? DatabaseManager.shared.searchDevelopers(text: searchText)) ?? []
        }
    }
}

#Preview {
    NavigationStack { ExploreView() }
        .environment(previewAuth("player1"))
}
