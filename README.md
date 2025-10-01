# Gudangin

A Flutter application for warehouse inventory management using the EL-UHF-RH03 RFID reader hardware.

## Enhanced Features

This project enhances the basic flutter_uhf_rh03 application to fully utilize the capabilities of the EL-UHF-RH03 RFID reader hardware.

### Enhancements Completed

1. **Modern UI Design**

   - Completely redesigned inventory page with better tag visualization
   - Enhanced settings page with more options and better user experience
   - Added signal strength indicators and visualization
   - Improved layout and spacing throughout the app

2. **Extended Reader Functionality**

   - Added support for tag memory operations (read/write)
   - Added support for tag locking and killing
   - Added device temperature monitoring
   - Added frequency region configuration

3. **Improved User Interactions**
   - Added tag action modal with operation options
   - Enhanced power control with continuous slider
   - Added informative tooltips and helper text
   - Implemented proper loading and error states

## Implementation Details

The following key files have been updated:

- `lib/pages/inventory_page.dart` - Enhanced inventory page with better UI and tag operations
- `lib/pages/settings_page.dart` - Enhanced settings page with more configuration options
- `lib/cubits/reader_cubit/reader_cubit.dart` - Extended with additional reader operations
- `lib/cubits/reader_cubit/reader_state.dart` - Added new states for additional operations

## Native API Implementation Status

While the Flutter side of the application has been enhanced with new functionality, the native (Android) side still needs implementation. The following features need native implementation:

- Tag memory read/write operations
- Tag lock/kill operations
- Temperature reading
- Frequency region configuration

See the `NATIVE_IMPLEMENTATION_GUIDE.md` file for detailed implementation instructions.

### Internationalization

The application now supports both Indonesian and English languages:

1. **Default Language**

   - The default language is set to Indonesian
   - Technical terms like "print", "upload", "download", etc. remain in English

2. **Language Selection**

   - Users can switch between Indonesian and English in the Settings page
   - Language preference is saved and persists between app restarts

3. **Implementation Details**
   - Localization is implemented using Flutter's intl package
   - Translation files are located in `lib/l10n/` directory
   - See `INTERNATIONALIZATION_GUIDE.md` for implementation details

## Next Steps

1. **Implement Native Side**

   - Follow the instructions in `NATIVE_IMPLEMENTATION_GUIDE.md` to implement the native functions
   - Test each operation with the hardware

2. **Add Additional Features**

   - Persistent settings storage
   - Export tag data to CSV or other formats
   - Batch operations on multiple tags
   - Filter and search functionality for tags

3. **Optimization**
   - Performance improvements for large tag lists
   - Battery optimization for mobile devices
   - Localization for multiple languages

## How to Use

1. Start the app - the home screen shows the inventory page
2. Use the "Start Scan" button to begin scanning for RFID tags
3. Tap on any discovered tag to see available operations (read, write, lock, kill)
4. Access the settings page to configure reader power, frequency region, etc.

## Note on Implementation

The current implementation includes mock functionality for operations that require native implementation. These will show success dialogs but don't actually perform the operations until the native side is implemented.

## Getting Started with Development

This project uses Flutter's standard development workflow:

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Build the app
flutter build apk
```

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
