import SwiftUI

struct BrandPickerView: View {
    @Binding var selectedBrand: String?
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    let allBrands = ["Audi", "BMW", "BYD", "Chery", "Chevrolet", "Citroen", "Fiat", "Ford", "Geely", "Haval", "Honda", "Hyundai", "Kia", "Lada", "Mazda", "Mercedes-Benz", "Mitsubishi", "Nissan", "Opel", "Peugeot", "Renault", "Skoda", "Subaru", "Suzuki", "Tesla", "Toyota", "Volkswagen", "Volvo"]
    
    var filteredBrands: [String] {
        searchText.isEmpty ? allBrands : allBrands.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var groupedBrands: [String: [String]] {
        Dictionary(grouping: filteredBrands) { String($0.prefix(1)) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(Color("textSecondary"))
                            TextField("Поиск марки", text: $searchText)
                                .font(.onestMedium(16))
                        }
                        .padding()
                        .background(Color("bgInput"))
                        .cornerRadius(14)
                        .padding(.horizontal)
                        
                        if searchText.isEmpty {
                            Text("ПОПУЛЯРНЫЕ")
                                .font(.onestBold(12))
                                .foregroundColor(Color("textTertiary"))
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(["BMW", "Volkswagen", "Audi", "Toyota", "Mercedes", "Renault"], id: \.self) { brand in
                                        Button {
                                            selectedBrand = brand
                                            dismiss()
                                        } label: {
                                            Text(brand)
                                                .font(.onestSemibold(14))
                                                .padding(.horizontal, 16).padding(.vertical, 10)
                                                .background(selectedBrand == brand ? Color("brandPrimary") : Color("bgSurface"))
                                                .foregroundColor(selectedBrand == brand ? .white : Color("textPrimary"))
                                                .cornerRadius(20)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(groupedBrands.keys.sorted(), id: \.self) { letter in
                                Text(letter)
                                    .font(.onestMedium(12))
                                    .foregroundColor(Color("textTertiary"))
                                    .padding(.horizontal)
                                    .padding(.top, 16)
                                    .padding(.bottom, 8)
                                
                                VStack(spacing: 0) {
                                    ForEach(groupedBrands[letter] ?? [], id: \.self) { brand in
                                        Button {
                                            selectedBrand = brand
                                            dismiss()
                                        } label: {
                                            HStack {
                                                Circle()
                                                    .fill(Color("bgInput"))
                                                    .frame(width: 32, height: 32)
                                                    .overlay(Text(String(brand.prefix(1))).font(.onestBold(14)).foregroundColor(Color("textPrimary")))
                                                
                                                Text(brand)
                                                    .font(.onestSemibold(16))
                                                    .foregroundColor(Color("textPrimary"))
                                                
                                                Spacer()
                                                
                                                if selectedBrand == brand {
                                                    Image(systemName: "checkmark").foregroundColor(Color("brandPrimary"))
                                                }
                                            }
                                            .padding()
                                            .background(Color("bgSurface"))
                                        }
                                        Divider().padding(.leading, 50)
                                    }
                                }
                                .cornerRadius(16)
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Марка")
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
