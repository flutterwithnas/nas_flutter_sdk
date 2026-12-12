/// Supported built-in SDK languages (`'en'` for English, `'bd'` for Bengali, `'hi'` for Hindi).
class NasSdkLanguage {
  /// English (default).
  static const String en = 'en';

  /// Bengali (বাংলা).
  static const String bd = 'bd';

  /// Hindi (हिन्दी).
  static const String hi = 'hi';

  /// All supported canonical SDK language codes.
  static const List<String> supported = <String>[en, bd, hi];

  /// Current active SDK language code (`'en'`, `'bd'`, or `'hi'`).
  static String current = en;

  /// Returns `true` when the active SDK language is Bengali (`'bd'`).
  static bool get isBengali => current.trim().toLowerCase() == bd;

  /// Returns `true` when the active SDK language is Hindi (`'hi'`).
  static bool get isHindi => current.trim().toLowerCase() == hi;

  /// Configures the SDK language (`'en'` by default, `'bd'` / `'bn'` for Bengali, or `'hi'` for Hindi).
  static void configure(String? language) {
    if (language == null) return;
    final normalized = language.trim().toLowerCase();
    if (normalized == bd || normalized == 'bn') {
      current = bd;
    } else if (normalized == hi) {
      current = hi;
    } else {
      current = en;
    }
  }

  /// Resets the SDK language back to English (`'en'`).
  static void reset() {
    current = en;
  }
}

/// Centralized localized strings for all built-in SDK UI and error messages.
class NasSdkStrings {
  static String _pick({required String en, required String bd, required String hi}) {
    if (NasSdkLanguage.isBengali) return bd;
    if (NasSdkLanguage.isHindi) return hi;
    return en;
  }

  static String get sorry => _pick(en: 'Sorry', bd: 'দুঃখিত', hi: 'क्षमा करें');
  static String get sorryExclamation => _pick(en: 'Sorry!', bd: 'দুঃখিত!', hi: 'क्षमा करें!');
  static String get close => _pick(en: 'Close', bd: 'বন্ধ করুন', hi: 'बंद करें');
  static String get goBack => _pick(en: 'Go Back', bd: 'ফিরে যান', hi: 'वापस जाएँ');
  static String get tryAgain => _pick(en: 'Try Again', bd: 'পুনরায় চেষ্টা করুন', hi: 'पुनः प्रयास करें');

  // OTP Page
  static String get otpTitle => _pick(en: 'OTP Verification', bd: 'ওটিপি ভেরিফিকেশন', hi: 'ओटीपी सत्यापन');
  static String get otpVerify => _pick(en: 'Verify', bd: 'যাচাই করুন', hi: 'सत्यापित करें');
  static String get otpSentPrefix =>
      _pick(en: 'OTP has been sent to ', bd: 'ওটিপি পাঠানো হয়েছে ', hi: 'आपके नंबर ');
  static String get otpSentSuffix =>
      _pick(en: '', bd: '', hi: ' पर ओटीपी भेजा गया है');
  static String get otpNotReceived =>
      _pick(en: "Didn't receive OTP?", bd: 'ওটিপি পাননি?', hi: 'ओटीपी नहीं मिला?');
  static String get otpResend => _pick(en: 'Resend', bd: 'পুনরায় পাঠান', hi: 'पुनः भेजें');

  // Networking & Error Messages
  static String get requestNotCompleted => _pick(
    en: 'Request could not be completed. Please try again.',
    bd: 'অনুরোধটি সম্পন্ন হয়নি। দয়া করে পুনরায় চেষ্টা করুন।',
    hi: 'अनुरोध पूरा नहीं हो सका। कृपया पुनः प्रयास करें।',
  );

  static String get success201Title => _pick(en: 'Success (10201)', bd: 'সফল (১০২০১)', hi: 'सफल (10201)');

  static String get fallbackTryAgain => _pick(
    en: 'Sorry! Please try again.',
    bd: 'দুঃখিত! দয়া করে পুনরায় চেষ্টা করুন।।',
    hi: 'क्षमा करें! कृपया पुनः प्रयास करें।',
  );

  static String get serverErrorMessage => _pick(
    en: 'Please try again. Sorry for the temporary inconvenience!',
    bd: 'দয়া করে পুনরায় চেষ্টা করুন। সাময়িক অসুবিধার জন্য দুঃখিত!',
    hi: 'कृपया पुनः प्रयास करें। अस्थायी असुविधा के लिए क्षमा चाहते हैं!',
  );

