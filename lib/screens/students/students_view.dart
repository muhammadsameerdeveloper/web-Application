import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/students_controller.dart';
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

  late final StudentsController controller;
  final TextEditingController searchController = TextEditingController();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final studentIdController = TextEditingController();
  final passwordController = TextEditingController();

  final RxString selectedDepartment = ''.obs;
  final RxString selectedSemester = '1st Semester'.obs;
  final RxBool obscurePassword = true.obs;

  final List<String> departmentOptions = [
    'Computer Science',
    'Software Engineering',
    'Information Technology',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Business Administration',
    'English',
    'Mathematics',
  ];

  final List<String> semesterOptions = [
    '1st Semester',
    '2nd Semester',
    '3rd Semester',
    '4th Semester',
    '5th Semester',
    '6th Semester',
    '7th Semester',
    '8th Semester',
  ];

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<StudentsController>()
        ? Get.find<StudentsController>()
        : Get.put(StudentsController());
  }

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    emailController.dispose();
    studentIdController.dispose();
    passwordController.dispose();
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
      children: [
        IconButton(
          tooltip: 'Back to Dashboard',
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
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
      onPressed: _showAddStudentDialog,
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

  // ADD STUDENT DIALOG
  void _showAddStudentDialog() {
    nameController.clear();
    emailController.clear();
    studentIdController.clear();
    passwordController.text = controller.generateTemporaryPassword();

    selectedDepartment.value = departmentOptions.first;
    selectedSemester.value = semesterOptions.first;
    obscurePassword.value = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EFFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add New Student',
                              style: TextStyle(
                                color: darkBlue,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Create a new university student account.',
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  _formLabel('Full Name'),
                  _textField(
                    controller: nameController,
                    hint: 'Enter student full name',
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 16),

                  _formLabel('Email Address'),
                  _textField(
                    controller: emailController,
                    hint: 'student@example.com',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 16),

                  _formLabel('Student ID'),
                  _textField(
                    controller: studentIdController,
                    hint: 'e.g. STU-2026-001',
                    icon: Icons.badge_outlined,
                  ),

                  const SizedBox(height: 16),

                  _formLabel('Department'),
                  Obx(
                    () => DropdownButtonFormField<String>(
                      value: selectedDepartment.value,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        'Select department',
                        Icons.account_balance_outlined,
                      ),
                      items: departmentOptions.map((department) {
                        return DropdownMenuItem(
                          value: department,
                          child: Text(department),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          selectedDepartment.value = value;
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  _formLabel('Semester'),
                  Obx(
                    () => DropdownButtonFormField<String>(
                      value: selectedSemester.value,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        'Select semester',
                        Icons.school_outlined,
                      ),
                      items: semesterOptions.map((semester) {
                        return DropdownMenuItem(
                          value: semester,
                          child: Text(semester),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          selectedSemester.value = value;
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  _formLabel('Temporary Password'),
                  Obx(
                    () => TextField(
                      controller: passwordController,
                      obscureText: obscurePassword.value,
                      decoration:
                          _inputDecoration(
                            'Temporary password',
                            Icons.lock_outline,
                          ).copyWith(
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Generate Password',
                                  onPressed: () {
                                    passwordController.text = controller
                                        .generateTemporaryPassword();
                                  },
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    color: primary,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    obscurePassword.toggle();
                                  },
                                  icon: Icon(
                                    obscurePassword.value
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Password must contain at least 8 characters. Share it securely with the student.',
                    style: TextStyle(color: Colors.blueGrey, fontSize: 10),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            side: const BorderSide(color: Color(0xFFE0E7F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: darkBlue),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(
                          () => ElevatedButton.icon(
                            onPressed: controller.isCreating.value
                                ? null
                                : () => _submitStudent(dialogContext),
                            icon: controller.isCreating.value
                                ? const SizedBox(
                                    height: 17,
                                    width: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.person_add_alt_1, size: 17),
                            label: Text(
                              controller.isCreating.value
                                  ? 'Creating...'
                                  : 'Create Student',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // SUBMIT STUDENT
  Future<void> _submitStudent(BuildContext dialogContext) async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final studentId = studentIdController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        studentId.isEmpty ||
        password.isEmpty) {
      _showMessage('Missing Fields', 'Please fill in all required fields.');
      return;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _showMessage('Invalid Email', 'Please enter a valid email address.');
      return;
    }

    if (password.length < 8) {
      _showMessage(
        'Weak Password',
        'Temporary password must contain at least 8 characters.',
      );
      return;
    }

    final success = await controller.createStudent(
      name: name,
      email: email,
      studentId: studentId,
      department: selectedDepartment.value,
      semester: selectedSemester.value,
      password: password,
    );

    if (success && mounted) {
      Navigator.pop(dialogContext);
    }
  }

  void _showMessage(String title, String message) {
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);
  }

  // FORM HELPERS
  Widget _formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: darkBlue,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _inputDecoration(hint, icon),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 11),
      prefixIcon: Icon(icon, color: primary, size: 19),
      filled: true,
      fillColor: background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
    );
  }

  // STATISTICS
  Widget _statistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900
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
            Obx(
              () => _statCard(
                'Total Students',
                controller.totalStudents.toString(),
                Icons.people_alt_rounded,
                primary,
                const Color(0xFFE8EFFF),
              ),
            ),
            Obx(
              () => _statCard(
                'Active Students',
                controller.activeStudents.toString(),
                Icons.verified_user_rounded,
                const Color(0xFF16A36A),
                const Color(0xFFE7F8EF),
              ),
            ),
            Obx(
              () => _statCard(
                'Inactive Students',
                controller.inactiveStudents.toString(),
                Icons.person_off_rounded,
                const Color(0xFFF59E0B),
                const Color(0xFFFFF4E5),
              ),
            ),
            Obx(
              () => _statCard(
                'Departments',
                controller.totalDepartments.toString().padLeft(2, '0'),
                Icons.account_balance_rounded,
                const Color(0xFF8B5CF6),
                const Color(0xFFF0EAFE),
              ),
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
          Obx(
            () => Row(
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
                  '${controller.filteredStudents.length} Students',
                  style: const TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Obx(() {
            if (controller.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.all(35),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: primary),
                      SizedBox(height: 12),
                      Text('Loading students from Firebase...'),
                    ],
                  ),
                ),
              );
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 35,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Unable to load students',
                      style: TextStyle(
                        color: darkBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: controller.refreshStudents,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            return _studentsTable();
          }),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: controller.updateSearch,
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
    return Obx(
      () => DropdownButtonFormField<String>(
        value:
            controller.departments.contains(controller.selectedDepartment.value)
            ? controller.selectedDepartment.value
            : 'All Departments',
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
        items: controller.departments.map((department) {
          return DropdownMenuItem(
            value: department,
            child: Text(
              department,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          );
        }).toList(),
        onChanged: controller.updateDepartment,
      ),
    );
  }

  // STUDENTS TABLE
  Widget _studentsTable() {
    final list = controller.filteredStudents;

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
          final name = student['name']?.toString() ?? 'Unknown Student';
          final email = student['email']?.toString() ?? 'No email';
          final studentId = student['id']?.toString() ?? 'N/A';
          final department =
              student['department']?.toString() ?? 'Not specified';
          final semester = student['semester']?.toString() ?? 'N/A';
          final status = student['status']?.toString() ?? 'Active';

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
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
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
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              email,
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
              DataCell(Text(studentId)),
              DataCell(
                SizedBox(
                  width: 155,
                  child: Text(department, overflow: TextOverflow.ellipsis),
                ),
              ),
              DataCell(Text(semester)),
              DataCell(_statusBadge(status)),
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
                      tooltip: 'Edit Student',
                      onPressed: () => _editStudent(student),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: primary,
                        size: 19,
                      ),
                    ),
                    IconButton(
                      tooltip: status.toLowerCase() == 'active'
                          ? 'Deactivate Student'
                          : 'Activate Student',
                      onPressed: () => _changeStudentStatus(student),
                      icon: Icon(
                        status.toLowerCase() == 'active'
                            ? Icons.block_rounded
                            : Icons.check_circle_outline,
                        color: status.toLowerCase() == 'active'
                            ? Colors.redAccent
                            : Colors.green,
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
    final active = status.toLowerCase() == 'active';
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

  // VIEW STUDENT

  void _editStudent(Map<String, dynamic> student) {
    final uid = student['uid'].toString();

    final department = (student['department'] ?? '').toString();
    final semester = (student['semester'] ?? '1st Semester').toString();
    final status = (student['status'] ?? 'Active').toString();

    final editDepartment = departmentOptions.contains(department)
        ? department.obs
        : departmentOptions.first.obs;

    final editSemester = semesterOptions.contains(semester)
        ? semester.obs
        : semesterOptions.first.obs;

    final editStatus = status.toLowerCase() == 'inactive'
        ? 'Inactive'.obs
        : 'Active'.obs;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Student',
                      style: TextStyle(
                        color: darkBlue,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      student['name']?.toString() ?? 'Student',
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 22),

                    _formLabel('Department'),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        value: editDepartment.value,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          'Select department',
                          Icons.account_balance_outlined,
                        ),
                        items: departmentOptions.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            editDepartment.value = value;
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    _formLabel('Semester'),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        value: editSemester.value,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          'Select semester',
                          Icons.school_outlined,
                        ),
                        items: semesterOptions.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            editSemester.value = value;
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    _formLabel('Account Status'),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        value: editStatus.value,
                        decoration: _inputDecoration(
                          'Select status',
                          Icons.verified_user_outlined,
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
                            editStatus.value = value;
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(
                            () => ElevatedButton(
                              onPressed: controller.isUpdating.value
                                  ? null
                                  : () async {
                                      final success = await controller
                                          .updateStudent(
                                            uid: uid,
                                            department: editDepartment.value,
                                            semester: editSemester.value,
                                            status: editStatus.value,
                                          );

                                      if (success && mounted) {
                                        Navigator.pop(dialogContext);
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                              ),
                              child: controller.isUpdating.value
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Save Changes'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _changeStudentStatus(Map<String, dynamic> student) {
    final currentStatus = (student['status'] ?? 'Active').toString();

    final newStatus = currentStatus.toLowerCase() == 'active'
        ? 'Inactive'
        : 'Active';

    final studentName = student['name']?.toString() ?? 'this student';

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          '$newStatus Student?',
          style: const TextStyle(color: darkBlue, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to set $studentName as $newStatus?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back();

              await controller.updateStudentStatus(
                uid: student['uid'].toString(),
                status: newStatus,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            child: Text(newStatus),
          ),
        ],
      ),
    );
  }

  void _viewStudent(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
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
              _detailRow('Name', student['name']),
              _detailRow('Student ID', student['id']),
              _detailRow('Email', student['email']),
              _detailRow('Department', student['department']),
              _detailRow('Semester', student['semester']),
              _detailRow('Status', student['status']),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, dynamic value) {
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
            value?.toString() ?? 'N/A',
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

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFE8EDF5)),
    );
  }
}
