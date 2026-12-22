import SwiftUI
import Kingfisher

struct FullScreenGalleryView: View {
    let images: [String]
    @State var currentIndex: Int
    @Environment(\.dismiss) var dismiss
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var isDraggingDown = false
    
    init(images: [String], initialIndex: Int) {
        self.images = images
        self._currentIndex = State(initialValue: initialIndex)
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.03).ignoresSafeArea()
            
            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color("textPrimary").opacity(0.4))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("\(currentIndex + 1) / \(images.count)")
                        .font(.onestBold(16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button { } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color("textPrimary").opacity(0.4))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                TabView(selection: $currentIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, urlStr in
                        KFImage(URL(string: urlStr))
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(index == currentIndex ? scale : 1.0)
                            .offset(index == currentIndex ? offset : .zero)
                            .tag(index)
                            .onTapGesture(count: 2) {
                                withAnimation(.spring()) {
                                    if scale > 1.0 {
                                        scale = 1.0
                                        lastScale = 1.0
                                        offset = .zero
                                        lastOffset = .zero
                                    } else {
                                        scale = 2.5
                                        lastScale = 2.5
                                    }
                                }
                            }
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        if scale > 1.0 {
                                            offset = CGSize(
                                                width: lastOffset.width + value.translation.width,
                                                height: lastOffset.height + value.translation.height
                                            )
                                        }
                                    }
                                    .onEnded { _ in
                                        if scale > 1.0 {
                                            lastOffset = offset
                                        }
                                    },
                                including: scale > 1.0 ? .all : .subviews
                            )
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .onChange(of: currentIndex) { _ in
                    withAnimation {
                        scale = 1.0
                        lastScale = 1.0
                        offset = .zero
                        lastOffset = .zero
                    }
                }
                
                Text("Двойной тап — увеличить · свайп вниз — закрыть")
                    .font(.onestMedium(12))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 20)
                
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(images.enumerated()), id: \.offset) { index, urlStr in
                                KFImage(URL(string: urlStr))
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 45)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(currentIndex == index ? Color.white : Color.clear, lineWidth: 2)
                                    )
                                    .onTapGesture {
                                        withAnimation { currentIndex = index }
                                    }
                                    .id(index)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .onChange(of: currentIndex) { newIndex in
                        withAnimation { proxy.scrollTo(newIndex, anchor: .center) }
                    }
                }
                .frame(height: 60)
                .padding(.bottom, 40)
            }
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    if scale == 1.0 && value.translation.height > 0 && abs(value.translation.height) > abs(value.translation.width) {
                        isDraggingDown = true
                    }
                }
                .onEnded { value in
                    if scale == 1.0 && isDraggingDown && value.translation.height > 100 {
                        dismiss()
                    }
                    isDraggingDown = false
                }
        )
    }
}

