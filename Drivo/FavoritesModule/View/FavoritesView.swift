import SwiftUI

struct FavoritesView: View {
    @StateObject private var viewModel = FavoritesViewModel()
    @Binding var selectedTab: Int
    var initialSegment: Int = 0
    var onGoToSearch: (() -> Void)? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Избранное")
                            .font(.exo(28))
                            .foregroundColor(Color("textPrimary"))
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    
                    HStack(spacing: 0) {
                        segmentButton(title: "Объявления · \(viewModel.favoriteAds.count)", index: 0)
                        segmentButton(title: "Поиски · \(viewModel.savedSearches.count)", index: 1)
                    }
                    .padding(3)
                    .background(Color("bgInput"))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                    
                    if viewModel.selectedSegment == 0 {
                        if viewModel.favoriteAds.isEmpty {
                            emptyStateView
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 12) {
                                    HStack {
                                        Text("Цены обновлены сегодня")
                                            .font(.onestMedium(14))
                                            .foregroundColor(Color("textSecondary"))
                                            .padding(.leading, -16)
                                        Spacer()
                                        Button {
                                            viewModel.toggleSortByDate()
                                        } label: {
                                            HStack(spacing: 4) {
                                                Image(systemName: "arrow.up.arrow.down")
                                                Text("По дате")
                                            }
                                            .font(.onestSemibold(12))
                                            .foregroundColor(Color("brandPrimary"))
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 4)
                                    
                                    ForEach(viewModel.favoriteAds) { ad in
                                        NavigationLink {
                                            if let id = ad.id {
                                                ViewedAdLoaderView(adId: id)
                                            }
                                        } label: {
                                            favoriteCard(ad: ad)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.bottom, 20)
                            }
                        }
                    } else {
                        if viewModel.savedSearches.isEmpty {
                            emptySearchesState
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 12) {
                                    ForEach(viewModel.savedSearches) { search in
                                        savedSearchCard(search: search)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 10)
                            }
                        }
                    }
                    
                    Spacer(minLength: 0)
                }
                .onAppear {
                    viewModel.selectedSegment = initialSegment
                    viewModel.loadSearches()
                    viewModel.loadFavorites()
                }
            }
        }
    }
        
    private func segmentButton(title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedSegment = index
            }
        } label: {
            Text(title)
                .font(.onestSemibold(14))
                .foregroundColor(viewModel.selectedSegment == index ? Color("textPrimary") : Color("textSecondary"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(viewModel.selectedSegment == index ? Color("bgSurface") : Color.clear)
                .cornerRadius(10)
                .shadow(color: .black.opacity(viewModel.selectedSegment == index ? 0.04 : 0), radius: 2, x: 0, y: 1)
        }
    }
        
    private func favoriteCard(ad: Ad) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let imageUrl = ad.imageURLs?.first, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color("bgInput")
                }
                .frame(width: 96, height: 84)
                .cornerRadius(12)
                .clipped()
            } else {
                Color("bgInput").frame(width: 96, height: 84).cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    Text(ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")")
                        .font(.onestSemibold(15))
                        .foregroundColor(Color("textPrimary"))
                        .lineLimit(1)
                    Spacer()
                    Button { viewModel.removeFavorite(ad: ad) } label: {
                        Image(systemName: "heart.fill")
                            .foregroundColor(Color("paintRed"))
                            .font(.system(size: 16))
                    }
                }
                
                HStack(alignment: .center) {
                    Text("\(Int(ad.price)) $")
                        .font(.exo(18))
                        .foregroundColor(Color("textPrimary"))
                    
                    Spacer()
                    
                    if let diff = viewModel.priceDiff(for: ad.id ?? ""), diff < 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "arrow.down.right")
                            Text("\(Int(diff)) $")
                        }
                        .font(.onestBold(10))
                        .foregroundColor(Color("stateSuccess"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color("stateSuccess").opacity(0.1))
                        .cornerRadius(6)
                    }
                }
                
                Text("\(ad.engineVolume ?? 0.0, specifier: "%.1f") \(ad.engineType ?? "") · \(ad.transmission ?? "") · \(ad.mileageKm ?? 0) км")
                    .font(.onestMedium(11))
                    .foregroundColor(Color("textSecondary"))
                    .lineLimit(1)
            }
        }
        .padding(12)
        .background(Color("bgSurface"))
        .cornerRadius(18)
    }
        
    private func savedSearchCard(search: SavedSearchItem) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color("brandPrimary"))
                    .frame(width: 36, height: 36)
                    .background(Color("brandPrimary").opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(search.title)
                        .font(.onestBold(16))
                        .foregroundColor(Color("textPrimary"))
                        .lineLimit(1)
                    
                    Text(search.query)
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textSecondary"))
                        .lineLimit(2)
                }
                Spacer()
            }
            .padding(12)
            
            Divider().padding(.leading, 60)
            
            HStack {
                Image(systemName: "bell")
                    .foregroundColor(Color("textSecondary"))
                    .font(.system(size: 14))
                Text("Уведомлять о новых")
                    .font(.onestMedium(13))
                    .foregroundColor(Color("textPrimary"))
                Spacer()
                Toggle("", isOn: Binding(
                    get: { search.notify },
                    set: { _ in viewModel.toggleSearchNotification(search) }
                ))
                .tint(Color("brandPrimary"))
                .labelsHidden()
                .scaleEffect(0.85)
            }
            .padding(12)
        }
        .background(Color("bgSurface"))
        .cornerRadius(18)
        .contextMenu {
            Button(role: .destructive) {
                viewModel.removeSearch(search)
            } label: {
                Label("Удалить", systemImage: "trash")
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color("brandPrimary").opacity(0.08))
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color("bgSurface"))
                    .frame(width: 56, height: 56)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
                
                Image(systemName: "heart")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color("paintRed"))
            }
            .padding(.bottom, 8)
            
            Text("Пока ничего нет")
                .font(.exo(20))
                .foregroundColor(Color("textPrimary"))
            
            Text("Нажмите ♡ на объявлении — сохраним его и сообщим, если цена снизится")
                .font(.onestMedium(14))
                .foregroundColor(Color("textSecondary"))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 36)
            
            Button {
                if let onGoToSearch = onGoToSearch {
                            onGoToSearch()
                } else {
                    selectedTab = 0
                }
            } label: {
                Text("Перейти к поиску")
                    .font(.onestBold(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color("brandPrimary"))
                    .cornerRadius(14)
            }
            .padding(.horizontal, 50)
            .padding(.top, 8)
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.bottom, 60)
    }
        
    private var emptySearchesState: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color("brandPrimary").opacity(0.08))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "bell.slash")
                    .font(.system(size: 36))
                    .foregroundColor(Color("textTertiary"))
            }
            .padding(.bottom, 8)
            
            Text("Нет сохранённых поисков")
                .font(.exo(20))
                .foregroundColor(Color("textPrimary"))
            
            Text("Сохраните поиск, чтобы получать уведомления о новых объявлениях")
                .font(.onestMedium(14))
                .foregroundColor(Color("textSecondary"))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 36)
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.bottom, 60)
    }
}

