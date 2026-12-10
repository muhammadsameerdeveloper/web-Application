import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../utils/routes/app_routes.dart';

class AdminPasswordController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final isLoading = false.obs;

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      final user = _auth.currentUser;

      if (user == null || user.email == null) {
        throw Exception('Admin session not found. Please login again.');
      }

      // Verify current password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      // Update password in Firebase Authentication
      await user.updatePassword(newPassword);

      // Logout from current device
      await _auth.signOut();

      Get.offAllNamed(AppRoutes.adminLogin);

      Get.snackbar(
        'Success',
        'Password changed successfully. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Current password is incorrect.';
          break;
        case 'weak-password':
          message = 'New password is too weak. Use at least 6 characters.';
          break;
        case 'requires-recent-login':
          message = 'Please login again and retry.';
          break;
        case 'network-request-failed':
          message = 'Internet connection failed.';
          break;
        default:
          message = e.message ?? 'Password change failed.';
      }

      Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);

      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
