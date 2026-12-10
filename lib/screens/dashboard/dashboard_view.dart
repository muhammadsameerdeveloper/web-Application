import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../controllers/dashboard_controller.dart';
import '../../utils/colors/app_colors.dart';
import '../../utils/routes/app_routes.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;
        final isTablet = constraints.maxWidth >= 650;

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          drawer: isDesktop ? null : Drawer(width: 270, child: _sidebar()),
          body: Row(
            children: [
              if (isDesktop) _sidebar(),
              Expanded(
                child: Column(
                  children: [
                    _topBar(context, isDesktop),
                    Expanded(child: _dashboardContent(isDesktop, isTablet)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // SIDEBAR
  Widget _sidebar() {
    return Container(
      width: 255,
      color: AppColors.darkBlueColor,
      child: Column(
        children: [
          const SizedBox(height: 28),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Container(
                  height: 43,
                  width: 43,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CampusConnect',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'ADMIN PANEL',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 15),
              child: Column(
                children: [
                  _sidebarLabel('MAIN MENU'),
                  _menuItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    index: 0,
                  ),
                  _menuItem(
                    icon: Icons.people_alt_rounded,
                    title: 'Students',
                    index: 1,
                  ),
                  _menuItem(
                    icon: Icons.report_problem_rounded,
                    title: 'Complaints',
                    index: 2,
                  ),
                  _menuItem(
                    icon: Icons.inventory_2_rounded,
                    title: 'Lost & Found',
                    index: 3,
                  ),
                  _menuItem(
                    icon: Icons.campaign_rounded,
                    title: 'Announcements',
                    index: 4,
                  ),

                  const SizedBox(height: 25),

                  _sidebarLabel('MANAGEMENT'),
                  _menuItem(
                    icon: Icons.account_balance_rounded,
                    title: 'Departments',
                    index: 5,
                  ),
                  _menuItem(
                    icon: Icons.smart_toy_rounded,
                    title: 'AI Management',
                    index: 6,
                  ),
                  _menuItem(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    index: 7,
                  ),
                ],
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xFFA7E8C1),
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Color(0xFF17315F),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Super Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Administrator',
                        style: TextStyle(color: Colors.white60, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_vert, color: Colors.white60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarLabel(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 0, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    return Obx(() {
      final selected = controller.selectedMenu.value == index;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () {
            controller.changeMenu(index);

            if (index == 1) {
              Get.toNamed(AppRoutes.students);
            } else if (index == 2) {
              Get.toNamed(AppRoutes.complaints);
            } else if (index == 3) {
              Get.toNamed(AppRoutes.lostFound);
            } else if (index == 4) {
              Get.toNamed(AppRoutes.announcements);
            } else if (index == 5) {
              Get.toNamed(AppRoutes.departments);
            } else if (index == 6) {
              Get.toNamed(AppRoutes.aiManagement);
            } else if (index == 7) {
              Get.toNamed(AppRoutes.settings);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected ? Colors.white : Colors.white70,
                ),
                const SizedBox(width: 13),
                Text(
                  title,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // TOP BAR
  Widget _topBar(BuildContext context, bool isDesktop) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 25),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE8EDF5))),
      ),
      child: Row(
        children: [
          if (!isDesktop)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded),
              ),
            ),

          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard Overview',
                  style: TextStyle(
                    color: AppColors.darkBlueColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Welcome back, Admin!',
                  style: TextStyle(color: AppColors.greyColor, fontSize: 11),
                ),
              ],
            ),
          ),

          // REFRESH BUTTON
          IconButton(
            tooltip: 'Refresh Dashboard',
            onPressed: controller.refreshDashboard,
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.darkBlueColor,
            ),
          ),

          // NOTIFICATIONS
          IconButton(
            onPressed: () {
              Get.snackbar(
                'Notifications',
                'You have no new notifications.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.darkBlueColor,
            ),
          ),

          const SizedBox(width: 8),

          const CircleAvatar(
            radius: 19,
            backgroundColor: AppColors.lightBlueColor,
            child: Icon(Icons.person, color: AppColors.primaryColor),
          ),

          if (isDesktop) ...[
            const SizedBox(width: 10),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin User',
                  style: TextStyle(
                    color: AppColors.darkBlueColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
                Text(
                  'Super Admin',
                  style: TextStyle(color: AppColors.greyColor, fontSize: 10),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // DASHBOARD CONTENT

  // DASHBOARD CONTENT WITH LOADING AND ERROR UI
  Widget _dashboardContent(bool isDesktop, bool isTablet) {
    return Obx(() {
      // LOADING UI
      if (controller.isLoading.value) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppColors.primaryColor,
                strokeWidth: 3,
              ),
              SizedBox(height: 18),
              Text(
                'Loading Dashboard...',
                style: TextStyle(
                  color: AppColors.darkBlueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Fetching university data from Firebase',
                style: TextStyle(color: AppColors.greyColor, fontSize: 11),
              ),
            ],
          ),
        );
      }

      // ERROR UI
      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 75,
                  width: 75,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE8E8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    color: Colors.red,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Unable to Load Dashboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.darkBlueColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please check your internet connection and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.greyColor, fontSize: 12),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: controller.refreshDashboard,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // NORMAL DASHBOARD UI
      return SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 28 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _welcomeBanner(),
            const SizedBox(height: 25),

            _sectionTitle('Dashboard Statistics'),
            const SizedBox(height: 15),

            GridView.count(
              crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: isDesktop ? 1.65 : (isTablet ? 2.3 : 3.1),
              children: [
                Obx(
                  () => _statCard(
                    title: 'Total Students',
                    value: controller.totalStudents.value.toString(),
                    change: 'Live data',
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF2563EB),
                    bg: const Color(0xFFE5EDFF),
                  ),
                ),
                Obx(
                  () => _statCard(
                    title: 'Total Complaints',
                    value: controller.totalComplaints.value.toString(),
                    change: 'Live data',
                    icon: Icons.report_problem_rounded,
                    color: const Color(0xFFF59E0B),
                    bg: const Color(0xFFFFF3E0),
                  ),
                ),
                Obx(
                  () => _statCard(
                    title: 'Pending Complaints',
                    value: controller.pendingComplaints.value.toString(),
                    change: 'Needs attention',
                    icon: Icons.pending_actions_rounded,
                    color: const Color(0xFFEF4444),
                    bg: const Color(0xFFFFE8E8),
                  ),
                ),
                Obx(
                  () => _statCard(
                    title: 'Resolved Complaints',
                    value: controller.resolvedComplaints.value.toString(),
                    change: 'Live data',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF16A36A),
                    bg: const Color(0xFFE3F8ED),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _complaintChart()),
                  const SizedBox(width: 18),
                  Expanded(flex: 2, child: _complaintOverview()),
                ],
              )
            else ...[
              _complaintChart(),
              const SizedBox(height: 18),
              _complaintOverview(),
            ],

            const SizedBox(height: 28),
            _recentComplaints(),
            const SizedBox(height: 25),
            _recentActivity(),
            const SizedBox(height: 30),
          ],
        ),
      );
    });
  }

  // WELCOME BANNER
  Widget _welcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF173FAD)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to CampusConnect AI 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Manage your university activities from one place.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 17),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.school_rounded, size: 75, color: Colors.white24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.darkBlueColor,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  // STATISTICS CARD
  Widget _statCard({
    required String title,
    required String value,
    required String change,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.lightGreyColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 19),
              ),
            ],
          ),

          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.darkBlueColor,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  change,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // COMPLAINT CHART

  // FIREBASE WEEKLY COMPLAINT CHART
  Widget _complaintChart() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Complaints Overview',
            style: TextStyle(
              color: AppColors.darkBlueColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Daily complaints - Last 7 days',
            style: TextStyle(color: AppColors.greyColor, fontSize: 11),
          ),
          const SizedBox(height: 25),

          Obx(() {
            final values = controller.weeklyComplaintCounts;

            if (values.length != 7) {
              return const SizedBox(
                height: 175,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final maxValue = values.isEmpty
                ? 1
                : values.reduce((a, b) => a > b ? a : b);

            return SizedBox(
              height: 175,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final value = values[index];

                  final barHeight = maxValue == 0
                      ? 4.0
                      : (value / maxValue) * 125;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            value.toString(),
                            style: const TextStyle(
                              color: AppColors.greyColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: index == 6
                                  ? AppColors.primaryColor
                                  : AppColors.lightBlueColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            days[index],
                            style: const TextStyle(
                              color: AppColors.greyColor,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  // COMPLAINT OVERVIEW
  Widget _complaintOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Complaint Status',
            style: TextStyle(
              color: AppColors.darkBlueColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Current complaint distribution',
            style: TextStyle(color: AppColors.greyColor, fontSize: 11),
          ),
          const SizedBox(height: 25),

          Obx(() {
            final total = controller.totalComplaints.value;
            final count = controller.resolvedComplaints.value;

            return _progressItem(
              'Resolved',
              count.toString(),
              total == 0 ? 0 : count / total,
              const Color(0xFF16A36A),
            );
          }),

          const SizedBox(height: 19),

          Obx(() {
            final total = controller.totalComplaints.value;
            final count = controller.pendingComplaints.value;

            return _progressItem(
              'Pending',
              count.toString(),
              total == 0 ? 0 : count / total,
              const Color(0xFFF59E0B),
            );
          }),

          const SizedBox(height: 19),

          Obx(() {
            final total = controller.totalComplaints.value;
            final count = controller.inProgressComplaints.value;

            return _progressItem(
              'In Progress',
              count.toString(),
              total == 0 ? 0 : count / total,
              AppColors.primaryColor,
            );
          }),
        ],
      ),
    );
  }

  Widget _progressItem(
    String title,
    String value,
    double progress,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.darkBlueColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: const Color(0xFFEDF1F7),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }

  // RECENT COMPLAINTS
  Widget _recentComplaints() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Complaints',
                  style: TextStyle(
                    color: AppColors.darkBlueColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.toNamed(AppRoutes.complaints);
                },
                child: const Text('View All'),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(() {
            final complaints = controller.recentComplaints;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF6F8FC),
                ),
                columnSpacing: 35,
                columns: const [
                  DataColumn(label: Text('Complaint ID')),
                  DataColumn(label: Text('Student')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Status')),
                ],
                rows: complaints.isEmpty
                    ? [
                        const DataRow(
                          cells: [
                            DataCell(Text('—')),
                            DataCell(Text('No complaints yet')),
                            DataCell(Text('—')),
                            DataCell(Text('—')),
                            DataCell(Text('—')),
                          ],
                        ),
                      ]
                    : complaints.map((complaint) {
                        final studentName =
                            complaint['studentName'] ??
                            complaint['name'] ??
                            complaint['studentEmail'] ??
                            complaint['uid'] ??
                            'Student';

                        final category =
                            complaint['selectedCategory'] ??
                            complaint['category'] ??
                            'Other';

                        final status =
                            complaint['status']?.toString() ?? 'Pending';

                        final complaintId =
                            complaint['id']?.toString() ?? 'N/A';

                        return _complaintRow(
                          '#$complaintId',
                          studentName.toString(),
                          category.toString(),
                          _formatComplaintDate(complaint['createdAt']),
                          status,
                        );
                      }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  // COMPLAINT DATE FORMAT
  String _formatComplaintDate(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return '—';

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

  // COMPLAINT TABLE ROW
  DataRow _complaintRow(
    String id,
    String student,
    String category,
    String date,
    String status,
  ) {
    final Color statusColor = status == 'Resolved'
        ? const Color(0xFF16A36A)
        : status == 'Pending'
        ? const Color(0xFFF59E0B)
        : AppColors.primaryColor;

    return DataRow(
      cells: [
        DataCell(Text(id, style: const TextStyle(fontWeight: FontWeight.w700))),
        DataCell(Text(student)),
        DataCell(Text(category)),
        DataCell(Text(date)),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // RECENT ACTIVITY

  // FIREBASE RECENT ACTIVITY
  Widget _recentActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activity',
            style: TextStyle(
              color: AppColors.darkBlueColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),

          Obx(() {
            final activities = controller.recentActivities;

            print('========== DASHBOARD VIEW DEBUG ==========');
            print('VIEW CONTROLLER ID: ${identityHashCode(controller)}');
            print('VIEW ACTIVITIES:');

            for (final activity in activities) {
              print(
                '${activity['type']} | ${activity['subtitle']} | ID: ${activity['id']}',
              );
            }

            print('==========================================');

            if (activities.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 25),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 35,
                        color: AppColors.greyColor,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No recent activity found',
                        style: TextStyle(
                          color: AppColors.greyColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: activities.map((activity) {
                final type = activity['type']?.toString() ?? '';

                IconData icon;
                Color color;

                if (type == 'student') {
                  icon = Icons.person_add_alt_1_rounded;
                  color = const Color(0xFF2563EB);
                } else if (type == 'resolved') {
                  icon = Icons.check_circle_rounded;
                  color = const Color(0xFF16A36A);
                } else if (type == 'complaint') {
                  icon = Icons.report_problem_rounded;
                  color = const Color(0xFFF59E0B);
                } else if (type == 'lost_found') {
                  icon = Icons.inventory_2_rounded;
                  color = const Color(0xFF8B5CF6);
                } else {
                  icon = Icons.notifications_rounded;
                  color = AppColors.greyColor;
                }

                return _activityItem(
                  icon,
                  activity['title']?.toString() ?? '',
                  activity['subtitle']?.toString() ?? '',
                  controller.getTimeAgo(activity['date']),
                  color,
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _activityItem(
    IconData icon,
    String title,
    String subtitle,
    String time,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.10),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.darkBlueColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Text(
            time,
            style: const TextStyle(color: AppColors.greyColor, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // COMMON CARD DECORATION
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: AppColors.lightGreyColor),
    );
  }
}
