import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardController extends GetxController {
  final selectedMenu = 0.obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Dashboard statistics
  final totalStudents = 0.obs;
  final totalComplaints = 0.obs;
  final pendingComplaints = 0.obs;
  final inProgressComplaints = 0.obs;
  final resolvedComplaints = 0.obs;

  // Recent complaints
  final recentComplaints = <Map<String, dynamic>>[].obs;

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  void changeMenu(int index) {
    selectedMenu.value = index;
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Total students
      final studentsSnapshot = await _firestore.collection('students').get();

      totalStudents.value = studentsSnapshot.size;

      // All complaints
      final complaintsSnapshot = await _firestore
          .collection('complaints')
          .get();

      final complaints = complaintsSnapshot.docs;

      totalComplaints.value = complaints.length;

      pendingComplaints.value = complaints
          .where((doc) => doc.data()['status'] == 'Pending')
          .length;

      inProgressComplaints.value = complaints
          .where((doc) => doc.data()['status'] == 'In Progress')
          .length;

      resolvedComplaints.value = complaints
          .where((doc) => doc.data()['status'] == 'Resolved')
          .length;

      // Recent complaints
      final sortedComplaints = [...complaints];

      sortedComplaints.sort((a, b) {
        final aDate = a.data()['createdAt'];
        final bDate = b.data()['createdAt'];

        final aTime = aDate is Timestamp
            ? aDate.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);

        final bTime = bDate is Timestamp
            ? bDate.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);

        return bTime.compareTo(aTime);
      });

      recentComplaints.value = sortedComplaints.take(5).map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Dashboard Error',
        'Firebase data load nahi ho saka: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboardData();
  }
}
