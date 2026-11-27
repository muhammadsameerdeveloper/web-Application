import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DepartmentsView extends StatefulWidget {
  const DepartmentsView({super.key});

  @override
  State<DepartmentsView> createState() => _DepartmentsViewState();
}

class _DepartmentsViewState extends State<DepartmentsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final searchController = TextEditingController();

  final List<Map<String, dynamic>> departments = [
    {
      'name': 'Computer Science',
      'code': 'CS-01',
      'hod': 'Dr. Ahmed Khan',
      'programs': 4,
      'students': 450,
      'status': 'Active',
    },
    {
      'name': 'Software Engineering',
      'code': 'SE-02',
      'hod': 'Dr. Ali Raza',
      'programs': 3,
      'students': 320,
      'status': 'Active',
    },
    {
      'name': 'Electrical Engineering',
      'code': 'EE-03',
      'hod': 'Dr. Sara Ahmed',
      'programs': 2,
      'students': 280,
      'status': 'Active',
    },
    {
      'name': 'Business Administration',
      'code': 'BBA-04',
      'hod': 'Dr. Usman Malik',
      'programs': 3,
      'students': 390,
      'status': 'Inactive',
    },
    {
      'name': 'Information Technology',
      'code': 'IT-05',
      'hod': 'Dr. Hassan Ali',
      'programs': 2,
      'students': 210,
      'status': 'Active',
    },
  ];

  List<Map<String, dynamic>> get filteredDepartments {
    final query = searchController.text.toLowerCase();

    return departments.where((department) {
      return department['name'].toString().toLowerCase().contains(query) ||
          department['code'].toString().toLowerCase().contains(query) ||
          department['hod'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get totalStudents =>
      departments.fold(0, (sum, item) => sum + (item['students'] as int));

  int get totalPrograms =>
      departments.fold(0, (sum, item) => sum + (item['programs'] as int));

  int get activeDepartments =>
      departments.where((e) => e['status'] == 'Active').length;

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
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Get.offNamed('/dashboard');
                      },
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Departments Management',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: darkBlue,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Manage university departments and programs',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => showDepartmentDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Department'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Statistics Cards
                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        'Total Departments',
                        departments.length.toString(),
                        Icons.business,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: statCard(
                        'Total Programs',
                        totalPrograms.toString(),
                        Icons.menu_book,
                        Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: statCard(
                        'Total Students',
                        totalStudents.toString(),
                        Icons.people,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: statCard(
                        'Active Departments',
                        activeDepartments.toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Departments Table
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'All Departments',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: 350,
                        child: TextField(
                          controller: searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search departments...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(background),
                          columns: const [
                            DataColumn(label: Text('Department')),
                            DataColumn(label: Text('Code')),
                            DataColumn(label: Text('Head of Department')),
                            DataColumn(label: Text('Programs')),
                            DataColumn(label: Text('Students')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: filteredDepartments.map((department) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    department['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                DataCell(Text(department['code'])),
                                DataCell(Text(department['hod'])),
                                DataCell(Text('${department['programs']}')),
                                DataCell(Text('${department['students']}')),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: department['status'] == 'Active'
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      department['status'],
                                      style: TextStyle(
                                        color: department['status'] == 'Active'
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        tooltip: 'View',
                                        onPressed: () {
                                          showDetails(department);
                                        },
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          color: primary,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit',
                                        onPressed: () {
                                          showDepartmentDialog(
                                            department: department,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          color: Colors.orange,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete',
                                        onPressed: () {
                                          setState(() {
                                            departments.remove(department);
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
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

                      if (filteredDepartments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(25),
                          child: Center(child: Text('No departments found')),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 7),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showDepartmentDialog({Map<String, dynamic>? department}) {
    final isEdit = department != null;

    final nameController = TextEditingController(
      text: department?['name'] ?? '',
    );
    final codeController = TextEditingController(
      text: department?['code'] ?? '',
    );
    final hodController = TextEditingController(text: department?['hod'] ?? '');
    final programsController = TextEditingController(
      text: department?['programs']?.toString() ?? '',
    );
    final studentsController = TextEditingController(
      text: department?['students']?.toString() ?? '',
    );

    String status = department?['status'] ?? 'Active';

    Get.dialog(
      StatefulBuilder(
        builder: (context, dialogSetState) {
          return AlertDialog(
            title: Text(isEdit ? 'Edit Department' : 'Add Department'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    dialogField(nameController, 'Department Name'),
                    dialogField(codeController, 'Department Code'),
                    dialogField(hodController, 'Head of Department'),
                    dialogField(
                      programsController,
                      'Total Programs',
                      number: true,
                    ),
                    dialogField(
                      studentsController,
                      'Total Students',
                      number: true,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Active',
                          child: Text('Active'),
                        ),
                        DropdownMenuItem(
                          value: 'Inactive',
                          child: Text('Inactive'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          dialogSetState(() => status = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.trim().isEmpty ||
                      codeController.text.trim().isEmpty ||
                      hodController.text.trim().isEmpty) {
                    Get.snackbar('Required', 'Please fill all fields');
                    return;
                  }

                  final data = {
                    'name': nameController.text.trim(),
                    'code': codeController.text.trim(),
                    'hod': hodController.text.trim(),
                    'programs': int.tryParse(programsController.text) ?? 0,
                    'students': int.tryParse(studentsController.text) ?? 0,
                    'status': status,
                  };

                  setState(() {
                    if (isEdit) {
                      final index = departments.indexOf(department);
                      departments[index] = data;
                    } else {
                      departments.add(data);
                    }
                  });

                  Get.back();
                  nameController.dispose();
                  codeController.dispose();
                  hodController.dispose();
                  programsController.dispose();
                  studentsController.dispose();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(isEdit ? 'Update' : 'Add Department'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget dialogField(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void showDetails(Map<String, dynamic> department) {
    Get.dialog(
      AlertDialog(
        title: const Text('Department Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            detailRow('Name', department['name']),
            detailRow('Code', department['code']),
            detailRow('HOD', department['hod']),
            detailRow('Programs', '${department['programs']}'),
            detailRow('Students', '${department['students']}'),
            detailRow('Status', department['status']),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
