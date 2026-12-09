import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_exceptions.dart';

class StorageFileModel {
  final String id;
  final String accountId;
  final String role;
  final String bucketName;
  final String filePath;
  final String category;
  final String? fileType;
  final String? fileName;
  final int fileSize;
  final String signedUrl;
  final DateTime? createdAt;

  StorageFileModel({
    required this.id,
    required this.accountId,
    required this.role,
    required this.bucketName,
    required this.filePath,
    required this.category,
    this.fileType,
    this.fileName,
    this.fileSize = 0,
    required this.signedUrl,
    this.createdAt,
  });

  factory StorageFileModel.fromJson(Map<String, dynamic> json) {
    return StorageFileModel(
      id: json['id']?.toString() ?? '',
      accountId: json['account_id']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      bucketName: json['bucket_name']?.toString() ?? '',
      filePath: json['file_path']?.toString() ?? '',
      category: json['category']?.toString() ?? 'profile',
      fileType: json['file_type']?.toString(),
      fileName: json['file_name']?.toString(),
      fileSize: json['file_size'] is int
          ? json['file_size']
          : (int.tryParse(json['file_size']?.toString() ?? '0') ?? 0),
      signedUrl: json['signed_url']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class ProfileRemoteData {
  final String accountId;
  final String email;
  final String role;
  final String? fullName;
  final String? phoneNumber;
  final String? businessName;
  final String? businessLocation;
  final String? profileImageBucket;
  final String? profileImagePath;
  final String? profileImageUrl;
  final DateTime? profileImageUpdatedAt;

  ProfileRemoteData({
    required this.accountId,
    required this.email,
    required this.role,
    this.fullName,
    this.phoneNumber,
    this.businessName,
    this.businessLocation,
    this.profileImageBucket,
    this.profileImagePath,
    this.profileImageUrl,
    this.profileImageUpdatedAt,
  });

  factory ProfileRemoteData.fromJson(Map<String, dynamic> json) {
    return ProfileRemoteData(
      accountId: json['account_id']?.toString() ?? json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      fullName: json['full_name']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      businessName: json['business_name']?.toString(),
      businessLocation: json['business_location']?.toString(),
      profileImageBucket: json['profile_image_bucket']?.toString(),
      profileImagePath: json['profile_image_path']?.toString(),
      profileImageUrl: json['profile_image_url']?.toString(),
      profileImageUpdatedAt: json['profile_image_updated_at'] != null
          ? DateTime.tryParse(json['profile_image_updated_at'].toString())
          : null,
    );
  }
}

class StorageService extends ChangeNotifier {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const int maxProfileImageBytes = 5 * 1024 * 1024; // 5 MB

  final ApiClient _apiClient = ApiClient();

  List<StorageFileModel> _userFiles = [];
  bool _isLoading = false;
  String? _error;

  List<StorageFileModel> get userFiles => _userFiles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String? get profilePictureSignedUrl {
    final match = _userFiles.firstWhere(
      (f) => f.category == 'profile' && f.signedUrl.isNotEmpty,
      orElse: () => StorageFileModel(
        id: '',
        accountId: '',
        role: '',
        bucketName: '',
        filePath: '',
        category: '',
        signedUrl: '',
      ),
    );
    return match.signedUrl.isNotEmpty ? match.signedUrl : null;
  }

  /// Validates an image file's existence, size (<= 5 MB), and actual magic bytes.
  /// Returns `(subType, extension)` e.g. `('jpeg', 'jpg')`.
  static Future<(String, String)> validateImageFile(File file) async {
    if (!await file.exists()) {
      throw ApiException(message: 'Selected image file could not be found.');
    }

    final size = await file.length();
    if (size <= 0) {
      throw ApiException(message: 'Selected image file is empty.');
    }
    if (size > maxProfileImageBytes) {
      throw ApiException(
        message: 'Image is too large. Please select an image of 5 MB or less.',
      );
    }

    final raf = await file.open();
    late Uint8List header;
    try {
      header = await raf.read(16);
    } finally {
      await raf.close();
    }

    if (header.length >= 3 &&
        header[0] == 0xFF &&
        header[1] == 0xD8 &&
        header[2] == 0xFF) {
      return ('jpeg', 'jpg');
    }
    if (header.length >= 8 &&
        header[0] == 0x89 &&
        header[1] == 0x50 &&
        header[2] == 0x4E &&
        header[3] == 0x47 &&
        header[4] == 0x0D &&
        header[5] == 0x0A &&
        header[6] == 0x1A &&
        header[7] == 0x0A) {
      return ('png', 'png');
    }
    if (header.length >= 12 &&
        header[0] == 0x52 &&
        header[1] == 0x49 &&
        header[2] == 0x46 &&
        header[3] == 0x46 &&
        header[8] == 0x57 &&
        header[9] == 0x45 &&
        header[10] == 0x42 &&
        header[11] == 0x50) {
      return ('webp', 'webp');
    }

    throw ApiException(
      message: 'Unsupported image format. Please choose a JPG, PNG, or WebP image.',
    );
  }

  /// Uploads a validated profile picture via POST /profile/upload-picture
  /// and returns the updated backend profile (with fresh signed URL).
  Future<ProfileRemoteData> uploadProfilePicture({
    required File file,
    void Function(int sent, int total)? onProgress,
  }) async {
    final (subType, ext) = await validateImageFile(file);

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawName = file.path.split(Platform.pathSeparator).last;
      final fileName = rawName.contains('.') ? rawName : 'profile_picture.$ext';
      final endpoints = [
        ApiEndpoints.profileUploadPicture,
        '/api/v1${ApiEndpoints.profileUploadPicture}',
      ];

      ApiException? lastError;
      for (final endpoint in endpoints) {
        try {
          final formData = FormData.fromMap({
            'file': await MultipartFile.fromFile(
              file.path,
              filename: fileName,
              contentType: DioMediaType('image', subType),
            ),
          });
          final response = await _apiClient.postMultipart(
            endpoint,
            formData: formData,
            onSendProgress: onProgress,
          );
          if ((response.statusCode == 200 || response.statusCode == 201) &&
              response.data is Map) {
            return ProfileRemoteData.fromJson(
              Map<String, dynamic>.from(response.data as Map),
            );
          }
        } on ApiException catch (e) {
          lastError = e;
          if (e.statusCode != 404) rethrow;
        }
      }
      throw lastError ?? ApiException(message: 'Failed to upload profile picture.');
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } catch (e) {
      _error = 'Upload failed: $e';
      throw ApiException(message: 'Failed to upload profile picture: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches authenticated Grower/Vendor profile with a fresh signed image URL.
  Future<ProfileRemoteData> fetchMyProfile() async {
    final endpoints = [
      ApiEndpoints.profile,
      '/api/v1${ApiEndpoints.profile}',
    ];
    ApiException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _apiClient.get(endpoint);
        if (response.statusCode == 200 && response.data is Map) {
          return ProfileRemoteData.fromJson(
            Map<String, dynamic>.from(response.data as Map),
          );
        }
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) rethrow;
      }
    }
    throw lastError ?? ApiException(message: 'Could not load user profile.');
  }

  /// Updates Grower/Vendor profile text fields on the backend.
  Future<ProfileRemoteData> updateMyProfile({
    String? fullName,
    String? phoneNumber,
    String? businessName,
    String? businessLocation,
  }) async {
    final payload = <String, dynamic>{
      if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
      'phone_number':? phoneNumber,
      if (businessName != null && businessName.isNotEmpty)
        'business_name': businessName,
      'business_location':? businessLocation,
    };

    final endpoints = [
      ApiEndpoints.profile,
      '/api/v1${ApiEndpoints.profile}',
    ];
    ApiException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _apiClient.patch(endpoint, data: payload);
        if (response.statusCode == 200 && response.data is Map) {
          return ProfileRemoteData.fromJson(
            Map<String, dynamic>.from(response.data as Map),
          );
        }
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) rethrow;
      }
    }
    throw lastError ?? ApiException(message: 'Could not update user profile.');
  }

  /// Deletes the authenticated user's profile picture via DELETE /profile/profile-picture.
  Future<ProfileRemoteData> deleteProfilePicture() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final endpoints = [
        ApiEndpoints.profileDeletePicture,
        '/api/v1${ApiEndpoints.profileDeletePicture}',
      ];
      ApiException? lastError;

      for (final endpoint in endpoints) {
        try {
          final response = await _apiClient.delete(endpoint);
          if (response.statusCode == 200 && response.data is Map) {
            _userFiles.removeWhere((f) => f.category == 'profile');
            return ProfileRemoteData.fromJson(
              Map<String, dynamic>.from(response.data as Map),
            );
          }
        } on ApiException catch (e) {
          lastError = e;
          if (e.statusCode != 404) rethrow;
        }
      }
      throw lastError ?? ApiException(message: 'Could not delete profile picture.');
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generic file upload (orchard images, products, documents, etc.)
  Future<StorageFileModel?> uploadFile({
    required File file,
    required String category,
    void Function(int sent, int total)? onProgress,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fileName = file.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'category': category,
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      });

      final response = await _apiClient.postMultipart(
        ApiEndpoints.storageUpload,
        formData: formData,
        onSendProgress: onProgress,
      );

      if (response.statusCode == 201 && response.data != null) {
        final model =
            StorageFileModel.fromJson(Map<String, dynamic>.from(response.data));
        if (category == 'profile') {
          _userFiles.removeWhere((f) => f.category == 'profile');
        }
        _userFiles.insert(0, model);
        _isLoading = false;
        notifyListeners();
        return model;
      }
    } on ApiException catch (e) {
      _error = e.message;
      debugPrint('StorageService upload error: ${e.message}');
    } catch (e) {
      _error = 'Upload failed: $e';
      debugPrint('StorageService upload exception: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Fetches all files for the authenticated user with valid signed URLs
  Future<List<StorageFileModel>> fetchMyFiles({String? category}) async {
    _isLoading = true;
    _error = null;

    try {
      final queryParams = category != null ? {'category': category} : null;
      final response = await _apiClient.get(
        ApiEndpoints.storageMyFiles,
        queryParameters: queryParams,
      );

      if (response.data is List) {
        final list = (response.data as List)
            .map((item) =>
                StorageFileModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        if (category != null) {
          _userFiles.removeWhere((f) => f.category == category);
          _userFiles.addAll(list);
        } else {
          _userFiles = list;
        }

        _isLoading = false;
        notifyListeners();
        return list;
      }
    } on ApiException catch (e) {
      _error = e.message;
      debugPrint('StorageService fetch error: ${e.message}');
    } catch (e) {
      _error = 'Failed to load files: $e';
      debugPrint('StorageService fetch exception: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return _userFiles;
  }

  /// Deletes a file by ID
  Future<bool> deleteFile(String fileId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response =
          await _apiClient.delete('${ApiEndpoints.storageDelete}/$fileId');
      if (response.statusCode == 200) {
        _userFiles.removeWhere((f) => f.id == fileId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on ApiException catch (e) {
      _error = e.message;
      debugPrint('StorageService delete error: ${e.message}');
    } catch (e) {
      _error = 'Delete failed: $e';
      debugPrint('StorageService delete exception: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  void clearCache() {
    _userFiles.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
