//
//  ContentView.swift
//  mapsgl-issue-sample
//
//  Created by Mahdi CHTIOUI on 11/11/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            NavigationView {
                VStack {
                    Text("MapsGL Issue Sample")
                    NavigationLink(destination: SampleView()) {
                        Text("Open MapBox")
                    }
                }
            }
        }
        .padding()
    }
}
