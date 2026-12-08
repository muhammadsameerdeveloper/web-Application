import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ComplaintsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final complaints = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isUpdating = false.obs;
  final errorMessage = ''.obs;

  final searchText = ''.obs;
  final selectedStatus = 'All'.obs;
  final selectedCategory = 'All'.obs;

  final statuses = ['All', 'Pending', 'In Progress', 'Resolved'];

  final categories = [
    'All',
    'Maintenance',
    'Electrical',
    'Cleanliness',
    'Internet',
    'Classroom',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    loadComplaints();
  }

  Future<void> loadComplaints() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final snapshot = await _firestore.collection('complaints').get();

      complaints.value = snapshot.docs.map((doc) {
        final data = doc.data();
        return {...data, 'id': doc.id};
      }).toList();

      complaints.sort((a, b) {
        final dateA = a['createdAt'];
        final dateB = b['createdAt'];

        final aDate = dateA is Timestamp ? dateA.toDate() : DateTime(2000);

        final bDate = dateB is Timestamp ? dateB.toDate() : DateTime(2000);

        return bDate.compareTo(aDate);
      });
    } on FirebaseException catch (e) {
      errorMessage.value = e.message ?? 'Unable to load complaints';

      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredComplaints {
    return complaints.where((complaint) {
      final query = searchText.value.toLowerCase();

      final name = (complaint['studentName'] ?? complaint['studentEmail'] ?? '')
          .toString()
          .toLowerCase();

      final id = (complaint['id'] ?? '').toString().toLowerCase();

      final title = (complaint['title'] ?? '').toString().toLowerCase();

      final status = (complaint['status'] ?? 'Pending').toString();

      final category =
          (complaint['selectedCategory'] ?? complaint['category'] ?? 'Other')
              .toString();

      final matchesSearch =
          query.isEmpty ||
          name.contains(query) ||
          id.contains(query) ||
          title.contains(query);

      final matchesStatus =
          selectedStatus.value == 'All' || status == selectedStatus.value;

      final matchesCategory =
          selectedCategory.value == 'All' || category == selectedCategory.value;

      return matchesSearch && matchesStatus && matchesCategory;
    }).toList();
  }

  // Update status and assigned department
  Future<bool> updateComplaint({
    required String complaintId,
    required String status,
    required String department,
  }) async {
    try {
      isUpdating.value = true;

      await _firestore.collection('complaints').doc(complaintId).update({
        'status': status,
        'department': department,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final index = complaints.indexWhere((item) => item['id'] == complaintId);

      if (index != -1) {
        complaints[index]['status'] = status;
        complaints[index]['department'] = department;
        complaints.refresh();
      }

      Get.snackbar(
        'Success',
        'Complaint status and department updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } on FirebaseException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'Unable to update complaint',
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

  // Status-only update (kept for existing screen compatibility)
  Future<void> updateComplaintStatus({
    required String complaintId,
    required String status,
  }) async {
    try {
      await _firestore.collection('complaints').doc(complaintId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final index = complaints.indexWhere((item) => item['id'] == complaintId);

      if (index != -1) {
        complaints[index]['status'] = status;
        complaints.refresh();
      }

      Get.snackbar(
        'Success',
        'Complaint status updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on FirebaseException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'Unable to update complaint status',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  int get totalComplaints => complaints.length;

  int get pendingComplaints =>
      complaints.where((c) => c['status'] == 'Pending').length;

  int get inProgressComplaints =>
      complaints.where((c) => c['status'] == 'In Progress').length;

  int get resolvedComplaints =>
      complaints.where((c) => c['status'] == 'Resolved').length;
}
