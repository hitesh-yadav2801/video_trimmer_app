# Video Trimmer App

A WhatsApp-style video trimming application built with Flutter. This app allows users to pick videos from their device, trim them to the desired length, and preview the trimmed result.

## Features

### Video Trimmer Package
- ✂️ **Simple Trimming**: Quick and easy video trimming
- 👁️ **Live Preview**: Preview while trimming
- 🎨 **WhatsApp-style UI**: Clean, modern interface
- ⚡ **Lightweight**: Fast and efficient

### Video Editor Package
- ✂️ **Advanced Trimming**: Precise timeline control
- 🔄 **Rotate**: Rotate video 90° left or right
- ✨ **Crop**: Multiple aspect ratios (Free, 1:1, 9:16, 16:9, 4:5)
- 🎬 **Professional Tools**: Complete video editing suite

### Common Features
- 🎥 **Video Selection**: Pick videos from device storage
- 👁️ **Preview Only**: No files saved to device (demo mode)
- 🧹 **Proper Cleanup**: Controllers disposed to prevent background playback
- ⏱️ **Duration Control**: Maximum 60 seconds

## Screens

### Home Screen
Choose between two video editing packages:
1. **Video Editor** - Advanced editing with crop, trim, rotate
2. **Video Trimmer** - Simple, fast trimming

### Video Trimmer Flow
1. **Trimmer Screen**: Trim with visual timeline
2. **Preview Screen**: View trimmed portion

### Video Editor Flow
1. **Editor Screen**: Crop, trim, rotate controls
2. **Preview Screen**: View edited result

## Getting Started

### Prerequisites

- Flutter SDK (3.7.2 or higher)
- Android Studio / Xcode for mobile development
- A physical device or emulator

### Installation

1. Clone this repository:
```bash
git clone <repository-url>
cd video_trimmer_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Dependencies

This project uses the following packages:

- **video_trimmer** (^5.0.0): Simple video trimming (native, no FFmpeg)
- **video_editor** (^3.0.0): Advanced video editing with crop, trim, rotate
- **file_picker** (^8.1.6): File selection from device storage
- **path_provider** (^2.1.5): Access to device storage paths

## Permissions

### Android

The app requires the following permissions (already configured in `AndroidManifest.xml`):

- `READ_EXTERNAL_STORAGE`: Read videos from device storage
- `WRITE_EXTERNAL_STORAGE`: Save trimmed videos
- `READ_MEDIA_VIDEO`: Access video files (Android 13+)

### iOS

For iOS, you need to add the following to your `Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to select videos for trimming</string>
<key>NSCameraUsageDescription</key>
<string>We need access to your camera to record videos</string>
```

## Usage

### Using Video Trimmer
1. **Launch app** → Tap "Video Trimmer" card
2. **Pick video** from device
3. **Adjust trim handles** on timeline
4. **Tap play** to preview selection
5. **Tap "PREVIEW"** to view trimmed portion

### Using Video Editor
1. **Launch app** → Tap "Video Editor" card
2. **Pick video** from device
3. **Use editing tools**:
   - **Crop**: Tap crop icon, select aspect ratio
   - **Rotate**: Tap rotate right/left icons
   - **Trim**: Drag timeline handles
4. **Tap "PREVIEW"** to view edited result

## Customization

### Change Maximum Video Length

In `lib/main.dart`, find the `TrimViewer` widget and modify the `maxVideoLength` parameter:

```dart
maxVideoLength: const Duration(seconds: 60), // Change to your desired length
```

### Modify Theme Colors

The app uses WhatsApp-inspired colors. To customize, modify the theme in `main.dart`:

```dart
theme: ThemeData(
  primaryColor: const Color(0xFF075E54), // WhatsApp green
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF075E54),
    primary: const Color(0xFF075E54),
    secondary: const Color(0xFF25D366), // WhatsApp light green
  ),
),
```

## Project Structure

```
lib/
├── main.dart                                    # App entry & home screen
└── screens/
    ├── video_trimmer_screen.dart               # Video trimmer editing
    ├── video_trimmer_preview_screen.dart       # Trimmer preview
    ├── video_editor_screen.dart                # Video editor editing
    └── video_editor_preview_screen.dart        # Editor preview
```

### Code Organization

- **Clean separation**: Each package has its own screen files
- **Reusable components**: Shared UI elements in main.dart
- **Proper disposal**: All controllers properly cleaned up
- **Type safety**: Strong typing throughout

## Troubleshooting

### Video not loading
- Ensure you have granted storage permissions
- Check that the video format is supported (MP4, MOV, etc.)

### Video keeps playing in background
- This should not happen - the app properly disposes video controllers
- If it does, please report as a bug

### App crashes on Android
- Make sure you're running on Android 5.0 (API 21) or higher
- Check that all permissions are properly configured

## Known Limitations

- Maximum video length is configurable but defaults to 60 seconds
- Some video codecs may not be supported on all devices
- Videos are NOT saved to device - this is a demo app for preview only
- Large video files may take longer to load

## Future Enhancements

- [ ] Add video filters and effects
- [ ] Support for multiple video formats
- [ ] Cloud storage integration
- [ ] Video compression options
- [ ] Social media sharing
- [ ] Video rotation and cropping

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Acknowledgments

- [video_trimmer](https://pub.dev/packages/video_trimmer) package by Souvik Biswas
- [file_picker](https://pub.dev/packages/file_picker) package
- WhatsApp for UI/UX inspiration

## Support

If you encounter any issues or have questions, please file an issue on the GitHub repository.

---

Made with ❤️ using Flutter
