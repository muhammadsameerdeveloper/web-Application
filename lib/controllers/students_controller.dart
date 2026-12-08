import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

class StudentsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'asia-south1',
  );

  final students = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isCreating = false.obs;
  final isUpdating = false.obs;
  final errorMessage = ''.obs;

  final searchText = ''.obs;
  final selectedDepartment = 'All Departments'.obs;

  final departments = <String>['All Departments'].obs;

  int get totalStudents => students.length;

  int get activeStudents => students
      .where(
        (student) => student['status'].toString().toLowerCase() == 'active',
      )
      .length;

  int get inactiveStudents => students
      .where(
        (student) => student['status'].toString().toLowerCase() == 'inactive',
      )
      .length;

  int get totalDepartments => students
      .map((student) => student['department'].toString())
      .where(
        (department) => department.isNotEmpty && department != 'Not specified',
      )
      .toSet()
      .length;

  List<Map<String, dynamic>> get filteredStudents {
    final query = searchText.value.trim().toLowerCase();

    return students.where((student) {
      final name = (student['name'] ?? '').toString().toLowerCase();
      final email = (student['email'] ?? '').toString().toLowerCase();
      final id = (student['id'] ?? '').toString().toLowerCase();
      final department = (student['department'] ?? '').toString();

      final matchesSearch =
          name.contains(query) || email.contains(query) || id.contains(query);

      final matchesDepartment =
          selectedDepartment.value == 'All Departments' ||
          department == selectedDepartment.value;

      return matchesSearch && matchesDepartment;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadStudents();
  }

  // LOAD STUDENTS
  Future<void> loadStudents() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final snapshot = await _firestore.collection('students').get();

      final loadedStudents = snapshot.docs.map((doc) {
        final data = doc.data();

        return <String, dynamic>{
          'uid': doc.id,
          'name': data['name']?.toString() ?? 'Unknown Student',
          'email': data['email']?.toString() ?? 'No email',
          'id':
              data['studentId']?.toString() ?? data['id']?.toString() ?? doc.id,
          'department': data['department']?.toString() ?? 'Not specified',
          'semester': data['semester']?.toString() ?? 'N/A',
          'status': data['status']?.toString() ?? 'Active',
        };
      }).toList();

      loadedStudents.sort(
        (a, b) => a['name'].toString().toLowerCase().compareTo(
          b['name'].toString().toLowerCase(),
        ),
      );

      students.assignAll(loadedStudents);

      final uniqueDepartments = loadedStudents
          .map((student) => student['department'].toString())
          .where(
            (department) =>
                department.isNotEmpty && department != 'Not specified',
          )
          .toSet()
          .toList();

      uniqueDepartments.sort();

      departments.assignAll(['All Departments', ...uniqueDepartments]);

      if (!departments.contains(selectedDepartment.value)) {
        selectedDepartment.value = 'All Departments';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE STUDENT USING CLOUD FUNCTION
  Future<bool> createStudent({
    required String name,
    required String email,
    required String studentId,
    required String department,
    required String semester,
    required String password,
  }) async {
    if (isCreating.value) return false;

    try {
      isCreating.value = true;

      final callable = _functions.httpsCallable('createStudent');

      final result = await callable.call({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'studentId': studentId.trim(),
        'department': department.trim(),
        'semester': semester.trim(),
        'password': password,
      });

      final response = Map<String, dynamic>.from(result.data);

      if (response['success'] == true) {
        await loadStudents();

        Get.snackbar(
          'Student Created',
          'Student account successfully created.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFE7F8EF),
          colorText: const Color(0xFF166534),
        );

        return true;
      }

      return false;
    } on FirebaseFunctionsException catch (e) {
      Get.snackbar(
        'Creation Failed',
        e.message ?? 'Unable to create student account.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFEEEE),
        colorText: const Color(0xFFB91C1C),
      );

      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong: $e',
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isCreating.value = false;
    }
  }

  // EDIT STUDENT
  Future<bool> updateStudent({
    required String uid,
    required String department,
    required String semester,
    required String status,
  }) async {
    if (isUpdating.value) return false;

    try {
      isUpdating.value = true;

      await _firestore.collection('students').doc(uid).update({
        'department': department,
        'semester': semester,
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await loadStudents();

      Get.snackbar(
        'Updated Successfully',
        'Student information has been updated.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE7F8EF),
        colorText: const Color(0xFF166534),
      );

      return true;
    } on FirebaseException catch (e) {
      Get.snackbar(
        'Update Failed',
        e.message ?? 'Unable to update student.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);

      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  // ACTIVATE / DEACTIVATE STUDENT
  Future<bool> updateStudentStatus({
    required String uid,
    required String status,
  }) async {
    return updateStudent(
      uid: uid,
      department: students
          .firstWhere((student) => student['uid'] == uid)['department']
          .toString(),
      semester: students
          .firstWhere((student) => student['uid'] == uid)['semester']
          .toString(),
      status: status,
    );
  }

  // GENERATE TEMPORARY PASSWORD
  String generateTemporaryPassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789@#';

    final random = Random.secure();

    return List.generate(12, (_) => chars[random.nextInt(chars.length)]).join();
  }

  // SEARCH
  void updateSearch(String value) {
    searchText.value = value;
  }

  // DEPARTMENT FILTER
  void updateDepartment(String? value) {
    if (value != null) {
      selectedDepartment.value = value;
    }
  }

  // REFRESH
  Future<void> refreshStudents() async {
    await loadStudents();
  }
}
