# Hisaab-Kitaab

A minimalist, offline-first mobile accounting app for managing dealer transactions (credit/debit) with automatic calculations, photo attachments, PDF exports, and an integrated floating calculator.

## Project Overview

**Hisaab-Kitaab** (Hindi: "Accounts") is a Flutter-based mobile application designed to help business owners and dealers track their financial transactions efficiently. The app works completely offline and syncs data to the cloud when internet is available.

## Key Features

### Phase 1 - Core MVP (✅ COMPLETED)
- ✅ Party/Account Management (Add, Edit, Delete, View)
- ✅ Transaction Management (Credit/Payment tracking)
- ✅ Offline-First Architecture (SQLite local storage)
- ✅ Automatic Balance Calculations
- ✅ Search & Sort Functionality
- ✅ Dark & Light Theme Support
- ✅ Party Detail Screen with Tabs
- ✅ Transaction List & History

### Phase 2 - Enhanced Features (✅ COMPLETED)
- ✅ PDF Statement Generation
- ✅ CSV Export Framework
- ✅ Photo/Bill Attachment Service (with compression)
- ✅ Floating Calculator Widget
- ✅ Settings Screen (6 sections)
- ✅ Notifications Service Framework

### Phase 3 - Advanced Features (🔄 IN PROGRESS)
- ✅ Firebase Sync Service Framework (scaffolded)
- 🚀 Firebase Cloud Sync Integration (next)
- 🔔 Payment Reminders & Notifications (ready to integrate)
- 🔐 App Lock (PIN/Fingerprint)
- 📊 Advanced Analytics & Reports
- 🎨 UI Customization Options

## Tech Stack

### Frontend
- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Provider
- **UI**: Material Design 3

### Local Database
- **Primary**: SQLite (sqflite package)

### Cloud Services (Planned)
- **Backend**: Firebase (Firestore + Storage)
- **Authentication**: Firebase Auth

### Key Packages
- `provider`: State management
- `sqflite`: Local database
- `path_provider`: File storage
- `image_picker`: Camera/gallery access
- `pdf`: PDF generation
- `intl`: Date/time formatting
- `connectivity_plus`: Internet status
- `shared_preferences`: App settings

## Project Structure

