/// Supported built-in SDK languages (`'en'` for English, `'bd'` for Bengali).
class NasSdkLanguage {
  /// English (default).
  static const String en = 'en';

  /// Bengali (বাংলা).
  static const String bd = 'bd';

  /// Current active SDK language code (`'en'` or `'bd'`).
  static String current = en;

  /// Returns `true` when the active SDK language is Bengali (`'bd'`).
  static bool get isBengali => current.trim().toLowerCase() == bd;

  /// Configures the SDK language (`'en'` by default, or `'bd'` for Bengali).
  static void configure(String? language) {
    if (language == null) return;
    final normalized = language.trim().toLowerCase();
    current = normalized == bd ? bd : en;
  }

  /// Resets the SDK language back to English (`'en'`).
  static void reset() {
    current = en;
  }
}

/// Centralized localized strings for all built-in SDK UI and error messages.
class NasSdkStrings {
  static bool get _isBd => NasSdkLanguage.isBengali;

  static String get sorry => _isBd ? 'দুঃখিত' : 'Sorry';
  static String get sorryExclamation => _isBd ? 'দুঃখিত!' : 'Sorry!';
  static String get close => _isBd ? 'বন্ধ করুন' : 'Close';
  static String get goBack => _isBd ? 'ফিরে যান' : 'Go Back';
  static String get tryAgain => _isBd ? 'পুনরায় চেষ্টা করুন' : 'Try Again';

  // OTP Page
  static String get otpTitle => _isBd ? 'ওটিপি ভেরিফিকেশন' : 'OTP Verification';
  static String get otpVerify => _isBd ? 'যাচাই করুন' : 'Verify';
  static String get otpSentPrefix => _isBd ? 'ওটিপি পাঠানো হয়েছে ' : 'OTP has been sent to ';
  static String get otpNotReceived => _isBd ? 'ওটিপি পাননি?' : "Didn't receive OTP?";
  static String get otpResend => _isBd ? 'পুনরায় পাঠান' : 'Resend';

  // Networking & Error Messages
  static String get requestNotCompleted =>
      _isBd ? 'অনুরোধটি সম্পন্ন হয়নি। দয়া করে পুনরায় চেষ্টা করুন।' : 'Request could not be completed. Please try again.';

  static String get success201Title => _isBd ? 'সফল (১০২০১)' : 'Success (10201)';

  static String get fallbackTryAgain =>
      _isBd ? 'দুঃখিত! দয়া করে পুনরায় চেষ্টা করুন।।' : 'Sorry! Please try again.';

  static String get serverErrorMessage => _isBd
      ? 'দয়া করে পুনরায় চেষ্টা করুন। সাময়িক অসুবিধার জন্য দুঃখিত!'
      : 'Please try again. Sorry for the temporary inconvenience!';

  static String get connectionTimeoutMessage => _isBd
      ? '10001. সংযোগের সময়সীমা শেষ হয়েছে। আপনার ইন্টারনেট পরীক্ষা করে পুনরায় চেষ্টা করুন।'
      : '10001. Connection timed out. Please check your internet and try again.';

  static String get noInternetMessage => _isBd
      ? '10002. ইন্টারনেট সংযোগ পাওয়া যায়নি। দয়া করে সংযোগ পরীক্ষা করুন।'
      : '10002. No internet connection found. Please check your connection.';

