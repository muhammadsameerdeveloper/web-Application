import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnnouncementsView extends StatefulWidget {
  const AnnouncementsView({super.key});

  @override
  State<AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<AnnouncementsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final searchController = TextEditingController();

  String selectedStatus = 'All';

  final List<Map<String, dynamic>> announcements = [
    {
      'id': 'ANN-001',
      'title': 'Mid Term Examination Schedule',
      'category': 'Examination',
      'description':
          'Mid term examinations will begin from 10 December 2026. Students should check their examination schedule.',
      'date': '27 Nov 2026',
      'status': 'Published',
      'audience': 'All Students',
    },
    {
      'id': 'ANN-002',
      'title': 'University Sports Week',
      'category': 'Events',
      'description':
          'University sports week will be organized next month. Interested students can register.',
      'date': '26 Nov 2026',
      'status': 'Published',
      'audience': 'All Students',
    },
    {
      'id': 'ANN-003',
      'title': 'Library Timing Update',
      'category': 'General',
      'description':
          'The university library will remain open until 8 PM during examination days.',
      'date': '25 Nov 2026',
      'status': 'Draft',
      'audience': 'All Students',
    },
    {
      'id': 'ANN-004',
      'title': 'Fee Submission Deadline',
      'category': 'Important',
      'description': 'Last date for fee submission is 5 December 2026.',
      'date': '24 Nov 2026',
      'status': 'Scheduled',
      'audience': 'All Students',
    },
    {
      'id': 'ANN-005',
      'title': 'Holiday Notification',
      'category': 'Holiday',
      'description':
          'University will remain closed on the announced public holiday.',
      'date': '22 Nov 2026',
      'status': 'Published',
      'audience': 'All Students',
    },
  ];

  List<Map<String, dynamic>> get filteredAnnouncements {
    return announcements.where((item) {
      final search = searchController.text.toLowerCase();

      final matchesSearch =
          item['title'].toString().toLowerCase().contains(search) ||
          item['id'].toString().toLowerCase().contains(search) ||
          item['category'].toString().toLowerCase().contains(search);

      final matchesStatus =
          selectedStatus == 'All' || item['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  int get publishedCount =>
      announcements.where((e) => e['status'] == 'Published').length;

  int get draftCount =>
      announcements.where((e) => e['status'] == 'Draft').length;

  int get scheduledCount =>
      announcements.where((e) => e['status'] == 'Scheduled').length;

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
              _announcementsSection(),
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
                'Announcements Management',
                style: TextStyle(
                  color: darkBlue,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Create and manage university announcements.',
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
              'Total Announcements',
              announcements.length.toString(),
              Icons.campaign_rounded,
              primary,
            ),
            _statCard(
              'Published',
              publishedCount.toString(),
              Icons.check_circle_outline_rounded,
              Colors.green,
            ),
            _statCard(
              'Drafts',
              draftCount.toString(),
              Icons.edit_note_rounded,
              Colors.orange,
            ),
            _statCard(
              'Scheduled',
              scheduledCount.toString(),
              Icons.schedule_rounded,
              Colors.purple,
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

  Widget _announcementsSection() {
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
                  'All Announcements',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _announcementDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create New'),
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
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('Announcement')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Audience')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: filteredAnnouncements.map((item) {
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
                    DataCell(
                      SizedBox(
                        width: 190,
                        child: Text(
                          item['title'],
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(Text(item['category'])),
                    DataCell(Text(item['audience'])),
                    DataCell(Text(item['date'])),
                    DataCell(_statusBadge(item['status'])),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'View',
                            onPressed: () => _showDetails(item),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              color: primary,
                              size: 19,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => _announcementDialog(item: item),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.orange,
                              size: 19,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => _deleteAnnouncement(item),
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
          if (filteredAnnouncements.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text(
                  'No announcements found.',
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
        hintText: 'Search announcements...',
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
      items: ['All', 'Published', 'Draft', 'Scheduled']
          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value!;
        });
      },
    );
  }

  Widget _statusBadge(String status) {
    final color = status == 'Published'
        ? Colors.green
        : status == 'Draft'
        ? Colors.orange
        : Colors.purple;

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

  void _announcementDialog({Map<String, dynamic>? item}) {
    final isEditing = item != null;

    final titleController = TextEditingController(text: item?['title'] ?? '');
    final descriptionController = TextEditingController(
      text: item?['description'] ?? '',
    );

    String category = item?['category'] ?? 'General';
    String audience = item?['audience'] ?? 'All Students';
    String status = item?['status'] ?? 'Draft';

    Get.dialog(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(
              isEditing ? 'Edit Announcement' : 'Create Announcement',
              style: const TextStyle(
                color: darkBlue,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dialogField(titleController, 'Announcement Title'),
                    const SizedBox(height: 14),
                    _dialogField(
                      descriptionController,
                      'Description',
                      maxLines: 4,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          [
                            'General',
                            'Examination',
                            'Events',
                            'Important',
                            'Holiday',
                          ].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setDialogState(() => category = value!);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: audience,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Target Audience',
                        border: OutlineInputBorder(),
                      ),
                      items: ['All Students', 'Faculty', 'Administration'].map((
                        value,
                      ) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => audience = value!);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Draft', 'Published', 'Scheduled'].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => status = value!);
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
                  titleController.dispose();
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
                  if (titleController.text.trim().isEmpty ||
                      descriptionController.text.trim().isEmpty) {
                    Get.snackbar(
                      'Required Fields',
                      'Please enter title and description.',
                    );
                    return;
                  }

                  setState(() {
                    if (isEditing) {
                      item['title'] = titleController.text.trim();
                      item['description'] = descriptionController.text.trim();
                      item['category'] = category;
                      item['audience'] = audience;
                      item['status'] = status;
                    } else {
                      announcements.insert(0, {
                        'id':
                            'ANN-${(announcements.length + 1).toString().padLeft(3, '0')}',
                        'title': titleController.text.trim(),
                        'description': descriptionController.text.trim(),
                        'category': category,
                        'audience': audience,
                        'date': '27 Nov 2026',
                        'status': status,
                      });
                    }
                  });

                  Get.back();
                  titleController.dispose();
                  descriptionController.dispose();

                  Get.snackbar(
                    'Success',
                    isEditing
                        ? 'Announcement updated successfully.'
                        : 'Announcement created successfully.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: Text(isEditing ? 'Save Changes' : 'Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Announcement Details',
          style: TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
        ),
        content: SizedBox(
          width: 430,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('ID', item['id']),
                _detailRow('Title', item['title']),
                _detailRow('Category', item['category']),
                _detailRow('Audience', item['audience']),
                _detailRow('Date', item['date']),
                _detailRow('Status', item['status']),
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
                  style: const TextStyle(color: Colors.blueGrey, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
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
            width: 95,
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

  void _deleteAnnouncement(Map<String, dynamic> item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Announcement'),
        content: Text('Are you sure you want to delete "${item['title']}"?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                announcements.remove(item);
              });
              Get.back();
              Get.snackbar(
                'Deleted',
                'Announcement deleted successfully.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
