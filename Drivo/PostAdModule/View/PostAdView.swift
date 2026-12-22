

import SwiftUI
import PhotosUI
import Kingfisher
import Photos

struct PostAdView: View {
    @StateObject private var viewModel = PostAdViewModel()
    @Binding var selectedTab: Int
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedItems: [PhotosPickerItem] = []
    
    @State private var activePicker: PickerType?
    @State private var newPhotoURL = ""
    
    @State private var showPhotoPermissionAlert = false
    
    enum PickerType: Identifiable {
        case brand, model, year, generation
        var id: Int { hashValue }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    headerView
                    
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 20) {
                            if viewModel.currentStep == 1 {
                                step1View
                            } else if viewModel.currentStep == 2 {
                                step2View
                            } else if viewModel.currentStep == 3 {
                                step3View
                            } else if viewModel.currentStep == 4 {
                                step4View
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .padding(.bottom, 120)
                    }
                    
                    Spacer(minLength: 0)
                }
                                
                .overlay(alignment: .bottom) {
                    Button {
                        switch viewModel.currentStep {
                        case 1:
                            guard viewModel.isStep1Valid else { return }
                            viewModel.nextStep()
                        case 2:
                            guard viewModel.isStep2Valid else { return }
                            viewModel.nextStep()
                        case 3:
                            viewModel.nextStep()
                        case 4:
                            guard viewModel.isStep4Valid else { return }
                            viewModel.showPreview = true
                        default:
                            break
                        }
                    } label: {
                        Text(viewModel.currentStep == 4 ? "Предпросмотр" : "Далее")
                            .font(.onestBold(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("brandPrimary"))
                            .cornerRadius(14)
                    }
                    .disabled(!isCurrentStepValid)
                    .opacity(isCurrentStepValid ? 1 : 0.5)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 60)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .allowsHitTesting(true)
        
            .navigationBarHidden(true)
            .sheet(item: $activePicker) { picker in
                switch picker {
                case .brand:
                    SelectionSheet(
                        title: "Марка",
                        items: viewModel.brands,
                        selected: Binding(
                            get: { viewModel.draft.brand },
                            set: { viewModel.setBrand($0) }
                        )
                    )
                case .model:
                    SelectionSheet(
                        title: "Модель",
                        items: viewModel.availableModels(for: viewModel.draft.brand),
                        selected: Binding(
                            get: { viewModel.draft.model },
                            set: { viewModel.setModel($0) }
                        )
                    )
                case .year:
                    SelectionSheet(
                        title: "Год выпуска",
                        items: viewModel.years,
                        selected: $viewModel.draft.year
                    )
                case .generation:
                    SelectionSheet(
                        title: "Поколение",
                        items: viewModel.availableGenerations(for: viewModel.draft.model),
                        selected: Binding(
                            get: { viewModel.draft.generation },
                            set: { viewModel.setGeneration($0) }
                        )
                    )
                }
            }
            .fullScreenCover(isPresented: $viewModel.showPreview) {
                PreviewAdView(viewModel: viewModel)
            }
            .fullScreenCover(isPresented: $viewModel.showModerationSuccess) {
                ModerationSuccessView(
                    viewModel: viewModel,
                    onGoToMyAds: {
                        viewModel.showModerationSuccess = false
                        viewModel.showPreview = false
                        viewModel.clearDraft()
                        NotificationCenter.default.post(name: NSNotification.Name("GoToProfile"), object: nil)
                    },
                    onGoHome: {
                        viewModel.showModerationSuccess = false
                        viewModel.showPreview = false
                        viewModel.clearDraft()
                        NotificationCenter.default.post(name: NSNotification.Name("GoToFeed"), object: nil)
                    }
                )
            }
        }
    }
    
    private var isCurrentStepValid: Bool {
        switch viewModel.currentStep {
        case 1: return viewModel.isStep1Valid
        case 2: return viewModel.isStep2Valid
        case 3: return viewModel.isStep3Valid
        case 4: return viewModel.isStep4Valid
        default: return true
        }
    }
        
    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                Button { NotificationCenter.default.post(name: NSNotification.Name("GoToFeed"), object: nil)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("textPrimary"))
                        .frame(width: 36, height: 36)
                        .background(Color("bgInput"))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                Text("Шаг \(viewModel.currentStep) из 4")
                    .font(.onestSemibold(16))
                    .foregroundColor(Color("textPrimary"))
                
                Spacer()
                
                Button("Черновик") {
                    viewModel.saveDraft()
                }
                .font(.onestSemibold(14))
                .foregroundColor(Color("brandPrimary"))
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color("separator"))
                        .frame(height: 3)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(Color("brandPrimary"))
                        .frame(width: geo.size.width * CGFloat(viewModel.currentStep) / 4.0, height: 3)
                        .cornerRadius(2)
                }
            }
            .frame(height: 3)
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
    }
        
    private var step1View: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Что продаёте?")
                .font(.exo(28))
                .foregroundColor(Color("textPrimary"))
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(viewModel.categories, id: \.self) { cat in
                    categoryButton(title: cat)
                }
            }
            
            Text("Автомобиль")
                .font(.exo(20))
                .foregroundColor(Color("textPrimary"))
                .padding(.top, 10)
            
            VStack(spacing: 0) {
                pickerRow(title: "Марка", value: viewModel.draft.brand) { activePicker = .brand }
                Divider()
                pickerRow(title: "Модель", value: viewModel.draft.model) { activePicker = .model }
                    .disabled(viewModel.draft.brand.isEmpty)
                    .opacity(viewModel.draft.brand.isEmpty ? 0.5 : 1)
                Divider()
                pickerRow(title: "Год выпуска", value: viewModel.draft.year) { activePicker = .year }
                Divider()
                pickerRow(title: "Поколение", value: viewModel.draft.generation) { activePicker = .generation }
                    .disabled(viewModel.draft.model.isEmpty)
                    .opacity(viewModel.draft.model.isEmpty ? 0.5 : 1)
            }
            .background(Color("bgSurface"))
            .cornerRadius(16)
        }
    }
    
    private func categoryButton(title: String) -> some View {
        Button {
            viewModel.draft.category = title
        } label: {
            VStack(spacing: 8) {
                Image(FilterData.categoryImageName(for: title))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                Text(title)
                    .font(.onestSemibold(12))
                    .foregroundColor(Color("textPrimary"))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(viewModel.draft.category == title ? Color("brandPrimary").opacity(0.1) : Color("bgSurface"))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(viewModel.draft.category == title ? Color("brandPrimary") : Color.clear, lineWidth: 1.5)
            )
        }
    }
    
    private func categoryIcon(for title: String) -> String {
        switch title {
        case "Легковые": return "car.fill"
        case "Мото": return "bicycle"
        case "Грузовые": return "truck.box.fill"
        case "Автобусы": return "bus.fill"
        case "Спецтехника": return "wrench.and.screwdriver.fill"
        case "Запчасти": return "gearshape.fill"
        default: return "car.fill"
        }
    }
    
    private func pickerRow(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textTertiary"))
                    Text(value.isEmpty ? "Выберите" : value)
                        .font(.onestSemibold(16))
                        .foregroundColor(Color("textPrimary"))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Color("textTertiary"))
            }
            .padding(16)
        }
    }
    
    
    private var step2View: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Характеристики")
                .font(.exo(28))
                .foregroundColor(Color("textPrimary"))
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Пробег")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                HStack {
                    TextField("86 000", text: $viewModel.draft.mileageKm)
                        .keyboardType(.numberPad)
                        .font(.onestBold(18))
                        .foregroundColor(Color("textPrimary"))
                    Spacer()
                    Text("км")
                        .font(.onestMedium(14))
                        .foregroundColor(Color("textTertiary"))
                }
                .padding()
                .background(Color("bgSurface"))
                .cornerRadius(14)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(viewModel.draft.mileageKm.isEmpty ? Color("separator") : Color("brandPrimary"), lineWidth: 1))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Кузов")
                        .font(.onestSemibold(14))
                        .foregroundColor(Color("textSecondary"))
                    Spacer()
                    Text("Все \(viewModel.bodyTypes.count)")
                        .font(.onestMedium(12))
                        .foregroundColor(Color("brandPrimary"))
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.bodyTypes, id: \.self) { body in
                            bodyButton(title: body)
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Двигатель")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.engineTypes, id: \.self) { engine in
                            chipButton(title: engine, isSelected: viewModel.draft.engineType == engine) {
                                viewModel.draft.engineType = engine
                            }
                        }
                    }
                }
                HStack(spacing: 12) {
                    HStack {
                        TextField("2.0", text: $viewModel.draft.engineVolume)
                            .keyboardType(.decimalPad)
                            .font(.onestBold(16))
                        Text("л")
                            .foregroundColor(Color("textTertiary"))
                    }
                    .padding()
                    .background(Color("bgSurface"))
                    .cornerRadius(12)
                    
                    HStack {
                        TextField("149", text: $viewModel.draft.powerHp)
                            .keyboardType(.numberPad)
                            .font(.onestBold(16))
                        Text("л.с.")
                            .foregroundColor(Color("textTertiary"))
                    }
                    .padding()
                    .background(Color("bgSurface"))
                    .cornerRadius(12)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Коробка")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                HStack(spacing: 8) {
                    ForEach(viewModel.transmissions, id: \.self) { trans in
                        chipButton(title: trans, isSelected: viewModel.draft.transmission == trans) {
                            viewModel.draft.transmission = trans
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Привод")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                HStack(spacing: 8) {
                    ForEach(viewModel.drives, id: \.self) { drive in
                        chipButton(title: drive, isSelected: viewModel.draft.drive == drive) {
                            viewModel.draft.drive = drive
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Цвет")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.colors, id: \.self) { color in
                            colorCircle(color: color)
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("VIN · необязательно")
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textSecondary"))
                HStack {
                    TextField("JTMBFREV40D094821", text: $viewModel.draft.vin)
                        .keyboardType(.asciiCapable)
                        .autocapitalization(.allCharacters)
                        .font(.onestBold(16))
                        .foregroundColor(Color("textPrimary"))
                    
                    if viewModel.isVinValid {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(Color("stateSuccess"))
                    }
                }
                .padding()
                .background(Color("bgSurface"))
                .cornerRadius(14)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(viewModel.isVinValid ? Color("stateSuccess") : Color("separator"), lineWidth: 1))
                
                Text("Объявления с VIN смотрят на 40% чаще. Номер не показываем целиком")
                    .font(.onestMedium(12))
                    .foregroundColor(Color("textTertiary"))
                    .lineSpacing(2)
            }
        }
    }
    
    private func bodyButton(title: String) -> some View {
        Button {
            viewModel.draft.bodyType = title
        } label: {
            VStack(spacing: 4) {
                Image(FilterData.bodyImageName(for: title))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                
                Text(title)
                    .font(.onestMedium(11))
                    .foregroundColor(viewModel.draft.bodyType == title ? Color("brandPrimary") : Color("textPrimary"))
            }
            .frame(width: 78)
            .padding(.vertical, 10)
            .background(viewModel.draft.bodyType == title ? Color("brandPrimary").opacity(0.1) : Color("bgSurface"))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(viewModel.draft.bodyType == title ? Color("brandPrimary") : Color.clear, lineWidth: 1))
        }
    }
    
    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.onestSemibold(14))
                .foregroundColor(isSelected ? .white : Color("textPrimary"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isSelected ? Color("brandPrimary") : Color("bgSurface"))
                .cornerRadius(12)
        }
    }
    
    private func colorCircle(color: String) -> some View {
        let hexColor: Color = {
            switch color {
            case "Белый": return .white
            case "Черный": return .black
            case "Серый": return .gray
            case "Синий": return .blue
            case "Красный": return .red
            case "Зеленый": return .green
            case "Коричневый": return .brown
            case "Желтый": return .yellow
            default: return .gray
            }
        }()
        
        return Circle()
            .fill(hexColor)
            .frame(width: 32, height: 32)
            .overlay(
                Circle()
                    .stroke(viewModel.draft.color == color ? Color("brandPrimary") : Color.clear, lineWidth: 3)
            )
            .onTapGesture {
                viewModel.draft.color = color
            }
    }
    
    private func handlePhotoSelection(_ items: [PhotosPickerItem]) {
        for item in items {
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    let scaled = uiImage.scaledToMaxDimension(1600)
                    if let jpegData = scaled.jpegData(compressionQuality: 0.8) {
                        viewModel.uploadPhoto(data: jpegData) { url in
                            if let url = url {
                                viewModel.addPhotoURL(url)
                            }
                        }
                    }
                }
            }
        }
        selectedItems = []
    }
    
    private func photoCell(urlStr: String, index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            KFImage(URL(string: urlStr))
                .placeholder { Color("bgInput") }
                .resizable()
                .scaledToFill()
                .frame(height: 140)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            Button {
                viewModel.removePhoto(at: index)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(Color.black.opacity(0.6))
                    .clipShape(Circle())
            }
            .padding(8)
            
            if index == 0 {
                VStack {
                    Spacer()
                    HStack {
                        Text("Обложка")
                            .font(.onestBold(11))
                            .foregroundColor(Color("textPrimary"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color("brandAccent"))
                            .cornerRadius(6)
                        Spacer()
                    }
                    .padding(8)
                }
            } else {
                VStack {
                    Spacer()
                    HStack {
                        Button("Обложка") {
                            viewModel.setCover(at: index)
                        }
                        .font(.onestBold(10))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(6)
                        Spacer()
                    }
                    .padding(8)
                }
            }
        }
    }
    
    private var step3View: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Фотографии")
                .font(.exo(28))
                .foregroundColor(Color("textPrimary"))
            
            Text("От 3 до 30 фото. Перетащите, чтобы изменить порядок")
                .font(.onestMedium(14))
                .foregroundColor(Color("textSecondary"))
            
            PhotosPicker(
                selection: $selectedItems,
                maxSelectionCount: max(0, 30 - viewModel.draft.photos.count),
                matching: .images
            ) {
                HStack {
                    Image(systemName: "photo.on.rectangle.angled")
                    Text("Добавить фото")
                }
                .font(.onestBold(16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color("brandPrimary"))
                .cornerRadius(14)
            }
            .disabled(viewModel.draft.photos.count >= 30 || viewModel.isUploadingPhoto)
            .onChange(of: selectedItems) { newItems in
                handlePhotoSelection(newItems)
            }
            
            if viewModel.isUploadingPhoto {
                VStack(spacing: 8) {
                    ProgressView()
                        .tint(Color("brandPrimary"))
                    Text("Загрузка фото...")
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textSecondary"))
                }
                .padding()
            }
            
            if let error = viewModel.photoError {
                Text(error)
                    .font(.onestMedium(12))
                    .foregroundColor(Color("stateError"))
            }
            
            if viewModel.draft.photos.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 48))
                        .foregroundColor(Color("textTertiary"))
                    Text("Добавьте хотя бы 3 фото")
                        .font(.onestMedium(14))
                        .foregroundColor(Color("textSecondary"))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Color("bgSurface"))
                .cornerRadius(16)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(viewModel.draft.photos.enumerated()), id: \.offset) { index, urlStr in
                        photoCell(urlStr: urlStr, index: index)
                    }
                }
                
                HStack {
                    Text("\(viewModel.draft.photos.count) из 30 · \(viewModel.isUploadingPhoto ? "1 загружается" : "все загружены")")
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textSecondary"))
                    Spacer()
                    Text("Обложку видно в поиске")
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textTertiary"))
                }
                .padding(.top, 8)
            }
        }
        .onAppear {
            PHPhotoLibrary.requestAuthorization { status in
                DispatchQueue.main.async {
                    if status == .denied || status == .restricted {
                        showPhotoPermissionAlert = true
                    }
                }
            }
        }
        .alert("Нет доступа к фото", isPresented: $showPhotoPermissionAlert) {
            Button("Открыть настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Разрешите доступ к галерее в настройках, чтобы добавлять фото.")
        }
    }
    
    private var step4View: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Цена и контакты")
                .font(.exo(28))
                .foregroundColor(Color("textPrimary"))
                .padding(.horizontal, 4)
                .padding(.top, 8)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Цена")
                    .font(.onestSemibold(13))
                    .foregroundColor(Color("textSecondary"))
                
                HStack(spacing: 10) {
                    TextField("27 900", text: $viewModel.draft.price)
                        .keyboardType(.numberPad)
                        .font(.exo(22))
                        .foregroundColor(Color("textPrimary"))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .background(Color("bgSurface"))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("brandPrimary").opacity(0.6), lineWidth: 1.5))
                        .onChange(of: viewModel.draft.price) { _ in
                            viewModel.updateCurrencyConversion()
                        }
                    
                    HStack(spacing: 0) {
                        currencyBtn("USD")
                        currencyBtn("BYN")
                    }
                    .background(Color("bgInput"))
                    .cornerRadius(12)
                }
                
                if let priceNum = Double(viewModel.draft.price.replacingOccurrences(of: " ", with: "")) {
                    if viewModel.draft.currency == "USD" {
                        Text("≈ \(Int(priceNum * 3.25)) р.")
                            .font(.onestMedium(13))
                            .foregroundColor(Color("textTertiary"))
                    } else {
                        Text("≈ \(Int(priceNum / 3.25)) $")
                            .font(.onestMedium(13))
                            .foregroundColor(Color("textTertiary"))
                    }
                }
            }
            .padding(.horizontal, 8)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Описание")
                    .font(.onestSemibold(13))
                    .foregroundColor(Color("textSecondary"))
                
                TextEditor(text: $viewModel.draft.description)
                    .frame(height: 120)
                    .padding(12)
                    .background(Color("bgSurface"))
                    .cornerRadius(14)
                    .font(.onestMedium(14))
                    .foregroundColor(Color("textPrimary"))
                    .overlay(
                        Text("Опишите автомобиль")
                            .font(.onestMedium(14))
                            .foregroundColor(Color("textTertiary"))
                            .padding(.leading, 10)
                            .padding(.top, 20)
                            .opacity(viewModel.draft.description.isEmpty ? 1 : 0),
                        alignment: .topLeading
                    )
                
                HStack {
                    Spacer()
                    Text("\(viewModel.draft.description.count) / 3000")
                        .font(.onestMedium(11))
                        .foregroundColor(Color("textTertiary"))
                }
            }
            .padding(.horizontal, 8)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Контакты")
                    .font(.exo(18))
                    .foregroundColor(Color("textPrimary"))
                
                VStack(spacing: 0) {
                    Menu {
                        ForEach(viewModel.cities, id: \.self) { city in
                            Button(city) { viewModel.draft.city = city }
                        }
                    } label: {
                        stepRow(title: "Город", value: viewModel.draft.city.isEmpty ? "Выберите город" : viewModel.draft.city) { }
                    }
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Телефон")
                            .font(.onestSemibold(12))
                            .foregroundColor(Color("textSecondary"))
                        TextField("+375...", text: $viewModel.draft.phone)
                            .keyboardType(.phonePad)
                            .font(.onestSemibold(16))
                            .foregroundColor(Color("textPrimary"))
                    }
                    .padding(10)
                }
                .background(Color("bgSurface"))
                .cornerRadius(16)
            }
            .padding(.horizontal, 4)
        }
    }
    
    private func currencyBtn(_ title: String) -> some View {
        Button { viewModel.draft.currency = title; viewModel.updateCurrencyConversion() } label: {
            Text(title)
                .font(.onestSemibold(14))
                .foregroundColor(viewModel.draft.currency == title ? Color("textPrimary") : Color("textSecondary"))
                .padding(.horizontal, 14).padding(.vertical, 14)
                .background(viewModel.draft.currency == title ? Color("bgSurface") : Color.clear)
                .cornerRadius(10).padding(4)
        }
    }
    
    private func stepRow(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textTertiary"))
                    Text(value)
                        .font(.onestSemibold(16))
                        .foregroundColor(value.contains("Выберите") ? Color("textTertiary") : Color("textPrimary"))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Color("textTertiary"))
            }
            .padding(16)
        }
    }
}
