# MacMenuInternetSpeedTest

![macOS](https://img.shields.io/badge/macOS-15.2+-blue)
![Swift](https://img.shields.io/badge/Swift-5.0-orange)
![Xcode](https://img.shields.io/badge/Xcode-16.0+-blue)

A lightweight macOS menu bar application that provides quick internet speed testing right from your menu bar. No need to open a browser or navigate to speed test websites - get your internet speed instantly with a single click.

## 🚀 Features

- **Menu Bar Integration**: Lives in your macOS menu bar for instant access
- **Quick Speed Tests**: Fast download speed testing optimized for 1-second results
- **Background App**: Runs as a menu bar-only app (no dock icon)
- **Real-time Results**: Shows speed test results directly in the menu
- **Continuous Testing**: Provides progressive results for more accurate measurements
- **System Icon**: Uses native macOS speedometer icon for consistent look

## 📱 Screenshots

*Menu bar icon with speedometer symbol*

*Speed test results displayed in dropdown menu*

## 🛠 Requirements

- macOS 15.2 or later
- Xcode 16.0 or later (for building from source)
- Internet connection (obviously! 😄)

## 📦 Installation

### Option 1: Download Release (Coming Soon)
1. Download the latest release from the [Releases](../../releases) page
2. Drag `MacMenuInternetSpeedTest.app` to your Applications folder
3. Launch the app - it will appear in your menu bar

### Option 2: Build from Source
1. Clone this repository:
   ```bash
   git clone https://github.com/yourusername/MacMenuInternetSpeedTest.git
   cd MacMenuInternetSpeedTest
   ```

2. Open the project in Xcode:
   ```bash
   open MacMenuInternetSpeedTest.xcodeproj
   ```

3. Build and run the project (⌘+R)

## 🔧 Usage

1. **Launch the app** - Look for the speedometer icon in your menu bar
2. **Click the icon** - Opens the dropdown menu
3. **Run a test** - Click "Click to test speed..." to start a speed test
4. **View results** - Download speed results appear in real-time
5. **Quit** - Use "Quit the app" or press ⌘+Q

### Menu Options
- **Speed Test Results**: Shows current/last test results or prompts to start a test
- **Quit the app**: Closes the application

## ⚡ How It Works

The app performs optimized speed tests using:
- **Multiple concurrent downloads** from Cloudflare's speed test servers
- **Progressive measurement** for more accurate results
- **Optimized file sizes** (5MB downloads) for quick 1-second tests
- **Real-time updates** showing speed as the test progresses

## 🏗 Architecture

- **SwiftUI** + **AppKit** hybrid approach
- **NSStatusItem** for menu bar integration
- **URLSession** for network requests
- **Concurrent download streams** for accurate speed measurement
- **Background queue processing** to keep UI responsive

## 🛣 Roadmap

- [ ] Upload speed testing
- [ ] Historical speed tracking
- [ ] Customizable test intervals
- [ ] Speed test notifications/alerts
- [ ] Export speed test history
- [ ] Multiple server locations
- [ ] Network quality indicators (ping, jitter)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Cloudflare](https://speed.cloudflare.com/) for providing the speed test infrastructure
- Apple for the excellent SwiftUI and AppKit frameworks
- The open-source community for inspiration and best practices

## 🐛 Known Issues

- Upload speed testing is currently disabled for faster results
- Limited to download speed testing only
- Requires internet connection (obviously, but worth mentioning!)

## 📞 Support

If you encounter any issues or have feature requests:
1. Check the [Issues](../../issues) page
2. Create a new issue with detailed information
3. Include your macOS version and any relevant error messages

---

**Made with ❤️ for the macOS community**
