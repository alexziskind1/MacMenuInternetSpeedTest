//
//  MacMenuInternetSpeedTestApp.swift
//  MacMenuInternetSpeedTest
//
//  Created by Alexander Ziskind on 8/26/25.
//

import SwiftUI
import AppKit

@main
struct MacMenuInternetSpeedTestApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var resultsMenuItem: NSMenuItem?
    var isTestRunning = false
    var continuousTestTimer: Timer?
    var testStartTime: Date?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create the status item in the menu bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Set the menu bar icon (using a system symbol)
            button.image = NSImage(systemSymbolName: "speedometer", accessibilityDescription: "MacMenuInternetSpeedTest")
            button.image?.size = NSSize(width: 16, height: 16)
            button.image?.isTemplate = true
        }
        
        // Create the menu
        let menu = NSMenu()
        menu.autoenablesItems = false // Prevent automatic enabling/disabling
        menu.delegate = self // Set delegate to handle menu opening
        
        // Add results menu item (shows speed test results or status)
        resultsMenuItem = NSMenuItem(title: "Click to test speed...", action: nil, keyEquivalent: "")
        resultsMenuItem?.isEnabled = false
        menu.addItem(resultsMenuItem!)
        
        // Add separator
        menu.addItem(NSMenuItem.separator())
        
        // Add "Quit" menu item
        let quitMenuItem = NSMenuItem(title: "Quit the app", action: #selector(quitApp), keyEquivalent: "q")
        quitMenuItem.target = self
        menu.addItem(quitMenuItem)
        
        // Set the menu for the status item
        statusItem?.menu = menu
        
        // Hide the dock icon since this is a menu bar only app
        NSApp.setActivationPolicy(.accessory)
    }
    
    @objc func quitApp() {
        continuousTestTimer?.invalidate()
        NSApplication.shared.terminate(nil)
    }
    
    @objc func runSpeedTest() {
        guard !isTestRunning else { return }
        
        isTestRunning = true
        testStartTime = Date()
        
        // Show "Testing..." in results menu item immediately
        resultsMenuItem?.title = "⏱️ Testing..."
        
        // Stop any existing timer
        continuousTestTimer?.invalidate()
        
        // Run initial quick test
        performSpeedTest { [weak self] result in
            DispatchQueue.main.async {
                // Show initial result quickly
                self?.updateResultsInMenu(result, isInitial: true)
                
                // Start continuous testing for 5 more seconds
                self?.startContinuousTesting()
            }
        }
    }
    
    private func performSpeedTest(completion: @escaping (SpeedTestResult) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let startTime = Date()
            
            // Test download speed only for now
            self.testDownloadSpeedProgressive { downloadSpeed in
                // Comment out upload test for speed
                // self.testUploadSpeedProgressive { uploadSpeed in
                    let result = SpeedTestResult(
                        downloadSpeed: downloadSpeed,
                        uploadSpeed: 0.0, // uploadSpeed,
                        testDuration: Date().timeIntervalSince(startTime)
                    )
                    completion(result)
                // }
            }
        }
    }
    
    private func testDownloadSpeedProgressive(completion: @escaping (Double) -> Void) {
        // Optimized for 1-second results - smaller files, fewer streams
        let testURLs = [
            "https://speed.cloudflare.com/__down?bytes=5242880",   // 5MB
            "https://speed.cloudflare.com/__down?bytes=5242880"    // 5MB
        ]
        
        var totalBytes: Double = 0
        var completedTests = 0
        
        let group = DispatchGroup()
        let lock = NSLock()
        
        let overallStartTime = CFAbsoluteTimeGetCurrent()
        
        // Run 2 concurrent 5MB downloads for fast results
        for url in testURLs {
            group.enter()
            self.performSingleDownloadTest(url: url) { bytes, duration, success in
                if success {
                    lock.lock()
                    totalBytes += bytes
                    completedTests += 1
                    lock.unlock()
                }
                group.leave()
            }
        }
        
        group.notify(queue: .global()) {
            let overallDuration = CFAbsoluteTimeGetCurrent() - overallStartTime
            
            if completedTests > 0 && overallDuration > 0.1 {
                let speedBps = totalBytes / overallDuration
                let speedMbps = (speedBps * 8) / 1_000_000
                completion(speedMbps)
            } else {
                completion(0.0)
            }
        }
    }
    
    private func performSingleDownloadTest(url: String, completion: @escaping (Double, Double, Bool) -> Void) {
        guard let testURL = URL(string: url) else {
            completion(0, 0, false)
            return
        }
        
        var request = URLRequest(url: testURL)
        request.timeoutInterval = 5.0 // Very short timeout for speed
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            let endTime = CFAbsoluteTimeGetCurrent()
            let duration = endTime - startTime
            
            guard let data = data,
                  error == nil,
                  let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200,
                  duration > 0.01 else {
                completion(0, 0, false)
                return
            }
            
            completion(Double(data.count), duration, true)
        }
        task.resume()
    }
    
    private func testUploadSpeedProgressive(completion: @escaping (Double) -> Void) {
        // Match Google's upload approach - multiple large concurrent uploads
        let testSize = 16777216 // 16MB per upload stream
        let numberOfStreams = 3
        
        var totalBytes: Double = 0
        var completedTests = 0
        
        let group = DispatchGroup()
        let lock = NSLock()
        
        let overallStartTime = CFAbsoluteTimeGetCurrent()
        
        // Run multiple concurrent large uploads
        for i in 0..<numberOfStreams {
            group.enter()
            self.performSingleUploadTest(dataSize: testSize) { speed, bytes, duration in
                if speed > 0 {
                    lock.lock()
                    totalBytes += bytes
                    completedTests += 1
                    lock.unlock()
                }
                group.leave()
            }
        }
        
        group.notify(queue: .global()) {
            let overallDuration = CFAbsoluteTimeGetCurrent() - overallStartTime
            
            if completedTests > 0 && overallDuration > 0.5 {
                let speedBps = totalBytes / overallDuration
                let speedMbps = (speedBps * 8) / 1_000_000
                completion(speedMbps) // Remove cap to see true speed
            } else {
                completion(0.0)
            }
        }
    }
    
    private func performSingleUploadTest(dataSize: Int, completion: @escaping (Double, Double, Double) -> Void) {
        // Create random data for realistic upload test
        var testData = Data(count: dataSize)
        testData.withUnsafeMutableBytes { bytes in
            _ = SecRandomCopyBytes(kSecRandomDefault, dataSize, bytes.bindMemory(to: UInt8.self).baseAddress!)
        }
        
        guard let testURL = URL(string: "https://httpbin.org/post") else {
            completion(0.0, 0.0, 0.0)
            return
        }
        
        var request = URLRequest(url: testURL)
        request.httpMethod = "POST"
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0 // Longer timeout for large uploads
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let task = URLSession.shared.uploadTask(with: request, from: testData) { _, response, error in
            let endTime = CFAbsoluteTimeGetCurrent()
            let duration = endTime - startTime
            
            if error == nil,
               let httpResponse = response as? HTTPURLResponse,
               httpResponse.statusCode == 200,
               duration > 0.1 {
                
                let speedBps = Double(testData.count) / duration
                let speedMbps = (speedBps * 8) / 1_000_000
                completion(speedMbps, Double(testData.count), duration)
            } else {
                completion(0.0, 0.0, 0.0)
            }
        }
        task.resume()
    }
    
    private func updateResultsInMenu(_ result: SpeedTestResult, isInitial: Bool = false) {
        let elapsed = testStartTime?.timeIntervalSinceNow ?? 0
        let totalElapsed = abs(elapsed)
        
        if isInitial {
            let resultText = "📊 \(String(format: "%.0f", result.downloadSpeed)) Mbps • updating..."
            resultsMenuItem?.title = resultText
        } else {
            let resultText = "📊 \(String(format: "%.0f", result.downloadSpeed)) Mbps • \(String(format: "%.1f", totalElapsed))s"
            resultsMenuItem?.title = resultText
        }
        
        // Force menu to update while open
        if let menu = statusItem?.menu {
            menu.update()
            
            // Force a visual refresh by briefly changing and restoring enabled state
            let wasEnabled = resultsMenuItem?.isEnabled ?? false
            resultsMenuItem?.isEnabled = !wasEnabled
            resultsMenuItem?.isEnabled = wasEnabled
        }
    }
    
    private func startContinuousTesting() {
        var testCount = 0
        let maxTests = 5 // 5 more seconds of testing
        
        continuousTestTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            testCount += 1
            
            if testCount > maxTests {
                // Finished continuous testing
                timer.invalidate()
                self?.isTestRunning = false
                return
            }
            
            // Run another quick test
            self?.performSpeedTest { [weak self] result in
                DispatchQueue.main.async {
                    self?.updateResultsInMenu(result, isInitial: false)
                    
                    if testCount >= maxTests {
                        self?.isTestRunning = false
                    }
                }
            }
        }
    }
}

// MARK: - NSMenuDelegate
extension AppDelegate: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // Run speed test automatically when menu opens (if not already running)
        if !isTestRunning {
            runSpeedTest()
        }
    }
    
    func menuDidClose(_ menu: NSMenu) {
        // Optional: Stop continuous testing when menu closes
        // Uncomment if you want to stop testing when menu is closed
        // continuousTestTimer?.invalidate()
        // isTestRunning = false
    }
}

struct SpeedTestResult {
    let downloadSpeed: Double // Mbps
    let uploadSpeed: Double   // Mbps
    let testDuration: TimeInterval // seconds
}
