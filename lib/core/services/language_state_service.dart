import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageStateService extends ChangeNotifier {
  static final LanguageStateService _instance =
      LanguageStateService._internal();
  factory LanguageStateService() => _instance;

  LanguageStateService._internal() {
    loadLanguage();
  }

  String _currentLanguage = 'English'; // 'English' or 'Urdu'
  bool _isLoaded = false;

  String get currentLanguage => _currentLanguage;
  bool get isUrdu => _currentLanguage == 'Urdu';

  static const Map<String, String> _urduValues = {
    // Dashboards & Navigation
    'Assalam-o-Alaikum': 'السلام علیکم',
    'Home': 'ہوم',
    'History': 'تاریخ',
    'Scan': 'اسکین',
    'Bids': 'بڈز / بولیاں',
    'Profile': 'پروفائل',
    'Orders': 'آرڈرز',
    'Payments': 'ادائیگیاں',
    'Orchards': 'باغات',
    'My Orchards': 'میرے باغات',
    'Add Orchard': 'نیا باغ شامل کریں',
    'Ripeness overview': 'پکنے کا جائزہ',
    'Full report': 'مکمل رپورٹ',
    'Recent scans': 'حالیہ اسکینز',
    'See all': 'سب دیکھیں',
    'Your listing': 'آپ کی لسٹنگ',
    'Review bids': 'بولیاں دیکھیں',
    'Start a new scan': 'نیا اسکین شروع کریں',
    'Scanning tip': 'اسکیننگ کی ہدایت',
    'Move slowly around the tree for about 20 seconds in even daylight. Steady footage gives a more reliable count.': 'روشنی میں درخت کے گرد آہستہ سے ۲۰ سیکنڈ پھریں۔ مستحکم ویڈیو بہتر گنتی دیتی ہے۔',
    'All figures are sample data for the prototype.':
        'تمام اعداد و شمار پروٹو ٹائپ کی نمونہ معلومات ہیں۔',
    'Estimated Total Fruits': 'تخمینی کل پھل',
    'Active Listings': 'فعال لسٹنگز',
    'Total Scans': 'کل اسکینز',
    'New Bids Received': 'موصول شدہ نئی بولیاں',

    // Vendor Marketplace
    'Marketplace': 'مارکیٹ پلیس',
    'Search listed orchards...': 'درج شدہ باغات تلاش کریں...',
    'Filter listings': 'لسٹنگز کو فلٹر کریں',
    'Your bidding activity': 'آپ کی بولیوں کی سرگرمی',
    'Pending bids': 'زیر التوا بولیاں',
    'Accepted': 'منظور شدہ',
    'Open listings': 'کھلی لسٹنگز',
    'Place Bid': 'بولی لگائیں',
    'Asking Price': 'طلب کردہ قیمت',
    'Minimum Bid': 'کم از کم بولی',
    'Estimated Fruit Count': 'تخمینی پھلوں کی تعداد',

    // Profile & Settings
    'Account': 'اکاؤنٹ',
    'Preferences': 'ترجیحات',
    'Security': 'سیکیورٹی',
    'Language': 'زبان',
    'Area Unit': 'رقبے کی اکائی',
    'Change Password': 'پاس ورڈ تبدیل کریں',
    'Log out': 'لاگ آؤٹ',
    'Select Language': 'زبان منتخب کریں',
    'Select Area Unit': 'رقبے کی اکائی منتخب کریں',
    'Update Profile Picture': 'پروفائل تصویر اپ ڈیٹ کریں',
    'View Profile Picture': 'پروفائل تصویر دیکھیں',
    'Take Photo (Camera)': 'تصویر لیں (کیمرہ)',
    'Choose from Gallery': 'گیلری سے منتخب کریں',
    'Remove Photo': 'تصویر ہٹائیں',
    'View Full Profile': 'مکمل پروفائل دیکھیں',
    'Change photo': 'تصویر تبدیل کریں',
    'Acres': 'ایکڑ',
    'Hectares': 'ہیکٹر',
    'English': 'انگریزی',
    'Urdu (اردو)': 'اردو',

    // Notifications & Details
    'Notifications': 'نوٹیفیکیشنز',
    'Mark all as read': 'تمام پڑھی ہوئی نشان زد کریں',
    'Clear All': 'تمام صاف کریں',
    'Scan History': 'اسکین ہسٹری',
    'Payment Schedule': 'ادائیگی کا شیڈول',

    // Status & Ripeness Labels
    'Completed': 'مکمل',
    'Active': 'فعال',
    'Pending': 'زیر التوا',
    'Cancelled': 'منسوخ',
    'Rejected': 'مسترد',
    'Asking': 'طلب',
    'Unripe': 'کچا',
    'Partially ripe': 'نیم پکا',
    'Ripe': 'پکا ہوا',
    'Overripe': 'زیادہ پکا',

    // Welcome and authentication
    'Choose how you use ORIVIS': 'ORIVIS استعمال کرنے کا طریقہ منتخب کریں',
    'You can change this later by going back.':
        'آپ واپس جا کر بعد میں اسے تبدیل کر سکتے ہیں۔',
    'Grower': 'کاشتکار',
    'Vendor': 'فروخت کنندہ',
    'Scan orchards and meet buyers.': 'باغ اسکین کریں اور خریداروں سے ملیں۔',
    'Browse produce and place bids.': 'پیداوار دیکھیں اور بولی لگائیں۔',
    'Select a role to continue': 'جاری رکھنے کے لیے اپنا کردار منتخب کریں',
    'Continue as Grower': 'کاشتکار کے طور پر جاری رکھیں',
    'Continue as Vendor': 'فروخت کنندہ کے طور پر جاری رکھیں',
    'Welcome back': 'خوش آمدید',
    'Grower account': 'کاشتکار کا اکاؤنٹ',
    'Sign in': 'سائن اِن',
    'Email': 'ای میل',
    'Email ': 'ای میل ',
    'Email address': 'ای میل ایڈریس',
    'Email address ': 'ای میل ایڈریس ',
    'Password': 'پاس ورڈ',
    'Password ': 'پاس ورڈ ',
    'Forgot password?': 'پاس ورڈ بھول گئے؟',
    'or continue with': 'یا اس کے ساتھ جاری رکھیں',
    'New here? ': 'نئے صارف ہیں؟ ',
    'Already have an account? ': 'پہلے سے اکاؤنٹ موجود ہے؟ ',
    'Create account': 'اکاؤنٹ بنائیں',
    'Change role': 'کردار تبدیل کریں',
    'Create your account': 'اپنا اکاؤنٹ بنائیں',
    'Create your vendor account': 'فروخت کنندہ کا اکاؤنٹ بنائیں',
    'Join ORIVIS to manage your orchard':
        'اپنے باغ کے انتظام کے لیے ORIVIS میں شامل ہوں',
    'Connect with growers and discover fresh produce':
        'کاشتکاروں سے رابطہ کریں اور تازہ پیداوار دیکھیں',
    'Enter your full name': 'اپنا پورا نام درج کریں',
    'Enter your business name': 'اپنے کاروبار کا نام درج کریں',
    'Enter your phone number': 'اپنا فون نمبر درج کریں',
    'Create a password': 'پاس ورڈ بنائیں',
    'Re-enter your password': 'پاس ورڈ دوبارہ درج کریں',
    'At least 8 characters': 'کم از کم 8 حروف',
    'Use at least 8 characters': 'کم از کم 8 حروف استعمال کریں',
    'Use at least 8 characters.': 'کم از کم 8 حروف استعمال کریں۔',
    'Use at least 8 characters for your password.':
        'اپنے پاس ورڈ کے لیے کم از کم 8 حروف استعمال کریں۔',
    'City or area': 'شہر یا علاقہ',
    'name@example.com': 'مثال: name@example.com',
    'I agree to the ': 'میں اتفاق کرتا/کرتی ہوں: ',
    ' and ': ' اور ',
    'Terms of Service': 'سروس کی شرائط',
    'Privacy Policy.': 'رازداری کی پالیسی۔',
    'Please agree to the Terms of Service and Privacy Policy to continue.':
        'جاری رکھنے کے لیے سروس کی شرائط اور رازداری کی پالیسی سے اتفاق کریں۔',
    'You must agree to the terms to register.':
        'رجسٹریشن کے لیے شرائط سے اتفاق کرنا ضروری ہے۔',
    'Account registered successfully!': 'اکاؤنٹ کامیابی سے رجسٹر ہو گیا!',
    'Vendor account registered successfully!':
        'فروخت کنندہ کا اکاؤنٹ کامیابی سے رجسٹر ہو گیا!',
    'Invalid email or password. Please check your credentials and try again.':
        'ای میل یا پاس ورڈ درست نہیں۔ اپنی معلومات چیک کر کے دوبارہ کوشش کریں۔',
    'Reset your password': 'اپنا پاس ورڈ ری سیٹ کریں',
    'Send reset instructions': 'ری سیٹ کرنے کی ہدایات بھیجیں',
    'Enter the 6-digit verification code sent to your email.':
        'اپنی ای میل پر بھیجا گیا 6 ہندسوں کا تصدیقی کوڈ درج کریں۔',
    'Enter the 6-digit code to continue resetting your password.':
        'پاس ورڈ ری سیٹ جاری رکھنے کے لیے 6 ہندسوں کا کوڈ درج کریں۔',
    'Password Reset Code': 'پاس ورڈ ری سیٹ کوڈ',
    'Verify Email': 'ای میل کی تصدیق کریں',
    'Verify your identity': 'اپنی شناخت کی تصدیق کریں',
    'Please enter a valid 6-digit code.': 'درست 6 ہندسوں کا کوڈ درج کریں۔',
    'Please enter the complete 6-digit code.': 'مکمل 6 ہندسوں کا کوڈ درج کریں۔',
    'Please enter the complete 6-digit verification code.':
        'مکمل 6 ہندسوں کا تصدیقی کوڈ درج کریں۔',
    'Invalid verification code. Please check and try again.':
        'تصدیقی کوڈ درست نہیں۔ چیک کر کے دوبارہ کوشش کریں۔',
    'Invalid verification code. Please enter the correct OTP.':
        'تصدیقی کوڈ درست نہیں۔ صحیح OTP درج کریں۔',
    'Verification successful! Welcome to Grower Portal.':
        'تصدیق کامیاب! کاشتکار پورٹل میں خوش آمدید۔',
    'Verification successful! Welcome to Vendor Portal.':
        'تصدیق کامیاب! فروخت کنندہ پورٹل میں خوش آمدید۔',
    'Identity verified successfully!': 'شناخت کی تصدیق کامیاب ہو گئی!',
    'Verify & Continue': 'تصدیق کر کے جاری رکھیں',
    'Verify & Reset Password': 'تصدیق کر کے پاس ورڈ ری سیٹ کریں',
    'Resend Code': 'کوڈ دوبارہ بھیجیں',
    'Change email address': 'ای میل ایڈریس تبدیل کریں',
    'Create new password': 'نیا پاس ورڈ بنائیں',
    'Choose a strong password for your account.':
        'اپنے اکاؤنٹ کے لیے مضبوط پاس ورڈ منتخب کریں۔',
    'Enter your new password': 'اپنا نیا پاس ورڈ درج کریں',
    'Re-enter your new password': 'اپنا نیا پاس ورڈ دوبارہ درج کریں',
    'Remember your password? ': 'پاس ورڈ یاد ہے؟ ',
    'Password validation completed successfully (demo).':
        'پاس ورڈ کی جانچ کامیاب رہی (ڈیمو)۔',
    'Your password has been reset successfully. Please log in with your new password.':
        'آپ کا پاس ورڈ ری سیٹ ہو گیا ہے۔ نئے پاس ورڈ سے لاگ اِن کریں۔',

    // Shared actions and profile
    'Cancel': 'منسوخ کریں',
    'Close': 'بند کریں',
    'Done': 'مکمل',
    'Save Changes': 'تبدیلیاں محفوظ کریں',
    'Save changes': 'تبدیلیاں محفوظ کریں',
    'Delete': 'حذف کریں',
    'Edit': 'ترمیم کریں',
    'Accept': 'منظور کریں',
    'Reject': 'رد کریں',
    'Highest': 'سب سے زیادہ',
    'Clear all': 'سب صاف کریں',
    'Area unit': 'رقبے کی اکائی',
    'Edit profile': 'پروفائل میں ترمیم کریں',
    'Edit Profile': 'پروفائل میں ترمیم کریں',
    'My orchards': 'میرے باغات',
    'Payment schedule': 'ادائیگی کا شیڈول',
    'Bid alerts': 'بولیوں کی اطلاعات',
    'Scan ready alerts': 'اسکین تیار ہونے کی اطلاعات',
    'Select option to update your profile photo:':
        'پروفائل تصویر اپ ڈیٹ کرنے کا طریقہ منتخب کریں:',
    'Open full-screen photo view': 'تصویر پوری اسکرین پر دیکھیں',
    'Use device camera to capture new photo':
        'نئی تصویر لینے کے لیے کیمرہ استعمال کریں',
    'Select photo from device photo gallery':
        'ڈیوائس کی گیلری سے تصویر منتخب کریں',
    'Browse Files / Drive / PC Storage':
        'فائلز، ڈرائیو یا کمپیوٹر اسٹوریج دیکھیں',
    'Log out?': 'لاگ آؤٹ کریں؟',
    'Are you sure you want to log out?': 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟',
    'Profile updated successfully.': 'پروفائل کامیابی سے اپ ڈیٹ ہو گیا۔',
    'Profile picture updated successfully.':
        'پروفائل تصویر کامیابی سے اپ ڈیٹ ہو گئی۔',

    // Orchard management and dashboard
    'Add orchard': 'باغ شامل کریں',
    'Save Orchard': 'باغ محفوظ کریں',
    'Orchard added successfully.': 'باغ کامیابی سے شامل ہو گیا۔',
    'Orchard updated successfully.': 'باغ کامیابی سے اپ ڈیٹ ہو گیا۔',
    'Edit orchard': 'باغ میں ترمیم کریں',
    'Delete Orchard?': 'باغ حذف کریں؟',
    'Scans are linked to the orchard you pick.':
        'اسکین آپ کے منتخب کردہ باغ سے منسلک ہوں گے۔',
    'e.g. Kinnow Block B': 'مثال: کینو بلاک بی',
    'e.g. Sargodha': 'مثال: سرگودھا',
    'e.g. Kinnow': 'مثال: کینو',
    'Enter full name': 'پورا نام درج کریں',
    'Email cannot be changed here.': 'یہاں ای میل تبدیل نہیں کی جا سکتی۔',
    'Enter phone number': 'فون نمبر درج کریں',
    'Sample data.': 'نمونہ ڈیٹا۔',
    'fruits': 'پھل',
    'Available produce': 'دستیاب پیداوار',
    'No listings match your search.': 'آپ کی تلاش کے مطابق کوئی فہرست نہیں۔',
    'Search by orchard or location': 'باغ یا مقام کے ذریعے تلاش کریں',
    'Clear filters': 'فلٹرز صاف کریں',
    'Fruit variety': 'پھل کی قسم',
    'Location': 'مقام',
    'Price range (PKR)': 'قیمت کی حد (PKR)',
    'AI-scanned listings only': 'صرف AI اسکین شدہ فہرستیں',
    'Apply filters': 'فلٹرز لاگو کریں',
    'Your recent bids': 'آپ کی حالیہ بولیاں',
    'No bids yet. Tap Bid on any listing to get started.':
        'ابھی کوئی بولی نہیں۔ شروع کرنے کے لیے کسی بھی فہرست پر بولی لگائیں۔',
    'Listings and figures are sample data. The bid form uses a PKR 150,000 minimum.': 'فہرستیں اور اعداد نمونہ ہیں۔ بولی فارم میں کم از کم رقم PKR 150,000 ہے۔',
    'Create listing': 'فہرست بنائیں',
    'Tree variety': 'درخت کی قسم',
    'Notes for buyers': 'خریداروں کے لیے نوٹس',
    'Open for bids': 'بولیوں کے لیے دستیاب',
    'Vendors see the AI estimate and scan summary. You can pause or close the listing later.': 'فروخت کنندگان AI تخمینہ اور اسکین کا خلاصہ دیکھیں گے۔ آپ بعد میں فہرست روک یا بند کر سکتے ہیں۔',
    'Publish listing': 'فہرست شائع کریں',
    'Listing Published!': 'فہرست شائع ہو گئی!',
    'Received bids': 'موصولہ بولیاں',
    'No pending bids': 'کوئی زیرِ التوا بولی نہیں',
    'All bids have been actioned.': 'تمام بولیوں پر کارروائی ہو چکی ہے۔',
    'Bid Accepted!': 'بولی منظور ہو گئی!',
    'Bid Rejected': 'بولی مسترد کر دی گئی',
    'Bids History': 'بولیوں کی تاریخ',
    'Place a bid': 'بولی لگائیں',
    'Confirm Bid': 'بولی کی تصدیق کریں',
    'Your bid amount (PKR) *': 'آپ کی بولی کی رقم (PKR) *',
    'Submit bid': 'بولی جمع کریں',
    'Yes, submit': 'ہاں، جمع کریں',
    'This is a local demo bid. No real transaction occurs.':
        'یہ مقامی ڈیمو بولی ہے۔ کوئی حقیقی لین دین نہیں ہوگا۔',
    'My Orders': 'میرے آرڈرز',
    'View Details': 'تفصیلات دیکھیں',
    'Grower Information': 'کاشتکار کی معلومات',
    'Agreed Amount': 'طے شدہ رقم',
    'Accepted Bid Amount': 'منظور شدہ بولی کی رقم',
    'Order Date': 'آرڈر کی تاریخ',
    'Quantity': 'مقدار',
    'Date': 'تاریخ',
    'Notes': 'نوٹس',
    'Vendor Payments': 'فروخت کنندہ کی ادائیگیاں',
    'Payments & Bids': 'ادائیگیاں اور بولیاں',
    'Overall Payment Progress': 'ادائیگی کی مجموعی پیش رفت',
    'Confirmed Bids (Payment Enabled)': 'تصدیق شدہ بولیاں (ادائیگی فعال)',
    'No confirmed bids available for payment.':
        'ادائیگی کے لیے کوئی تصدیق شدہ بولی موجود نہیں۔',
    'Pending Bids (Payment Locked)': 'زیرِ التوا بولیاں (ادائیگی بند)',
    'No pending unconfirmed bids.': 'کوئی غیر تصدیق شدہ زیرِ التوا بولی نہیں۔',
    'Payments are enabled strictly for confirmed & accepted grower bids via Credit/Debit Card or Bank Account.': 'ادائیگی صرف تصدیق شدہ اور منظور شدہ کاشتکار بولیوں کے لیے کارڈ یا بینک اکاؤنٹ کے ذریعے دستیاب ہے۔',
    'Payment Percentage Stages': 'ادائیگی کے فیصدی مراحل',
    'Pay Custom Percentage': 'اپنی مرضی کا فیصد ادا کریں',
    'Select Payment Percentage': 'ادائیگی کا فیصد منتخب کریں',
    'Select Payment Method': 'ادائیگی کا طریقہ منتخب کریں',
    'Select Bank / Mobile Wallet': 'بینک یا موبائل والٹ منتخب کریں',
    'Account / IBAN': 'اکاؤنٹ / IBAN',
    'Account / IBAN Number': 'اکاؤنٹ / IBAN نمبر',
    'Account Title': 'اکاؤنٹ کا عنوان',
    'Card': 'کارڈ',
    'Cardholder Name': 'کارڈ ہولڈر کا نام',
    'Card Number': 'کارڈ نمبر',
    'Expiry (MM/YY)': 'میعاد ختم ہونے کی تاریخ (MM/YY)',
    'Send Payment': 'ادائیگی بھیجیں',
    'Send reminder': 'یاد دہانی بھیجیں',
    'Payment Successful!': 'ادائیگی کامیاب!',
    'Success': 'کامیاب',
    'Paid': 'ادا شدہ',
    'Pending Confirmation': 'تصدیق زیرِ التوا',
    'Advance (30%)': 'پیشگی (30%)',
    'Harvest (40%)': 'فصل کی کٹائی (40%)',
    'Final (30%)': 'آخری ادائیگی (30%)',

    // Scanning and reports
    'Select Orchard': 'باغ منتخب کریں',
    'Scan orchard': 'باغ اسکین کریں',
    'Orchard': 'باغ',
    'Change ›': 'تبدیل کریں ›',
    'Source': 'ذریعہ',
    'Photo': 'تصویر',
    'Video': 'ویڈیو',
    'Gallery': 'گیلری',
    'Photo Captured': 'تصویر لے لی گئی',
    'Tap Submit scan to analyze.': 'تجزیے کے لیے اسکین جمع کریں۔',
    'Camera Ready': 'کیمرہ تیار ہے',
    'Tap the orange capture button to take a photo.':
        'تصویر لینے کے لیے نارنجی بٹن دبائیں۔',
    'Shoot in even daylight and avoid fast movement.':
        'یکساں دن کی روشنی میں تصویر لیں اور تیز حرکت سے گریز کریں۔',
    'Submit scan': 'اسکین جمع کریں',
    'Review scan': 'اسکین کا جائزہ',
    'Target Orchard': 'منتخب باغ',
    'Ready': 'تیار',
    'Sample Scan Preview': 'نمونہ اسکین کا پیش منظر',
    'Retake photo': 'دوبارہ تصویر لیں',
    'Submit for AI analysis': 'AI تجزیے کے لیے جمع کریں',
    'Processing': 'پروسیسنگ جاری ہے',
    'Analysing your scan': 'آپ کے اسکین کا تجزیہ ہو رہا ہے',
    'Video can take longer than a photo. Your report will also appear in History.': 'ویڈیو میں تصویر سے زیادہ وقت لگ سکتا ہے۔ رپورٹ تاریخ میں بھی نظر آئے گی۔',
    'Scan history': 'اسکین کی تاریخ',
    'No scan records found': 'اسکین کا کوئی ریکارڈ نہیں ملا',
    'Sample records.': 'نمونہ ریکارڈ۔',
    'Retry': 'دوبارہ کوشش کریں',
    'Scan report': 'اسکین رپورٹ',
    'Estimated fruit count': 'پھلوں کی تخمینی تعداد',
    'AI estimate, may vary with lighting and occlusion':
        'AI کا تخمینہ؛ روشنی اور رکاوٹوں سے فرق ہو سکتا ہے',
    'Visible health': 'ظاہری صحت',
    'Healthy 86%': 'صحت مند 86%',
    'Visibly damaged 14%': 'ظاہری نقصان 14%',
    'AI-based visual assessment only. Not a professional disease diagnosis.':
        'صرف AI کی بصری جانچ ہے، بیماری کی پیشہ ورانہ تشخیص نہیں۔',
    'Indicative value': 'اشاری تخمینی قیمت',
    'Sample estimate': 'نمونہ تخمینہ',
    'Create marketplace listing': 'مارکیٹ پلیس پر فہرست بنائیں',
    'Export report': 'رپورٹ برآمد کریں',
    'Share Scan Report': 'اسکین رپورٹ شیئر کریں',
    'Copy Text Summary': 'متن کا خلاصہ کاپی کریں',
    'Copy report text to clipboard': 'رپورٹ کا متن کلپ بورڈ پر کاپی کریں',
    'Report summary copied to clipboard.':
        'رپورٹ کا خلاصہ کلپ بورڈ پر کاپی ہو گیا۔',
    'Export PDF Report': 'PDF رپورٹ برآمد کریں',
    'Download printable PDF document': 'پرنٹ کے قابل PDF دستاویز ڈاؤن لوڈ کریں',
    'PDF report generated and saved.': 'PDF رپورٹ بنائی اور محفوظ کی گئی۔',
    'Demo mode: All analysis figures shown below are sample data for prototype demonstration.':
        'ڈیمو موڈ: تجزیے کے تمام اعداد پروٹوٹائپ کے نمونے ہیں۔',
    'Detections overlay (illustrative)': 'شناخت شدہ پھلوں کا منظر (مثالی)',

    // Notifications and security
    'Clear All Notifications?': 'تمام اطلاعات صاف کریں؟',
    'Are you sure you want to clear all notifications? This action cannot be undone.': 'کیا آپ واقعی تمام اطلاعات صاف کرنا چاہتے ہیں؟ یہ عمل واپس نہیں ہو سکتا۔',
    'Are you sure you want to clear all vendor notifications?':
        'کیا آپ واقعی فروخت کنندہ کی تمام اطلاعات صاف کرنا چاہتے ہیں؟',
    'All notifications cleared.': 'تمام اطلاعات صاف کر دی گئی ہیں۔',
    'All notifications marked as read.':
        'تمام اطلاعات پڑھی ہوئی نشان زد ہو گئیں۔',
    'All vendor notifications marked as read.':
        'فروخت کنندہ کی تمام اطلاعات پڑھی ہوئی نشان زد ہو گئیں۔',
    'No notifications found': 'کوئی اطلاع نہیں ملی',
    'Vendor alerts for bids, payments, orders & market listings.':
        'بولیوں، ادائیگیوں، آرڈرز اور مارکیٹ کی فہرستوں کی اطلاعات۔',
    'Security Verification': 'سیکیورٹی کی تصدیق',
    'Change password': 'پاس ورڈ تبدیل کریں',
    'Current password': 'موجودہ پاس ورڈ',
    'New password': 'نیا پاس ورڈ',
    'Re-enter new password': 'نیا پاس ورڈ دوبارہ درج کریں',
    'Update password': 'پاس ورڈ اپ ڈیٹ کریں',
    'Password Requirements': 'پاس ورڈ کے تقاضے',

    // General status and informational copy
    'Demo mode: AI analysis is not connected yet.':
        'ڈیمو موڈ: AI تجزیہ ابھی منسلک نہیں ہے۔',
    'Demo mode: AI analysis and scan submission are not connected yet.':
        'ڈیمو موڈ: AI تجزیہ اور اسکین جمع کرنے کی سہولت ابھی منسلک نہیں ہے۔',
    'Change Photo': 'تصویر تبدیل کریں',
    'Today': 'آج',
    'Yesterday': 'گزشتہ روز',
    'Last week': 'گزشتہ ہفتہ',
    '5 minutes ago': '5 منٹ پہلے',
    '10 minutes ago': '10 منٹ پہلے',
    '1 hour ago': '1 گھنٹہ پہلے',
    '3 hours ago': '3 گھنٹے پہلے',
    '2 days ago': '2 دن پہلے',
    'Bid accepted successfully': 'بولی کامیابی سے منظور ہو گئی',
    'Al-Noor Traders placed a bid of PKR 182,000 for Kinnow Block A.':
        'Al-Noor Traders نے Kinnow Block A کے لیے PKR 182,000 کی بولی لگائی۔',
    "You accepted Madni Fruit Co.'s bid of PKR 176,500 for Kinnow Block A.": "آپ نے Kinnow Block A کے لیے Madni Fruit Co. کی PKR 176,500 کی بولی منظور کی۔",
    'Your bid of PKR 182,000 for Kinnow Block A was accepted by Grower Account. You can now send the 30% advance payment.': 'Grower Account نے Kinnow Block A کے لیے آپ کی PKR 182,000 کی بولی منظور کی۔ اب آپ 30٪ پیشگی ادائیگی بھیج سکتے ہیں۔',
    'Payment of PKR 54,600 (30% Advance) for Kinnow Block A was processed successfully. Ref: TXN-948201.': 'Kinnow Block A کے لیے PKR 54,600 (30٪ پیشگی) کی ادائیگی کامیابی سے مکمل ہوئی۔ حوالہ: TXN-948201۔',
    'Mandarin North in Bhalwal was listed. Asking PKR 320,000 (~2,010 fruits). Place your bid now.': 'بھلوال میں Mandarin North کی فہرست شامل ہوئی۔ طلب کردہ قیمت PKR 320,000 (تقریباً 2,010 پھل) ہے۔ ابھی بولی لگائیں۔',
    'Your bid of PKR 140,000 for Block C Mixed was rejected by the grower.': 'کاشتکار نے Block C Mixed کے لیے آپ کی PKR 140,000 کی بولی مسترد کر دی۔',
    'Order #ord_002 for Block C Mixed has been marked as Completed.':
        'Block C Mixed کا آرڈر #ord_002 مکمل نشان زد کر دیا گیا ہے۔',
    'Your commercial trader account (Al-Noor Traders) is fully verified. Enjoy priority bidding.': 'آپ کا تجارتی اکاؤنٹ (Al-Noor Traders) مکمل طور پر تصدیق شدہ ہے۔ ترجیحی بولیوں سے فائدہ اٹھائیں۔',
    'Please enter your bid amount.': 'اپنی بولی کی رقم درج کریں۔',
    'Please enter a valid amount.': 'درست رقم درج کریں۔',
    'Please enter asking price.': 'طلب کردہ قیمت درج کریں۔',
    'Please enter a valid asking price.': 'درست طلب کردہ قیمت درج کریں۔',
    'Please enter minimum bid.': 'کم از کم بولی درج کریں۔',
    'Please enter a valid minimum bid.': 'درست کم از کم بولی درج کریں۔',
    'Minimum bid cannot exceed asking price.':
        'کم از کم بولی طلب کردہ قیمت سے زیادہ نہیں ہو سکتی۔',
    'Company name cannot be empty.': 'کمپنی کا نام خالی نہیں ہو سکتا۔',
    'Region cannot be empty.': 'علاقہ خالی نہیں ہو سکتا۔',
    'Email address cannot be empty.': 'ای میل ایڈریس خالی نہیں ہو سکتا۔',
    'Please enter a valid email address.': 'درست ای میل ایڈریس درج کریں۔',
    'Phone number cannot be empty.': 'فون نمبر خالی نہیں ہو سکتا۔',
    'Enter area.': 'رقبہ درج کریں۔',
    'Invalid number.': 'نمبر درست نہیں۔',
    'New password must contain at least 8 characters.':
        'نئے پاس ورڈ میں کم از کم 8 حروف ہونے چاہئیں۔',
    'Password must be at least 8 characters':
        'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے۔',
    'Password must be at least 8 characters.':
        'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے۔',
    'Password must contain at least 8 characters.':
        'پاس ورڈ میں کم از کم 8 حروف ہونے چاہئیں۔',
    'Passwords do not match': 'پاس ورڈ ایک جیسے نہیں ہیں۔',
    'Passwords do not match.': 'پاس ورڈ ایک جیسے نہیں ہیں۔',
    'Please confirm your new password.': 'اپنے نئے پاس ورڈ کی تصدیق کریں۔',
    'Please confirm your password': 'اپنے پاس ورڈ کی تصدیق کریں۔',
    'Please confirm your password.': 'اپنے پاس ورڈ کی تصدیق کریں۔',
    'Please create a password': 'پاس ورڈ بنائیں',
    'Please create a password.': 'پاس ورڈ بنائیں۔',
    'Please enter a new password.': 'نیا پاس ورڈ درج کریں۔',
    'Please enter current password.': 'موجودہ پاس ورڈ درج کریں۔',
    'Please enter full name.': 'پورا نام درج کریں۔',
    'Please enter new password.': 'نیا پاس ورڈ درج کریں۔',
    'Please enter phone number.': 'فون نمبر درج کریں۔',
    'Please enter your email': 'اپنی ای میل درج کریں',
    'Please enter your email address': 'اپنا ای میل ایڈریس درج کریں',
    'Please enter your email address.': 'اپنا ای میل ایڈریس درج کریں۔',
    'Please enter your full name': 'اپنا پورا نام درج کریں',
    'Please enter your full name.': 'اپنا پورا نام درج کریں۔',
    'Please enter your password': 'اپنا پاس ورڈ درج کریں',
    'Please re-enter new password.': 'نیا پاس ورڈ دوبارہ درج کریں۔',
    'Agreed Bid Amount': 'طے شدہ بولی کی رقم',
    'Bid Status Update': 'بولی کی حیثیت کی تازہ کاری',
    'Business & Account Details': 'کاروبار اور اکاؤنٹ کی تفصیلات',
    'Business details updated successfully.':
        'کاروبار کی تفصیلات کامیابی سے اپ ڈیٹ ہو گئیں۔',
    'Confirmed Bid': 'تصدیق شدہ بولی',
    'Demo reminder action completed.': 'ڈیمو یاد دہانی مکمل ہو گئی۔',
    'Edit Business Details': 'کاروباری تفصیلات میں ترمیم کریں',
    'Edit Details': 'تفصیلات میں ترمیم کریں',
    'Enter current password': 'موجودہ پاس ورڈ درج کریں',
    'Enter new password': 'نیا پاس ورڈ درج کریں',
    'Enter the 6-digit verification code to edit your business details.':
        'کاروباری تفصیلات میں ترمیم کے لیے 6 ہندسوں کا تصدیقی کوڈ درج کریں۔',
    'Enter tree variety': 'درخت کی قسم درج کریں',
    'Forgot current password?': 'موجودہ پاس ورڈ بھول گئے؟',
    'Frontend prototype demonstration using local dummy data. No real transaction, payment, or delivery occurred.': 'یہ مقامی نمونہ ڈیٹا پر مبنی ابتدائی ڈیمو ہے۔ کوئی حقیقی لین دین، ادائیگی یا ترسیل نہیں ہوئی۔',
    'Harvest timing, access, etc.': 'فصل کی کٹائی کا وقت، رسائی وغیرہ',
    'Incorrect verification code. Please check and try again.':
        'تصدیقی کوڈ درست نہیں۔ چیک کر کے دوبارہ کوشش کریں۔',
    'Min bid': 'کم از کم بولی',
    'New AI-Scanned Orchard Listed': 'AI اسکین شدہ نیا باغ درج ہوا',
    'New bid received!': 'نئی بولی موصول ہوئی!',
    'Notifications & Alerts': 'اطلاعات اور انتباہات',
    'Offered Bid Amount': 'پیش کردہ بولی کی رقم',
    'Order Status Changed': 'آرڈر کی حیثیت تبدیل ہوئی',
    'Pay by percentage stage via Card or Account':
        'کارڈ یا اکاؤنٹ کے ذریعے مرحلے کے مطابق ادائیگی کریں',
    'Pay Now': 'ابھی ادائیگی کریں',
    'Payments can only be sent for confirmed bids accepted by the grower.': 'ادائیگی صرف کاشتکار کی منظور کردہ تصدیق شدہ بولیوں کے لیے کی جا سکتی ہے۔',
    'Processing...': 'پروسیسنگ جاری ہے...',
    'Profile Photo Options': 'پروفائل تصویر کے اختیارات',
    'Reset password': 'پاس ورڈ ری سیٹ کریں',
    'Ripeness': 'پکنے کی حالت',
    'Security & Session': 'سیکیورٹی اور سیشن',
    'Select file from Google Drive or local storage':
        'Google Drive یا مقامی اسٹوریج سے فائل منتخب کریں',
    'Select source to upload commercial vendor profile photo:':
        'فروخت کنندہ کی پروفائل تصویر اپ لوڈ کرنے کا ذریعہ منتخب کریں:',
    'Sell': 'فروخت کریں',
    'Send payment reminder?': 'ادائیگی کی یاد دہانی بھیجیں؟',
    'Send Payments for Confirmed Bids': 'تصدیق شدہ بولیوں کی ادائیگی بھیجیں',
    'Status: Confirmed by Banking Gateway': 'حیثیت: بینکنگ گیٹ وے سے تصدیق شدہ',
    'This is a demo reminder for Al-Noor Traders regarding the advance payment of PKR 54,600.': 'یہ Al-Noor Traders کے لیے PKR 54,600 کی پیشگی ادائیگی سے متعلق ڈیمو یاد دہانی ہے۔',
    'This UI is fully responsive using flutter_screenutil and connected with your FastAPI network layer.':
        'یہ انٹرفیس تمام اسکرینوں کے مطابق ہے اور FastAPI نیٹ ورک سے منسلک ہے۔',
    'Today · 1,248 fruits': 'آج · 1,248 پھل',
    'Bid': 'بولی',
    'Payment Confirmation Sent': 'ادائیگی کی تصدیق بھیج دی گئی',
    'Welcome to Orivis App!': 'Orivis ایپ میں خوش آمدید!',
    '+ Add': '+ شامل کریں',
    '+ Add orchard': '+ باغ شامل کریں',
    '+ PKR 10,000': '+ PKR 10,000',
    '3 days ago · 860 fruits': '3 دن پہلے · 860 پھل',
    '86%': '86%',
    'AI-scanned': 'AI سے اسکین شدہ',
    'Area: ': 'رقبہ: ',
    'All': 'سب',
    'Block C': 'بلاک سی',
    'e.g. 10': 'مثال: 10',
    'e.g. 150000': 'مثال: 150000',
    'e.g. 200000': 'مثال: 200000',
    'Last week · — fruits': 'گزشتہ ہفتے · — پھل',
    'PKR 200,000': 'PKR 200,000',
    'Sample': 'نمونہ',
    'Unable to connect to the server. Please check your internet connection and try again.':
        'سرور سے رابطہ نہیں ہو سکا۔ انٹرنیٹ کنکشن چیک کر کے دوبارہ کوشش کریں۔',
    'Update company name, region, email, and phone number.':
        'کمپنی کا نام، علاقہ، ای میل اور فون نمبر اپ ڈیٹ کریں۔',
    'Update password for Al-Noor Traders commercial account.':
        'Al-Noor Traders کے کاروباری اکاؤنٹ کا پاس ورڈ اپ ڈیٹ کریں۔',
    'Update Vendor Profile Picture': 'فروخت کنندہ کی پروفائل تصویر اپ ڈیٹ کریں',
    'Vendor Account': 'فروخت کنندہ کا اکاؤنٹ',
    'Vendor account password updated successfully!':
        'فروخت کنندہ کے اکاؤنٹ کا پاس ورڈ کامیابی سے اپ ڈیٹ ہو گیا!',
    'Vendor Profile Photo Options': 'فروخت کنندہ کی پروفائل تصویر کے اختیارات',
    'Vendor profile picture updated successfully.':
        'فروخت کنندہ کی پروفائل تصویر کامیابی سے اپ ڈیٹ ہو گئی۔',
    'Vendor Shortcuts': 'فروخت کنندہ کے فوری لنکس',
    'Verification code resent to your registered email.':
        'تصدیقی کوڈ آپ کی رجسٹرڈ ای میل پر دوبارہ بھیج دیا گیا۔',
    'Verified Commercial Vendor': 'تصدیق شدہ کاروباری فروخت کنندہ',
    'Verified Vendor': 'تصدیق شدہ فروخت کنندہ',
    'Verified Vendor Welcome': 'تصدیق شدہ فروخت کنندہ کو خوش آمدید',
    'View Full Vendor Profile': 'فروخت کنندہ کا مکمل پروفائل دیکھیں',
    'e.g. +92 300 9876543': 'مثال: +92 300 9876543',
    'e.g. Al-Noor Traders': 'مثال: Al-Noor Traders',
    'e.g. alnoor.traders@orivis.pk': 'مثال: alnoor.traders@orivis.pk',
    'e.g. Sargodha & Bhalwal Region': 'مثال: سرگودھا اور بھلوال کا علاقہ',
    'All figures are sample data.': 'تمام اعداد نمونہ ہیں۔',
  };

  String tr(String key) {
    if (!isUrdu) return key;
    final translated = _urduValues[key];
    if (translated != null) return translated;

    final deleteMatch = RegExp(
      r'^Are you sure you want to delete (.+)\? This will remove its associated scan records\.$',
    ).firstMatch(key);
    if (deleteMatch != null) {
      return 'کیا آپ واقعی ${deleteMatch.group(1)} حذف کرنا چاہتے ہیں؟ اس کے اسکین ریکارڈ بھی حذف ہو جائیں گے۔';
    }

    final estimateMatch = RegExp(r'^Latest AI estimate · (.+)$')
        .firstMatch(key);
    if (estimateMatch != null) {
      return 'تازہ ترین AI تخمینہ · ${estimateMatch.group(1)}';
    }

    final reportMatch = RegExp(
      r'^ORIVIS AI Assessment Report summary for (.+)$',
    ).firstMatch(key);
    if (reportMatch != null) {
      return '${reportMatch.group(1)} کے لیے ORIVIS AI جانچ رپورٹ کا خلاصہ';
    }

    final noResultsMatch = RegExp(
      r'^No (.+) (notifications|bids found\.?|orders)$',
    ).firstMatch(key);
    if (noResultsMatch != null) {
      final rawCategory = noResultsMatch.group(1) ?? '';
      final normalizedCategory = rawCategory.isEmpty
          ? rawCategory
          : '${rawCategory[0].toUpperCase()}${rawCategory.substring(1)}';
      final category =
          _urduValues[rawCategory] ??
          _urduValues[normalizedCategory] ??
          rawCategory;
      switch (noResultsMatch.group(2)) {
        case 'notifications':
          return '$category کے لیے کوئی اطلاع نہیں';
        case 'bids found':
        case 'bids found.':
          return 'کوئی $category بولی نہیں ملی';
        case 'orders':
          return 'کوئی $category آرڈر نہیں';
      }
    }

    final scansMatch = RegExp(r'^There are no scans under (.+)$')
        .firstMatch(key);
    if (scansMatch != null) {
      return '${scansMatch.group(1)} کے تحت کوئی اسکین نہیں ہے';
    }

    final notificationsMatch = RegExp(r'^You have no notifications in (.+)$')
        .firstMatch(key);
    if (notificationsMatch != null) {
      return '${notificationsMatch.group(1)} میں کوئی اطلاع نہیں';
    }

    final listingMatch = RegExp(r'^(.+) · ~([\d,]+) fruits \(AI estimate\)$')
        .firstMatch(key);
    if (listingMatch != null) {
      return '${listingMatch.group(1)} · تقریباً ${listingMatch.group(2)} پھل (AI تخمینہ)';
    }

    final scanResultMatch = RegExp(r'^(.+) · Today · sample result$')
        .firstMatch(key);
    if (scanResultMatch != null) {
      return '${scanResultMatch.group(1)} · آج · نمونہ نتیجہ';
    }

    final ripenessMatch = RegExp(r'^Ripe (\d+)% · Visibly healthy (\d+)%$')
        .firstMatch(key);
    if (ripenessMatch != null) {
      return '${ripenessMatch.group(1)}% پکا · ${ripenessMatch.group(2)}% بظاہر صحت مند';
    }

    final askingMatch = RegExp(r'^Asking PKR (.+)$').firstMatch(key);
    if (askingMatch != null) {
      return 'طلب کردہ قیمت PKR ${askingMatch.group(1)}';
    }

    final minimumBidMatch = RegExp(r'^Min bid PKR (.+)$').firstMatch(key);
    if (minimumBidMatch != null) {
      return 'کم از کم بولی PKR ${minimumBidMatch.group(1)}';
    }

    final demoTabMatch = RegExp(r'^Demo mode: (.+) tab is not connected yet\.$')
        .firstMatch(key);
    if (demoTabMatch != null) {
      final label = demoTabMatch.group(1) ?? '';
      final translatedLabel = _urduValues[label] ?? label;
      return 'ڈیمو موڈ: $translatedLabel ٹیب ابھی منسلک نہیں ہے۔';
    }

    final imageErrorMatch = RegExp(
      r'^(Could not pick image|Could not update image): (.+)$',
    ).firstMatch(key);
    if (imageErrorMatch != null) {
      final action = imageErrorMatch.group(1) == 'Could not pick image'
          ? 'تصویر منتخب نہیں ہو سکی'
          : 'تصویر اپ ڈیٹ نہیں ہو سکی';
      return '$action: ${imageErrorMatch.group(2)}';
    }

    final profileMatch = RegExp(r'^(.+) · (grower|vendor)$').firstMatch(key);
    if (profileMatch != null) {
      final role = profileMatch.group(2)!.toLowerCase() == 'grower'
          ? 'کاشتکار'
          : 'فروخت کنندہ';
      return '${profileMatch.group(1)} · $role';
    }

    final accountBadgeMatch = RegExp(r'^(GROWER|VENDOR) ACCOUNT$')
        .firstMatch(key);
    if (accountBadgeMatch != null) {
      final role = accountBadgeMatch.group(1) == 'GROWER'
          ? 'کاشتکار'
          : 'فروخت کنندہ';
      return '$role کا اکاؤنٹ';
    }

    final deletedMatch = RegExp(r'^(.+) deleted\.$').firstMatch(key);
    if (deletedMatch != null) {
      return '${deletedMatch.group(1)} حذف کر دیا گیا۔';
    }

    final growerMatch = RegExp(r'^Grower: (.+)$').firstMatch(key);
    if (growerMatch != null) return 'کاشتکار: ${growerMatch.group(1)}';

    final orderIdMatch = RegExp(r'^Order ID: (.+)$').firstMatch(key);
    if (orderIdMatch != null) return 'آرڈر نمبر: ${orderIdMatch.group(1)}';

    final percentPaidMatch = RegExp(r'^(\d+(?:\.\d+)?)% Paid$').firstMatch(key);
    if (percentPaidMatch != null) {
      return '${percentPaidMatch.group(1)}٪ ادا شدہ';
    }

    final paidScheduleMatch = RegExp(
      r'^(\d+(?:\.\d+)?)% paid\. Contract schedule synced with active deals\.$',
    ).firstMatch(key);
    if (paidScheduleMatch != null) {
      return '${paidScheduleMatch.group(1)}٪ ادا شدہ۔ معاہدے کا شیڈول فعال سودوں کے ساتھ منسلک ہے۔';
    }

    final paymentPercentMatch = RegExp(r'^(\d+(?:\.\d+)?)% Paid \(PKR (.+)\)$')
        .firstMatch(key);
    if (paymentPercentMatch != null) {
      return '${paymentPercentMatch.group(1)}٪ ادا شدہ (PKR ${paymentPercentMatch.group(2)})';
    }

    final labelAmountMatch = RegExp(
      r'^(Asking|Min|Bid Amount|Remaining): PKR (.+)$',
    ).firstMatch(key);
    if (labelAmountMatch != null) {
      final label = switch (labelAmountMatch.group(1)) {
        'Asking' => 'طلب کردہ قیمت',
        'Min' => 'کم از کم بولی',
        'Bid Amount' => 'بولی کی رقم',
        _ => 'باقی رقم',
      };
      return '$label: PKR ${labelAmountMatch.group(2)}';
    }

    final minimumListingBidMatch = RegExp(
      r'^Minimum bid for this listing: PKR (.+)$',
    ).firstMatch(key);
    if (minimumListingBidMatch != null) {
      return 'اس فہرست کے لیے کم از کم بولی: PKR ${minimumListingBidMatch.group(1)}';
    }

    final bidValidationMatch = RegExp(r'^Bid must be at least PKR (.+)\.$')
        .firstMatch(key);
    if (bidValidationMatch != null) {
      return 'بولی کم از کم PKR ${bidValidationMatch.group(1)} ہونی چاہیے۔';
    }

    final relativeDateMatch = RegExp(r'^(\d+) days ago$').firstMatch(key);
    if (relativeDateMatch != null) {
      return '${relativeDateMatch.group(1)} دن پہلے';
    }

    final resendCountdownMatch = RegExp(r'^Resend in (.+)$').firstMatch(key);
    if (resendCountdownMatch != null) {
      return '${resendCountdownMatch.group(1)} میں دوبارہ بھیجیں';
    }

    final confirmedBidMatch = RegExp(r'^Confirmed Bid: (.+)$').firstMatch(key);
    if (confirmedBidMatch != null) {
      return 'تصدیق شدہ بولی: ${confirmedBidMatch.group(1)}';
    }

    final placedMatch = RegExp(r'^Placed (.+)$').firstMatch(key);
    if (placedMatch != null) {
      return 'لگائی گئی: ${placedMatch.group(1)}';
    }

    final newCountMatch = RegExp(r'^(.+) new$').firstMatch(key);
    if (newCountMatch != null) {
      return '${newCountMatch.group(1)} نئی';
    }

    final amountMatch = RegExp(r'^PKR (.+)$').firstMatch(key);
    if (amountMatch != null) return 'PKR ${amountMatch.group(1)}';

    final resetCodeMatch = RegExp(r'^Password reset (OTP|code) sent to (.+)\.$')
        .firstMatch(key);
    if (resetCodeMatch != null) {
      return 'پاس ورڈ ری سیٹ کوڈ ${resetCodeMatch.group(2)} پر بھیج دیا گیا۔';
    }

    final codeSentMatch = RegExp(r'^Verification code sent to (.+)\.$')
        .firstMatch(key);
    if (codeSentMatch != null) {
      return 'تصدیقی کوڈ ${codeSentMatch.group(1)} پر بھیج دیا گیا۔';
    }

    final resendMatch = RegExp(r'^Resend code requested for (.+)\.$')
        .firstMatch(key);
    if (resendMatch != null) {
      return '${resendMatch.group(1)} کے لیے کوڈ دوبارہ بھیجنے کی درخواست کر دی گئی۔';
    }

    final summaryMatch = RegExp(
      r'^ORIVIS Scan Report \((.+)\):\nFruit Count: (.+)\nRipeness: (.+)\nHealth: (.+)\nEstimated Crop Value: (.+)$',
    ).firstMatch(key);
    if (summaryMatch != null) {
      return 'ORIVIS اسکین رپورٹ (${summaryMatch.group(1)}):\nپھلوں کی تعداد: ${summaryMatch.group(2)}\nپکنے کی حالت: ${summaryMatch.group(3)}\nصحت: ${summaryMatch.group(4)}\nفصل کی تخمینی قیمت: ${summaryMatch.group(5)}';
    }

    return key;
  }

  Future<void> loadLanguage() async {
    if (_isLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString('orivis_selected_language');
      _currentLanguage = savedLanguage == 'Urdu' ? 'Urdu' : 'English';
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading language: $e');
    }
  }

  Future<void> setLanguage(String lang) async {
    if (lang != 'English' && lang != 'Urdu') {
      throw ArgumentError.value(lang, 'lang', 'Unsupported language');
    }
    _currentLanguage = lang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('orivis_selected_language', lang);
    } catch (e) {
      debugPrint('Error saving language: $e');
    }
  }
}

extension StringTranslationExtension on String {
  String get tr => LanguageStateService().tr(this);
}
