import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_exceptions.dart';
import '../storage/secure_storage_service.dart';
import 'storage_service.dart';

class ProfileStateService extends ChangeNotifier {
  static final ProfileStateService _instance = ProfileStateService._internal();
  factory ProfileStateService() => _instance;
  ProfileStateService._internal();

  String? _profileImageUrl;
  String? _profileImagePath;
  String? _profileImageBucket;
  int _imageVersion = 0;

  bool _isUploadingImage = false;
  bool _isLoadingProfile = false;
  String? _imageError;
  DateTime? _lastSignedUrlRefresh;

  String _userName = 'User';
  String _userEmail = 'user@example.com';
  String _userPhone = '';
  String _userRole = '';
  String? _businessName;
  String? _businessLocation;

  static const _nameKey = 'profile_name';
  static const _emailKey = 'profile_email';
  static const _phoneKey = 'profile_phone';
  static const _roleKey = 'profile_role';
  static const _businessNameKey = 'profile_business_name';
  static const _businessLocationKey = 'profile_business_location';
  static const _legacyImagePathKey = 'profile_image_path';
  static const _legacyImageUrlKey = 'profile_image_url';

  String? get profileImageUrl => _profileImageUrl;
  String? get profileImagePath => _profileImagePath;
  String? get profileImageBucket => _profileImageBucket;
  int get imageVersion => _imageVersion;
  bool get hasProfileImage =>
      _profileImageUrl != null && _profileImageUrl!.isNotEmpty;

  /// Kept only as null unless needed by legacy callers; profile pictures
  /// are always served from Supabase Storage via [profileImageUrl].
  File? get profileImageFile => null;

  bool get isUploadingImage => _isUploadingImage;
  bool get isLoadingProfile => _isLoadingProfile;
  String? get imageError => _imageError;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String get userRole => _userRole;
  String? get businessName => _businessName;
  String? get businessLocation => _businessLocation;

