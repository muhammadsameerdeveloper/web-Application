import 'package:get/get.dart';

import '../../screens/dashboard/dashboard_view.dart';
import '../../screens/students/students_view.dart';
import '../../screens/complaints/complaints_view.dart';
import '../../screens/lost_found/lost_found_view.dart';
import '../../screens/announcements/announcements_view.dart';
import '../../screens/departments/departments_view.dart';
import '../../screens/ai_management/ai_management_view.dart';
import '../../screens/settings/settings_view.dart';
import '../../screens/auth/admin_login_view.dart';
import '../../screens/complaints/complaint_details_view.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.adminLogin, page: () => const AdminLoginView()),
    GetPage(name: AppRoutes.dashboard, page: () => const DashboardView()),
    GetPage(name: AppRoutes.students, page: () => const StudentsView()),
    GetPage(name: AppRoutes.complaints, page: () => const ComplaintsView()),
    GetPage(name: AppRoutes.lostFound, page: () => const LostFoundView()),
    GetPage(
      name: AppRoutes.announcements,
      page: () => const AnnouncementsView(),
    ),
    GetPage(name: AppRoutes.departments, page: () => const DepartmentsView()),
    GetPage(name: AppRoutes.aiManagement, page: () => const AIManagementView()),
    GetPage(name: AppRoutes.settings, page: () => const SettingsView()),
    GetPage(
      name: AppRoutes.complaintDetails,
      page: () => const ComplaintDetailsView(),
    ),
  ];
}
