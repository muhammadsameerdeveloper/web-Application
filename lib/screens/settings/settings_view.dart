import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  final universityController = TextEditingController(
    text: 'CampusConnect University',
  );
  final emailController = TextEditingController(
    text: 'admin@campusconnect.edu',
  );
  final phoneController = TextEditingController(text: '+92 300 1234567');
  final addressController = TextEditingController(text: 'Karachi, Pakistan');

  final adminNameController = TextEditingController(text: 'System Admin');
  final adminEmailController = TextEditingController(
    text: 'admin@campusconnect.edu',
  );

  bool emailNotifications = true;
  bool pushNotifications = true;
  bool complaintAlerts = true;
  bool lostFoundAlerts = true;
  bool twoFactorAuth = false;
  bool maintenanceMode = false;

  String selectedLanguage = 'English';
  String selectedTimezone = 'Pakistan Standard Time';
  String selectedTheme = 'Light';

  @override
  void dispose() {
    universityController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    adminNameController.dispose();
    adminEmailController.dispose();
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
                          'Settings Management',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: darkBlue,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Manage your university system preferences',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: saveSettings,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Changes'),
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

              // Settings Content
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 950) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              universitySettingsCard(),
                              const SizedBox(height: 20),
                              notificationSettingsCard(),
                              const SizedBox(height: 20),
                              securitySettingsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              adminProfileCard(),
                              const SizedBox(height: 20),
                              preferencesCard(),
                              const SizedBox(height: 20),
                              systemStatusCard(),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      universitySettingsCard(),
                      const SizedBox(height: 20),
                      adminProfileCard(),
                      const SizedBox(height: 20),
                      notificationSettingsCard(),
                      const SizedBox(height: 20),
                      preferencesCard(),
                      const SizedBox(height: 20),
                      securitySettingsCard(),
                      const SizedBox(height: 20),
                      systemStatusCard(),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              // Bottom Save Button
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: saveSettings,
                  icon: const Icon(Icons.save),
                  label: const Text('Save All Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // University Settings
  Widget universitySettingsCard() {
    return settingsCard(
      icon: Icons.account_balance_outlined,
      title: 'University Information',
      subtitle: 'Manage university details',
      children: [
        settingsField(
          'University Name',
          universityController,
          Icons.school_outlined,
        ),
        settingsField('Contact Email', emailController, Icons.email_outlined),
        settingsField('Contact Phone', phoneController, Icons.phone_outlined),
        settingsField(
          'University Address',
          addressController,
          Icons.location_on_outlined,
        ),
      ],
    );
  }

  // Admin Profile
  Widget adminProfileCard() {
    return settingsCard(
      icon: Icons.person_outline,
      title: 'Admin Profile',
      subtitle: 'Manage administrator account',
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: primary.withOpacity(0.1),
                child: const Icon(Icons.person, size: 42, color: primary),
              ),
              const SizedBox(height: 10),
              const Text(
                'System Administrator',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              const Text('Super Admin', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        settingsField('Admin Name', adminNameController, Icons.person_outline),
        settingsField(
          'Admin Email',
          adminEmailController,
          Icons.email_outlined,
        ),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: showChangePasswordDialog,
            icon: const Icon(Icons.lock_outline),
            label: const Text('Change Password'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  // Notification Settings
  Widget notificationSettingsCard() {
    return settingsCard(
      icon: Icons.notifications_none,
      title: 'Notification Settings',
      subtitle: 'Control system notifications',
      children: [
        switchTile(
          'Email Notifications',
          'Receive updates through email',
          emailNotifications,
          (value) => setState(() => emailNotifications = value),
        ),
        const Divider(),
        switchTile(
          'Push Notifications',
          'Receive browser notifications',
          pushNotifications,
          (value) => setState(() => pushNotifications = value),
        ),
        const Divider(),
        switchTile(
          'Complaint Alerts',
          'Get alerts for new complaints',
          complaintAlerts,
          (value) => setState(() => complaintAlerts = value),
        ),
        const Divider(),
        switchTile(
          'Lost & Found Alerts',
          'Get alerts for lost and found items',
          lostFoundAlerts,
          (value) => setState(() => lostFoundAlerts = value),
        ),
      ],
    );
  }

  // Preferences
  Widget preferencesCard() {
    return settingsCard(
      icon: Icons.tune,
      title: 'System Preferences',
      subtitle: 'Customize your experience',
      children: [
        const Text(
          'Language',
          style: TextStyle(fontWeight: FontWeight.w600, color: darkBlue),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedLanguage,
          decoration: inputDecoration(),
          items: const [
            DropdownMenuItem(value: 'English', child: Text('English')),
            DropdownMenuItem(value: 'Urdu', child: Text('Urdu')),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedLanguage = value);
            }
          },
        ),

        const SizedBox(height: 18),

        const Text(
          'Timezone',
          style: TextStyle(fontWeight: FontWeight.w600, color: darkBlue),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedTimezone,
          decoration: inputDecoration(),
          items: const [
            DropdownMenuItem(
              value: 'Pakistan Standard Time',
              child: Text('Pakistan Standard Time'),
            ),
            DropdownMenuItem(value: 'UTC', child: Text('UTC')),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedTimezone = value);
            }
          },
        ),

        const SizedBox(height: 18),

        const Text(
          'Appearance',
          style: TextStyle(fontWeight: FontWeight.w600, color: darkBlue),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedTheme,
          decoration: inputDecoration(),
          items: const [
            DropdownMenuItem(value: 'Light', child: Text('Light')),
            DropdownMenuItem(value: 'Dark', child: Text('Dark')),
            DropdownMenuItem(
              value: 'System Default',
              child: Text('System Default'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedTheme = value);
            }
          },
        ),
      ],
    );
  }

  // Security Settings
  Widget securitySettingsCard() {
    return settingsCard(
      icon: Icons.security_outlined,
      title: 'Security Settings',
      subtitle: 'Manage system security',
      children: [
        switchTile(
          'Two-Factor Authentication',
          'Add an extra layer of account security',
          twoFactorAuth,
          (value) => setState(() => twoFactorAuth = value),
        ),
        const Divider(),
        switchTile(
          'Maintenance Mode',
          'Temporarily restrict system access',
          maintenanceMode,
          (value) => setState(() => maintenanceMode = value),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Security changes will take effect after connecting the backend.',
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // System Status
  Widget systemStatusCard() {
    return settingsCard(
      icon: Icons.monitor_heart_outlined,
      title: 'System Status',
      subtitle: 'Current platform information',
      children: [
        statusRow('Platform', 'CampusConnect AI'),
        const Divider(),
        statusRow('Version', '1.0.0'),
        const Divider(),
        statusRow('Environment', 'Development'),
        const Divider(),
        statusRow('Database', 'Demo Mode'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Admin panel UI is running',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Common Settings Card
  Widget settingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primary, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: darkBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }

  // Text Field
  Widget settingsField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            decoration: inputDecoration(hint: label, icon: icon),
          ),
        ],
      ),
    );
  }

  // Switch Tile
  Widget switchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(value: value, activeColor: primary, onChanged: onChanged),
        ],
      ),
    );
  }

  // Status Row
  Widget statusRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.grey)),
          ),
          Text(
            value,
            style: const TextStyle(
              color: darkBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration inputDecoration({String? hint, IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon) : null,
      filled: true,
      fillColor: background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  // Change Password Dialog
  void showChangePasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              passwordField(currentController, 'Current Password'),
              const SizedBox(height: 14),
              passwordField(newController, 'New Password'),
              const SizedBox(height: 14),
              passwordField(confirmController, 'Confirm New Password'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (currentController.text.isEmpty ||
                  newController.text.isEmpty ||
                  confirmController.text.isEmpty) {
                Get.snackbar('Required', 'Please fill all password fields.');
                return;
              }

              if (newController.text != confirmController.text) {
                Get.snackbar('Password Error', 'New passwords do not match.');
                return;
              }

              Get.back();

              Get.snackbar(
                'Demo Mode',
                'Password change will work after backend integration.',
              );

              currentController.dispose();
              newController.dispose();
              confirmController.dispose();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Password'),
          ),
        ],
      ),
    );
  }

  Widget passwordField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  // Save Settings
  void saveSettings() {
    Get.snackbar(
      'Settings Saved',
      'Your settings have been updated in this demo.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      colorText: darkBlue,
      margin: const EdgeInsets.all(15),
    );
  }
}
