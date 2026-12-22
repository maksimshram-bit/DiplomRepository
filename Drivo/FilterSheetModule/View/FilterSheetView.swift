import SwiftUI

struct FilterSheetView: View {
    @ObservedObject var viewModel: FeedViewModel

    @State private var selectedCondition = "Все"

    @State private var tempCategory: String? = nil
    @State private var tempBrand: String? = nil
    @State private var selectedCurrency = "USD"
    @State private var tempMinPrice = ""
    @State private var tempMaxPrice = ""
    @State private var tempMinYear = ""
    @State private var tempMaxYear = ""
    @State private var tempMinMileage = ""
    @State private var tempMaxMileage = ""
    @State private var tempEngineVolMin = ""
    @State private var tempEngineVolMax = ""
    @State private var tempCity: String? = nil
    @State private var showCityPicker = false

    @State private var selectedBodyTypes: Set<String> = []
    @State private var selectedEngineTypes: Set<String> = []
    @State private var selectedTransmissions: Set<String> = []
    @State private var selectedDrives: Set<String> = []
    @State private var selectedColors: Set<String> = []

    @State private var showBrandPicker = false
    @State private var showModelPicker = false
    @State private var selectedModels: Set<String> = []

//    @State private var estimatedCount: Int

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color("bgPrimary").ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        topConditionSwitcher
                        categorySection
                        brandModelSection
                        priceSection
                        yearSection
                        mileageSection
                        bodyTypeSection
                        transmissionSection
                        engineSection
                        driveSection
                        colorSection
                        citySection

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                }

                bottomApplyButton
            }
            .navigationTitle("Фильтры")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        viewModel.resetAllFilters()
                        withAnimation {
                            viewModel.activeFlow = nil
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(Color("textPrimary"))
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сбросить") {
                        resetFilters()
                    }
                    .foregroundColor(Color("brandPrimary"))
                }
            }
            .fullScreenCover(isPresented: $showBrandPicker) {
                BrandPickerView(selectedBrand: $tempBrand)
            }
            .fullScreenCover(isPresented: $showModelPicker) {
                if let brand = tempBrand {
                    ModelPickerView(brand: brand, selectedModels: $selectedModels)
                }
            }
            .sheet(isPresented: $showCityPicker) {
                CityPickerView(selectedCity: $tempCity)
            }
            .onAppear {
                tempCategory = viewModel.filterCategory
                tempBrand = viewModel.filterBrand
                tempMinPrice = viewModel.filterMinPrice != nil ? String(viewModel.filterMinPrice!) : ""
                tempMaxPrice = viewModel.filterMaxPrice != nil ? String(viewModel.filterMaxPrice!) : ""
                selectedBodyTypes = viewModel.filterBodyTypes
                selectedTransmissions = viewModel.filterTransmissions
                selectedEngineTypes = viewModel.filterEngineTypes
                selectedDrives = viewModel.filterDrives
                selectedColors = viewModel.filterColors
                selectedModels = viewModel.filterModels
                tempCity = viewModel.filterCity
                
                if viewModel.shouldOpenBrandPicker {
                    viewModel.shouldOpenBrandPicker = false
                    showBrandPicker = true
                }
            }
        }
    }

    private var topConditionSwitcher: some View {
        HStack(spacing: 0) {
            conditionButton(title: "Все")
            conditionButton(title: "С пробегом")
            conditionButton(title: "Новые")
        }
        .background(Color("bgSurface"))
        .cornerRadius(12)
        .padding(.bottom, 8)
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Категория")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                chipButton(title: "Все", isSelected: tempCategory == nil) {
                    tempCategory = nil
                }
                ForEach(["Автомобили", "Мото", "Грузовые", "Автобусы", "Спецтехника", "Запчасти"], id: \.self) { cat in
                    chipButton(title: cat, isSelected: tempCategory == cat) {
                        tempCategory = cat
                    }
                }
            }
        }
    }

    private var brandModelSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Марка и модель")
            VStack(spacing: 0) {
                // Марка
                Button { showBrandPicker = true } label: {
                    pickerRow(title: tempBrand ?? "Марка", isSelected: tempBrand != nil)
                }
                Divider()

                // Модель
                Button { showModelPicker = true } label: {
                    let modelsText = selectedModels.isEmpty
                        ? "Модель"
                        : Array(selectedModels).joined(separator: ", ")

                    pickerRow(title: modelsText, isSelected: !selectedModels.isEmpty)
                }
                .disabled(tempBrand == nil)
                .opacity(tempBrand == nil ? 0.5 : 1)
            }
            .background(Color("bgSurface"))
            .cornerRadius(14)
        }
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Цена")
            HStack(spacing: 0) {
                currencyButton(title: "USD", isSelected: selectedCurrency == "USD")
                currencyButton(title: "BYN", isSelected: selectedCurrency == "BYN")
                currencyButton(title: "EUR", isSelected: selectedCurrency == "EUR")
            }
            .background(Color("bgSurface"))
            .cornerRadius(10)

            HStack(spacing: 12) {
                inputField(text: $tempMinPrice, placeholder: "от 10 000")
                inputField(text: $tempMaxPrice, placeholder: "до 30 000")
            }
        }
    }

    private var yearSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Год выпуска")
            HStack(spacing: 12) {
                inputField(text: $tempMinYear, placeholder: "от 2015")
                inputField(text: $tempMaxYear, placeholder: "до 2021")
            }
        }
    }

    private var mileageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Пробег")
            HStack(spacing: 12) {
                inputField(text: $tempMinMileage, placeholder: "от 0 км")
                inputField(text: $tempMaxMileage, placeholder: "до 150 000 км")
            }
        }
    }

    private var bodyTypeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Кузов")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 12) {
                ForEach(FilterData.bodyTypes, id: \.self) { body in
                    selectableBodyType(title: body, isSelected: selectedBodyTypes.contains(body)) {
                        toggleSelection(body, in: $selectedBodyTypes)
                    }
                }
            }
        }
    }

    private var transmissionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Коробка передач")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                ForEach(FilterData.transmissions, id: \.self) { trans in
                    chipButton(title: trans, isSelected: selectedTransmissions.contains(trans)) {
                        toggleSelection(trans, in: $selectedTransmissions)
                    }
                }
            }
        }
    }

    private var engineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Двигатель")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                ForEach(FilterData.engineTypes, id: \.self) { engine in
                    chipButton(title: engine, isSelected: selectedEngineTypes.contains(engine)) {
                        toggleSelection(engine, in: $selectedEngineTypes)
                    }
                }
            }
            HStack(spacing: 12) {
                inputField(text: $tempEngineVolMin, placeholder: "от 1.6 л")
                inputField(text: $tempEngineVolMax, placeholder: "до 2.5 л")
            }
        }
    }

    private var driveSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Привод")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                ForEach(FilterData.drives, id: \.self) { drive in
                    chipButton(title: drive, isSelected: selectedDrives.contains(drive)) {
                        toggleSelection(drive, in: $selectedDrives)
                    }
                }
            }
        }
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Цвет")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FilterData.carColors, id: \.name) { item in
                        Circle()
                            .fill(item.color)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Circle()
                                    .stroke(
                                        Color("brandPrimary"),
                                        lineWidth: selectedColors.contains(item.name) ? 2 : 0
                                    )
                            )
                            .onTapGesture {
                                toggleSelection(item.name, in: $selectedColors)
                            }
                    }
                }
            }
        }
    }

    private var citySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Где")
            Button { showCityPicker = true } label: {
                pickerRow(
                    title: tempCity ?? "Город",
                    isSelected: tempCity != nil,
                    icon: "mappin.and.ellipse"
                )
            }
            .background(Color("bgSurface"))
            .cornerRadius(14)
        }
    }

    private var bottomApplyButton: some View {
        VStack {
            Button {
                viewModel.selectedCondition = selectedCondition
                viewModel.filterCategory = tempCategory
                viewModel.filterBrand = tempBrand

                if tempBrand != nil {
                    viewModel.filterModels = selectedModels
                } else {
                    viewModel.filterModels = []
                }

                let multiplier = selectedCurrency == "BYN" ? 0.3 : (selectedCurrency == "EUR" ? 1.1 : 1.0)
                viewModel.filterMinPrice = Int((Double(tempMinPrice) ?? 0) * multiplier)
                viewModel.filterMaxPrice = Int((Double(tempMaxPrice) ?? 0) * multiplier)

                viewModel.filterMinYear = Int(tempMinYear)
                viewModel.filterMaxYear = Int(tempMaxYear)
                viewModel.filterMinMileage = Int(tempMinMileage)
                viewModel.filterMaxMileage = Int(tempMaxMileage)

                viewModel.filterEngineTypes = selectedEngineTypes
                viewModel.filterMinEngine = Double(tempEngineVolMin.replacingOccurrences(of: ",", with: "."))
                viewModel.filterMaxEngine = Double(tempEngineVolMax.replacingOccurrences(of: ",", with: "."))

                viewModel.filterBodyTypes = selectedBodyTypes
                viewModel.filterTransmissions = selectedTransmissions
                viewModel.filterDrives = selectedDrives
                viewModel.filterColors = selectedColors
                viewModel.filterCity = tempCity

                viewModel.search()
                withAnimation { viewModel.activeFlow = .search }
            } label: {
                Text("Показать объявлений") // \(estimatedCount)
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

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.onestSemibold(14))
            .foregroundColor(Color("textSecondary"))
    }

    private func pickerRow(title: String, isSelected: Bool, icon: String? = nil) -> some View {
        HStack {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(Color("textSecondary"))
            }
            Text(title)
                .font(.onestMedium(16))
                .foregroundColor(isSelected ? Color("textPrimary") : Color("textTertiary"))
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(Color("textTertiary"))
        }
        .padding()
    }

    private func conditionButton(title: String) -> some View {
        Button { selectedCondition = title } label: {
            Text(title).font(.onestMedium(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(selectedCondition == title ? Color.white : Color.clear)
                .foregroundColor(selectedCondition == title ? Color("textPrimary") : Color("textSecondary"))
                .cornerRadius(8)
                .padding(4)
        }
    }

    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.onestMedium(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? Color("brandPrimary") : Color("bgSurface"))
                .foregroundColor(isSelected ? .white : Color("textPrimary"))
                .cornerRadius(10)
        }
    }

    private func currencyButton(title: String, isSelected: Bool) -> some View {
        Button { selectedCurrency = title } label: {
            Text(title).font(.onestMedium(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? Color.white : Color.clear)
                .foregroundColor(isSelected ? Color("textPrimary") : Color("textSecondary"))
                .cornerRadius(8)
                .padding(4)
        }
    }

    private func inputField(text: Binding<String>, placeholder: String) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(.numberPad)
            .padding()
            .background(Color("bgInput"))
            .cornerRadius(10)
            .font(.onestMedium(14))
            .foregroundColor(Color("textPrimary"))
    }

    private func selectableBodyType(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(FilterData.bodyImageName(for: title))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .foregroundColor(isSelected ? Color("brandPrimary") : Color("textSecondary"))
                Text(title)
                    .font(.onestMedium(12))
                    .foregroundColor(isSelected ? Color("brandPrimary") : Color("textPrimary"))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color("brandPrimary").opacity(0.1) : Color("bgSurface"))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color("brandPrimary") : Color.clear, lineWidth: 1)
            )
        }
    }

    private func toggleSelection(_ item: String, in set: Binding<Set<String>>) {
        if set.wrappedValue.contains(item) {
            set.wrappedValue.remove(item)
        } else {
            set.wrappedValue.insert(item)
        }
    }

    private func resetFilters() {
        tempCategory = nil
        tempBrand = nil

        tempMinPrice = ""
        tempMaxPrice = ""
        tempMinYear = ""
        tempMaxYear = ""
        tempMinMileage = ""
        tempMaxMileage = ""
        tempEngineVolMin = ""
        tempEngineVolMax = ""

        selectedCondition = "Все"
        selectedCurrency = "USD"

        selectedBodyTypes.removeAll()
        selectedTransmissions.removeAll()
        selectedEngineTypes.removeAll()
        selectedDrives.removeAll()
        selectedColors.removeAll()
        selectedModels.removeAll()
        tempCity = nil

        viewModel.resetAllFilters()
    }
}
