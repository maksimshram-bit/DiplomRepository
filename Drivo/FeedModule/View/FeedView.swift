import SwiftUI
import Kingfisher
import CoreData

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var searchText = ""
    @State private var showAllBrands = false
    @State private var isLoadingViewedAd = false
    @State private var loadedViewedAd: Ad? = nil
    @State private var showVINAlert = false
    @State private var showNotifications = false
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ViewedAd.viewedAt, ascending: false)],
        animation: .default)
    private var viewedAds: FetchedResults<ViewedAd>
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        HStack {
                            HStack(spacing: 6) {
                                Image("logoWordmark").resizable().scaledToFit().frame(height: 20)
                            }
                            Spacer()
                            Button(action: { showNotifications = true }) {
                                Image(systemName: "bell")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color("textPrimary"))
                                    .padding(10)
                                    .background(Color("bgSurface"))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal).padding(.top, 10)
                        
                        HStack(spacing: 8) {
                            Button {
                                viewModel.activeFlow = .search
                            } label: {
                                HStack {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(Color("textSecondary"))
                                    Text("Марка, модель, год...")
                                        .font(.onestMedium(16))
                                        .foregroundColor(Color("textTertiary"))
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color("bgSurface"))
                                .cornerRadius(14)
                            }
                            
                            Button(action: { viewModel.activeFlow = .filters }) {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                                    .padding(14)
                                    .background(Color("brandPrimary"))
                                    .cornerRadius(14)
                            }
                        }
                        .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                Button { openFilterWithCategory("Легковые") } label: { CategoryButton(title: "Легковые", count: "38 410", imageName: "categoryCars") }
                                Button { openFilterWithCategory("Мото") } label: { CategoryButton(title: "Мото", count: "2 870", imageName: "categoryMoto") }
                                Button { openFilterWithCategory("Грузовые") } label: { CategoryButton(title: "Грузовые", count: "4 120", imageName: "categoryTrucks") }
                                Button { openFilterWithCategory("Автобусы") } label: { CategoryButton(title: "Автобусы", count: "960", imageName: "categoryBuses") }
                                Button { openFilterWithCategory("Спецтехника") } label: { CategoryButton(title: "Спецтехника", count: "1 230", imageName: "categorySpecial") }
                                Button { openFilterWithCategory("Запчасти") } label: { CategoryButton(title: "Запчасти", count: "5 400", imageName: "categoryParts") }
                            }
                            .padding(.horizontal)
                        }
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Популярные марки")
                                    .font(.exo(18)).foregroundColor(Color("textPrimary"))
                                Spacer()
                                Button("Все марки") { viewModel.shouldOpenBrandPicker = true
                                    viewModel.activeFlow = .filters
                                }
                                    .font(.onestSemibold(14)).foregroundColor(Color("brandPrimary"))
                            }
                            .padding(.horizontal)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                                Button { openFilterWithBrand("BMW") } label: {
                                    BrandCard(initial: "B", name: "BMW", count: "2 140")
                                }
                                Button { openFilterWithBrand("Volkswagen") } label: {
                                    BrandCard(initial: "V", name: "Volkswagen", count: "3 410")
                                }
                                Button { openFilterWithBrand("Audi") } label: {
                                    BrandCard(initial: "A", name: "Audi", count: "1 870")
                                }
                                Button { openFilterWithBrand("Toyota") } label: {
                                    BrandCard(initial: "T", name: "Toyota", count: "1 960")
                                }
                                Button { openFilterWithBrand("Mercedes-Benz") } label: {
                                    BrandCard(initial: "M", name: "Mercedes", count: "1 640")
                                }
                                Button { openFilterWithBrand("Renault") } label: {
                                    BrandCard(initial: "R", name: "Renault", count: "2 210")
                                }
                                Button { openFilterWithBrand("Opel") } label: {
                                    BrandCard(initial: "O", name: "Opel", count: "1 530")
                                }
                                Button { openFilterWithBrand("Ford") } label: {
                                    BrandCard(initial: "F", name: "Ford", count: "1 480")
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        VStack(spacing: 16) {
                            ZStack(alignment: .leading) {
                                Color("brandPrimary").cornerRadius(20)
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Продайте авто за 5 минут")
                                            .font(.exo(20))
                                            .foregroundColor(.white)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        Text("Бесплатно · 2 млн просмотров в месяц")
                                            .font(.onestMedium(13))
                                            .foregroundColor(.white.opacity(0.85))
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        Button {
                                            withAnimation(.easeInOut(duration: 0.25)) {
                                                    NotificationCenter.default.post(name: NSNotification.Name("GoToPostAd"), object: nil)
                                                }
                                        } label: {
                                            Text("Подать объявление")
                                                .font(.onestBold(14))
                                                .foregroundColor(Color("brandPrimary"))
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(Color.white)
                                                .cornerRadius(10)
                                        }
                                        .padding(.top, 8)
                                    }
                                    Spacer()
                                    Image("promoSell")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 120)
                                }
                                .padding(20)
                            }
                            .padding(.horizontal, 16)
                            
                            ZStack(alignment: .leading) {
                                Color("brandPrimary").cornerRadius(20)
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Проверьте авто по VIN")
                                            .font(.exo(20))
                                            .foregroundColor(.white)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        Text("Узнайте о прошлом вашего будущего авто")
                                            .font(.onestMedium(13))
                                            .foregroundColor(.white.opacity(0.85))
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        Button {
                                            showVINAlert = true
                                        } label: {
                                            Text("Проверить по VIN")
                                                .font(.onestBold(14))
                                                .foregroundColor(Color("brandPrimary"))
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(Color.white)
                                                .cornerRadius(10)
                                        }
                                        .padding(.top, 8)
                                    }
                                    Spacer()
                                    Image("promoCheck")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100)
                                }
                                .padding(20)
                            }
                            .padding(.horizontal, 16)
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Новые объявления")
                                .font(.exo(20)).foregroundColor(Color("textPrimary"))
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 16) {
                                    ForEach(viewModel.ads) { ad in
                                        NavigationLink(destination: AdDetailView(ad: ad, onDismiss: {})) {
                                            AdCardView(ad: ad, isFavorite: viewModel.isFavorite(ad: ad)) {
                                                viewModel.toggleFavorite(ad: ad)
                                            }
                                                .frame(width: 260)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .onAppear {
                                            if ad.id == viewModel.ads.last?.id {
                                                viewModel.loadNextPage()
                                            }
                                        }
                                    }
                                    
                                    if viewModel.isLoading {
                                        ProgressView().padding()
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        if !viewedAds.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Вы смотрели")
                                    .font(.exo(20)).foregroundColor(Color("textPrimary"))
                                    .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 12) {
                                        ForEach(viewedAds.prefix(10), id: \.objectID) { viewed in
                                            NavigationLink {
                                                if let id = viewed.id {
                                                    ViewedAdLoaderView(adId: id)
                                                }
                                            } label: {
                                                HStack(spacing: 12) {
                                                    if let imageUrl = viewed.imageURL, let url = URL(string: imageUrl) {
                                                        KFImage(url)
                                                            .placeholder { Color("bgInput") }
                                                            .resizable()
                                                            .scaledToFill()
                                                            .frame(width: 80, height: 80)
                                                            .cornerRadius(10)
                                                            .clipped()
                                                    }
                                                    
                                                    VStack(alignment: .leading, spacing: 4) {
                                                        Text(viewed.title ?? "Без названия")
                                                            .font(.onestSemibold(14))
                                                            .foregroundColor(Color("textPrimary"))
                                                            .lineLimit(2)
                                                        
                                                        Text("\(Int(viewed.price)) $")
                                                            .font(.onestBold(14))
                                                            .foregroundColor(Color("brandPrimary"))
                                                    }
                                                    Spacer()
                                                }
                                                .padding(10)
                                                .frame(width: 240)
                                                .background(Color("bgSurface"))
                                                .cornerRadius(14)
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.bottom, 20)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .refreshable {
                viewModel.refresh()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(isPresented: Binding(
                get: { viewModel.activeFlow != nil },
                set: { if !$0 { viewModel.activeFlow = nil } }
            )) {
                if viewModel.activeFlow == .filters {
                    FilterSheetView(viewModel: viewModel)
                } else if viewModel.activeFlow == .search {
                    SearchResultsView(viewModel: viewModel)
                }
            }
            .onAppear {
                viewModel.refresh()
            }
        }.alert("Функция пока недоступна", isPresented: $showVINAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Проверка по VIN появится в ближайшем обновлении.")
        }
    }
    
    private func openFilterWithCategory(_ category: String) {
        viewModel.filterCategory = category
        viewModel.search()
        withAnimation { viewModel.activeFlow = .filters }
    }
    
    private func openFilterWithBrand(_ brand: String) {
        viewModel.filterBrand = brand
        viewModel.search()
        withAnimation { viewModel.activeFlow = .filters }
    }
}

struct CategoryButton: View {
    let title: String
    let count: String
    let imageName: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(imageName).resizable().scaledToFit().frame(width: 48, height: 48)
                .padding(8).background(Color("bgSurface")).cornerRadius(16)
            
            VStack(spacing: 2) {
                Text(title).font(.onestSemibold(12)).foregroundColor(Color("textPrimary"))
                Text(count).font(.onestMedium(11)).foregroundColor(Color("textSecondary"))
            }
        }
    }
}
    
struct BrandCard: View {
    let initial: String
    let name: String
    let count: String
    
    var body: some View {
        VStack(spacing: 6) {
            Circle().fill(Color("bgSurface")).frame(width: 40, height: 40)
                .overlay(Text(initial).font(.onestBold(18)).foregroundColor(Color("textPrimary")))
            
            Text(name).font(.onestSemibold(12)).foregroundColor(Color("textPrimary")).lineLimit(1).minimumScaleFactor(0.8)
            Text(count).font(.onestMedium(10)).foregroundColor(Color("textSecondary"))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12).background(Color("bgSurface")).cornerRadius(16)
    }
}
