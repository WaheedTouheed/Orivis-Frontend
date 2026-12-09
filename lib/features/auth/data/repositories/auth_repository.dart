import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/services/google_auth_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

/// A Google account that has no ORIVIS account yet. The user must finish the
/// role's registration form before they can enter the app.
class GoogleOnboardingInfo {
  final String onboardingToken;
  final String email;
  final String? fullName;
  final String? googlePictureUrl;

  const GoogleOnboardingInfo({
    required this.onboardingToken,
    required this.email,
    this.fullName,
    this.googlePictureUrl,
  });
}

/// Result of "Continue with Google": either signed in, or onboarding needed.
class GoogleAuthResult {
  final UserModel? user;
  final GoogleOnboardingInfo? onboarding;

  const GoogleAuthResult._({this.user, this.onboarding});

  bool get needsOnboarding => onboarding != null;
}

class AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<UserModel> login({
    required String email,
    required String password,
    String role = 'grower',
  }) async {
    // 'role' tells the backend which portal this login came from, so it can
    // reject a vendor account on the grower page (and vice versa).
    final payload = {
      'email': email,
      'password': password,
      'role': role.toLowerCase(),
    };

    final endpointsToTry = [ApiEndpoints.login, '/api/v1/auth/login'];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        final response = await _apiClient.post(endpoint, data: payload);
        final data = response.data;
        if (data != null && data is Map<String, dynamic>) {
          final user = UserModel.fromJson(data);
          await _storageService.saveUserRole(
            user.role.isNotEmpty ? user.role : role,
          );
          return user;
        }
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (e) {
        lastError = ApiException(
          message: 'Unable to connect to server. Please check your network and backend URL.',
        );
      }
    }

    throw lastError ??
        ApiException(
          message: 'Invalid email or password. Please check your credentials and try again.',
        );
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
    String? businessName,
    String? location,
  }) async {
    final payload = {
      'email': email,
      'password': password,
      'confirm_password': password,
      'full_name': fullName,
      'role': role,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (phone != null && phone.isNotEmpty) 'phone_number': phone,
      if (businessName != null && businessName.isNotEmpty)
        'business_name': businessName,
      if (location != null && location.isNotEmpty) 'location': location,
      if (location != null && location.isNotEmpty)
        'business_location': location,
    };

    final endpointsToTry = [
      ApiEndpoints.signup,
      ApiEndpoints.register,
      '/api/v1/auth/signup',
      '/api/v1/auth/register',
    ];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        final response = await _apiClient.post(endpoint, data: payload);
        final data = response.data;
        if (data != null && data is Map<String, dynamic>) {
          final user = UserModel.fromJson(data);
          await _storageService.saveUserRole(
            user.role.isNotEmpty ? user.role : role,
          );
          return user;
        }
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (e) {
        lastError = ApiException(
          message: 'Unable to connect to server. Please check your network and backend URL.',
        );
      }
    }

    throw lastError ??
        ApiException(
          message:
              'Signup failed. Please check your information and try again.',
        );
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    final payload = {'email': email, 'otp': otp, 'token': otp};

    final endpointsToTry = [ApiEndpoints.verifyOtp, '/api/v1/auth/verify-otp'];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        final response = await _apiClient.post(endpoint, data: payload);
        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = response.data;
          if (data is Map<String, dynamic>) {
            final token = data['access_token'] ?? data['token'];
            if (token != null && token.toString().isNotEmpty) {
              await _storageService.saveToken(token.toString());
            }
            if (data['role'] != null) {
              await _storageService.saveUserRole(data['role'].toString());
            }
          }
          return true;
        }
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (e) {
        lastError = ApiException(
          message: 'Unable to connect to server. Please check your network and backend URL.',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    return false;
  }

  Future<void> resendOtp({required String email}) async {
    final payload = {'email': email};
    final endpointsToTry = ['/auth/resend-otp', '/api/v1/auth/resend-otp'];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        await _apiClient.post(endpoint, data: payload);
        return;
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (_) {}
    }

    if (lastError != null) {
      throw lastError;
    }
  }

  Future<void> forgotPassword({required String email}) async {
    final payload = {'email': email};
    final endpointsToTry = [
      ApiEndpoints.forgotPassword,
      '/api/v1/auth/forgot-password',
    ];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        await _apiClient.post(endpoint, data: payload);
        return;
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (_) {}
    }

    if (lastError != null) {
      throw lastError;
    }
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? token,
  }) async {
    final payload = {
      'email': email,
      'new_password': newPassword,
      'token': token,
    };

    final endpointsToTry = [
      ApiEndpoints.resetPassword,
      '/api/v1/auth/reset-password',
    ];

    ApiException? lastError;

    for (var endpoint in endpointsToTry) {
      try {
        await _apiClient.post(endpoint, data: payload);
        return;
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) {
          rethrow;
        }
      } catch (_) {}
    }

    if (lastError != null) {
      throw lastError;
    }
  }

  /// Continue with Google from the [role]'s login page ('grower'/'vendor').
  ///
  /// Throws [GoogleSignInCancelled] if the picker is closed,
  /// [GoogleSignInFailure] for device/Google problems and [ApiException] for
  /// backend errors, e.g. `isRoleMismatch` when a vendor account is used on
  /// the grower page. Nothing is saved unless the backend approves the role.
  Future<GoogleAuthResult> signInWithGoogle({required String role}) async {
    final requestedRole = role.toLowerCase();
    final idToken = await GoogleAuthService().getIdToken();

    final response = await _apiClient.post(
      ApiEndpoints.googleLogin,
      data: {'id_token': idToken, 'role': requestedRole},
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw ApiException(message: 'Unexpected response from the server.');
    }

    final status = data['status']?.toString();
    if (status == 'needs_onboarding') {
      final token = data['onboarding_token']?.toString() ?? '';
      if (token.isEmpty) {
        throw ApiException(message: 'Unexpected response from the server.');
      }
      return GoogleAuthResult._(
        onboarding: GoogleOnboardingInfo(
          onboardingToken: token,
          email: data['email']?.toString() ?? '',
          fullName: data['full_name']?.toString(),
          googlePictureUrl: data['google_picture_url']?.toString(),
        ),
      );
    }

    if (status == 'authenticated') {
      return GoogleAuthResult._(
        user: await _saveGoogleSession(data, requestedRole),
      );
    }
    throw ApiException(message: 'Unexpected response from the server.');
  }

  /// Finish registering a new Google user as [role] and sign them in.
  Future<UserModel> completeGoogleSignup({
    required String onboardingToken,
    required String role,
    required String fullName,
    String? phone,
    String? businessName,
    String? businessLocation,
    bool useGooglePicture = false,
  }) async {
    final requestedRole = role.toLowerCase();
    final response = await _apiClient.post(
      ApiEndpoints.googleCompleteSignup,
      data: {
        'onboarding_token': onboardingToken,
        'role': requestedRole,
        'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone_number': phone,
        if (businessName != null && businessName.isNotEmpty)
          'business_name': businessName,
        if (businessLocation != null && businessLocation.isNotEmpty)
          'business_location': businessLocation,
        'use_google_picture': useGooglePicture,
      },
    );
    final data = response.data;
    if (data is! Map<String, dynamic> || data['status'] != 'authenticated') {
      throw ApiException(message: 'Unexpected response from the server.');
    }
    return _saveGoogleSession(data, requestedRole);
  }

  /// Saves the session only after the backend has confirmed the role.
  Future<UserModel> _saveGoogleSession(
    Map<String, dynamic> data,
    String requestedRole,
  ) async {
    final token = (data['access_token'] ?? data['token'])?.toString() ?? '';
    final role = data['role']?.toString().toLowerCase() ?? '';
    if (token.isEmpty || role != requestedRole) {
      // Defence in depth: never store a session for the wrong portal.
      throw ApiException(message: 'Google sign-in could not be completed.');
    }
    await _storageService.saveToken(token);
    await _storageService.saveUserRole(role);
    return UserModel.fromJson(data);
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.profile);
      if (response.data != null && response.data is Map<String, dynamic>) {
        return UserModel.fromJson(response.data);
      }
    } catch (_) {}
    return null;
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiEndpoints.logout);
    } catch (_) {}
    await GoogleAuthService().signOut();
    await _storageService.clearAll();
  }
}
