//
//  MotionDataManager.swift
//  ActivityTrackerClass1
//
//  Created by Lavonde Dunigan on 12/18/25.
//
import Foundation
import CoreMotion
internal import Combine

class MotionDataManager: ObservableObject {
    private var motionManager = CMMotionManager()
    private var pedometer = CMPedometer()
    private var targetSteps: Int = 100
    private var lastActiveTime = Date()
    private let inactivityThreshold: TimeInterval = 60 * 30
    private var nextMilestone = 500
    
    @Published var rotation: (roll: Double, pitch: Double, yaw: Double) = (0, 0, 0)
    @Published var acceleration: (x: Double, y: Double, z: Double) = (0, 0, 0)
    @Published var heading: Double = 0
    @Published var motivationalMessage: String = ""
    @Published var inactivityMessage: String = ""
    
    // These two data variables come from the pedometer
    @Published var stepCount: Int = 0
    @Published var distance: Double = 0
    
    init() {

        #if targetEnvironment(simulator)
        print("Running on simulator → Using mock motion data")
        startFakeData()
        #else
        self.configureCMMotion()
        self.startMotionTracking()
        self.startAccelerationTracking()
        self.startMagnetometerTracking()
        self.startPedometerTracking()
        self.startInactivityMonitor()
        #endif
    }
    
    func startFakeData() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            // Fake rotation
            self.rotation = (
                roll: Double.random(in: -3...3),
                pitch: Double.random(in: -3...3),
                yaw: Double.random(in: -3...3)
            )
            
            // Fake acceleration
            self.acceleration = (
                x: Double.random(in: -1...1),
                y: Double.random(in: -1...1),
                z: Double.random(in: -1...1)
            )
            
            // Fake heading
            self.heading = Double.random(in: 0...360)
            
            // Fake pedometer updates
            self.stepCount += Int.random(in: 5...20)
            self.distance += Double.random(in: 1...5)
            
            // Check user's steps to display a message
            if self.stepCount >= self.nextMilestone {
                self.motivationalMessage = "Great job! You've reached \(self.nextMilestone) steps! 🚀"
                self.nextMilestone += 500
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    self.motivationalMessage = ""
                }
            }
            
            // Update active time
            self.updateLastActiveTime()
        }
    }
    
    func configureCMMotion() {
        motionManager.deviceMotionUpdateInterval = 1
    }
    
    func startMotionTracking() {
        // Start Accelerometer and Gyroscope updates
        motionManager.startDeviceMotionUpdates(to: .main) { motion, _ in // error = _, It's not used.
            // This guard is just checking that motion comes with actual data and not empty or NIL
            if let motion = motion {
                self.rotation = (motion.attitude.roll, motion.attitude.pitch, motion.attitude.yaw) // (x, y, z) or (roll, pitch, yaw)
            }
        }
    }
    
    func startAccelerationTracking () {
        motionManager.startAccelerometerUpdates(to: .main) { data, _ in
                if let data = data {
                self.acceleration = (data.acceleration.x, data.acceleration.y, data.acceleration.z)
            }
        }
    }
    
    func startMagnetometerTracking() {
        motionManager.startMagnetometerUpdates(to: .main) { data, _  in
                if let data = data {
                    let angle = atan2(data.magneticField.x, data.magneticField.y)
                    
                    let degrees = angle * 180 / .pi
                    self.heading = degrees >= 0 ? degrees: 360 + degrees
            }
        }
    }
    
    func startPedometerTracking() {
        if CMPedometer.isStepCountingAvailable() {
            self.pedometer.startUpdates(from: Date()) { data, error in
                if let data = data {
                    DispatchQueue.main.async {
                        let newSteps = data.numberOfSteps.intValue
                        self.stepCount = newSteps

                        // Check user's steps to display a message
                        if newSteps > 0, newSteps % 500 == 0 {
                            self.motivationalMessage = "Great job! You've reached \(newSteps) steps! 🚀"
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                                self.motivationalMessage = ""
                            }
                        }

                        if let distance = data.distance?.doubleValue {
                            self.distance = distance
                        }

                        // Update last activity
                        self.updateLastActiveTime()
                    }
                }
            }
        }
    }
    
    func updateLastActiveTime() {
        self.lastActiveTime = Date()
        self.inactivityMessage = ""
    }
    
    func startInactivityMonitor() {
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            let elapsed = Date().timeIntervalSince(self.lastActiveTime)
            if elapsed >= self.inactivityThreshold {
                self.inactivityMessage = "You've been inactive for a while. Time to move! 💪"
            }
        }
    }
}
