//
//  ContentView.swift
//  ActivityTrackerClass1
//
//  Created by Lavonde Dunigan on 11/29/25.
//
import SwiftUI

struct ContentView: View {
    @StateObject var motionManager = MotionDataManager()

    var body: some View {
        VStack(spacing: 20) {
            Text("Activity Tracker")
                .font(.title)
                .padding()
            
            Text("Steps: \(motionManager.stepCount)")
            
            Text(String(format: "Distance: %.2f meters", motionManager.distance))
            
            Text(String(format: "Acceleration: x=%.2f, y=%.2f, z=%.2f", motionManager.acceleration.x, motionManager.acceleration.y, motionManager.acceleration.z))
            
            Text(String(format: "Rotation: roll=%.2f, pitch=%.2f, yaw=%.2f", motionManager.rotation.roll, motionManager.rotation.pitch, motionManager.rotation.yaw))
            
            if !motionManager.motivationalMessage.isEmpty {
                Text(motionManager.motivationalMessage)
                    .font(.headline)
                    .foregroundColor(.green)
            }

            if !motionManager.inactivityMessage.isEmpty {
                Text(motionManager.inactivityMessage)
                    .font(.headline)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let radius = size / 2 - 20
            
            ZStack {
                Circle()
                    .stroke(Color.gray, lineWidth: 3)
                
                ForEach(0..<4) { i in
                    let directions = ["E", "S", "W", "N"]
                    let angle = Double(i) * 90.0 * .pi / 180.0
                    
                    Text(directions[i])
                        .position(
                            x: geometry.size.width / 2 + radius * CGFloat(cos(angle)),
                            y: geometry.size.width / 2 + radius * CGFloat(sin(angle)) + 50
                        )
                }
                
                // Needle
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 4, height: radius - 10)
                    .offset(y: -radius / 2)
                    .rotationEffect(.degrees(motionManager.heading))
                    .animation(.easeInOut, value: motionManager.heading)
            }
        }
    }
}

#Preview {
    ContentView()
}
