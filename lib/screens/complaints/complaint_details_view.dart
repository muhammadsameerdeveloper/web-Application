import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/complaints_controller.dart';

class ComplaintDetailsView extends StatefulWidget {
  const ComplaintDetailsView({super.key});

  @override
  State<ComplaintDetailsView> createState() => _ComplaintDetailsViewState();
}

class _ComplaintDetailsViewState extends State<ComplaintDetailsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final ComplaintsController controller = Get.find<ComplaintsController>();

  final List<String> departments = [
    'Computer Science',
    'Electrical Engineering',
    'Administration',
    'Student Affairs',
    'Examination Department',
    'Hostel Management',
  ];

  String selectedStatus = 'Pending';
  String selectedDepartment = 'Student Affairs';

  bool isSaving = false;

  dynamic get complaint => Get.arguments;

  @override
  void initState() {
    super.initState();

    if (Get.arguments is Map) {
      final data = Get.arguments as Map;

      selectedStatus = (data['status'] ?? 'Pending').toString();

      final department = (data['department'] ?? 'Student Affairs').toString();

      if (departments.contains(department)) {
        selectedDepartment = department;
      }
    }
  }

  String getValue(List<String> keys, String fallback) {
    if (complaint is Map) {
      for (final key in keys) {
        final value = complaint[key];

        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
    }

    return fallback;
  }

  String _formatDate(dynamic value) {
    if (value is DateTime) {
      return '${value.day} ${_monthName(value.month)} ${value.year}';
    }

    if (value != null && value.runtimeType.toString() == 'Timestamp') {
      final date = value.toDate();
      return '${date.day} ${_monthName(date.month)} ${date.year}';
    }

    return value?.toString() ?? 'N/A';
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

  @override
  Widget build(BuildContext context) {
    final title = getValue([
      'title',
      'subject',
      'complaintTitle',
    ], 'Untitled Complaint');

    final id = getValue(['id', 'complaintId'], 'CMP-001');

    final description = getValue([
      'description',
      'details',
      'message',
    ], 'No description available.');

    final category = getValue(['selectedCategory', 'category'], 'Other');

    final student = getValue([
      'studentName',
      'student',
      'name',
      'submittedBy',
    ], 'Unknown Student');

    final email = getValue(['email', 'studentEmail'], 'N/A');

    final date = _formatDate(
      complaint is Map ? complaint['createdAt'] ?? complaint['date'] : null,
    );

    final priority = getValue(['aiPriority', 'priority'], 'Medium');

    final aiSummary = getValue(['aiSummary'], 'No AI summary available.');

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 1000;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 30 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Complaint Details',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: darkBlue,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'View and manage complaint information',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isDesktop)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            id,
                            style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // COMPLAINT INFORMATION
                  _sectionCard(
                    title: 'Complaint Information',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.report_problem_outlined,
                              color: primary,
                              size: 25,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Complaint Overview',
                                style: TextStyle(
                                  color: darkBlue,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _statusBadge(selectedStatus),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 21,
                            color: darkBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Complaint ID: $id',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 15),
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: darkBlue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          description,
                          style: const TextStyle(
                            color: Colors.black54,
                            height: 1.7,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 35,
                          runSpacing: 15,
                          children: [
                            _infoItem('Category', category),
                            _infoItem('Priority', priority),
                            _infoItem('Submitted Date', date),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // AI SUMMARY
                  _sectionCard(
                    title: 'AI Analysis',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome, color: primary),
                            SizedBox(width: 9),
                            Text(
                              'AI Generated Summary',
                              style: TextStyle(
                                color: darkBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          aiSummary,
                          style: const TextStyle(
                            color: Colors.black54,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // STUDENT INFORMATION
                  _sectionCard(
                    title: 'Student Information',
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundColor: Color(0xFFEFF6FF),
                          child: Icon(
                            Icons.person_outline,
                            color: primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: darkBlue,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                email,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // MANAGEMENT SECTION
                  _sectionCard(
                    title: 'Manage Complaint',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assign Department',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: darkBlue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: selectedDepartment,
                          isExpanded: true,
                          decoration: _inputDecoration(),
                          items: departments.map((department) {
                            return DropdownMenuItem(
                              value: department,
                              child: Text(department),
                            );
                          }).toList(),
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedDepartment = value;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Update Status',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: darkBlue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: selectedStatus,
                          isExpanded: true,
                          decoration: _inputDecoration(),
                          items: ['Pending', 'In Progress', 'Resolved'].map((
                            status,
                          ) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedStatus = value;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: isSaving ? null : saveChanges,
                            icon: isSaving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              isSaving ? 'Saving Changes...' : 'Save Changes',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: primary.withValues(
                                alpha: 0.6,
                              ),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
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
          Text(
            title,
            style: const TextStyle(
              color: darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _infoItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: darkBlue,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'Resolved':
        color = Colors.green;
        break;
      case 'In Progress':
        color = Colors.purple;
        break;
      case 'Pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
    );
  }

  Future<void> saveChanges() async {
    final complaintId = getValue(['id', 'complaintId'], '');

    if (complaintId.isEmpty) {
      Get.snackbar(
        'Error',
        'Complaint ID not found',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final success = await controller.updateComplaint(
      complaintId: complaintId,
      status: selectedStatus,
      department: selectedDepartment,
    );

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (success) {
      Get.back();
    }
  }
}
