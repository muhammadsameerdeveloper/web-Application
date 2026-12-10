import 'dart:async';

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
  final weeklyComplaintCounts = <int>[].obs;
  final recentActivities = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // REAL-TIME SUBSCRIPTIONS
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _studentsSubscription;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _complaintsSubscription;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _lostFoundSubscription;

  // LATEST FIRESTORE DATA
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _students = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _complaints = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _lostFoundItems = [];

  bool _studentsLoaded = false;
  bool _complaintsLoaded = false;
  bool _lostFoundLoaded = false;

  @override
  void onInit() {
    super.onInit();
    _startDashboardListeners();
  }

  void changeMenu(int index) {
    selectedMenu.value = index;
  }

  // START REAL-TIME LISTENERS
  void _startDashboardListeners() {
    isLoading.value = true;
    errorMessage.value = '';

    // STUDENTS LISTENER
    _studentsSubscription = _firestore
        .collection('students')
        .snapshots()
        .listen(
          (snapshot) {
            _students = snapshot.docs;
            _studentsLoaded = true;
            _updateDashboardData();
          },
          onError: (error) {
            _handleListenerError(error);
          },
        );

    // COMPLAINTS LISTENER
    _complaintsSubscription = _firestore
        .collection('complaints')
        .snapshots()
        .listen(
          (snapshot) {
            _complaints = snapshot.docs;
            _complaintsLoaded = true;
            _updateDashboardData();
          },
          onError: (error) {
            _handleListenerError(error);
          },
        );

    // LOST & FOUND LISTENER
    _lostFoundSubscription = _firestore
        .collection('lost_found')
        .snapshots()
        .listen((snapshot) {
          print('========== LIVE LOST FOUND ==========');
          print('Documents received: ${snapshot.docs.length}');

          _lostFoundItems = snapshot.docs;
          _lostFoundLoaded = true;

          _updateDashboardData();

          print('Activities after update:');
          for (final activity in recentActivities) {
            print('${activity['type']} | ${activity['subtitle']}');
          }

          print('=====================================');
        });
  }

  // UPDATE DASHBOARD FROM LATEST DATA

  void _updateDashboardData() {
    if (!_studentsLoaded || !_complaintsLoaded || !_lostFoundLoaded) {
      return;
    }

    try {
      errorMessage.value = '';

      totalStudents.value = _students.length;
      totalComplaints.value = _complaints.length;

      int pending = 0;
      int inProgress = 0;
      int resolved = 0;

      for (final doc in _complaints) {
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

      _calculateWeeklyComplaints(_complaints);

      final sortedComplaints = [..._complaints];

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

      _loadRecentActivities(_students, _complaints, _lostFoundItems);

      isLoading.value = false;

      // DEBUG INFORMATION
      print('========== DASHBOARD DEBUG ==========');
      print('CONTROLLER ID: ${identityHashCode(this)}');
      print('STUDENTS COUNT: ${_students.length}');
      print('COMPLAINTS COUNT: ${_complaints.length}');
      print('LOST FOUND COUNT: ${_lostFoundItems.length}');
      print('ACTIVITIES COUNT: ${recentActivities.length}');

      print('CURRENT ACTIVITIES:');

      for (final activity in recentActivities) {
        print(
          'TYPE: ${activity['type']} | '
          'TITLE: ${activity['title']} | '
          'SUBTITLE: ${activity['subtitle']} | '
          'ID: ${activity['id']}',
        );
      }

      print('=====================================');
    } catch (e) {
      _handleListenerError(e);
    }
  }

  // LISTENER ERROR
  void _handleListenerError(dynamic error) {
    errorMessage.value = error.toString();
    isLoading.value = false;

    print('Dashboard Listener Error: $error');

    Get.snackbar(
      'Dashboard Error',
      'Firebase data load nahi ho saka. Internet aur Firestore Rules check karein.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  // RECENT ACTIVITIES
  void _loadRecentActivities(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> students,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> complaints,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> lostFoundItems,
  ) {
    final List<Map<String, dynamic>> activities = [];

    // STUDENT ACTIVITIES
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

      if (createdAt.millisecondsSinceEpoch != 0) {
        activities.add({
          'type': 'complaint',
          'title': 'New complaint submitted',
          'subtitle': title,
          'date': createdAt,
        });
      }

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

    // LOST & FOUND ACTIVITIES
    for (final doc in lostFoundItems) {
      final data = doc.data();

      final itemName =
          data['title']?.toString() ??
          data['itemName']?.toString() ??
          'An item';

      final createdAt = _getDateTime(data['createdAt'] ?? data['date']);

      if (createdAt.millisecondsSinceEpoch == 0) continue;

      activities.add({
        'type': 'lost_found',
        'id': doc.id,
        'title': data['type']?.toString().toLowerCase() == 'lost'
            ? 'Lost item reported'
            : 'Found item reported',
        'subtitle': itemName,
        'date': createdAt,
      });
    }

    // SORT LATEST FIRST
    activities.sort((a, b) {
      final aDate = _getDateTime(a['date']);
      final bDate = _getDateTime(b['date']);

      return bDate.compareTo(aDate);
    });

    // Only current existing Lost & Found documents are allowed.
    final existingLostFoundIds = lostFoundItems.map((doc) => doc.id).toSet();

    activities.removeWhere((activity) {
      if (activity['type'] != 'lost_found') return false;

      return !existingLostFoundIds.contains(activity['id']);
    });

    // SHOW LATEST 5 ACTIVITIES
    recentActivities.assignAll(activities.take(5).toList());
  }

  // WEEKLY COMPLAINT CHART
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

    if (difference.isNegative || difference.inSeconds < 60) {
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

  // MANUAL REFRESH
  Future<void> refreshDashboard() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final results = await Future.wait([
        _firestore
            .collection('students')
            .get(const GetOptions(source: Source.server)),
        _firestore
            .collection('complaints')
            .get(const GetOptions(source: Source.server)),
        _firestore
            .collection('lost_found')
            .get(const GetOptions(source: Source.server)),
      ]);

      _students = results[0].docs;
      _complaints = results[1].docs;
      _lostFoundItems = results[2].docs;

      _studentsLoaded = true;
      _complaintsLoaded = true;
      _lostFoundLoaded = true;

      _updateDashboardData();

      Get.snackbar(
        'Success',
        'Dashboard successfully refreshed!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar(
        'Refresh Error',
        'Dashboard refresh nahi ho saka.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // CANCEL LISTENERS
  @override
  void onClose() {
    _studentsSubscription?.cancel();
    _complaintsSubscription?.cancel();
    _lostFoundSubscription?.cancel();

    super.onClose();
  }
}
