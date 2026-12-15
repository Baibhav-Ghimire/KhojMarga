import 'package:firebase_core/firebase_core.dart';
import '../constants/app_strings.dart';

/// Sealed hierarchy of domain failures for clean error handling.
abstract class AppFailure {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppFailure(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppFailure($code): $message';

  /// Maps any exception or error to a user-friendly AppFailure.
  factory AppFailure.fromException(Object e) {
    if (e is AppFailure) return e;

    if (e is FirebaseException) {
      switch (e.code) {
        case 'permission-denied':
          return PermissionFailure(AppStrings.errorPermissionDenied, code: e.code, originalError: e);
        case 'unavailable':
        case 'network-request-failed':
          return NetworkFailure(AppStrings.errorNetwork, code: e.code, originalError: e);
        case 'not-found':
          return NotFoundFailure(AppStrings.errorNotFound, code: e.code, originalError: e);
        case 'unauthenticated':
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return AuthFailure(AppStrings.errorUnauthorized, code: e.code, originalError: e);
        case 'quota-exceeded':
        case 'object-not-found':
        case 'unauthorized':
          return StorageFailure(e.message ?? AppStrings.errorGeneric, code: e.code, originalError: e);
        case 'canceled':
        case 'cancelled':
          return StorageFailure('Operation was cancelled.', code: e.code, originalError: e);
        default:
          return GenericFailure(e.message ?? AppStrings.errorGeneric, code: e.code, originalError: e);
      }
    }

    final errorStr = e.toString().toLowerCase();
    if (errorStr.contains('socket') || errorStr.contains('network') || errorStr.contains('connection')) {
      return NetworkFailure(AppStrings.errorNetwork, originalError: e);
    }

    return GenericFailure(AppStrings.errorGeneric, originalError: e);
  }
}

class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.code, super.originalError});
}

class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.code, super.originalError});
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message, {super.code, super.originalError});
}

class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.code, super.originalError});
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.code, super.originalError});
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.code, super.originalError});
}

class GenericFailure extends AppFailure {
  const GenericFailure(super.message, {super.code, super.originalError});
}