  static String get connectionTimeoutMessage => _pick(
    en: '10001. Connection timed out. Please check your internet and try again.',
    bd: '10001. সংযোগের সময়সীমা শেষ হয়েছে। আপনার ইন্টারনেট পরীক্ষা করে পুনরায় চেষ্টা করুন।',
    hi: '10001. कनेक्शन का समय समाप्त हो गया है। कृपया अपना इंटरनेट जाँचें और पुनः प्रयास करें।',
  );

  static String get noInternetMessage => _pick(
    en: '10002. No internet connection found. Please check your connection.',
    bd: '10002. ইন্টারনেট সংযোগ পাওয়া যায়নি। দয়া করে সংযোগ পরীক্ষা করুন।',
    hi: '10002. इंटरनेट कनेक्शन नहीं मिला। कृपया अपना कनेक्शन जाँचें।',
  );

  static Map<int, String> get defaultStatusMessages => {
    200: _pick(
      en: '10200. Request succeeded (OK)',
      bd: '10200. অনুরোধটি সফল হয়েছে (OK)',
      hi: '10200. अनुरोध सफल रहा (OK)',
    ),
    201: _pick(
      en: '10201. Successfully completed or created (Created)',
      bd: '10201. সফলভাবে সম্পন্ন বা তৈরি হয়েছে (Created)',
      hi: '10201. सफलतापूर्वक संपन्न या निर्मित हुआ (Created)',
    ),
    400: _pick(
      en: '10400. Sorry, the request could not be processed. Please try again.',
      bd: '10400. দুঃখিত, কাজটি হয়নি। আবার চেষ্টা করুন।',
      hi: '10400. क्षमा करें, अनुरोध संसाधित नहीं हो सका। कृपया पुनः प्रयास करें।',
    ),
    401: _pick(
      en: '10401. Your session has expired. Please log in again.',
      bd: '10401. আপনার লগইনের সময় শেষ। আবার লগইন করুন।',
      hi: '10401. आपका सत्र समाप्त हो गया है। कृपया पुनः लॉगिन करें।',
    ),
    402: _pick(
      en: '10402. Payment is required to access this service.',
      bd: '10402. এই সেবা পেতে পেমেন্ট করতে হবে।',
      hi: '10402. इस सेवा का उपयोग करने के लिए भुगतान आवश्यक है।',
    ),
    403: _pick(
      en: '10403. Sorry, access to this page is forbidden.',
      bd: '10403. দুঃখিত, এই পেজে প্রবেশ করা যাচ্ছে না।',
      hi: '10403. क्षमा करें, इस पृष्ठ तक पहुँच की अनुमति नहीं है।',
    ),
    404: _pick(
      en: '10404. Sorry, the requested page was not found.',
      bd: '10404. দুঃখিত, পেজটি খুঁজে পাওয়া যাচ্ছে না।',
      hi: '10404. क्षमा करें, अनुरोधित पृष्ठ नहीं मिला।',
    ),
    405: _pick(
      en: '10405. Sorry, this action is not allowed here.',
      bd: '10405. দুঃখিত, এই কাজটি এখানে করা যাবে না।',
      hi: '10405. क्षमा करें, यहाँ इस कार्य की अनुमति नहीं है।',
    ),
    406: _pick(
      en: '10406. Sorry, this request cannot be accepted right now.',
      bd: '10406. দুঃখিত, কাজটি এখন করা যাচ্ছে না।',
      hi: '10406. क्षमा करें, यह अनुरोध अभी स्वीकार नहीं किया जा सकता।',
    ),
    408: _pick(
      en: '10408. Request took too long. Please try again.',
      bd: '10408. অনেক সময় লাগছে। আবার চেষ্টা করুন।',
      hi: '10408. अनुरोध में बहुत समय लग गया। कृपया पुनः प्रयास करें।',
    ),
    409: _pick(
      en: '10409. Data has changed. Please refresh and try again.',
      bd: '10409. তথ্য বদলে গেছে। পেজ রিফ্রেশ করুন।',
      hi: '10409. डेटा बदल गया है। कृपया पृष्ठ रिफ्रेश करें और पुनः प्रयास करें।',
    ),
    410: _pick(
      en: '10410. Sorry, this resource is no longer available.',
      bd: '10410. দুঃখিত, এই পেজটি আর নেই।',
      hi: '10410. क्षमा करें, यह संसाधन अब उपलब्ध नहीं है।',
    ),
    412: _pick(
      en: '10412. Some information does not match. Please try again.',
      bd: '10412. কিছু তথ্য মিলছে না। আবার চেষ্টা করুন।',
      hi: '10412. कुछ जानकारी मेल नहीं खाती। कृपया पुनः प्रयास करें।',
    ),
    413: _pick(
      en: '10413. File is too large. Please upload a smaller file.',
      bd: '10413. ফাইলটি অনেক বড়। ছোট ফাইল দিন।',
      hi: '10413. फ़ाइल बहुत बड़ी है। कृपया छोटी फ़ाइल अपलोड करें।',
    ),
    415: _pick(
      en: '10415. Unsupported file type. Please choose another file.',
      bd: '10415. এই ফাইলটি দেওয়া যাবে না। অন্য ফাইল দিন।',
      hi: '10415. यह फ़ाइल प्रकार समर्थित नहीं है। कृपया कोई अन्य फ़ाइल चुनें।',
    ),
    422: _pick(
      en: '10422. Invalid information provided. Please check and try again.',
      bd: '10422. তথ্য সঠিক নয়। দেখে আবার দিন।',
      hi: '10422. दी गई जानकारी अमान्य है। कृपया जाँचें और पुनः प्रयास करें।',
    ),
    429: _pick(
      en: '10429. Too many attempts. Please wait a moment and try again.',
      bd: '10429. অনেকবার চেষ্টা হয়েছে। একটু পরে আবার করুন।',
      hi: '10429. बहुत अधिक प्रयास किए गए हैं। कृपया थोड़ी देर प्रतीक्षा करें और पुनः प्रयास करें।',
    ),
    500: '10500. $serverErrorMessage',
    502: '10502. $serverErrorMessage',
    503: '10503. $serverErrorMessage',
    504: '10504. $serverErrorMessage',
  };

