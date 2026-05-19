import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Simple static map for now to avoid async loading issues on quick turnarounds
  // In a real app, this would be loaded from JSON assets
  final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'login': 'Login',
      'signup': 'Sign Up',
      'citizen_connect': 'Citizen Connect',
      'slogan': 'Voice of the People',
      'email': 'Email',
      'password': 'Password',
      'dont_have_account': "Don't have an account?",
      'full_name': 'Full Name',
      'cnic': 'CNIC',
      'phone_number': 'Phone Number',
      'address': 'Address',
      'dashboard': 'Dashboard',
      'my_complaints': 'My Complaints',
      'how_to_file': 'How to File?',
      'video_tutorials': 'Video Tutorials',
      'profile_settings': 'Profile Settings',
      'logout': 'Logout',
      'total': 'Total',
      'pending': 'Pending',
      'in_progress': 'In Progress',
      'resolved': 'Resolved',
      'rejected': 'Rejected',
      'overdue': 'Overdue',
      'no_complaints': 'No complaints match filter.',
      'select_status': 'Select a status above to view complaints.',
      'new_complaint': 'New Complaint',
      'departments': 'Departments',
      'categories': 'Categories',
      'select_department': 'Select Department',
      'choose_department': 'Choose Department',
      'select_category': 'Select Category',
      'choose_category': 'Choose Category',
      'complaint_details': 'Complaint Details',
      'title': 'Title',
      'description': 'Description',
      'location': 'Location',
      'tap_to_pick_location': 'Tap to Pick Location on Map',
      'location_selected': 'Location Selected',
      'submit_complaint': 'Submit Complaint',
      'admin_dashboard': 'Admin Dashboard',
      'manage_departments': 'Manage Departments',
      'manage_citizens': 'Manage Citizens',
      'manage_categories': 'Manage Categories',
      'analytics': 'Analytics',
      'reports': 'Reports',
      'warnings': 'Warnings',
    },
    'ur': {
      'login': 'لاگ ان',
      'signup': 'سائن اپ',
      'citizen_connect': 'شہری رابطہ',
      'slogan': 'عوام کی آواز',
      'email': 'ای میل',
      'password': 'پاس ورڈ',
      'dont_have_account': 'کیا آپ کا اکاؤنٹ نہیں ہے؟',
      'full_name': 'پورا نام',
      'cnic': 'شناختی کارڈ نمبر',
      'phone_number': 'فون نمبر',
      'address': 'پتہ',
      'dashboard': 'ڈیش بورڈ',
      'my_complaints': 'میری شکایات',
      'how_to_file': 'شکایت کیسے درج کریں؟',
      'video_tutorials': 'ویڈیو ٹیوٹوریلز',
      'profile_settings': 'پروفائل کی ترتیبات',
      'logout': 'لاگ آؤٹ',
      'total': 'کل شکایات',
      'pending': 'زیر التواء',
      'in_progress': 'کام جاری ہے',
      'resolved': 'حل شدہ',
      'rejected': 'مسترد شدہ',
      'overdue': 'تاخیر کا شکار',
      'no_complaints': 'کوئی شکایت موجود نہیں',
      'select_status': 'شکایات دیکھنے کے لیے اوپر کی حیثیت منتخب کریں۔',
      'new_complaint': 'نئی شکایت',
      'departments': 'محکمے',
      'categories': 'کیٹیگریز',
      'select_department': 'محکمہ منتخب کریں',
      'choose_department': 'محکمہ چلیں',
      'select_category': 'کیٹیگری منتخب کریں',
      'choose_category': 'کیٹیگری چلیں',
      'complaint_details': 'شکایت کی تفصیلات',
      'title': 'عنوان',
      'description': 'تفصیل',
      'location': 'مقام',
      'tap_to_pick_location': 'مقام منتخب کرنے کے لیے نقشے پر ٹیپ کریں',
      'location_selected': 'مقام منتخب ہو گیا',
      'submit_complaint': 'شکایت جمع کروائیں',
      'admin_dashboard': 'ایڈمن ڈیش بورڈ',
      'manage_departments': 'محکموں کا انتظام',
      'manage_citizens': 'شہریوں کا انتظام',
      'manage_categories': 'کیٹیگریز کا انتظام',
      'analytics': 'تجزیات',
      'reports': 'رپورٹس',
      'warnings': 'انتباہات',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ur'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}
