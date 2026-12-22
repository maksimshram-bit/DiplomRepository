import SwiftUI
import MapKit

struct MapViewScreen: View {
    @ObservedObject var viewModel: AdDetailViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var position: MapCameraPosition
    
    init(viewModel: AdDetailViewModel) {
        self.viewModel = viewModel
        _position = State(initialValue: .region(MKCoordinateRegion(
            center: viewModel.cityCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )))
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
               
                Map(position: $position) {
                    Marker(viewModel.mapCity, coordinate: viewModel.cityCoordinate)
                        .tint(Color("brandPrimary"))
                }
                .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            Button {
                                withAnimation {
                                    position = .region(MKCoordinateRegion(
                                        center: viewModel.cityCoordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                                    ))
                                }
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color("textPrimary"))
                                    .frame(width: 44, height: 44)
                                    .background(Color("bgSurface"))
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                            
                            Button {
                                withAnimation {
                                    position = .region(MKCoordinateRegion(
                                        center: viewModel.cityCoordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                                    ))
                                }
                            } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color("textPrimary"))
                                    .frame(width: 44, height: 44)
                                    .background(Color("bgSurface"))
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                        }
                        .padding(.trailing, 16)
                        .padding(.bottom, 100)
                    }
                }
                
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundColor(Color("brandPrimary"))
                    Text(viewModel.mapCity)
                        .font(.onestSemibold(18))
                        .foregroundColor(Color("textPrimary"))
                    Spacer()
                }
                .padding()
                .background(Color("bgSurface"))
                .cornerRadius(16)
                .padding()
            }
            .navigationTitle("Расположение")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(Color("brandPrimary"))
                }
            }
        }
    }
}
