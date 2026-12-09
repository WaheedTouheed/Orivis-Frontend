import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileStateService extends ChangeNotifier {
  static final ProfileStateService _instance = ProfileStateService._internal();
  factory ProfileStateService() => _instance;
  ProfileStateService._internal();

  File? _profileImageFile;
  String _userName = 'User';
  String _userEmail = 'user@example.com';
  String _userPhone = '';

  static const _nameKey = 'profile_name';
  static const _emailKey = 'profile_email';
  static const _phoneKey = 'profile_phone';
  static const _imagePathKey = 'profile_image_path';

  File? get profileImageFile => _profileImageFile;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;

  Future<void> loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    _userName = preferences.getString(_nameKey) ?? 'User';
    _userEmail = preferences.getString(_emailKey) ?? 'user@example.com';
    _userPhone = preferences.getString(_phoneKey) ?? '';
    final imagePath = preferences.getString(_imagePathKey);
    _profileImageFile = imagePath != null && File(imagePath).existsSync()
        ? File(imagePath)
        : null;
    notifyListeners();
  }

  Future<void> setProfileImage(File file) async {
    _profileImageFile = file;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_imagePathKey, file.path);
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    File? imageFile,
  }) async {
    if (name != null && name.isNotEmpty) _userName = name;
    if (email != null && email.isNotEmpty) _userEmail = email;
    if (phone != null) _userPhone = phone;
    if (imageFile != null) _profileImageFile = imageFile;
    final preferences = await SharedPreferences.getInstance();
    if (name != null && name.isNotEmpty) {
      await preferences.setString(_nameKey, name);
    }
    if (email != null && email.isNotEmpty) {
      await preferences.setString(_emailKey, email);
    }
    if (phone != null) await preferences.setString(_phoneKey, phone);
    if (imageFile != null) {
      await preferences.setString(_imagePathKey, imageFile.path);
    }
    notifyListeners();
  }

  Future<void> updateProfileImage(String path) async {
    _profileImageFile = File(path);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_imagePathKey, path);
    notifyListeners();
  }

  Future<void> clearProfileImage() async {
    _profileImageFile = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_imagePathKey);
    notifyListeners();
  }

  Future<void> clearProfile() async {
    _userName = 'User';
    _userEmail = 'user@example.com';
    _userPhone = '';
    _profileImageFile = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_nameKey);
    await preferences.remove(_emailKey);
    await preferences.remove(_phoneKey);
    await preferences.remove(_imagePathKey);
    notifyListeners();
  }
}
