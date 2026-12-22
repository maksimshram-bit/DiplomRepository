import SwiftUI

struct ReportSheetView: View {
    let adId: String
    @Environment(\.dismiss) var dismiss
    
    let reasons = [
        "Машина уже продана",
        "Неверная цена",
        "Неверные характеристики",
        "Фото не соответствуют",
        "Мошенничество",
        "Другое"
    ]
    
    @State private var selectedReason: String = ""
    @State private var comment: String = ""
    @State private var isSubmitting = false
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Пожаловаться")
                                .font(.exo(22))
                                .foregroundColor(Color("textPrimary"))
                            
                            Text("Модераторы проверят объявление в течение суток")
                                .font(.onestMedium(12))
                                .foregroundColor(Color("textSecondary"))
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 16)
                        
                        VStack(spacing: 0) {
                            ForEach(reasons, id: \.self) { reason in
                                Button {
                                    selectedReason = reason
                                } label: {
                                    HStack {
                                        Text(reason)
                                            .font(.onestSemibold(15))
                                            .foregroundColor(Color("textPrimary"))
                                        
                                        Spacer()
                                        
                                        Image(systemName: selectedReason == reason ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                            .foregroundColor(selectedReason == reason ? Color("brandPrimary") : Color("textTertiary").opacity(0.5))
                                    }
                                    .padding(.vertical, 16)
                                    .padding(.horizontal, 20)
                                    .background(Color("bgSurface"))
                                }
                                Divider().padding(.leading, 20)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            TextEditor(text: $comment)
                                .frame(height: 80)
                                .padding(10)
                                .background(Color("bgSurface"))
                                .cornerRadius(14)
                                .foregroundColor(Color("textPrimary"))
                                .font(.onestMedium(14))
                                .overlay(
                                    Text(comment.isEmpty ? "Просит предоплату на карту до осмотра" : "")
                                        .foregroundColor(Color("textTertiary"))
                                        .padding(.leading, 14)
                                        .padding(.top, 18)
                                        .opacity(comment.isEmpty ? 1 : 0),
                                    alignment: .topLeading
                                )
                        }
                        .padding(20)
                        
                        Spacer().frame(height: 100)
                    }
                }
                
                VStack {
                    Button {
                        submitReport()
                    } label: {
                        if isSubmitting {
                            ProgressView().tint(.white)
                        } else {
                            Text("Отправить жалобу")
                                .font(.onestBold(16))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(selectedReason.isEmpty ? Color("textTertiary") : Color("brandPrimary"))
                    .cornerRadius(14)
                    .disabled(selectedReason.isEmpty || isSubmitting)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .background(Color("bgPrimary"))
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(Color("textPrimary"))
                    }
                }
            }
            .alert("Жалоба отправлена", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) { dismiss() }
            } message: {
                Text("Спасибо! Мы проверим объявление в ближайшее время.")
            }
        }
    }
    
    private func submitReport() {
        guard !selectedReason.isEmpty else { return }
        isSubmitting = true
        
        ReportService.shared.submitReport(adId: adId, reason: selectedReason, comment: comment) { error in
            DispatchQueue.main.async {
                isSubmitting = false
                if error == nil {
                    showSuccessAlert = true
                } else {
                    print("Ошибка отправки: \(error?.localizedDescription ?? "")")
                }
            }
        }
    }
}
