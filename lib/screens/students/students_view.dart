import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/routes/app_routes.dart';

class StudentsView extends StatefulWidget {
  const StudentsView({super.key});

  @override
  State<StudentsView> createState() => _StudentsViewState();
}

class _StudentsViewState extends State<StudentsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final searchController = TextEditingController();

  String selectedDepartment = 'All Departments';

  final List<String> departments = [
    'All Departments',
    'Computer Science',
    'Software Engineering',
    'Business Administration',
    'Electrical Engineering',
  ];

  final List<Map<String, String>> students = [
    {
      'id': 'STU-1001',
      'name': 'Ali Ahmed',
      'email': 'ali@student.edu',
      'department': 'Computer Science',
      'semester': '6th',
      'status': 'Active',
    },
    {
      'id': 'STU-1002',
      'name': 'Sara Khan',
      'email': 'sara@student.edu',
      'department': 'Software Engineering',
      'semester': '4th',
      'status': 'Active',
    },
    {
      'id': 'STU-1003',
      'name': 'Usman Malik',
      'email': 'usman@student.edu',
      'department': 'Business Administration',
      'semester': '5th',
      'status': 'Active',
    },
    {
      'id': 'STU-1004',
      'name': 'Ayesha Noor',
      'email': 'ayesha@student.edu',
      'department': 'Electrical Engineering',
      'semester': '3rd',
      'status': 'Inactive',
    },
    {
      'id': 'STU-1005',
      'name': 'Hassan Raza',
      'email': 'hassan@student.edu',
      'department': 'Computer Science',
      'semester': '7th',
      'status': 'Active',
    },
    {
      'id': 'STU-1006',
      'name': 'Fatima Ali',
      'email': 'fatima@student.edu',
      'department': 'Software Engineering',
      'semester': '2nd',
      'status': 'Active',
    },
  ];

  List<Map<String, String>> get filteredStudents {
    return students.where((student) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          student['name']!.toLowerCase().contains(query) ||
          student['id']!.toLowerCase().contains(query) ||
          student['email']!.toLowerCase().contains(query);

      final matchesDepartment =
          selectedDepartment == 'All Departments' ||
          student['department'] == selectedDepartment;

      return matchesSearch && matchesDepartment;
    }).toList();
  }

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
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 25),
              _statistics(),
              const SizedBox(height: 25),
              _studentsSection(),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _header() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 550;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heading(),
                  const SizedBox(height: 15),
                  _addButton(),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: _heading()),
                  _addButton(),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _heading() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Back to Dashboard',
          onPressed: () {
            Get.offNamed(AppRoutes.dashboard);
          },
          icon: const Icon(Icons.arrow_back_rounded, color: darkBlue, size: 24),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE8EDF5)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Students Management',
                style: TextStyle(
                  color: darkBlue,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Manage and monitor all university students.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _addButton() {
    return ElevatedButton.icon(
      onPressed: () => _showStudentDialog(),
      icon: const Icon(Icons.add, size: 19),
      label: const Text('Add New Student'),
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    );
  }

  // STATISTICS
  Widget _statistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns = constraints.maxWidth > 900
            ? 4
            : constraints.maxWidth > 550
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: columns == 1 ? 3.2 : 1.8,
          children: [
            _statCard(
              'Total Students',
              '2,450',
              Icons.people_alt_rounded,
              primary,
              const Color(0xFFE8EFFF),
            ),
            _statCard(
              'Active Students',
              '2,180',
              Icons.verified_user_rounded,
              const Color(0xFF16A36A),
              const Color(0xFFE7F8EF),
            ),
            _statCard(
              'Inactive Students',
              '270',
              Icons.person_off_rounded,
              const Color(0xFFF59E0B),
              const Color(0xFFFFF4E5),
            ),
            _statCard(
              'Departments',
              '08',
              Icons.account_balance_rounded,
              const Color(0xFF8B5CF6),
              const Color(0xFFF0EAFE),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _decoration(),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 23),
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
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STUDENTS SECTION
  Widget _studentsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'All Students',
            style: TextStyle(
              color: darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'View, search and manage student records.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 11),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    _searchField(),
                    const SizedBox(height: 12),
                    _departmentFilter(),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _searchField()),
                  const SizedBox(width: 12),
                  SizedBox(width: 230, child: _departmentFilter()),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Student Records',
                  style: TextStyle(
                    color: darkBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '${filteredStudents.length} Students',
                style: const TextStyle(
                  color: primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _studentsTable(),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search name, email or student ID...',
        prefixIcon: const Icon(Icons.search, color: primary),
        filled: true,
        fillColor: background,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _departmentFilter() {
    return DropdownButtonFormField<String>(
      value: selectedDepartment,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide.none,
        ),
      ),
      items: departments.map((department) {
        return DropdownMenuItem(
          value: department,
          child: Text(
            department,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11),
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => selectedDepartment = value);
        }
      },
    );
  }

  // STUDENTS TABLE
  Widget _studentsTable() {
    final list = filteredStudents;

    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.search_off, size: 40, color: Colors.grey),
              SizedBox(height: 10),
              Text(
                'No students found',
                style: TextStyle(color: darkBlue, fontWeight: FontWeight.w700),
              ),
            ],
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
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
        dataTextStyle: const TextStyle(color: darkBlue, fontSize: 11),
        columnSpacing: 28,
        horizontalMargin: 12,
        columns: const [
          DataColumn(label: Text('STUDENT')),
          DataColumn(label: Text('STUDENT ID')),
          DataColumn(label: Text('DEPARTMENT')),
          DataColumn(label: Text('SEMESTER')),
          DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('ACTIONS')),
        ],
        rows: list.map((student) {
          return DataRow(
            cells: [
              DataCell(
                SizedBox(
                  width: 175,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: const Color(0xFFE8EFFF),
                        child: Text(
                          student['name']![0],
                          style: const TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student['name']!,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              student['email']!,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(Text(student['id']!)),
              DataCell(
                SizedBox(
                  width: 155,
                  child: Text(
                    student['department']!,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(Text(student['semester']!)),
              DataCell(_statusBadge(student['status']!)),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      tooltip: 'View',
                      onPressed: () => _viewStudent(student),
                      icon: const Icon(
                        Icons.visibility_outlined,
                        color: primary,
                        size: 19,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => _showStudentDialog(student: student),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.orange,
                        size: 19,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      onPressed: () => _deleteStudent(student),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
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
  }

  Widget _statusBadge(String status) {
    final active = status == 'Active';
    final color = active ? const Color(0xFF16A36A) : Colors.redAccent;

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
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // ADD / EDIT STUDENT
  void _showStudentDialog({Map<String, String>? student}) {
    final isEditing = student != null;

    final nameController = TextEditingController(text: student?['name'] ?? '');
    final emailController = TextEditingController(
      text: student?['email'] ?? '',
    );
    final idController = TextEditingController(text: student?['id'] ?? '');

    String department = student?['department'] ?? departments[1];
    String semester = student?['semester'] ?? '1st';
    String status = student?['status'] ?? 'Active';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                isEditing ? 'Edit Student' : 'Add New Student',
                style: const TextStyle(
                  color: darkBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _dialogField(nameController, 'Full Name'),
                      const SizedBox(height: 12),
                      _dialogField(emailController, 'Email Address'),
                      const SizedBox(height: 12),
                      _dialogField(idController, 'Student ID'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: department,
                        decoration: _inputDecoration('Department'),
                        items: departments
                            .where((e) => e != 'All Departments')
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => department = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: semester,
                        decoration: _inputDecoration('Semester'),
                        items:
                            [
                              '1st',
                              '2nd',
                              '3rd',
                              '4th',
                              '5th',
                              '6th',
                              '7th',
                              '8th',
                            ].map((e) {
                              return DropdownMenuItem(value: e, child: Text(e));
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => semester = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: status,
                        decoration: _inputDecoration('Status'),
                        items: ['Active', 'Inactive'].map((e) {
                          return DropdownMenuItem(value: e, child: Text(e));
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => status = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        emailController.text.trim().isEmpty ||
                        idController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please complete all fields.'),
                        ),
                      );
                      return;
                    }

                    final newStudent = {
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'id': idController.text.trim(),
                      'department': department,
                      'semester': semester,
                      'status': status,
                    };

                    setState(() {
                      if (isEditing) {
                        final index = students.indexOf(student);
                        if (index != -1) {
                          students[index] = newStudent;
                        }
                      } else {
                        students.add(newStudent);
                      }
                    });

                    Navigator.pop(dialogContext);
                    nameController.dispose();
                    emailController.dispose();
                    idController.dispose();
                  },
                  child: Text(isEditing ? 'Update Student' : 'Add Student'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _dialogField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: _inputDecoration(label),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
    );
  }

  // VIEW STUDENT
  void _viewStudent(Map<String, String> student) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Student Details',
            style: TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Name', student['name']!),
              _detailRow('Student ID', student['id']!),
              _detailRow('Email', student['email']!),
              _detailRow('Department', student['department']!),
              _detailRow('Semester', student['semester']!),
              _detailRow('Status', student['status']!),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 10),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: darkBlue,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // DELETE STUDENT
  void _deleteStudent(Map<String, String> student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Student'),
          content: Text('Are you sure you want to delete ${student['name']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() => students.remove(student));
                Navigator.pop(dialogContext);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFE8EDF5)),
    );
  }
}
