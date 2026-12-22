import SwiftUI
import Kingfisher
import MapKit
import CoreData

struct AdDetailView: View {
    let ad: Ad
    var onDismiss: () -> Void
    @StateObject private var viewModel = AdDetailViewModel()
    @State private var currentImageIndex = 0
    @State private var miniMapPosition: MapCameraPosition = .automatic
    @State private var showGallery = false
    @State private var selectedSimilarAd: Ad?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        
                        
                        Button(action: { showGallery = true }) {
                            TabView(selection: $currentImageIndex) {
                                if let images = ad.imageURLs, !images.isEmpty {
                                    ForEach(Array(images.enumerated()), id: \.offset) { index, urlStr in
                                        KFImage(URL(string: urlStr))
                                            .placeholder { Color("bgInput") }
                                            .resizable().scaledToFill().clipped().tag(index)
                                    }
                                } else {
                                    Color("bgInput").tag(0)
                                }
                            }
                            .frame(height: 300)
                            .tabViewStyle(PageTabViewStyle())
                            .overlay(
                                Text("\(currentImageIndex + 1) / \(ad.imageURLs?.count ?? 1)")
                                    .font(.onestMedium(12)).foregroundColor(.white)
                                    .padding(6).background(Color.black.opacity(0.6)).cornerRadius(8).padding(16),
                                alignment: .bottomTrailing
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .fullScreenCover(isPresented: $showGallery) {
                            FullScreenGalleryView(images: ad.imageURLs ?? [], initialIndex: currentImageIndex)
                        }
                        
                        
                        
                        VStack(alignment: .leading, spacing: 24) {
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("\(Int(ad.price)) $")
                                            .font(.exo(32)).foregroundColor(Color("textPrimary"))
                                        
                                        if let byn = viewModel.priceInBYN {
                                            Text("≈ \(Int(byn)) р. по курсу Беларусбанка")
                                                .font(.onestMedium(12)).foregroundColor(Color("textTertiary"))
                                        }
                                    }
                                    Spacer()
                                    Button { viewModel.showCurrencyConverter = true } label: {
                                        Image(systemName: "arrow.left.arrow.right")
                                            .foregroundColor(Color("brandPrimary"))
                                            .padding(10).background(Color("brandPrimary").opacity(0.1)).clipShape(Circle())
                                    }
                                }
                                
                                Text(ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")")
                                    .font(.onestBold(22)).foregroundColor(Color("textPrimary"))
                                
                                Text("\(ad.bodyType ?? "") • \(ad.engineVolume ?? 0.0, specifier: "%.1f") л • \(ad.transmission ?? "")")
                                    .font(.onestMedium(14)).foregroundColor(Color("textSecondary"))
                            }
                            .padding(.horizontal)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Характеристики").font(.exo(18)).foregroundColor(Color("textPrimary"))
                                
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    specRow(title: "Год", value: "\(ad.year ?? 0)")
                                    specRow(title: "Пробег", value: "\(ad.mileageKm ?? 0) км")
                                    specRow(title: "Двигатель", value: "\(ad.engineVolume ?? 0.0) л / \(ad.engineType ?? "")")
                                    specRow(title: "Мощность", value: "\(ad.powerHp ?? 0) л.с.")
                                    specRow(title: "Коробка", value: ad.transmission ?? "—")
                                    specRow(title: "Привод", value: ad.drive ?? "—")
                                    specRow(title: "Кузов", value: ad.bodyType ?? "—")
                                    specRow(title: "Цвет", value: ad.color ?? "—")
                                }
                            }
                            .padding(.horizontal)
                            
                            if let vin = ad.vin, !vin.isEmpty {
                                HStack {
                                    Image(systemName: "shield.checkered").foregroundColor(Color("stateSuccess"))
                                    VStack(alignment: .leading) {
                                        let maskedVin = "\(vin.prefix(4))********\(vin.suffix(4))"
                                        Text("VIN \(maskedVin)").font(.onestSemibold(14))
                                        Text("Проверен").font(.onestMedium(12)).foregroundColor(Color("stateSuccess"))
                                    }
                                    Spacer()
                                }
                                .padding(16).background(Color("bgSurface")).cornerRadius(16).padding(.horizontal)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Описание").font(.exo(18)).foregroundColor(Color("textPrimary"))
                                Text(ad.description ?? "Описание отсутствует")
                                    .font(.onestMedium(14)).foregroundColor(Color("textSecondary"))
                                    .lineLimit(viewModel.showFullDescription ? nil : 4)
                                
                                Button { withAnimation { viewModel.showFullDescription.toggle() } } label: {
                                    Text(viewModel.showFullDescription ? "Свернуть" : "Читать полностью")
                                        .font(.onestSemibold(14)).foregroundColor(Color("brandPrimary"))
                                }
                            }
                            .padding(.horizontal)
                            
                            if !viewModel.priceHistory.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("История цены").font(.exo(18)).foregroundColor(Color("textPrimary"))
                                    
                                    VStack(spacing: 12) {
                                        ForEach(viewModel.priceHistory) { item in
                                            HStack {
                                                Text(item.date, format: .dateTime.day().month(.abbreviated))
                                                    .font(.onestMedium(14))
                                                    .foregroundColor(Color("textSecondary"))
                                                
                                                Spacer()
                                                
                                                Text("\(Int(item.price)) $")
                                                    .font(.onestSemibold(14))
                                                    .foregroundColor(Color("textPrimary"))
                                                
                                                if item.isStart {
                                                    Text("Старт")
                                                        .font(.onestMedium(12))
                                                        .foregroundColor(Color("textTertiary"))
                                                } else if item.diff != 0 {
                                                    Text("\(Int(item.diff)) $")
                                                        .font(.onestMedium(12))
                                                        .foregroundColor(item.diff < 0 ? Color("stateSuccess") : Color("stateError"))
                                                } else {
                                                    Text("Сейчас")
                                                        .font(.onestMedium(12))
                                                        .foregroundColor(Color("brandPrimary"))
                                                }
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .background(Color("bgSurface"))
                                    .cornerRadius(16)
                                }
                                .padding(.horizontal)
                            }
                            
                            Button {
                                viewModel.showCreditCalculator = true
                            } label: {
                                HStack {
                                    Image(systemName: "creditcard")
                                        .foregroundColor(Color("textSecondary"))
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("В кредит от \(Int(viewModel.creditMonthlyPayment)) $/мес")
                                            .font(.onestSemibold(14))
                                            .foregroundColor(Color("textPrimary"))
                                        Text("Рассчитать платеж")
                                            .font(.onestMedium(12))
                                            .foregroundColor(Color("textTertiary"))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(Color("textTertiary"))
                                }
                                .padding(16)
                                .background(Color("bgSurface"))
                                .cornerRadius(16)
                            }
                            .padding(.horizontal)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Где находится")
                                    .font(.exo(18))
                                    .foregroundColor(Color("textPrimary"))
                                    .padding(.horizontal, 16)
                                
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundColor(Color("textSecondary"))
                                        .padding(.horizontal, 16)
                                    
                                    Text(viewModel.mapCity)
                                        .font(.onestSemibold(16))
                                        .foregroundColor(Color("textPrimary"))
                                    
                                    Spacer()
                                    
                                    Button("Карта") {
                                        viewModel.showFullMap = true
                                    }
                                    .font(.onestMedium(14))
                                    .foregroundColor(Color("brandPrimary"))
                                    .padding(.horizontal, 16)
                                }
                                
                                Map(position: $miniMapPosition) {
                                    Marker(viewModel.mapCity, coordinate: viewModel.cityCoordinate)
                                        .tint(Color("brandPrimary"))
                                }
                                .frame(height: 150)
                                .cornerRadius(16)
                                .padding(.horizontal, 16)
                                .allowsHitTesting(false)
                                .onChange(of: viewModel.cityCoordinate.latitude) { _ in
                                    withAnimation {
                                        miniMapPosition = .region(MKCoordinateRegion(
                                            center: viewModel.cityCoordinate,
                                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                        ))
                                    }
                                }
                                .onAppear {
                                    miniMapPosition = .region(MKCoordinateRegion(
                                        center: viewModel.cityCoordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                    ))
                                }
                            }
                            
                            if !viewModel.similarAds.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Похожие объявления")
                                        .font(.exo(18))
                                        .foregroundColor(Color("textPrimary"))
                                        .padding(.horizontal, 16)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(viewModel.similarAds) { similarAd in
                                                Button {
                                                    selectedSimilarAd = similarAd
                                                } label: {
                                                    AdCardView(ad: similarAd)
                                                        .frame(width: 200, height: 250)
                                                }
                                                .buttonStyle(PlainButtonStyle())
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                            }
                            
                            Button(action: { viewModel.showReportSheet = true }) {
                                HStack {
                                    Image(systemName: "exclamationmark.bubble")
                                    Text("Пожаловаться")
                                }
                                .font(.onestMedium(14)).foregroundColor(Color("stateError"))
                                .frame(maxWidth: .infinity).padding(.vertical, 16)
                            }
                            
                            Spacer().frame(height: 100)
                        }
                        .padding(.top, 16)
                    }
                }
                
                VStack {
                    HStack(spacing: 12) {
                        Button(action: { viewModel.showChat = true }) {
                            Text("Написать")
                                .font(.onestBold(16))
                                .foregroundColor(Color("brandPrimary"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("bgSurface"))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("brandPrimary"), lineWidth: 1))
                        }
                        
                        Button(action: { viewModel.showPhoneSheet = true }) {
                            Text("Позвонить")
                                .font(.onestBold(16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("brandPrimary"))
                                .cornerRadius(14)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 55)
                }
                .background(
                    LinearGradient(
                        colors: [Color("bgPrimary").opacity(0), Color("bgPrimary")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
//                        if onDismiss != nil {
//                            onDismiss()
//                        } else {
                            dismiss()
                        
                        } label: {
                            Image(systemName: "chevron.left").foregroundColor(Color("textPrimary"))
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            viewModel.toggleFavorite(ad: ad)
                        } label: {
                            Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                                .foregroundColor(viewModel.isFavorite ? .red : Color("textPrimary"))
                        }
                    }
                }
                .onAppear { viewModel.setup(ad: ad) }
                .sheet(isPresented: $viewModel.showPhoneSheet) {
                    PhoneSheetView(isPresented: $viewModel.showPhoneSheet, phoneNumber: ad.phone ?? "+375 (29) 000-00-00")
                        .presentationDetents([.height(400)])
                        .presentationDragIndicator(.visible)
                }
                .sheet(isPresented: $viewModel.showCurrencyConverter) {
                    CurrencyConverterView(priceInUSD: ad.price)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .sheet(isPresented: $viewModel.showCreditCalculator) {
                    CreditCalculatorView(ad: ad, viewModel: viewModel)
                }
                .sheet(isPresented: $viewModel.showFullMap) {
                    MapViewScreen(viewModel: viewModel)
                }
                .fullScreenCover(item: $selectedSimilarAd) { similarAd in
                    AdDetailView(ad: similarAd, onDismiss: {
                        selectedSimilarAd = nil
                        onDismiss()
                    })
                }
                .sheet(isPresented: $viewModel.showReportSheet) {
                    if let adId = ad.id {
                        ReportSheetView(adId: adId)
                            .presentationDetents([.large])
                            .presentationDragIndicator(.visible)
                                                   }
                }
                .sheet(isPresented: $viewModel.showChat) {
                    ChatListView()
                }
                .onAppear {
                    viewModel.setup(ad: ad)
                    saveToHistory(ad: ad)
                }
            }
        }
    }
    
    private func specRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.onestMedium(12)).foregroundColor(Color("textTertiary"))
            Text(value).font(.onestSemibold(14)).foregroundColor(Color("textPrimary"))
        }
    }
    
    private func historyRow(date: String, price: String, diff: String, color: Color) -> some View {
        HStack {
            Text(date).font(.onestMedium(14)).foregroundColor(Color("textSecondary"))
            Spacer()
            Text(price).font(.onestSemibold(14)).foregroundColor(Color("textPrimary"))
            Text(diff).font(.onestMedium(12)).foregroundColor(color)
        }
    }
    
    private func saveToHistory(ad: Ad) {
        guard let adId = ad.id else { return }
        let context = PersistenceController.shared.container.viewContext
        let fetchRequest: NSFetchRequest<ViewedAd> = ViewedAd.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", adId)
        
        do {
            let existing = try context.fetch(fetchRequest)
            
            if let alreadyViewed = existing.first {
                alreadyViewed.viewedAt = Date()
                try context.save()
                print("✅ Обновлена дата просмотра: \(adId)")
            } else {
                let newViewed = ViewedAd(context: context)
                newViewed.id = adId
                newViewed.title = ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")"
                newViewed.price = ad.price
                newViewed.imageURL = ad.imageURLs?.first
                newViewed.viewedAt = Date()
                try context.save()
                print("✅ Сохранено в историю: \(adId)")
            }
        } catch {
            print("❌ Ошибка сохранения в историю: \(error.localizedDescription)")
        }
    }
}

