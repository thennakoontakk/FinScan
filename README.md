# FinScan - iOS/tvOS Expense Tracker

A comprehensive expense tracking application with CoreML receipt scanning for iOS and a focus-friendly dashboard for tvOS, built with SwiftUI and Core Data.

## Features

### iOS App (Part A)
- **Add Expense View**: Form with category picker, amount field, date picker, and notes
- **Receipt Scanning**: CoreML-powered receipt scanning with automatic amount extraction
- **Dashboard**: Navigation stack with expense summary chart and transaction list
- **Swipe-to-delete**: Easy transaction management
- **Charts Framework**: Visual expense breakdown by category

### tvOS App (Part B)
- **Focus-Friendly UI**: Large fonts and tvOS-optimized interface
- **Full-Screen Charts**: Bar chart displaying expense categories
- **Remote Navigation**: Category filtering with focus engine
- **Shared Core Data**: Seamless data synchronization between platforms

## Technical Requirements

- **Xcode 12.5** (compatible with macOS Big Sur 11.0+)
- **iOS 14.0+** / **tvOS 14.0+**
- **Swift 5.4**

## Project Structure

```
FinScan/
├── FinScan.xcdatamodeld/          # Core Data model
├── CoreDataManager.swift          # Shared Core Data manager
├── FinScanApp.swift               # Main app entry point
├── AddExpenseView.swift           # iOS expense entry with scanning
├── ContentView_iOS.swift          # iOS dashboard with charts
├── ContentView_tvOS.swift         # tvOS optimized dashboard
├── Info-iOS.plist                 # iOS app configuration
├── Info-tvOS.plist                # tvOS app configuration
└── project.yml                    # Xcode project generation
```

## Core Data Model

The `Transaction` entity includes:
- `id`: UUID (required)
- `amount`: Double (required)
- `date`: Date (required)
- `category`: String (required)
- `notes`: String (optional)

## Setup Instructions

1. **Open in Xcode 12.5+**
   - Double-click `project.yml` or create new Xcode project
   - Import the source files and Core Data model

2. **Configure Targets**
   - iOS target: Include `AddExpenseView.swift`, `ContentView_iOS.swift`
   - tvOS target: Include `ContentView_tvOS.swift`
   - Shared: All other files

3. **Framework Dependencies**
   - iOS: SwiftUI, CoreData, VisionKit, Vision, Charts
   - tvOS: SwiftUI, CoreData, Charts

4. **Permissions**
   - iOS: Camera access for receipt scanning
   - tvOS: No special permissions required

## Usage

### iOS App
1. Launch FinScan on iPhone/iPad
2. Tap "+" to add new expense
3. Fill form or tap "Scan Receipt" to auto-extract amount
4. View expense summary chart and transaction list
5. Swipe to delete transactions

### tvOS App
1. Launch FinScan on Apple TV
2. Navigate using remote
3. View expense breakdown by category
4. Filter expenses using category buttons
5. Large text optimized for TV viewing

## Receipt Scanning (iOS)

The app uses Vision framework to:
- Scan receipt text using camera
- Extract numerical amounts
- Auto-fill the largest amount found
- Support for various receipt formats

## Compatibility

- **Xcode**: 12.5+
- **macOS**: Big Sur 11.0+
- **iOS**: 14.0+
- **tvOS**: 14.0+
- **Swift**: 5.4+

## Architecture

- **MVVM Pattern**: SwiftUI with ObservableObject
- **Core Data**: Persistent storage with shared manager
- **Platform-Specific UI**: Optimized for iOS and tvOS
- **CoreML Integration**: On-device text recognition
- **Focus Engine**: tvOS navigation support