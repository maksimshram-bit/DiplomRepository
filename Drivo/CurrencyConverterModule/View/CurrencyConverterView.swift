import SwiftUI

struct CurrencyConverterView: View {
    let priceInUSD: Double
    @StateObject private var viewModel: CurrencyConverterViewModel
    @Environment(\.dismiss) var dismiss
    
    init(priceInUSD: Double) {
        self.priceInUSD = priceInUSD
        _viewModel = StateObject(wrappedValue: CurrencyConverterViewModel(priceInUSD: priceInUSD))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Цена в валютах")
                            .font(.exo(18))
                            .foregroundColor(Color("textPrimary"))
                        
                        Text("Курс Нацбанка РБ на \(viewModel.dateString)")
                            .font(.onestMedium(12))
                            .foregroundColor(Color("textSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 0) {
                        currencyRow(
                            iconText: "$",
                            title: "Доллар США",
                            subtitle: "цена продавца",
                            value: priceInUSD,
                            symbol: "$",
                            iconBg: Color.blue
                        )
                        
                        Divider().padding(.leading, 60)
                        
                        currencyRow(
                            iconText: "Br",
                            title: "Белорусский рубль",
                            subtitle: "",
                            value: viewModel.priceInBYN,
                            symbol: "р.",
                            iconBg: Color("bgInput")
                        )
                        
                        Divider().padding(.leading, 60)
                        
                        currencyRow(
                            iconText: "€",
                            title: "Евро",
                            subtitle: "",
                            value: viewModel.priceInEUR,
                            symbol: "€",
                            iconBg: Color("bgInput")
                        )
                        
                        Divider().padding(.leading, 60)
                        
                        currencyRow(
                            iconText: "₽",
                            title: "Российский рубль",
                            subtitle: "",
                            value: viewModel.priceInRUB,
                            symbol: "₽",
                            iconBg: Color("bgInput")
                        )
                    }
                    .background(Color("bgSurface"))
                    
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle")
                            .foregroundColor(Color("textTertiary"))
                            .font(.system(size: 14))
                        
                        Text("Пересчёт ориентировочный. Окончательную цену уточняйте у продавца.")
                            .font(.onestMedium(12))
                            .foregroundColor(Color("textSecondary"))
                    }
                    .padding(16)
                    .background(Color("bgInput"))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Text("Закрыть")
                            .font(.onestBold(16))
                            .foregroundColor(Color("textPrimary"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("bgSurface"))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("separator"), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private func currencyRow(iconText: String, title: String, subtitle: String, value: Double, symbol: String, iconBg: Color) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(iconBg)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(iconText)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(iconBg == Color.blue ? .white : Color("textPrimary"))
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.onestSemibold(15))
                    .foregroundColor(Color("textPrimary"))
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.onestMedium(12))
                        .foregroundColor(Color("textTertiary"))
                }
            }
            
            Spacer()
            
            Text("\(formatted(value)) \(symbol)")
                .font(.exo(16))
                .foregroundColor(Color("textPrimary"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private func formatted(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}
