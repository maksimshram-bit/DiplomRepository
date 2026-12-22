

import SwiftUI

struct SearchResultsView: View {
    @ObservedObject var viewModel: FeedViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showSortSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Button {
                            viewModel.resetAllFilters()
                            withAnimation {
                                viewModel.activeFlow = nil
                            }
                        } label: {
                                Image(systemName: "chevron.left").foregroundColor(Color("textPrimary"))
                            }
                        
                        HStack {
                            Image(systemName: "emptySearch").foregroundColor(Color("textSecondary"))
                            TextField("Марка, модель...", text: $viewModel.searchText)
                                .font(.onestMedium(16))
                                .onSubmit { viewModel.search() }
                            
                            if !viewModel.searchText.isEmpty {
                                Button { viewModel.searchText = "" } label: {
                                    Image(systemName: "xmark.circle.fill").foregroundColor(Color("textTertiary"))
                                }
                            }
                        }
                        .padding(10)
                        .background(Color("bgInput"))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            
                            Button {
                                withAnimation { viewModel.activeFlow = .filters }
                            } label: {
                                HStack {
                                    Image(systemName: "slider.horizontal.3")
                                    Text("Фильтры")
                                    if viewModel.activeFiltersCount > 0 {
                                        Text("\(viewModel.activeFiltersCount)")
                                            .font(.onestBold(10))
                                            .foregroundColor(.white)
                                            .frame(width: 16, height: 16)
                                            .background(Color("brandPrimary"))
                                            .clipShape(Circle())
                                    }
                                }
                                .font(.onestSemibold(14))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color("brandPrimarySoft"))
                                .foregroundColor(Color("brandPrimary"))
                                .cornerRadius(20)
                            }
                            
                            
                            if let cat = viewModel.filterCategory, !cat.isEmpty {
                                FilterChip(title: cat) { viewModel.filterCategory = nil; viewModel.search() }
                            }
                            
                            if let brand = viewModel.filterBrand, !brand.isEmpty {
                                FilterChip(title: brand) { viewModel.filterBrand = nil; viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterModels), id: \.self) { model in
                                FilterChip(title: model) { viewModel.filterModels.remove(model); viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterBodyTypes), id: \.self) { body in
                                FilterChip(title: body) { viewModel.filterBodyTypes.remove(body); viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterTransmissions), id: \.self) { trans in
                                FilterChip(title: trans) { viewModel.filterTransmissions.remove(trans); viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterEngineTypes), id: \.self) { engine in
                                FilterChip(title: engine) { viewModel.filterEngineTypes.remove(engine); viewModel.search() }
                            }
                            
                            if let minE = viewModel.filterMinEngine, minE > 0 {
                                FilterChip(title: "от \(minE, default: "%.1f") л") { viewModel.filterMinEngine = nil; viewModel.search() }
                            }
                            if let maxE = viewModel.filterMaxEngine, maxE > 0 {
                                FilterChip(title: "до \(maxE, default: "%.1f") л") { viewModel.filterMaxEngine = nil; viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterDrives), id: \.self) { drive in
                                FilterChip(title: drive) { viewModel.filterDrives.remove(drive); viewModel.search() }
                            }
                            
                            ForEach(Array(viewModel.filterColors), id: \.self) { color in
                                FilterChip(title: color) { viewModel.filterColors.remove(color); viewModel.search() }
                            }
                            
                            if let minP = viewModel.filterMinPrice, minP > 0 {
                                FilterChip(title: "от \(minP) $") { viewModel.filterMinPrice = nil; viewModel.search() }
                            }
                            if let maxP = viewModel.filterMaxPrice, maxP > 0 {
                                FilterChip(title: "до \(maxP) $") { viewModel.filterMaxPrice = nil; viewModel.search() }
                            }
                            
                            if let city = viewModel.filterCity, !city.isEmpty {
                                FilterChip(title: city) { viewModel.filterCity = nil; viewModel.search() }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                
                    HStack {
                        Text("Найдено \(viewModel.ads.count) объявлений")
                            .font(.onestSemibold(14))
                            .foregroundColor(Color("textPrimary"))
                        
                        Spacer()
                        
                        Button { showSortSheet = true } label: {
                            HStack {
                                Image(systemName: "arrow.up.arrow.down")
                                Text(viewModel.currentSort.rawValue)
                            }
                            .font(.onestMedium(14))
                            .foregroundColor(Color("brandPrimary"))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                    
                    ScrollView {
                        if viewModel.isLoading && viewModel.ads.isEmpty {
                            VStack(spacing: 16) {
                                ForEach(0..<3, id: \.self) { _ in SkeletonCard() }
                            }
                            .padding()
                        } else if viewModel.ads.isEmpty {
                            EmptyStateView(
                                onReset: {
                                    viewModel.searchText = ""
                                    viewModel.filterCategory = nil
                                    viewModel.filterBrand = nil
                                    viewModel.filterMinPrice = nil
                                    viewModel.filterMaxPrice = nil
                                    viewModel.filterBodyTypes = []
                                    viewModel.filterTransmissions = []
                                    viewModel.filterDrives = []
                                    viewModel.filterColors = []
                                    viewModel.filterCity = nil
                                    viewModel.filterModels = []
                                    viewModel.selectedCondition = "Все"
                                    
                                    withAnimation {
                                        viewModel.activeFlow = .filters
                                    }
                                },
                                onSaveSearch: {
                                    viewModel.saveCurrentSearch()
                                }
                            )
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.ads) { ad in
                                    NavigationLink(destination: AdDetailView(ad: ad, onDismiss: {})) {
                                        AdCardView(ad: ad)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .onAppear {
                                        if ad.id == viewModel.ads.last?.id {
                                            viewModel.loadNextPage()
                                        }
                                    }
                                }
                            }
                            .padding()
                            .padding(.bottom, 80)
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if !viewModel.searchText.isEmpty {
                            Button {
                                viewModel.saveCurrentSearch()
                            } label: {
                                HStack {
                                    Image(systemName: "bell")
                                    Text("Сохранить поиск")
                                }
                                .font(.onestBold(16))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 14)
                                .background(Color("textPrimary"))
                                .cornerRadius(24)
                                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                            }
                            .padding(.bottom, 16)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(.easeInOut, value: viewModel.searchText.isEmpty)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSortSheet) {
                SortSheetView(selectedSort: $viewModel.currentSort) {
                    viewModel.search()
                }
                .presentationDetents([.height(350)])
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let onDelete: () -> Void
    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(.onestMedium(14))
            Button(action: onDelete) {
                Image(systemName: "xmark").font(.system(size: 10, weight: .bold))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color("bgSurface"))
        .cornerRadius(20)
        .foregroundColor(Color("textPrimary"))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color("separator"), lineWidth: 1))
    }
}

