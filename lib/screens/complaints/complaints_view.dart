import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

  final TextEditingController searchController = TextEditingController();

  String selectedStatus = 'All';

  final List<Map<String, dynamic>> complaints = [
    {
      'id': 'CMP-001',
      'student': 'Ali Ahmed',
      'category': 'Infrastructure',
      'subject': 'Classroom AC not working',
      'date': '25 Nov 2026',
      'status': 'Pending',
      'description':
          'The air conditioner in classroom B-204 is not working properly.',
    },
    {
      'id': 'CMP-002',
      'student': 'Sara Khan',
      'category': 'IT Support',
      'subject': 'WiFi connectivity issue',
      'date': '24 Nov 2026',
      'status': 'In Progress',
      'description': 'Unable to connect to the university WiFi network.',
    },
    {
      'id': 'CMP-003',
      'student': 'Usman Malik',
      'category': 'Transport',
      'subject': 'Bus schedule problem',
      'date': '23 Nov 2026',
      'status': 'Resolved',
      'description': 'University bus is arriving late every morning.',
    },
    {
      'id': 'CMP-004',
      'student': 'Ayesha Noor',
      'category': 'Hostel',
      'subject': 'Water supply issue',
      'date': '22 Nov 2026',
      'status': 'Pending',
      'description': 'There is no proper water supply in the hostel.',
    },
    {
      'id': 'CMP-005',
      'student': 'Hamza Ali',
      'category': 'Other',
      'subject': 'Library timing issue',
      'date': '21 Nov 2026',
      'status': 'In Progress',
      'description': 'Library closing time should be extended.',
    },
  ];

  List<Map<String, dynamic>> get filteredComplaints {
    return complaints.where((complaint) {
      final search = searchController.text.toLowerCase();

      final matchesSearch =
          complaint['student'].toString().toLowerCase().contains(search) ||
          complaint['id'].toString().toLowerCase().contains(search) ||
          complaint['subject'].toString().toLowerCase().contains(search);

      final matchesStatus =
          selectedStatus == 'All' || complaint['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  int get pendingCount =>
      complaints.where((e) => e['status'] == 'Pending').length;

  int get progressCount =>
      complaints.where((e) => e['status'] == 'In Progress').length;

  int get resolvedCount =>
      complaints.where((e) => e['status'] == 'Resolved').length;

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
          onPressed: () {
            Get.offNamed('/dashboard');
          },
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
              complaints.length.toString(),
              Icons.report_problem_outlined,
              primary,
            ),
            _statCard(
              'Pending',
              pendingCount.toString(),
              Icons.pending_actions_rounded,
              Colors.orange,
            ),
            _statCard(
              'In Progress',
              progressCount.toString(),
              Icons.sync_rounded,
              Colors.purple,
            ),
            _statCard(
              'Resolved',
              resolvedCount.toString(),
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
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 550) {
                return Column(
                  children: [
                    _searchField(),
                    const SizedBox(height: 12),
                    _statusFilter(),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _searchField()),
                  const SizedBox(width: 15),
                  SizedBox(width: 170, child: _statusFilter()),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF6F8FC)),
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
              rows: filteredComplaints.map((complaint) {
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
                        onPressed: () async {
                          final updatedStatus = await Get.toNamed<String>(
                            AppRoutes.complaintDetails,
                            arguments: complaint,
                          );

                          if (updatedStatus != null) {
                            setState(() {
                              complaint['status'] = updatedStatus;
                            });
                          }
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
          ),
          if (filteredComplaints.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text(
                  'No complaints found.',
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

  Widget _statusFilter() {
    return DropdownButtonFormField<String>(
      value: selectedStatus,
      isExpanded: true,
      decoration: InputDecoration(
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
      items: ['All', 'Pending', 'In Progress', 'Resolved']
          .map(
            (status) => DropdownMenuItem(
              value: status,
              child: Text(status, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value!;
        });
      },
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
      default:
        color = Colors.green;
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

  void _showDetails(Map<String, dynamic> complaint) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        String currentStatus = complaint['status'];

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Complaint Details',
                style: TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 430,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _detailRow('Complaint ID', complaint['id']),
                      _detailRow('Student', complaint['student']),
                      _detailRow('Category', complaint['category']),
                      _detailRow('Subject', complaint['subject']),
                      _detailRow('Date', complaint['date']),
                      const SizedBox(height: 14),
                      const Text(
                        'Description',
                        style: TextStyle(
                          color: darkBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        complaint['description'],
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
                        items: ['Pending', 'In Progress', 'Resolved']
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
                      complaint['status'] = currentStatus;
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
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
