# Quick Start Guide - Local Variables UI Version

## 🚀 Get Started in 3 Steps

### Step 1: Update Dependencies
```bash
cd citizen_connect-main
flutter pub get
```

### Step 2: Run the App
```bash
flutter run
```

### Step 3: Login with Demo Credentials
```
Email: citizen@example.com
Password: 1234
```

---

## 📝 Available Demo Users

| Email | Password | Role | Name |
|-------|----------|------|------|
| citizen@example.com | 1234 | Citizen | John Citizen |
| traffic@example.com | 1234 | Department | Traffic Police |
| hygiene@example.com | 1234 | Department | City Hygiene |
| admin@example.com | 1234 | Admin | Admin User |

---

## 🎯 What You Can Do

### As a Citizen:
- View pending complaints
- File new complaints
- Check complaint status
- View department information
- Browse complaint categories

### As a Department:
- View complaints assigned to department
- Update complaint status
- Manage complaint categories
- View analytics
- Check warnings

### As an Admin:
- View all complaints from all departments
- View all citizens and departments
- Send warnings to departments
- View system analytics
- Generate reports

---

## 💾 Mock Data Available

### Sample Complaints:
1. **Pothole on Main Street** - Status: In Progress
   - Department: Traffic Police
   - Category: Infrastructure
   - Location: 123 Main Street, Karachi

2. **Garbage Accumulation** - Status: Pending
   - Department: City Hygiene
   - Category: Cleanliness
   - Location: Park Road, Karachi

3. **Broken Traffic Light** - Status: Resolved
   - Department: Traffic Police
   - Category: Traffic
   - Location: Beach Road, Karachi

### Categories:
- Traffic
- Cleanliness
- Infrastructure
- Water
- Electricity

---

## 🔑 Key Features Working

✅ Authentication (Login/Logout)
✅ Role-based Navigation
✅ Complaint Management
✅ Department Management
✅ Analytics & Reports
✅ Multi-language (English/Urdu)
✅ Complaint Filtering
✅ Complaint Details
✅ Profile Management

---

## 📱 Screen Guide

### Public Screens (Before Login):
- Landing Screen
- Login Screen
- Signup Screen
- Forgot Password Screen

### Citizen Screens:
- Citizen Home (my complaints)
- New Complaint Screen
- All Complaints
- Complaint Details
- How to File
- Profile Screen

### Department Screens:
- Department Home
- Department Complaints
- Manage Categories
- Department Warnings
- Analytics
- Reports
- Conflict Details

### Admin Screens:
- Admin Home
- All Complaints
- Citizens List
- Departments List
- Analytics
- Reports

---

## ⚙️ Technical Details

- **Framework**: Flutter
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **UI Framework**: Material Design
- **Data Storage**: Local Variables (In-Memory)
-Localization**: Flutter Localizations

---

## 🛠️ Troubleshooting

### "Package not found" error
- Run: `flutter pub get`
- Ensure all packages from pubspec.yaml are installed

### Navigation not working
- Ensure the app route matches URL in GoRouter
- Check if user is authenticated before accessing protected routes

### Data not persisting after restart
- This is expected! Data is stored in local variables
- To add persistence, integrate Hive or SharedPreferences

### Language not changing
- Make sure app is rebuilt after toggling language
- Language preference is stored in local state

---

## 📚 Code Structure for Your Understanding

### Local Authentication System
```dart
// In: lib/core/providers/local_auth_provider.dart
// Uses StateNotifier to manage authentication state locally
// No Supabase or backend calls
```

### Mock Data Repository
```dart
// In: lib/core/providers/mock_data.dart
// Contains all sample data for complaints, users, categories
// Can be edited to add/modify mock data
```

### Service Layer
```dart
// All services in lib/features/*/services/
// Return mock data instead of calling database
// Simulate delay with Future.delayed()
```

---

## 💡 Tips for Your Teacher Presentation

1. **Start with Login**: Use `citizen@example.com` to show citizen features
2. **Show Filtering**: Toggle complaint statuses to show UI responsiveness
3. **Highlight Local Data**: Explain that all data is in memory (variables)
4. **Show Multi-Language**: Switch language to demonstrate localization
5. **Test Forms**: Try the "File New Complaint" form
6. **Navigate Roles**: Logout and login as different roles to show role-based UI

---

## ❓ FAQ

**Q: Where is the database?**
A: There is no database! All data is stored in local Dart variables that reset on app restart.

**Q: Can I change the demo data?**
A: Yes! Edit `lib/core/providers/mock_data.dart` to add/modify mock data.

**Q: How do I persist data permanently?**
A: Add Hive, Get_storage, or SQLite. Or reconnect to Supabase when ready.

**Q: Why is the password always "1234"?**
A: For demo/teaching purposes. It's just a placeholder - no actual authentication.

**Q: Can I use real authentication?**
A: The code structure supports it. Uncomment Supabase initialization when needed.

---

## 🎓 Learning Points

This project demonstrates:
- Flutter state management with Riverpod
- Local data handling without database
- Role-based navigation
- Form validation
- Multi-language support
- Clean project architecture
- Service pattern
- Provider pattern

Perfect for:
- Learning Flutter UI development
- Understanding state management
- Learning project architecture
- Teaching app development concepts

---

**Happy Coding! 🎉**
