import SwiftUI

struct SortSheetView: View {
    @Binding var selectedSort: FeedViewModel.SortOption
    var onApply: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color("separator"))
                .frame(width: 40, height: 4)
                .padding(.top, 8)
                .frame(maxWidth: .infinity)
            
            Text("Сортировка")
                .font(.exo(18))
                .foregroundColor(Color("textPrimary"))
                .padding(20)
            
            ForEach(FeedViewModel.SortOption.allCases) { option in
                Button {
                    selectedSort = option
                    onApply()
                    dismiss()
                } label: {
                    HStack {
                        Text(option.rawValue)
                            .font(.onestSemibold(16))
                            .foregroundColor(Color("textPrimary"))
                        Spacer()
                        if selectedSort == option {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color("brandPrimary"))
                        } else {
                            Image(systemName: "circle")
                                .foregroundColor(Color("separator"))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
                Divider().padding(.leading, 20)
            }
            Spacer()
        }
        .background(Color("bgSurface")) 
    }
}

