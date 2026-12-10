import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/lost_found_controller.dart';

class LostFoundView extends StatefulWidget {
  const LostFoundView({super.key});

  @override
  State<LostFoundView> createState() => _LostFoundViewState();
}

class _LostFoundViewState extends State<LostFoundView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  late final LostFoundController controller;
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<LostFoundController>()
        ? Get.find<LostFoundController>()
        : Get.put(LostFoundController());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String _itemName(Map<String, dynamic> item) {
    final value = item['title'] ?? item['name'] ?? item['itemName'] ?? '';

    return value.toString();
  }

  String _studentName(Map<String, dynamic> item) {
    final owner = item['ownerName'] ?? item['student'] ?? item['studentName'];

    if (owner != null && owner.toString().trim().isNotEmpty) {
      return owner.toString();
    }

    return (item['studentEmail'] ?? item['email'] ?? 'Unknown Student')
        .toString();
  }

  String _value(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Not provided';
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(),
              const SizedBox(height: 28),
              _statistics(),
              const SizedBox(height: 28),
              _itemsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Get.offNamed('/dashboard'),
          icon: const Icon(Icons.arrow_back_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lost & Found Management',
                style: TextStyle(
                  color: darkBlue,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Manage lost and found items reported by students.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: controller.loadItems,
          icon: const Icon(Icons.refresh_rounded, color: primary),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
      ],
    );
  }

  Widget _statistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final count = width > 950
            ? 4
            : width > 550
            ? 2
            : 1;

        return Obx(() {
          final total = controller.totalItems;
          final lost = controller.lostCount;
          final found = controller.foundCount;

          final categoryCount = controller.items
              .map((item) => item['category'].toString())
              .toSet()
              .length;

          return GridView.count(
            crossAxisCount: count,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: width > 950
                ? 2.1
                : width > 550
                ? 2.2
                : 3.2,
            children: [
              _statCard(
                'Total Items',
                total.toString(),
                Icons.inventory_2_outlined,
                primary,
              ),
              _statCard(
                'Lost Items',
                lost.toString(),
                Icons.search_off_rounded,
                Colors.orange,
              ),
              _statCard(
                'Found Items',
                found.toString(),
                Icons.inventory_rounded,
                Colors.purple,
              ),
              _statCard(
                'Categories',
                categoryCount.toString(),
                Icons.category_outlined,
                Colors.green,
              ),
            ],
          );
        });
      },
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: darkBlue,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'All Lost & Found Items',
            style: TextStyle(
              color: darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 550) {
                return Column(
                  children: [
                    _searchField(),
                    const SizedBox(height: 12),
                    _typeFilter(),
                    const SizedBox(height: 12),
                    _categoryFilter(),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(flex: 2, child: _searchField()),
                  const SizedBox(width: 12),
                  Expanded(child: _typeFilter()),
                  const SizedBox(width: 12),
                  Expanded(child: _categoryFilter()),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          Obx(() {
            if (controller.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.all(45),
                child: Center(child: CircularProgressIndicator(color: primary)),
              );
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return _errorView();
            }

            final filtered = controller.filteredItems;

            if (filtered.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(35),
                child: Center(
                  child: Text(
                    'No Lost & Found items found.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF6F8FC),
                ),
                columnSpacing: 28,
                headingTextStyle: const TextStyle(
                  color: darkBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                columns: const [
                  DataColumn(label: Text('Item ID')),
                  DataColumn(label: Text('Item Name')),
                  DataColumn(label: Text('Student')),
                  DataColumn(label: Text('Location')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: filtered.map((item) {
                  final type = _value(item['type']);

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          _value(item['itemId']),
                          style: const TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DataCell(Text(_itemName(item))),
                      DataCell(Text(_studentName(item))),
                      DataCell(Text(_value(item['location']))),
                      DataCell(Text(_value(item['date']))),
                      DataCell(_typeBadge(type)),
                      DataCell(Text(_value(item['category']))),

                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'View Details',
                              onPressed: () => _showDetails(item),
                              icon: const Icon(
                                Icons.visibility_outlined,
                                color: primary,
                                size: 19,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete Item',
                              onPressed: () => _deleteItem(item),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red,
                                size: 19,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 30),
          const SizedBox(height: 10),
          const Text(
            'Unable to load Lost & Found items.',
            style: TextStyle(color: darkBlue, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            controller.errorMessage.value,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: controller.loadItems,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        controller.searchText.value = value;
      },
      decoration: InputDecoration(
        hintText: 'Search items...',
        prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
        ),
      ),
    );
  }

  Widget _typeFilter() {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: controller.selectedTab.value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Item Type',
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
        items: controller.tabs.map((tab) {
          return DropdownMenuItem(value: tab, child: Text(tab));
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedTab.value = value;
          }
        },
      );
    });
  }

  Widget _categoryFilter() {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: controller.selectedCategory.value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Category',
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
        items: controller.categories.map((category) {
          return DropdownMenuItem(value: category, child: Text(category));
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedCategory.value = value;
          }
        },
      );
    });
  }

  Widget _typeBadge(String type) {
    final color = type == 'Lost' ? Colors.orange : Colors.purple;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> item) {
    String currentStatus = _value(item['status']);

    Get.dialog(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'Item Details',
              style: TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 430,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow('Item ID', _value(item['itemId'])),
                    _detailRow('Item Name', _itemName(item)),
                    _detailRow('Student', _studentName(item)),
                    _detailRow('Category', _value(item['category'])),
                    _detailRow('Location', _value(item['location'])),
                    _detailRow('Date', _value(item['date'])),
                    _detailRow('Type', _value(item['type'])),

                    const SizedBox(height: 12),

                    const Text(
                      'Description',
                      style: TextStyle(
                        color: darkBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      _value(item['description']),
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Update Status',
                      style: TextStyle(
                        color: darkBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      value: currentStatus,
                      isExpanded: true,
                      items: ['Pending', 'Found', 'Returned']
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            currentStatus = value;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Close'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final success = await controller.updateItemStatus(
                    documentId: item['id'].toString(),
                    status: currentStatus,
                  );

                  if (success) {
                    Get.back();
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteItem(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete ${_itemName(item)}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final success = await controller.deleteItem(
                documentId: item['id'].toString(),
              );

              if (success) {
                Navigator.of(context, rootNavigator: true).pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              title,
              style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: darkBlue,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
