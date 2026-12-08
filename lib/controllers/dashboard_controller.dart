import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final selectedMenu = 0.obs;

  final totalStudents = 0.obs;
  final totalComplaints = 0.obs;
  final pendingComplaints = 0.obs;
  final inProgressComplaints = 0.obs;
  final resolvedComplaints = 0.obs;

  final recentComplaints = <Map<String, dynamic>>[].obs;

  // WEEKLY COMPLAINT DATA
  final weeklyComplaintCounts = <int>[].obs;

  // RECENT ACTIVITY DATA
  final recentActivities = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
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
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // STUDENTS
      final studentsSnapshot = await _firestore.collection('students').get();

      totalStudents.value = studentsSnapshot.size;

      // COMPLAINTS
      final complaintsSnapshot = await _firestore
          .collection('complaints')
          .get();

      final complaints = complaintsSnapshot.docs;

      totalComplaints.value = complaints.length;

      int pending = 0;
      int inProgress = 0;
      int resolved = 0;

      for (final doc in complaints) {
        final status = doc.data()['status']?.toString().trim().toLowerCase();

        if (status == 'pending') {
          pending++;
        } else if (status == 'in progress') {
          inProgress++;
        } else if (status == 'resolved') {
          resolved++;
        }
      }

      pendingComplaints.value = pending;
      inProgressComplaints.value = inProgress;
      resolvedComplaints.value = resolved;

      // WEEKLY CHART
      _calculateWeeklyComplaints(complaints);

      // RECENT COMPLAINTS
      final sortedComplaints = [...complaints];

      sortedComplaints.sort((a, b) {
        final aTime = _getDateTime(a.data()['createdAt']);
        final bTime = _getDateTime(b.data()['createdAt']);
        return bTime.compareTo(aTime);
      });

      recentComplaints.assignAll(
        sortedComplaints.take(5).map((doc) {
          return {'id': doc.id, ...doc.data()};
        }).toList(),
      );

      // RECENT ACTIVITIES
      _loadRecentActivities(studentsSnapshot.docs, complaints);
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar(
        'Dashboard Error',
        'Firebase data load nahi ho saka. Internet aur Firestore Rules check karein.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // LOAD RECENT ACTIVITIES
  void _loadRecentActivities(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> students,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> complaints,
  ) {
    final List<Map<String, dynamic>> activities = [];

    // STUDENT REGISTRATION ACTIVITIES
    for (final doc in students) {
      final data = doc.data();
      final date = _getDateTime(data['createdAt']);

      if (date.millisecondsSinceEpoch == 0) continue;

      final studentName =
          data['name']?.toString() ??
          data['studentName']?.toString() ??
          data['email']?.toString() ??
          'A student';

      activities.add({
        'type': 'student',
        'title': 'New student registered',
        'subtitle': '$studentName joined the platform',
        'date': date,
      });
    }

    // COMPLAINT ACTIVITIES
    for (final doc in complaints) {
      final data = doc.data();

      final title =
          data['title']?.toString() ?? 'A new complaint was submitted';

      final createdAt = _getDateTime(data['createdAt']);

      // NEW COMPLAINT
      if (createdAt.millisecondsSinceEpoch != 0) {
        activities.add({
          'type': 'complaint',
          'title': 'New complaint submitted',
          'subtitle': title,
          'date': createdAt,
        });
      }

      // RESOLVED COMPLAINT
      final status = data['status']?.toString().trim().toLowerCase();

      if (status == 'resolved') {
        final updatedAt = _getDateTime(data['updatedAt']);

        final resolvedDate = updatedAt.millisecondsSinceEpoch != 0
            ? updatedAt
            : createdAt;

        if (resolvedDate.millisecondsSinceEpoch != 0) {
          activities.add({
            'type': 'resolved',
            'title': 'Complaint resolved',
            'subtitle': title,
            'date': resolvedDate,
          });
        }
      }
    }

    // SORT LATEST ACTIVITIES FIRST
    activities.sort((a, b) {
      final aDate = _getDateTime(a['date']);
      final bDate = _getDateTime(b['date']);

      return bDate.compareTo(aDate);
    });

    recentActivities.assignAll(activities.take(5).toList());
  }

  // CALCULATE LAST 7 DAYS COMPLAINTS
  void _calculateWeeklyComplaints(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> complaints,
  ) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    final counts = List<int>.filled(7, 0);

    for (final doc in complaints) {
      final createdAt = _getDateTime(doc.data()['createdAt']);

      if (createdAt.millisecondsSinceEpoch == 0) continue;

      final complaintDate = DateTime(
        createdAt.year,
        createdAt.month,
        createdAt.day,
      );

      final difference = todayDate.difference(complaintDate).inDays;

      if (difference >= 0 && difference < 7) {
        counts[6 - difference]++;
      }
    }

    weeklyComplaintCounts.assignAll(counts);
  }

  // CONVERT FIREBASE DATE
  DateTime _getDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  // TIME AGO
  String getTimeAgo(dynamic value) {
    final date = _getDateTime(value);

    if (date.millisecondsSinceEpoch == 0) {
      return 'Unknown time';
    }

    final difference = DateTime.now().difference(date);

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hour ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} day ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // REFRESH DASHBOARD
  Future<void> refreshDashboard() async {
    await loadDashboardData();

    if (errorMessage.value.isEmpty) {
      Get.snackbar(
        'Dashboard Updated',
        'Dashboard data successfully refreshed.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }
}
