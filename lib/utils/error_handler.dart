import 'package:flutter/material.dart';

/// Error handling utilities
class ErrorHandler {
  /// Show error snackbar
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show success snackbar
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show info snackbar
  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show error dialog
  static Future<void> showErrorDialog(
    BuildContext context,
    String title,
    String message,
  ) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show confirmation dialog
  static Future<bool> showConfirmDialog(
    BuildContext context,
    String title,
    String message, {
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: confirmColor != null
                ? ElevatedButton.styleFrom(backgroundColor: confirmColor)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// Parse error message from exception
  static String parseError(dynamic error) {
    if (error == null) return 'Unknown error occurred';

    final errorString = error.toString();

    // Remove "Exception: " prefix if present
    if (errorString.startsWith('Exception: ')) {
      return errorString.substring(11);
    }

    // Handle Supabase errors
    if (errorString.contains('PostgrestException')) {
      return 'Database error occurred';
    }

    if (errorString.contains('AuthException')) {
      return 'Authentication error';
    }

    if (errorString.contains('StorageException')) {
      return 'File upload error';
    }

    return errorString;
  }

  /// Format error for user display
  static String formatErrorForUser(dynamic error) {
    final errorMessage = parseError(error);

    // Make error messages more user-friendly
    if (errorMessage.contains('duplicate key')) {
      return 'This record already exists';
    }

    if (errorMessage.contains('foreign key constraint')) {
      return 'Cannot complete operation due to dependencies';
    }

    if (errorMessage.contains('not found')) {
      return 'Record not found';
    }

    if (errorMessage.contains('unauthorized') ||
        errorMessage.contains('permission denied')) {
      return 'You do not have permission to perform this action';
    }

    if (errorMessage.contains('network') || errorMessage.contains('timeout')) {
      return 'Network error. Please check your connection';
    }

    return errorMessage;
  }

  /// Log error for debugging
  static void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    debugPrint('ERROR in $context: $error');
    if (stackTrace != null) {
      debugPrint('Stack trace: $stackTrace');
    }
  }

  /// Handle async errors with loading state
  static Future<T?> handleAsyncOperation<T>(
    Future<T> Function() operation, {
    required BuildContext context,
    String? successMessage,
    String? errorPrefix,
    bool showLoading = false,
  }) async {
    if (showLoading && context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    try {
      final result = await operation();

      if (showLoading && context.mounted) {
        Navigator.pop(context);
      }

      if (successMessage != null && context.mounted) {
        showSuccess(context, successMessage);
      }

      return result;
    } catch (error) {
      if (showLoading && context.mounted) {
        Navigator.pop(context);
      }

      if (context.mounted) {
        final errorMessage = formatErrorForUser(error);
        showError(
          context,
          errorPrefix != null ? '$errorPrefix: $errorMessage' : errorMessage,
        );
      }

      logError('AsyncOperation', error);
      return null;
    }
  }
}
