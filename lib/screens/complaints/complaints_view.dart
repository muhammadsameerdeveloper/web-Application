import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/complaints_controller.dart';
import '../../utils/routes/app_routes.dart';

class ComplaintsView extends StatefulWidget {
  const ComplaintsView({super.key});

  @override
  State<ComplaintsView> createState() => _ComplaintsViewState();
}

class _ComplaintsViewState extends State<ComplaintsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final ComplaintsController controller = Get.find<ComplaintsController>();
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String _formatDate(dynamic value) {
    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else if (value != null && value.runtimeType.toString() == 'Timestamp') {
      date = value.toDate();
    }

    if (date == null) return 'N/A';

    return '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} ${date.year}';
  }

  String _monthName(int month) {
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
    return months[month - 1];
  }

  Map<String, dynamic> _prepareComplaint(Map<String, dynamic> complaint) {
    return {
      ...complaint,
      'id': complaint['id']?.toString() ?? '',
      'student':
          (complaint['studentName'] ??
                  complaint['name'] ??
                  complaint['studentEmail'] ??
                  'Unknown Student')
              .toString(),
      'category':
          (complaint['selectedCategory'] ?? complaint['category'] ?? 'Other')
              .toString(),
      'subject': (complaint['title'] ?? 'Untitled Complaint').toString(),
      'date': _formatDate(complaint['createdAt']),
      'status': (complaint['status'] ?? 'Pending').toString(),
      'description': (complaint['description'] ?? 'No description available.')
          .toString(),
    };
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
              _statsSection(),
              const SizedBox(height: 28),
              _complaintsSection(),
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
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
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
                'Complaints Management',
                style: TextStyle(
                  color: darkBlue,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Manage and monitor student complaints.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh Complaints',
          onPressed: controller.loadComplaints,
          icon: const Icon(Icons.refresh_rounded, color: primary),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
      ],
    );
  }

  Widget _statsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final crossAxisCount = width > 950
            ? 4
            : width > 550
            ? 2
            : 1;

        return Obx(() {
          return GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            childAspectRatio: width > 950
                ? 2.1
                : width > 550
                ? 2.2
                : 3.2,
            children: [
              _statCard(
                'Total Complaints',
                controller.totalComplaints.toString(),
                Icons.report_problem_outlined,
                primary,
              ),
              _statCard(
                'Pending',
                controller.pendingComplaints.toString(),
                Icons.pending_actions_rounded,
                Colors.orange,
              ),
              _statCard(
                'In Progress',
                controller.inProgressComplaints.toString(),
                Icons.sync_rounded,
                Colors.purple,
              ),
              _statCard(
                'Resolved',
                controller.resolvedComplaints.toString(),
                Icons.check_circle_outline_rounded,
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
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 4),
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

  Widget _complaintsSection() {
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
            'All Complaints',
            style: TextStyle(
              color: darkBlue,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),

          // Search + Filters
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                return Column(
                  children: [
                    _searchField(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _statusFilter()),
                        const SizedBox(width: 12),
                        Expanded(child: _categoryFilter()),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _searchField()),
                  const SizedBox(width: 14),
                  SizedBox(width: 165, child: _statusFilter()),
                  const SizedBox(width: 12),
                  SizedBox(width: 180, child: _categoryFilter()),
                ],
              );
            },
          ),

          const SizedBox(height: 22),

          Obx(() {
            if (controller.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.all(45),
                child: Center(child: CircularProgressIndicator(color: primary)),
              );
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return _errorWidget();
            }

            final filtered = controller.filteredComplaints;

            if (filtered.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'No complaints found.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(background),
                headingTextStyle: const TextStyle(
                  color: darkBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                dataTextStyle: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 12,
                ),
                columnSpacing: 30,
                horizontalMargin: 12,
                columns: const [
                  DataColumn(label: Text('Complaint ID')),
                  DataColumn(label: Text('Student')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Subject')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Action')),
                ],
                rows: filtered.map((rawComplaint) {
                  final complaint = _prepareComplaint(rawComplaint);

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          complaint['id'],
                          style: const TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DataCell(Text(complaint['student'])),
                      DataCell(Text(complaint['category'])),
                      DataCell(
                        SizedBox(
                          width: 150,
                          child: Text(
                            complaint['subject'],
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      DataCell(Text(complaint['date'])),
                      DataCell(_statusBadge(complaint['status'])),
                      DataCell(
                        IconButton(
                          tooltip: 'View Complaint',
                          onPressed: () {
                            Get.toNamed(
                              AppRoutes.complaintDetails,
                              arguments: complaint,
                            );
                          },
                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: primary,
                          ),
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

  // Search Field
  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        controller.searchText.value = value;
      },
      decoration: InputDecoration(
        hintText: 'Search complaints...',
        prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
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

  // Status Filter
  Widget _statusFilter() {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: controller.selectedStatus.value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Status',
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
        items: controller.statuses.map((status) {
          return DropdownMenuItem<String>(
            value: status,
            child: Text(status, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedStatus.value = value;
          }
        },
      );
    });
  }

  // Category Filter
  Widget _categoryFilter() {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: controller.selectedCategory.value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Category',
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: Color(0xFFE8EDF5)),
          ),
        ),
        items: controller.categories.map((category) {
          return DropdownMenuItem<String>(
            value: category,
            child: Text(category, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedCategory.value = value;
          }
        },
      );
    });
  }

  Widget _errorWidget() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 35,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to load complaints.',
              style: TextStyle(color: darkBlue, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.loadComplaints,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'Pending':
        color = Colors.orange;
        break;
      case 'In Progress':
        color = Colors.purple;
        break;
      case 'Resolved':
        color = Colors.green;
        break;
      default:
        color = Colors.blueGrey;
    }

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
}
