import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class LostFoundController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<Map<String, dynamic>> items = <Map<String, dynamic>>[].obs;

  final isLoading = true.obs;
  final isUpdating = false.obs;
  final isDeleting = false.obs;
  final errorMessage = ''.obs;

  final searchText = ''.obs;
  final selectedTab = 'All Items'.obs;
  final selectedCategory = 'All'.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  final List<String> tabs = ['All Items', 'Lost Items', 'Found Items'];

  final List<String> categories = [
    'All',
    'Electronics',
    'Books',
    'Accessories',
    'Documents',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  void loadItems() {
    isLoading.value = true;
    errorMessage.value = '';

    _subscription?.cancel();

    _subscription = _firestore
        .collection('lost_found')
        .snapshots()
        .listen(
          (snapshot) {
            final loadedItems = snapshot.docs.map((doc) {
              final data = doc.data();

              final createdAt = data['createdAt'];

              String date = '';

              if (createdAt is Timestamp) {
                date = _formatDate(createdAt.toDate());
              } else if (data['date'] != null) {
                date = data['date'].toString();
              }

              return <String, dynamic>{
                ...data,
                'id': doc.id,
                'itemId':
                    data['itemId'] ??
                    'LF-${doc.id.substring(0, doc.id.length < 8 ? doc.id.length : 8).toUpperCase()}',
                'title': data['title'] ?? '',
                'category': data['category'] ?? 'Other',
                'location': data['location'] ?? '',
                'description': data['description'] ?? '',
                'type': data['type'] ?? 'Lost',
                'uid': data['uid'] ?? '',
                'studentEmail': data['studentEmail'] ?? '',
                'date': date,
                'status':
                    data['status'] ??
                    (data['type'] == 'Found' ? 'Found' : 'Pending'),
              };
            }).toList();

            loadedItems.sort((a, b) {
              final aDate = a['createdAt'];
              final bDate = b['createdAt'];

              if (aDate is Timestamp && bDate is Timestamp) {
                return bDate.compareTo(aDate);
              }

              return 0;
            });

            items.assignAll(loadedItems);
            isLoading.value = false;
          },
          onError: (error) {
            errorMessage.value = error.toString();
            isLoading.value = false;
          },
        );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  List<Map<String, dynamic>> get filteredItems {
    final search = searchText.value.toLowerCase().trim();

    return items.where((item) {
      final type = item['type'].toString();
      final category = item['category'].toString();

      final matchesTab =
          selectedTab.value == 'All Items' ||
          (selectedTab.value == 'Lost Items' && type == 'Lost') ||
          (selectedTab.value == 'Found Items' && type == 'Found');

      final matchesCategory =
          selectedCategory.value == 'All' || category == selectedCategory.value;

      final matchesSearch =
          item['title'].toString().toLowerCase().contains(search) ||
          item['location'].toString().toLowerCase().contains(search) ||
          item['itemId'].toString().toLowerCase().contains(search) ||
          item['studentEmail'].toString().toLowerCase().contains(search);

      return matchesTab && matchesCategory && matchesSearch;
    }).toList();
  }

  int get totalItems => items.length;

  int get lostCount => items.where((item) => item['type'] == 'Lost').length;

  int get foundCount => items.where((item) => item['type'] == 'Found').length;

  // UPDATE ITEM STATUS
  Future<bool> updateItemStatus({
    required String documentId,
    required String status,
  }) async {
    try {
      isUpdating.value = true;

      if (!['Pending', 'Found', 'Returned'].contains(status)) {
        throw Exception('Invalid item status.');
      }

      await _firestore.collection('lost_found').doc(documentId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Success',
        'Item status updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on FirebaseException catch (e) {
      Get.snackbar(
        'Update Failed',
        e.code == 'permission-denied'
            ? 'You do not have permission to update this item.'
            : e.message ?? 'Unable to update item.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  // DELETE ITEM
  Future<bool> deleteItem({required String documentId}) async {
    try {
      isDeleting.value = true;

      await _firestore.collection('lost_found').doc(documentId).delete();

      Get.snackbar(
        'Deleted',
        'Item deleted successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on FirebaseException catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.code == 'permission-denied'
            ? 'You do not have permission to delete this item.'
            : e.message ?? 'Unable to delete item.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isDeleting.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
