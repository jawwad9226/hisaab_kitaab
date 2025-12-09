# Hisaab-Kitaab - Quick Start Guide

## 🚀 Getting Started in 5 Minutes

### 1. Prerequisites
Ensure you have Flutter 3.x installed:
```bash
flutter --version
# Output should show: Flutter 3.x.x
```

### 2. Setup Project
```bash
cd /home/jawwad-linux/Documents/Hisaab_Kitaab
flutter pub get
```

### 3. Run the App
```bash
flutter run
```

### 4. Test the App
**On Home Screen:**
1. ✅ You'll see summary cards (Total Balance, You Owe, They Owe)
2. ✅ Click "Add Party" to create your first party
3. ✅ Go to "View All" to see the parties list

**Adding a Party:**
1. Fill in party name (required)
2. Add optional: phone, business name, address
3. Select category (Supplier/Vendor/Customer/Other)
4. Click "Add Party"

**Managing Transactions:**
1. Tap on a party to see details
2. Click "Add Credit" or "Add Payment"
3. Enter amount, date, and description
4. Save transaction
5. Balance updates automatically!

---

## 📱 Main Features Demo

### Home Screen
- **Summary Cards**: See your overall balance at a glance
- **Quick Actions**: Fast buttons for common tasks
- **Recent Parties**: View parties with non-zero balance
- **Sync Status**: See if data is synced

### Party Management
- **List View**: See all your parties with search
- **Detail View**: Complete party information
- **Transactions Tab**: All transactions for party
- **Summary Tab**: Balance breakdown

### Transactions
- **Add Credit**: Record goods/services you received
- **Add Payment**: Record payments you made
- **History**: See all transactions in chronological order
- **Filter**: View by type (all/credit/payment)

### Calculator
- **Floating Button**: Access from any screen
- **Basic Operations**: +, -, ×, ÷
- **Memory Functions**: M+, M-, MR, MC
- **Quick Copy**: Copy results to clipboard

### Settings
- **Business Profile**: Set your business details
- **Theme & Language**: Customize appearance
- **Sync Settings**: Control data synchronization
- **Security**: App lock and balance hiding
- **Data Management**: Backup and restore

---

## 🎯 Common Tasks

### Add a New Party
```
Home → "Add Party" button → Fill form → Save
```

### Record a Purchase (Credit/Udhaar)
```
Home → Party card → "Add Credit" → Enter amount → Save
```

### Make a Payment
```
Home → Party card → "Add Payment" → Enter amount → Save
```

### Check Party Balance
```
Home → Party card → View in header (Red = You owe, Green = They owe)
```

### Search for a Party
```
Parties tab → Search bar → Type name → View results
```

### View Transaction History
```
Party Detail → Transactions tab → See all transactions
```

### Use Calculator
```
Any screen → Floating calculator button (bottom-right) → Calculate
```

### Generate PDF Statement
```
Party Detail → "Statement" button (coming soon)
```

---

## 🛠 Settings Configuration

### Theme
- **Light Mode**: White background, dark text
- **Dark Mode**: Dark background, light text
- **System**: Follows device settings

### Language
- **English**: Full English interface
- **Hindi**: Hindi translations (coming soon)

### Sync
- **Auto Sync**: Automatic background sync when online
- **WiFi Only**: Only sync on WiFi connection
- **Manual**: Sync only when you tap sync button

### Security
- **App Lock**: Enable PIN/Fingerprint (coming soon)
- **Hide Balances**: Hide amounts on home screen

---

## 💾 Data Storage

### Local Database
All your data is stored **locally on your device**:
- Parties information
- All transactions
- Photos and attachments
- Sync logs

### Cloud Backup (Coming Soon)
- Optional cloud sync
- Automatic backups
- Data recovery
- Multi-device sync

---

## ⚠️ Important Notes

### Offline First
- ✅ App works completely offline
- ✅ All changes saved locally immediately
- ✅ No internet needed for basic operations
- ⏳ Cloud sync will be optional when implemented

### Balance Calculation
- Automatically recalculated when transactions added/edited/deleted
- "Red" = You owe money to party
- "Green" = Party owes money to you

### Data Safety
- ✅ All data stored locally on your device
- ✅ No data sent anywhere without your permission
- ✅ Easy backup/restore (coming soon)

---

## 🐛 Troubleshooting

### App Won't Start
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Database Errors
```bash
# Reset database
adb shell rm /data/data/com.example.hisaab_kitaab/databases/hisaab_kitaab.db
flutter run
```

### UI Not Responsive
```bash
# Rebuild widgets
# Hot reload: Press 'R' in terminal
# Full rebuild: Press 'R' twice or restart app
```

### Memory Issues
```bash
# Restart app
# Clear cache in Settings
```

---

## 📋 Feature Status

### ✅ Working Now
- Add/Edit/Delete parties
- Add/Edit/Delete transactions
- View all parties and transactions
- Automatic balance calculation
- Search and filter
- Dark/Light theme
- Floating calculator
- Settings screen

### 🔄 In Development
- Photo attachment
- PDF statement generation
- CSV export
- Photo gallery

### ⏳ Coming Soon
- Cloud sync (Firebase)
- Payment reminders
- Push notifications
- App lock
- Advanced analytics

---

## 🎓 Tips & Tricks

### Quick Balance Check
Tap any party card to see current balance in header

### Fast Transaction Entry
Use calculator for quick calculations while entering amounts

### Organize Parties
Use categories (Supplier/Vendor/Customer) to organize

### Easy Contact
Tap phone icon in party detail to call directly

### Dark Mode for Night
Settings → Theme → Dark (better for night use)

---

## 📞 Support

### Can't find something?
1. Check the home screen for quick action buttons
2. Tap on party cards to see more details
3. Use search to find specific parties
4. Refer to settings for customization options

### Report Issues
- Check DEVELOPMENT.md for known issues
- Test with sample data first
- Document steps to reproduce

---

## 🎉 You're Ready!

Start using Hisaab-Kitaab:
1. Add your business details in Settings
2. Add your first party
3. Record your first transaction
4. Watch the balance update automatically
5. Enjoy hassle-free accounting! 📊

---

**Happy Accounting! 🎯**

Questions? Check README.md or DEVELOPMENT.md for more details.