  Future<void> _evictImageUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      await NetworkImage(url).evict();
    } catch (_) {}
  }

  Future<void> _applyRemoteProfile(ProfileRemoteData remote) async {
    final previousUrl = _profileImageUrl;
    final previousPath = _profileImagePath;

    if (remote.fullName != null && remote.fullName!.isNotEmpty) {
      _userName = remote.fullName!;
    } else if (remote.businessName != null && remote.businessName!.isNotEmpty) {
      _userName = remote.businessName!;
    }
    if (remote.email.isNotEmpty) _userEmail = remote.email;
    if (remote.phoneNumber != null) _userPhone = remote.phoneNumber!;
    if (remote.role.isNotEmpty) _userRole = remote.role;
    if (remote.businessName != null) _businessName = remote.businessName;
    if (remote.businessLocation != null) {
      _businessLocation = remote.businessLocation;
    }

    _profileImageBucket = remote.profileImageBucket;
    _profileImagePath = remote.profileImagePath;
    _profileImageUrl =
        (remote.profileImageUrl != null && remote.profileImageUrl!.isNotEmpty)
            ? remote.profileImageUrl
            : null;
    _imageError = null;

    if (previousUrl != _profileImageUrl || previousPath != _profileImagePath) {
      await _evictImageUrl(previousUrl);
      _imageVersion++;
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_nameKey, _userName);
    await preferences.setString(_emailKey, _userEmail);
    await preferences.setString(_phoneKey, _userPhone);
    if (_userRole.isNotEmpty) await preferences.setString(_roleKey, _userRole);
    if (_businessName != null) {
      await preferences.setString(_businessNameKey, _businessName!);
    }
    if (_businessLocation != null) {
      await preferences.setString(_businessLocationKey, _businessLocation!);
    }
  }

  Future<void> loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    _userName = preferences.getString(_nameKey) ?? 'User';
    _userEmail = preferences.getString(_emailKey) ?? 'user@example.com';
    _userPhone = preferences.getString(_phoneKey) ?? '';
    _userRole = preferences.getString(_roleKey) ?? '';
    _businessName = preferences.getString(_businessNameKey);
    _businessLocation = preferences.getString(_businessLocationKey);

    // Clean up any legacy local-only image keys from older builds
    await preferences.remove(_legacyImagePathKey);
    await preferences.remove(_legacyImageUrlKey);

    notifyListeners();

    final token = await SecureStorageService().getToken();
    if (token != null && token.isNotEmpty) {
      await fetchProfileFromBackend();
    }
  }

  /// Fetches the authenticated user's profile and a fresh signed URL
  /// from GET /profile/me.
  Future<bool> fetchProfileFromBackend() async {
    final token = await SecureStorageService().getToken();
    if (token == null || token.isEmpty) return false;

    _isLoadingProfile = true;
    notifyListeners();

    try {
      final remote = await StorageService().fetchMyProfile();
      await _applyRemoteProfile(remote);
      return true;
    } catch (e) {
      debugPrint('ProfileStateService fetchProfileFromBackend failed: $e');
      return false;
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }

  /// Called when an existing signed URL fails to load (e.g. expired).
  /// Throttled so a broken network doesn't trigger a tight retry loop.
  Future<void> refreshSignedUrlIfNeeded() async {
    final now = DateTime.now();
    if (_lastSignedUrlRefresh != null &&
        now.difference(_lastSignedUrlRefresh!) < const Duration(seconds: 10)) {
      return;
    }
    _lastSignedUrlRefresh = now;
    await fetchProfileFromBackend();
  }

  /// Uploads a profile picture to Supabase Storage via the backend and updates
  /// state ONLY after both Storage upload and PostgreSQL update succeed.
  /// Throws an [ApiException] if validation or upload fails, preserving any
  /// existing working profile picture.
  Future<void> uploadProfileImage(File file) async {
    if (_isUploadingImage) return;

    _isUploadingImage = true;
    _imageError = null;
    notifyListeners();

    try {
      final remote = await StorageService().uploadProfilePicture(file: file);
      await _evictImageUrl(_profileImageUrl);
      await _applyRemoteProfile(remote);
      _imageVersion++;
      notifyListeners();
    } on ApiException catch (e) {
      _imageError = e.message;
      notifyListeners();
      rethrow;
    } catch (e) {
      final msg = 'Failed to upload profile picture: $e';
      _imageError = msg;
      notifyListeners();
      throw ApiException(message: msg);
    } finally {
      _isUploadingImage = false;
      notifyListeners();
    }
  }

  Future<void> updateProfileImage(String path) async {
    await uploadProfileImage(File(path));
  }

  Future<void> deleteProfileImage() async {
    if (_isUploadingImage) return;

    _isUploadingImage = true;
    _imageError = null;
    notifyListeners();

    try {
      final previousUrl = _profileImageUrl;
      final remote = await StorageService().deleteProfilePicture();
      await _evictImageUrl(previousUrl);
      await _applyRemoteProfile(remote);
      _imageVersion++;
      notifyListeners();
    } on ApiException catch (e) {
      _imageError = e.message;
      notifyListeners();
      rethrow;
    } finally {
      _isUploadingImage = false;
      notifyListeners();
    }
  }

  Future<void> clearProfileImage() async {
    await deleteProfileImage();
  }

  /// Updates profile text fields locally and persists them to the backend
  /// when an authenticated session exists.
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? role,
    String? businessName,
    String? businessLocation,
    String? profileImageUrl,
    String? profileImagePath,
    String? profileImageBucket,
    File? imageFile,
  }) async {
    if (name != null && name.isNotEmpty) _userName = name;
    if (email != null && email.isNotEmpty) _userEmail = email;
    if (phone != null) _userPhone = phone;
    if (role != null && role.isNotEmpty) _userRole = role;
    if (businessName != null && businessName.isNotEmpty) {
      _businessName = businessName;
    }
    if (businessLocation != null) _businessLocation = businessLocation;

    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      if (_profileImageUrl != profileImageUrl) {
        await _evictImageUrl(_profileImageUrl);
        _profileImageUrl = profileImageUrl;
        _imageVersion++;
      }
    }
    if (profileImagePath != null) _profileImagePath = profileImagePath;
    if (profileImageBucket != null) _profileImageBucket = profileImageBucket;

    final preferences = await SharedPreferences.getInstance();
    if (name != null && name.isNotEmpty) {
      await preferences.setString(_nameKey, name);
    }
    if (email != null && email.isNotEmpty) {
      await preferences.setString(_emailKey, email);
    }
    if (phone != null) await preferences.setString(_phoneKey, phone);
    if (role != null && role.isNotEmpty) {
      await preferences.setString(_roleKey, role);
    }
    if (businessName != null && businessName.isNotEmpty) {
      await preferences.setString(_businessNameKey, businessName);
    }
    if (businessLocation != null) {
      await preferences.setString(_businessLocationKey, businessLocation);
    }

    if (imageFile != null) {
      await uploadProfileImage(imageFile);
      return;
    }

    notifyListeners();

    // Sync metadata edits to backend if authenticated and caller edited profile fields
    final token = await SecureStorageService().getToken();
    if (token != null &&
        token.isNotEmpty &&
        profileImageUrl == null &&
        (name != null || phone != null || businessName != null || businessLocation != null)) {
      try {
        final remote = await StorageService().updateMyProfile(
          fullName: name,
          phoneNumber: phone,
          businessName: businessName,
          businessLocation: businessLocation,
        );
        await _applyRemoteProfile(remote);
        notifyListeners();
      } catch (e) {
        debugPrint('ProfileStateService backend metadata sync warning: $e');
      }
    }
  }

  Future<void> clearProfile() async {
    final previousUrl = _profileImageUrl;
    _userName = 'User';
    _userEmail = 'user@example.com';
    _userPhone = '';
    _userRole = '';
    _businessName = null;
    _businessLocation = null;
    _profileImageUrl = null;
    _profileImagePath = null;
    _profileImageBucket = null;
    _imageError = null;
    _isUploadingImage = false;
    _isLoadingProfile = false;
    _lastSignedUrlRefresh = null;
    _imageVersion++;

    await _evictImageUrl(previousUrl);
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}

    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_nameKey);
    await preferences.remove(_emailKey);
    await preferences.remove(_phoneKey);
    await preferences.remove(_roleKey);
    await preferences.remove(_businessNameKey);
    await preferences.remove(_businessLocationKey);
    await preferences.remove(_legacyImagePathKey);
    await preferences.remove(_legacyImageUrlKey);

    StorageService().clearCache();
    notifyListeners();
  }
}
