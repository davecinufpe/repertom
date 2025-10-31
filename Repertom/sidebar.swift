//
//  sidebar.swift
//  Repertom
//
//  Created by Deivson Pereira da Silva on 31/10/25.
//

import SwiftUI

struct SidebarView: View {
    @Binding var selectedRepertory: String?
    @Binding var isShowingSidebar: Bool
    @Binding var repertories: [String]
    var saveAction: () -> Void  // para salvar quando mudar
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Cabeçalho
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "music.note.list")
                        .font(.title2)
                    Text("Repertom")
                        .font(.headline)
                }
                .padding(.top, 40)
                Button(action: {
                    // Criar novo repertório com nome genérico
                    let newName = "Novo Repertório \(repertories.count + 1)"
                    repertories.append(newName)
                    saveAction()
                }) {
                    Label("Novo repertório", systemImage: "plus")
                        .font(.subheadline)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
            Divider()
            // Lista de repertórios
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(repertories, id: \.self) { rep in
                        Button {
                            selectedRepertory = rep
                            withAnimation { isShowingSidebar = false }
                        } label: {
                            HStack {
                                Text(rep)
                                    .font(.subheadline)
                                    .foregroundColor(selectedRepertory == rep ? .white : .primary)
                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal)
                            .background(selectedRepertory == rep ? Color.accentColor : Color.clear)
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
            }
            Spacer()
        }
        .frame(maxWidth: 300)
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea()
    }
}
// MARK: - ContentView
struct ContentView: View {
    @State private var selectedRepertory: String?
    @State private var isShowingSidebar = false
    @State private var repertories: [String] = []
    // Persistência
    @AppStorage("repertoriesData") private var repertoriesData: Data = Data()
    init() {
        // Carregar repertórios salvos ao iniciar
        if let decoded = try? JSONDecoder().decode([String].self, from: repertoriesData) {
            _repertories = State(initialValue: decoded)
        }
    }
    // Salvar quando algo muda
    private func saveRepertories() {
        if let encoded = try? JSONEncoder().encode(repertories) {
            repertoriesData = encoded
        }
    }
    var body: some View {
        NavigationStack {
            ZStack {
                // Conteúdo principal
                VStack {
                    if let repertory = selectedRepertory {
                        Text(":nota_musical: \(repertory)")
                            .font(.largeTitle)
                            .padding()
                    } else {
                        Text("Nenhum repertório selecionado")
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                // Sidebar deslizante
                if isShowingSidebar {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation { isShowingSidebar = false }
                        }
                    HStack(spacing: 0) {
                        SidebarView(
                            selectedRepertory: $selectedRepertory,
                            isShowingSidebar: $isShowingSidebar,
                            repertories: $repertories,
                            saveAction: saveRepertories
                        )
                        Spacer()
                    }
                    .transition(.move(edge: .leading))
                }
            }
            .navigationTitle("Repertom")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation { isShowingSidebar.toggle() }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
            }
        }
    }
}


#Preview {
    SidebarView(
        selectedRepertory: .constant("Show Voz e Piano"),
        isShowingSidebar: .constant(true),
        repertories: .constant(["Show Voz e Piano", "Treino Vocal", "Coral da Igreja"]),
        saveAction: {}
    )
}
