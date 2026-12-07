import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter your email and password.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Invalid Email',
        'Please enter a valid email address.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('Unable to verify your account.');
      }

      // Verify that this account is an authorized admin.
      final adminDoc = await _firestore
          .collection('admins')
          .doc(user.uid)
          .get();

      final adminData = adminDoc.data();

      final isAuthorized =
          adminDoc.exists &&
          adminData?['role'] == 'admin' &&
          adminData?['active'] == true;

      if (!isAuthorized) {
        await _auth.signOut();

        Get.snackbar(
          'Access Denied',
          'This account is not authorized to access the Admin Panel.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      Get.offAllNamed('/dashboard');
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'The email address is invalid.';
          break;
        case 'user-not-found':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'wrong-password':
          message = 'Incorrect password.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }

      Get.snackbar(
        'Login Failed',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseException catch (e) {
      await _auth.signOut();

      Get.snackbar(
        'Verification Error',
        e.code == 'permission-denied'
            ? 'Admin verification permission denied. Check Firestore rules.'
            : 'Unable to verify admin access. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      await _auth.signOut();

      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword(String email) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || !GetUtils.isEmail(cleanEmail)) {
      Get.snackbar(
        'Email Required',
        'Enter a valid email address first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);

      Get.snackbar(
        'Email Sent',
        'Password reset instructions have been sent to your email.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'Unable to send password reset email.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
