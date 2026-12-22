import SwiftUI

struct CreditCalculatorView: View {
    let ad: Ad
    @ObservedObject var viewModel: AdDetailViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var showSuccessAlert = false
    
    let terms: [Double] = [24, 36, 48, 60, 84]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        HStack {
                            Text("Кредитный калькулятор")
                                .font(.exo(20))
                                .foregroundColor(Color("textPrimary"))
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(Color("textSecondary"))
                                    .padding(8)
                                    .background(Color("bgInput"))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.top, 10)
                        
                        Text("\(ad.brand ?? "") \(ad.model ?? ""), \(ad.year ?? 0) · \(Int(ad.price)) $")
                            .font(.onestMedium(14))
                            .foregroundColor(Color("textSecondary"))
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Первый взнос")
                                    .font(.onestSemibold(16))
                                    .foregroundColor(Color("textPrimary"))
                                Spacer()
                                Text("\(Int(viewModel.creditDownPayment)) $ · \(Int((viewModel.creditDownPayment / ad.price) * 100))%")
                                    .font(.onestBold(16))
                                    .foregroundColor(Color("textPrimary"))
                            }
                            
                            Slider(value: $viewModel.creditDownPayment, in: 0...(ad.price * 0.9), step: 10)
                                .tint(Color("brandPrimary"))
                                .onChange(of: viewModel.creditDownPayment) { _ in
                                    viewModel.calculateCredit(ad: ad)
                                }
                            
                            HStack {
                                Text("0%").font(.onestMedium(12)).foregroundColor(Color("textTertiary"))
                                Spacer()
                                Text("90%").font(.onestMedium(12)).foregroundColor(Color("textTertiary"))
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Срок, месяцев")
                                .font(.onestSemibold(16))
                                .foregroundColor(Color("textPrimary"))
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(terms, id: \.self) { term in
                                        Button {
                                            viewModel.creditTermMonths = term
                                            viewModel.calculateCredit(ad: ad)
                                        } label: {
                                            Text("\(Int(term))")
                                                .font(.onestSemibold(14))
                                                .frame(width: 60, height: 44)
                                                .background(viewModel.creditTermMonths == term ? Color("brandPrimary") : Color("bgSurface"))
                                                .foregroundColor(viewModel.creditTermMonths == term ? .white : Color("textPrimary"))
                                                .cornerRadius(12)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(Color("separator"), lineWidth: viewModel.creditTermMonths == term ? 0 : 1)
                                                )
                                        }
                                    }
                                }
                            }
                        }
                        
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Ставка")
                                    .font(.onestMedium(12))
                                    .foregroundColor(Color("textSecondary"))
                                
                                HStack {
                                    TextField("14,0", text: $viewModel.creditInterestRate)
                                        .keyboardType(.decimalPad)
                                        .font(.onestBold(18))
                                        .foregroundColor(Color("textPrimary"))
                                    Spacer()
                                    Text("%").foregroundColor(Color("textSecondary"))
                                }
                                .padding()
                                .background(Color("bgInput"))
                                .cornerRadius(12)
                                .onChange(of: viewModel.creditInterestRate) { _ in
                                    viewModel.calculateCredit(ad: ad)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Валюта")
                                    .font(.onestMedium(12))
                                    .foregroundColor(Color("textSecondary"))
                                
                                HStack(spacing: 0) {
                                    currencyButton(title: "BYN")
                                    currencyButton(title: "USD")
                                }
                                .background(Color("bgSurface"))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color("separator"), lineWidth: 1))
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ежемесячный платёж")
                                .font(.onestMedium(12))
                                .foregroundColor(Color("brandPrimary"))
                            
                            Text("≈ \(Int(viewModel.creditMonthlyPayment)) \(viewModel.creditCurrency == "BYN" ? "р." : "$")")
                                .font(.exo(32))
                                .foregroundColor(Color("brandPrimary"))
                            
                            let monthlyInUSD = viewModel.creditMonthlyPayment / (viewModel.creditCurrency == "BYN" ? 3.25 : 1.0)
                            let overpayment = (viewModel.creditMonthlyPayment * viewModel.creditTermMonths) - (ad.price - viewModel.creditDownPayment) * (viewModel.creditCurrency == "BYN" ? 3.25 : 1.0)
                            
                            Text("≈ \(Int(monthlyInUSD)) $ · переплата \(Int(overpayment)) \(viewModel.creditCurrency == "BYN" ? "р." : "$")")
                                .font(.onestMedium(14))
                                .foregroundColor(Color("textSecondary"))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color("brandPrimarySoft"))
                        .cornerRadius(16)
                        
                        Button {
                            showSuccessAlert = true
                        } label: {
                            Text("Оставить заявку в банк")
                                .font(.onestBold(16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("brandPrimary"))
                                .cornerRadius(14)
                        }
                        
                        Text("Расчёт предварительный и не является офертой")
                            .font(.onestMedium(12))
                            .foregroundColor(Color("textTertiary"))
                            .frame(maxWidth: .infinity, alignment: .center)
                        
                        Spacer().frame(height: 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(Color("brandPrimary"))
                }
            }
            .alert("Заявка отправлена", isPresented: $showSuccessAlert) {
                Button("Отлично", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("Ваша заявка в банк успешно оставлена! С вами свяжется менеджер в ближайшее время.")
            }
        }
    }
    
    private func currencyButton(title: String) -> some View {
        Button {
            viewModel.creditCurrency = title
            viewModel.calculateCredit(ad: ad)
        } label: {
            Text(title)
                .font(.onestSemibold(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(viewModel.creditCurrency == title ? Color.white : Color.clear)
                .foregroundColor(viewModel.creditCurrency == title ? Color("textPrimary") : Color("textSecondary"))
                .cornerRadius(10)
                .padding(4)
        }
    }
}