  static Map<int, String> get defaultStatusMessages => {
    200: _isBd ? '10200. অনুরোধটি সফল হয়েছে (OK)' : '10200. Request succeeded (OK)',
    201: _isBd ? '10201. সফলভাবে সম্পন্ন বা তৈরি হয়েছে (Created)' : '10201. Successfully completed or created (Created)',
    400: _isBd ? '10400. দুঃখিত, কাজটি হয়নি। আবার চেষ্টা করুন।' : '10400. Sorry, the request could not be processed. Please try again.',
    401: _isBd ? '10401. আপনার লগইনের সময় শেষ। আবার লগইন করুন।' : '10401. Your session has expired. Please log in again.',
    402: _isBd ? '10402. এই সেবা পেতে পেমেন্ট করতে হবে।' : '10402. Payment is required to access this service.',
    403: _isBd ? '10403. দুঃখিত, এই পেজে প্রবেশ করা যাচ্ছে না।' : '10403. Sorry, access to this page is forbidden.',
    404: _isBd ? '10404. দুঃখিত, পেজটি খুঁজে পাওয়া যাচ্ছে না।' : '10404. Sorry, the requested page was not found.',
    405: _isBd ? '10405. দুঃখিত, এই কাজটি এখানে করা যাবে না।' : '10405. Sorry, this action is not allowed here.',
    406: _isBd ? '10406. দুঃখিত, কাজটি এখন করা যাচ্ছে না।' : '10406. Sorry, this request cannot be accepted right now.',
    408: _isBd ? '10408. অনেক সময় লাগছে। আবার চেষ্টা করুন।' : '10408. Request took too long. Please try again.',
    409: _isBd ? '10409. তথ্য বদলে গেছে। পেজ রিফ্রেশ করুন।' : '10409. Data has changed. Please refresh and try again.',
    410: _isBd ? '10410. দুঃখিত, এই পেজটি আর নেই।' : '10410. Sorry, this resource is no longer available.',
    412: _isBd ? '10412. কিছু তথ্য মিলছে না। আবার চেষ্টা করুন।' : '10412. Some information does not match. Please try again.',
    413: _isBd ? '10413. ফাইলটি অনেক বড়। ছোট ফাইল দিন।' : '10413. File is too large. Please upload a smaller file.',
    415: _isBd ? '10415. এই ফাইলটি দেওয়া যাবে না। অন্য ফাইল দিন।' : '10415. Unsupported file type. Please choose another file.',
    422: _isBd ? '10422. তথ্য সঠিক নয়। দেখে আবার দিন।' : '10422. Invalid information provided. Please check and try again.',
    429: _isBd ? '10429. অনেকবার চেষ্টা হয়েছে। একটু পরে আবার করুন।' : '10429. Too many attempts. Please wait a moment and try again.',
    500: '10500. $serverErrorMessage',
    502: '10502. $serverErrorMessage',
    503: '10503. $serverErrorMessage',
    504: '10504. $serverErrorMessage',
  };

  static String errorBadge(int? status) {
    if (status == null) return _isBd ? 'ত্রুটি' : 'Error';
    if (status == 404) return _isBd ? 'পাওয়া যায়নি: ১০৪০৪' : 'Not Found: 10404';
    if (status == 429) return _isBd ? 'অনুরোধ সীমা: ১০৪২৯' : 'Rate Limit: 10429';
    if (status == 400) return _isBd ? 'ভুল অনুরোধ: ১০৪০০' : 'Bad Request: 10400';
    if (status == 401) return _isBd ? 'অনুমতি নেই: ১০৪০১' : 'Unauthorized: 10401';
    if (status == 403) return _isBd ? 'নিষিদ্ধ: ১০৪০৩' : 'Forbidden: 10403';
    if (status == 409) return _isBd ? 'বিরোধ: ১০৪০৯' : 'Conflict: 10409';
    if (status == 422) return _isBd ? 'যাচাই ব্যর্থ: ১০৪২২' : 'Validation Failed: 10422';
    if (status == 502) return _isBd ? 'গেটওয়ে সমস্যা: ১০৫০২' : 'Bad Gateway: 10502';
    if (status == 504) return _isBd ? 'গেটওয়ে টাইমআউট: ১০৫০৪' : 'Gateway Timeout: 10504';
    if (status >= 500) return _isBd ? 'সার্ভার সমস্যা: 10$status' : 'Server Error: 10$status';
    return _isBd ? 'ত্রুটি: 10$status' : 'Error: 10$status';
  }
}
