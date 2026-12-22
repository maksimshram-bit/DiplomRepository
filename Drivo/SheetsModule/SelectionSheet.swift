import SwiftUI

struct SelectionSheet: View {
    let title: String
    let items: [String]
    @Binding var selected: String
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    var filteredItems: [String] {
        searchText.isEmpty ? items : items.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(Color("textSecondary"))
                            TextField("Поиск", text: $searchText)
                                .font(.onestMedium(16))
                        }
                        .padding()
                        .background(Color("bgInput"))
                        .cornerRadius(14)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        
                        VStack(spacing: 0) {
                            ForEach(filteredItems, id: \.self) { item in
                                Button {
                                    selected = item
                                    dismiss()
                                } label: {
                                    HStack {
                                        Text(item)
                                            .font(.onestSemibold(16))
                                            .foregroundColor(Color("textPrimary"))
                                        Spacer()
                                        if selected == item {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(Color("brandPrimary"))
                                        }
                                    }
                                    .padding()
                                    .background(Color("bgSurface"))
                                }
                                Divider().padding(.leading, 16)
                            }
                        }
                        .cornerRadius(16)
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(Color("brandPrimary"))
                }
            }
        }
    }
}
