import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LostFoundView extends StatefulWidget {
  const LostFoundView({super.key});

  @override
  State<LostFoundView> createState() => _LostFoundViewState();
}

class _LostFoundViewState extends State<LostFoundView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final searchController = TextEditingController();

  String selectedStatus = 'All';

  final List<Map<String, dynamic>> items = [
    {
      'id': 'LF-001',
      'name': 'Black Wallet',
      'category': 'Accessories',
      'student': 'Ali Ahmed',
      'location': 'Library',
      'date': '26 Nov 2026',
      'type': 'Lost',
      'status': 'Pending',
      'description': 'Black leather wallet lost in the university library.',
    },
    {
      'id': 'LF-002',
      'name': 'Samsung Headphones',
      'category': 'Electronics',
      'student': 'Sara Khan',
      'location': 'Cafeteria',
      'date': '25 Nov 2026',
      'type': 'Found',
      'status': 'Found',
      'description': 'A pair of Samsung headphones found in cafeteria.',
    },
    {
      'id': 'LF-003',
      'name': 'Student ID Card',
      'category': 'Documents',
      'student': 'Usman Malik',
      'location': 'Block A',
      'date': '24 Nov 2026',
      'type': 'Lost',
      'status': 'Returned',
      'description': 'Student identity card was lost near Block A.',
    },
    {
      'id': 'LF-004',
      'name': 'Blue Backpack',
      'category': 'Bags',
      'student': 'Ayesha Noor',
      'location': 'Parking Area',
      'date': '23 Nov 2026',
      'type': 'Lost',
      'status': 'Pending',
      'description': 'Blue backpack containing books and notebooks.',
    },
    {
      'id': 'LF-005',
      'name': 'Water Bottle',
      'category': 'Other',
      'student': 'Hamza Ali',
      'location': 'Sports Ground',
      'date': '22 Nov 2026',
      'type': 'Found',
      'status': 'Found',
      'description': 'A water bottle was found near the sports ground.',
    },
  ];

  List<Map<String, dynamic>> get filteredItems {
    return items.where((item) {
      final search = searchController.text.toLowerCase();

      final matchesSearch =
          item['name'].toString().toLowerCase().contains(search) ||
          item['student'].toString().toLowerCase().contains(search) ||
          item['id'].toString().toLowerCase().contains(search);

      final matchesStatus =
          selectedStatus == 'All' || item['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  int get lostCount => items.where((item) => item['type'] == 'Lost').length;

  int get foundCount => items.where((item) => item['type'] == 'Found').length;

  int get returnedCount =>
      items.where((item) => item['status'] == 'Returned').length;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
              items.length.toString(),
              Icons.inventory_2_outlined,
              primary,
            ),
            _statCard(
              'Lost Items',
              lostCount.toString(),
              Icons.search_off_rounded,
              Colors.orange,
            ),
            _statCard(
              'Found Items',
              foundCount.toString(),
              Icons.inventory_rounded,
              Colors.purple,
            ),
            _statCard(
              'Returned Items',
              returnedCount.toString(),
              Icons.check_circle_outline_rounded,
              Colors.green,
            ),
          ],
        );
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'All Lost & Found Items',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addItemDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 550) {
                return Column(
                  children: [
                    _searchField(),
                    const SizedBox(height: 12),
                    _filterDropdown(),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _searchField()),
                  const SizedBox(width: 15),
                  SizedBox(width: 170, child: _filterDropdown()),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF6F8FC)),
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
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: filteredItems.map((item) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        item['id'],
                        style: const TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DataCell(Text(item['name'])),
                    DataCell(Text(item['student'])),
                    DataCell(Text(item['location'])),
                    DataCell(Text(item['date'])),
                    DataCell(_typeBadge(item['type'])),
                    DataCell(_statusBadge(item['status'])),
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
          ),
          if (filteredItems.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text(
                  'No items found.',
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) => setState(() {}),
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

  Widget _filterDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedStatus,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
        ),
      ),
      items: ['All', 'Pending', 'Found', 'Returned']
          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value!;
        });
      },
    );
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

  Widget _statusBadge(String status) {
    final color = status == 'Returned'
        ? Colors.green
        : status == 'Found'
        ? Colors.purple
        : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> item) {
    String currentStatus = item['status'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                      _detailRow('Item ID', item['id']),
                      _detailRow('Item Name', item['name']),
                      _detailRow('Student', item['student']),
                      _detailRow('Category', item['category']),
                      _detailRow('Location', item['location']),
                      _detailRow('Date', item['date']),
                      _detailRow('Type', item['type']),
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
                        item['description'],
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
                        items: ['Pending', 'Found', 'Returned']
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            currentStatus = value!;
                          });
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
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      item['status'] = currentStatus;
                    });
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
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

  void _deleteItem(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete ${item['name']}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                items.remove(item);
              });
              Get.back();
              Get.snackbar(
                'Deleted',
                'Item has been deleted successfully.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _addItemDialog() {
    final nameController = TextEditingController();
    final studentController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();

    String type = 'Lost';
    String category = 'Other';

    Get.dialog(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'Add New Item',
              style: TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 430,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dialogField(nameController, 'Item Name'),
                    const SizedBox(height: 12),
                    _dialogField(studentController, 'Student Name'),
                    const SizedBox(height: 12),
                    _dialogField(locationController, 'Location'),
                    const SizedBox(height: 12),
                    _dialogField(descriptionController, 'Description'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(
                        labelText: 'Item Type',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Lost', 'Found']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          type = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          [
                                'Electronics',
                                'Accessories',
                                'Documents',
                                'Bags',
                                'Other',
                              ]
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          category = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                  nameController.dispose();
                  studentController.dispose();
                  locationController.dispose();
                  descriptionController.dispose();
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (nameController.text.trim().isEmpty ||
                      studentController.text.trim().isEmpty ||
                      locationController.text.trim().isEmpty) {
                    Get.snackbar(
                      'Required Fields',
                      'Please enter item name, student and location.',
                    );
                    return;
                  }

                  setState(() {
                    items.insert(0, {
                      'id':
                          'LF-${(items.length + 1).toString().padLeft(3, '0')}',
                      'name': nameController.text.trim(),
                      'category': category,
                      'student': studentController.text.trim(),
                      'location': locationController.text.trim(),
                      'date': '27 Nov 2026',
                      'type': type,
                      'status': type == 'Found' ? 'Found' : 'Pending',
                      'description': descriptionController.text.trim(),
                    });
                  });

                  Get.back();
                  nameController.dispose();
                  studentController.dispose();
                  locationController.dispose();
                  descriptionController.dispose();

                  Get.snackbar(
                    'Success',
                    'New item added successfully.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text('Add Item'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dialogField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      maxLines: label == 'Description' ? 3 : 1,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
