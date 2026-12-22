import SwiftUI

struct ModelPickerView: View {
    let brand: String
    @Binding var selectedModels: Set<String>
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    let modelsByBrand: [String: [String]] = [
        "BMW": ["1 серия", "2 серия", "3 серия", "4 серия", "5 серия", "7 серия", "X1", "X3", "X5", "X6"],
        "Audi": ["A1", "A3", "A4", "A5", "A6", "A7", "A8", "Q3", "Q5", "Q7", "Q8"],
        "Toyota": ["Camry", "Corolla", "RAV4", "Land Cruiser", "Highlander", "Prius", "C-HR"],
        "Volkswagen": ["Polo", "Golf", "Passat", "Tiguan", "Touareg", "Arteon", "Teramont"],
        "Mercedes-Benz": ["A-класс", "C-класс", "E-класс", "S-класс", "GLA", "GLC", "GLE", "GLS"],
        "Renault": ["Logan", "Duster", "Sandero", "Arkana", "Kaptur", "Megane"]
    ]
    
    var allModels: [String] {
        modelsByBrand[brand] ?? []
    }
    
    var filteredModels: [String] {
        searchText.isEmpty ? allModels : allModels.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(Color("textSecondary"))
                            TextField("Поиск модели", text: $searchText)
                                .font(.onestMedium(16))
                        }
                        .padding()
                        .background(Color("bgInput"))
                        .cornerRadius(14)
                        .padding(.horizontal)
                        
                        if !allModels.isEmpty {
                            Button {
                                if selectedModels.count == allModels.count {
                                    selectedModels.removeAll()
                                } else {
                                    selectedModels = Set(allModels)
                                }
                            } label: {
                                HStack {
                                    Text("Все модели")
                                        .font(.onestSemibold(16))
                                        .foregroundColor(Color("textPrimary"))
                                    Spacer()
                                    Image(systemName: selectedModels.count == allModels.count ? "checkmark.square.fill" : "square")
                                        .font(.title3)
                                        .foregroundColor(selectedModels.count == allModels.count ? Color("brandPrimary") : Color("textTertiary"))
                                }
                                .padding()
                                .background(Color("bgSurface"))
                                .cornerRadius(16)
                            }
                            .padding(.horizontal)
                        }
                        
                        if filteredModels.isEmpty {
                            Text("Нет моделей для этой марки")
                                .font(.onestMedium(14))
                                .foregroundColor(Color("textSecondary"))
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 20)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(filteredModels, id: \.self) { model in
                                    Button {
                                        if selectedModels.contains(model) { selectedModels.remove(model) }
                                        else { selectedModels.insert(model) }
                                    } label: {
                                        HStack {
                                            Text(model)
                                                .font(.onestSemibold(16))
                                                .foregroundColor(Color("textPrimary"))
                                            Spacer()
                                            Image(systemName: selectedModels.contains(model) ? "checkmark.square.fill" : "square")
                                                .font(.title3)
                                                .foregroundColor(selectedModels.contains(model) ? Color("brandPrimary") : Color("textTertiary"))
                                        }
                                        .padding()
                                        .background(Color("bgSurface"))
                                    }
                                    Divider().padding(.leading, 16)
                                }
                            }
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        
                        Spacer().frame(height: 100)
                    }
                    .padding(.top)
                }
                
                VStack {
                    Button { dismiss() } label: {
                        Text("Выбрать \(selectedModels.count) модели")
                            .font(.onestBold(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("brandPrimary"))
                            .cornerRadius(14)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
                .background(Color("bgPrimary"))
            }
            .navigationTitle(brand)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundColor(Color("textPrimary"))
                    }
                }
            }
        }
    }
}
