# LocalReader

[![Flutter CI](https://github.com/FengZi-lv/localreader/workflows/Flutter%20CI/badge.svg)](https://github.com/FengZi-lv/localreader/actions)

A cross-platform Flutter application for downloading and reading online novels locally.

## Features

- 📚 Download novels from various online sources
- 🔍 Automatic chapter detection and catalog parsing
- 📥 Background task management for downloads
- 💾 Local storage for offline reading
- 🎨 Modern, intuitive user interface
- 🖥️ Cross-platform support (Windows, macOS, Linux)

## Getting Started

### Prerequisites

- Flutter SDK (>=3.2.5 <4.0.0)
- Dart SDK
- Platform-specific requirements:
  - **Windows**: Visual Studio 2022 or later
  - **macOS**: Xcode
  - **Linux**: GTK 3.0+ development libraries

### Installation

1. Clone the repository:
```bash
git clone https://github.com/FengZi-lv/localreader.git
cd localreader
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

## Building

### Build for specific platform:

```bash
# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Linux
flutter build linux --release
```

## Project Structure

```
lib/
├── core/           # Core utilities and constants
├── models/         # Data models
├── services/       # Business logic services
├── widgets/        # Reusable widgets
├── main.dart       # Application entry point
├── *_page.dart     # UI pages
└── *_helper.dart   # Helper classes
```

## Testing

Run all tests:
```bash
flutter test
```

Run tests with coverage:
```bash
flutter test --coverage
```

## Code Quality

Run code analysis:
```bash
flutter analyze
```

Format code:
```bash
dart format .
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with [Flutter](https://flutter.dev/)
- Uses [Provider](https://pub.dev/packages/provider) for state management
- WebDriver integration for web scraping

## Support

For issues, questions, or contributions, please visit the [GitHub repository](https://github.com/FengZi-lv/localreader).