  static String errorBadge(int? status) {
    if (status == null) return _pick(en: 'Error', bd: 'ত্রুটি', hi: 'त्रुटि');
    if (status == 404) return _pick(en: 'Not Found: 10404', bd: 'পাওয়া যায়নি: ১০৪০৪', hi: 'नहीं मिला: 10404');
    if (status == 429) return _pick(en: 'Rate Limit: 10429', bd: 'অনুরোধ সীমা: ১০৪২৯', hi: 'अनुरोध सीमा: 10429');
    if (status == 400) return _pick(en: 'Bad Request: 10400', bd: 'ভুল অনুরোধ: ১০৪০০', hi: 'अमान्य अनुरोध: 10400');
    if (status == 401) return _pick(en: 'Unauthorized: 10401', bd: 'অনুমতি নেই: ১০৪০১', hi: 'अनधिकृत: 10401');
    if (status == 403) return _pick(en: 'Forbidden: 10403', bd: 'নিষিদ্ধ: ১০৪০৩', hi: 'निषिद्ध: 10403');
    if (status == 409) return _pick(en: 'Conflict: 10409', bd: 'বিরোধ: ১০৪০৯', hi: 'टकराव: 10409');
    if (status == 422) {
      return _pick(en: 'Validation Failed: 10422', bd: 'যাচাই ব্যর্থ: ১০৪২২', hi: 'सत्यापन विफल: 10422');
    }
    if (status == 502) return _pick(en: 'Bad Gateway: 10502', bd: 'গেটওয়ে সমস্যা: ১০৫০২', hi: 'गेटवे त्रुटि: 10502');
    if (status == 504) {
      return _pick(en: 'Gateway Timeout: 10504', bd: 'গেটওয়ে টাইমআউট: ১০৫০৪', hi: 'गेटवे समय समाप्त: 10504');
    }
    if (status >= 500) {
      return _pick(en: 'Server Error: 10$status', bd: 'সার্ভার সমস্যা: 10$status', hi: 'सर्वर त्रुटि: 10$status');
    }
    return _pick(en: 'Error: 10$status', bd: 'ত্রুটি: 10$status', hi: 'त्रुटि: 10$status');
  }
}
