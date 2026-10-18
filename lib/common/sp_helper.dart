import 'package:shared_preferences/shared_preferences.dart';
import 'app_string.dart';

class SPHelper {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Initialize SharedPreferences in main()
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- Login State ---
  static Future<bool> setIsLogin(bool value) async {
    final prefs = await instance;
    return await prefs.setBool(AppStrings.isLogin, value);
  }

  static bool getIsLogin() {
    return _prefs?.getBool(AppStrings.isLogin) ?? false;
  }

  // --- User ID / UID ---
  static Future<bool> setUserID(String userID) async {
    final prefs = await instance;
    return await prefs.setString(AppStrings.userID, userID);
  }

  static String getUserID() {
    return _prefs?.getString(AppStrings.userID) ?? '';
  }

  // --- Full Name ---
  static Future<bool> setFullName(String name) async {
    final prefs = await instance;
    return await prefs.setString(AppStrings.fullName, name);
  }

  static String getFullName() {
    return _prefs?.getString(AppStrings.fullName) ?? '';
  }

  // --- Email ID ---
  static Future<bool> setEmailID(String email) async {
    final prefs = await instance;
    return await prefs.setString(AppStrings.emailID, email);
  }

  static String getEmailID() {
    return _prefs?.getString(AppStrings.emailID) ?? '';
  }

  // --- User Image / Avatar URL ---
  static Future<bool> setUserImage(String imageUrl) async {
    final prefs = await instance;
    return await prefs.setString(AppStrings.userImage, imageUrl);
  }

  static String getUserImage() {
    return _prefs?.getString(AppStrings.userImage) ?? '';
  }

  // --- First Time Open ---
  static Future<bool> setIsFirstTime(bool value) async {
    final prefs = await instance;
    return await prefs.setBool(AppStrings.isFirstTime, value);
  }

  static bool getIsFirstTime() {
    return _prefs?.getBool(AppStrings.isFirstTime) ?? true;
  }

  // --- Save Full User Profile Data ---
  static Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    required String imageUrl,
  }) async {
    final prefs = await instance;
    await prefs.setBool(AppStrings.isLogin, true);
    await prefs.setString(AppStrings.userID, uid);
    await prefs.setString(AppStrings.fullName, name);
    await prefs.setString(AppStrings.emailID, email);
    await prefs.setString(AppStrings.userImage, imageUrl);
  }

  // --- Clear Session on Logout ---
  static Future<void> clearSession() async {
    final prefs = await instance;
    await prefs.setBool(AppStrings.isLogin, false);
    await prefs.setString(AppStrings.userID, '');
    await prefs.setString(AppStrings.fullName, '');
    await prefs.setString(AppStrings.emailID, '');
    await prefs.setString(AppStrings.userImage, '');
  }
}
