//
//  SampleView.swift
//  mapsgl-issue-sample
//
//  Created by Mahdi CHTIOUI on 11/11/2025.
//

import SwiftUI
import MapboxMaps
import MapsGLMapbox
import MapsGLMaps
import Combine
internal import MapsGLCore

let xWeatherClientID = "YOUR_CLIENT_ID"
let xWeatherClientSecret = "YOUR_CLIENT_SECRET"
let mapBoxAccessToken = "YOUR_ACCESS_TOKEN"

struct SampleView: View {
    @State private var isWindLayerVisible: Bool = false
    // xWeather data
    @State var mapController: MapboxMapController!
    @State var isWindLayerLoading: Bool = false
    
    @State var eventSubscriptions: Set<AnyCancellable> = []
    
    init() {
        // Set the Mapbox Access Token
        MapboxOptions.accessToken = mapBoxAccessToken
    }
    
    var body: some View {
        let center = CLLocationCoordinate2D(latitude: 37.785834, longitude: -122.406417)
        MapReader { proxy in
            Map(initialViewport: .camera(center: center, zoom: 18, bearing: 0, pitch: 0))
                .mapStyle(.satelliteStreets)
                .overlay(alignment: .center) {
                    if isWindLayerLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .padding()
                            .background(Color(.systemBackground).opacity(0.5))
                            .cornerRadius(8)
                            .shadow(radius: 5)
                            .frame(maxWidth: .infinity)
                            .transition(.opacity)
                    }
                }
                .overlay(alignment: .bottom) {
                    Button(action: {
                        toggleWindLayer()
                    }) {
                        Image(systemName: "wind")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(isWindLayerVisible ? .white : .blue)
                    }
                    .frame(width: 48, height: 48)
                    .background(Color(isWindLayerVisible ? .blue : .white))
                    .cornerRadius(20)
                    .padding(20)
                }
                .onAppear {
                    // Setup map GL for xWeather
                    guard let map = proxy.map else { return }
                    setupMapGLIntegration(with: map)
                }
                .ignoresSafeArea()
        }
    }
    
    func setupMapGLIntegration(with map: MapboxMap) {
        let controller = MapboxMapController(
            map: map,
            window: UIWindow?.none,
            account: XweatherAccount(id: xWeatherClientID, secret: xWeatherClientSecret)
        )
        
        mapController = controller
        
        mapController.onLoadStart.observe {
            print("Map GL is loading")
            self.isWindLayerLoading = true
        }.store(in: &eventSubscriptions)

        mapController.onLoadComplete.observe {
            print("Map GL completed loading")
            self.isWindLayerLoading = false
        }.store(in: &eventSubscriptions)
    }
    
    func toggleWindLayer() {
        if isWindLayerVisible {
            self.mapController.removeWeatherLayer(for: .windParticles)
            isWindLayerVisible = false
        } else {
            openWindLayer()
        }
    }
    
    func openWindLayer() {
        do {
            var layerConfig = MapsGLMaps.WeatherService.WindParticles(service: self.mapController.service)
            layerConfig.layer.paint.particle.density = .normal
            try self.mapController.addWeatherLayer(config: layerConfig)
            isWindLayerVisible = true
        } catch {
            NSLog("Failed to add weather layer: \(error)")
        }
    }
}
