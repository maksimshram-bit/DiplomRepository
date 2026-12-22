import SwiftUI

struct CityPickerView: View {
    @Binding var selectedCity: String?
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    let cities = ["Минск", "Гомель", "Брест", "Гродно", "Витебск", "Могилев", "Бобруйск", "Барановичи", "Борисов", "Пинск", "Орша", "Мозырь", "Солигорск", "Новополоцк", "Молодечно", "Полоцк", "Жлобин", "Светлогорск", "Речица", "Жодино"]
    
    var filteredCities: [String] {
        searchText.isEmpty ? cities : cities.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(Color("textSecondary"))
                            TextField("Поиск города", text: $searchText)
                                .font(.onestMedium(16))
                        }
                        .padding().background(Color("bgInput")).cornerRadius(14).padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            ForEach(filteredCities, id: \.self) { city in
                                Button {
                                    selectedCity = city
                                    dismiss()
                                } label: {
                                    HStack {
                                        Text(city).font(.onestSemibold(16)).foregroundColor(Color("textPrimary"))
                                        Spacer()
                                        if selectedCity == city {
                                            Image(systemName: "checkmark").foregroundColor(Color("brandPrimary"))
                                        }
                                    }
                                    .padding().background(Color("bgSurface"))
                                }
                                Divider().padding(.leading, 16)
                            }
                        }
                        .cornerRadius(16).padding(.horizontal)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Город")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "chevron.left").foregroundColor(Color("textPrimary")) }
                }
            }
        }
    }
}
