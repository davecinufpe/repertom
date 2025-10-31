//
//  ContentView.swift
//  Repertom
//
//  Created by Deivson Pereira da Silva on 29/10/25.
//

import SwiftUI

struct RepertomView: View {
    @State private var novaMusica: String = ""
    @State private var repertorio: [String] = []
    
    var audioProcessor = AudioProcessor()
    
    var body: some View {
        VStack {
            // Lista com exclusão e reordenação
            List {
                ForEach(repertorio, id: \.self) { musica in
                    HStack {
                        Text(musica)
                            .font(.headline)
                        Spacer()
                        HStack(spacing: 10) {
                            Button("Sheet") {
                                // abrir letra
                            }
                            Button("Tom") {
                                // escolher tom
                            }
                            Button {
                                // gravar/processar áudio
                                // audioProcessor.processAndSaveAudio(...)
                            } label: {
                                Image(systemName: "mic.fill")
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete(perform: deleteItem)
                .onMove(perform: moveItem)
            }
            .listStyle(.insetGrouped)
            .toolbar {
                EditButton() // botão automático para ativar modo de edição (reordenar/deletar)
            }
            
            Divider()
            
            HStack {
                TextField("Digite o nome da música...", text: $novaMusica)
                    .textFieldStyle(.roundedBorder)
                Button("Adicionar") {
                    guard !novaMusica.isEmpty else { return }
                    repertorio.append(novaMusica)
                    novaMusica = ""
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }
    
    // MARK: - Funções auxiliares
    
    func deleteItem(at offsets: IndexSet) {
        repertorio.remove(atOffsets: offsets)
    }
    
    func moveItem(from source: IndexSet, to destination: Int) {
        repertorio.move(fromOffsets: source, toOffset: destination)
    }
}

#Preview {
    RepertomView()
}
