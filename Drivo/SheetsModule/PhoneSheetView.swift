

import SwiftUI

struct PhoneSheetView: View {
    @Binding var isPresented: Bool
    let phoneNumber: String
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color("bgPrimary").ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(phoneNumber)
                            .font(.onestBold(22))
                            .foregroundColor(Color("textPrimary"))
                        
                        Text("Звонить с 9:00 до 21:00")
                            .font(.onestMedium(13))
                            .foregroundColor(Color("textSecondary"))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        let cleanNumber = phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                        if let url = URL(string: "tel://\(cleanNumber)") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .frame(width: 52, height: 52)
                            .background(Color("stateSuccess"))
                            .clipShape(Circle())
                    }
                }
                .padding(20)
                .background(Color("bgSurface"))
                .cornerRadius(16)
                
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "exclamationmark.shield.fill")
                        .foregroundColor(Color("stateWarning"))
                        .font(.system(size: 20))
                    
                    Text("Не переводите предоплату и не сообщайте коды из SMS — так действуют мошенники")
                        .font(.onestSemibold(13))
                        .foregroundColor(Color("stateWarning"))
                        .lineSpacing(2)
                }
                .padding(16)
                .background(Color("stateWarningSoft"))
                .cornerRadius(14)
                
                Spacer()
                
                Button {
                    isPresented = false
                } label: {
                    HStack {
                        Image(systemName: "bubble.left")
                        Text("Написать в чате")
                    }
                    .font(.onestBold(16))
                    .foregroundColor(Color("brandPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("brandPrimarySoft"))
                    .cornerRadius(14)
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 30) 
        }
    }
}