```
lib/
├── config/
│   └── theme.dart              # App themes (light/dark)
├── models/
│   ├── party.dart              # Party model
│   ├── transaction.dart        # Transaction model
│   └── photo.dart              # Photo model
├── services/
│   ├── database_service.dart   # SQLite operations
│   ├── sync_service.dart       # Cloud sync (planned)
│   ├── pdf_service.dart        # PDF generation (planned)
│   └── photo_service.dart      # Photo management (planned)
├── viewmodels/
│   ├── party_viewmodel.dart    # Party logic
│   ├── transaction_viewmodel.dart # Transaction logic
│   ├── sync_viewmodel.dart     # Sync status
│   └── calculator_viewmodel.dart # Calculator (planned)
├── views/
│   ├── home/
│   │   └── home_screen.dart    # Dashboard
│   ├── parties/
│   │   ├── party_list_screen.dart
│   │   ├── party_detail_screen.dart (planned)
│   │   └── add_party_screen.dart
│   ├── transactions/
│   │   ├── add_transaction_screen.dart (planned)
│   │   ├── transaction_list_screen.dart (planned)
│   │   └── transaction_detail_screen.dart (planned)
│   ├── reports/
│   │   └── reports_screen.dart (planned)
│   ├── settings/
│   │   └── settings_screen.dart (planned)
│   └── widgets/
│       ├── party_card.dart (planned)
│       ├── transaction_card.dart (planned)
│       ├── floating_calculator.dart (planned)
│       └── summary_card.dart (planned)
├── utils/
│   ├── constants.dart          # App constants
│   ├── helpers.dart            # Utility functions
│   └── validators.dart         # Input validation
└── main.dart                   # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / Xcode for emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd Hisaab_Kitaab
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Development Setup

1. **Get Flutter**
   ```bash
   flutter --version
   flutter upgrade
   ```

2. **Create emulator** (if needed)
   ```bash
   flutter emulators
   flutter emulators create --name myemulator
   flutter emulators launch myemulator
   ```

3. **Run on specific device**
   ```bash
   flutter devices
   flutter run -d <device-id>
   ```

## Database Schema

### Parties Table
```sql
CREATE TABLE parties (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT,
  business_name TEXT,
  address TEXT,
  category TEXT,
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  is_deleted INTEGER DEFAULT 0,
  sync_status INTEGER DEFAULT 0
);
```

### Transactions Table
```sql
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  party_id INTEGER NOT NULL,
  type TEXT NOT NULL,              -- 'credit' or 'payment'
  amount REAL NOT NULL,
  date DATE NOT NULL,
  description TEXT,
  payment_method TEXT,             -- 'cash', 'upi', 'cheque', 'bank'
  category TEXT,
  photo_path TEXT,
  photo_cloud_url TEXT,
  balance_after REAL,
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  is_deleted INTEGER DEFAULT 0,
  sync_status INTEGER DEFAULT 0,
  FOREIGN KEY (party_id) REFERENCES parties(id)
);
```

### Photos Table
```sql
CREATE TABLE photos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  transaction_id INTEGER NOT NULL,
  local_path TEXT,
  cloud_url TEXT,
  file_size INTEGER,
  uploaded INTEGER DEFAULT 0,
  created_at TIMESTAMP,
  FOREIGN KEY (transaction_id) REFERENCES transactions(id)
);
```

## Design System

### Colors
- **Primary**: #2196F3 (Blue)
- **Debt**: #F44336 (Red) - Money owed
- **Credit**: #4CAF50 (Green) - Money to receive
- **Background**: #FAFAFA (Light), #121212 (Dark)

### Typography
- **Headlines**: Bold, 20-24sp
- **Body**: Regular, 14-16sp
- **Numbers**: Monospace for better readability

### Icons
- Material Design icons
- Consistent sizing: 24x24dp (standard), 48x48dp (buttons)

## Offline-First Strategy

### How It Works
1. All operations save to SQLite **immediately**
2. UI updates instantly (no server wait)
3. Records marked as "pending sync" (sync_status = 0)
4. Background service syncs when online
5. Mark synced records (sync_status = 1)

### Conflict Resolution
- **Last-write-wins**: Latest timestamp takes precedence
- Keep sync log for debugging

## Testing Checklist

### Functional Tests
- [ ] Add/Edit/Delete party
- [ ] Add/Edit/Delete transaction
- [ ] Calculate balance correctly
- [ ] Search & filter working
- [ ] Offline mode working
- [ ] Sync when online
- [ ] Photos attach properly
- [ ] PDF generation works
- [ ] Share functionality
- [ ] Calculator integration

### Edge Cases
- [ ] No internet connection
- [ ] Large data sets (1000+ parties)
- [ ] Very large amounts
- [ ] Sync conflicts
- [ ] App crash recovery

## Contributing

1. Create a feature branch (`git checkout -b feature/amazing-feature`)
2. Commit your changes (`git commit -m 'Add amazing feature'`)
3. Push to the branch (`git push origin feature/amazing-feature`)
4. Open a Pull Request

## Development Phases

### Phase 1: Core MVP (In Progress)
- Party and transaction management
- Basic UI and navigation
- Offline SQLite storage
- Balance calculations

### Phase 2: Enhanced Features
- Photo attachment
- PDF exports
- Floating calculator
- Advanced filtering

### Phase 3: Cloud Sync
- Firebase integration
- Background sync
- Conflict resolution
- Data backup

### Phase 4: Polish
- Settings and customization
- Notifications
- Performance optimization
- User feedback improvements

## Known Issues & Limitations

- Cloud sync not implemented yet (Phase 3)
- PDF generation pending (Phase 2)
- Floating calculator pending (Phase 2)
- Settings screen pending (Phase 4)
- Dark mode refinements in progress

## Future Enhancements

- Multi-user support
- Advanced reporting
- Data visualization
- Integration with accounting software
- Mobile app on iOS (currently Android-focused)
- Web dashboard

## License

This project is proprietary and confidential.

## Support

For issues, feature requests, or questions:
- Create an issue on GitHub
- Contact: [Your Email]

## Roadmap

- **v1.0** (Current): Core functionality
- **v1.1**: Photo & PDF features
- **v1.2**: Floating calculator
- **v2.0**: Cloud sync & advanced features
- **v2.1**: Settings & customization
- **v3.0**: Analytics & reporting

---

**Last Updated**: November 17, 2025
**Status**: Active Development (Phase 1)
