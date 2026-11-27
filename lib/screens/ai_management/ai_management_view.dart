import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AIManagementView extends StatefulWidget {
  const AIManagementView({super.key});

  @override
  State<AIManagementView> createState() => _AIManagementViewState();
}

class _AIManagementViewState extends State<AIManagementView> {
  static const Color primary = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF17315F);
  static const Color background = Color(0xFFF6F8FC);

  bool assistantEnabled = true;
  bool chatbotEnabled = true;
  bool complaintAnalysis = true;
  bool lostFoundAI = true;
  bool smartSearch = false;

  String selectedModel = 'GPT-4o';

  final instructionsController = TextEditingController(
    text:
        'You are CampusConnect AI Assistant. Help students with university-related questions, complaints, announcements and general guidance. Always provide clear and helpful answers.',
  );

  final List<Map<String, String>> activities = [
    {
      'user': 'Student #1024',
      'query': 'How can I submit a complaint?',
      'time': '2 minutes ago',
      'status': 'Completed',
    },
    {
      'user': 'Student #1089',
      'query': 'Show my attendance details',
      'time': '15 minutes ago',
      'status': 'Completed',
    },
    {
      'user': 'Student #1102',
      'query': 'Where can I report a lost item?',
      'time': '32 minutes ago',
      'status': 'Completed',
    },
    {
      'user': 'Student #1150',
      'query': 'Explain admission requirements',
      'time': '1 hour ago',
      'status': 'Pending',
    },
  ];

  @override
  void dispose() {
    instructionsController.dispose();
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
                          'AI Management',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: darkBlue,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Manage AI assistant and intelligent features',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: assistantEnabled
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: assistantEnabled ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          assistantEnabled ? 'AI Active' : 'AI Inactive',
                          style: TextStyle(
                            color: assistantEnabled ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Statistics
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final cardWidth = width >= 1100
                      ? (width - 48) / 4
                      : width >= 650
                      ? (width - 16) / 2
                      : width;

                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: statCard(
                          'Total AI Queries',
                          '12,850',
                          Icons.question_answer_outlined,
                          Colors.blue,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: statCard(
                          'Successful Responses',
                          '12,420',
                          Icons.check_circle_outline,
                          Colors.green,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: statCard(
                          'Avg. Response Time',
                          '1.8 sec',
                          Icons.speed,
                          Colors.orange,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: statCard(
                          'Active Features',
                          '4 / 5',
                          Icons.auto_awesome,
                          Colors.purple,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              // Main Content
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              assistantCard(),
                              const SizedBox(height: 20),
                              instructionsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(flex: 4, child: featureCard()),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      assistantCard(),
                      const SizedBox(height: 20),
                      featureCard(),
                      const SizedBox(height: 20),
                      instructionsCard(),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              activityCard(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Statistics Card
  Widget statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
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

  // AI Assistant Settings
  Widget assistantCard() {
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
          const Row(
            children: [
              Icon(Icons.smart_toy_outlined, color: primary, size: 25),
              SizedBox(width: 10),
              Text(
                'AI Assistant Configuration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CampusConnect AI Assistant',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkBlue,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Control your AI assistant availability',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: assistantEnabled,
                  activeColor: primary,
                  onChanged: (value) {
                    setState(() {
                      assistantEnabled = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'AI Model',
            style: TextStyle(fontWeight: FontWeight.w600, color: darkBlue),
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: selectedModel,
            decoration: InputDecoration(
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'GPT-4o', child: Text('GPT-4o')),
              DropdownMenuItem(value: 'GPT-4.1', child: Text('GPT-4.1')),
              DropdownMenuItem(
                value: 'GPT-4o mini',
                child: Text('GPT-4o mini'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedModel = value;
                });
              }
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveSettings,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save AI Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // AI Features
  Widget featureCard() {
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
          const Row(
            children: [
              Icon(Icons.extension, color: primary, size: 25),
              SizedBox(width: 10),
              Text(
                'AI Features',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          featureTile(
            'AI Chatbot',
            'Student question assistant',
            Icons.chat_outlined,
            chatbotEnabled,
            (value) => setState(() => chatbotEnabled = value),
          ),

          const Divider(height: 25),

          featureTile(
            'Complaint Analysis',
            'Analyze student complaints',
            Icons.analytics_outlined,
            complaintAnalysis,
            (value) => setState(() => complaintAnalysis = value),
          ),

          const Divider(height: 25),

          featureTile(
            'Lost & Found AI',
            'Smart lost item assistance',
            Icons.search,
            lostFoundAI,
            (value) => setState(() => lostFoundAI = value),
          ),

          const Divider(height: 25),

          featureTile(
            'Smart Search',
            'Intelligent university search',
            Icons.manage_search,
            smartSearch,
            (value) => setState(() => smartSearch = value),
          ),
        ],
      ),
    );
  }

  Widget featureTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primary, size: 22),
        ),
        const SizedBox(width: 12),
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
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
        Switch(value: value, activeColor: primary, onChanged: onChanged),
      ],
    );
  }

  // System Instructions
  Widget instructionsCard() {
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
          const Row(
            children: [
              Icon(Icons.description_outlined, color: primary, size: 25),
              SizedBox(width: 10),
              Text(
                'AI System Instructions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Text(
            'Define how your AI assistant should respond to students.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: instructionsController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Enter AI instructions...',
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 15),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: saveSettings,
              icon: const Icon(Icons.save),
              label: const Text('Save Instructions'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Recent AI Activity
  Widget activityCard() {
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
          const Row(
            children: [
              Icon(Icons.history, color: primary, size: 25),
              SizedBox(width: 10),
              Text(
                'Recent AI Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(background),
              columns: const [
                DataColumn(label: Text('User')),
                DataColumn(label: Text('Query')),
                DataColumn(label: Text('Time')),
                DataColumn(label: Text('Status')),
              ],
              rows: activities.map((activity) {
                return DataRow(
                  cells: [
                    DataCell(Text(activity['user']!)),
                    DataCell(Text(activity['query']!)),
                    DataCell(Text(activity['time']!)),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: activity['status'] == 'Completed'
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          activity['status']!,
                          style: TextStyle(
                            color: activity['status'] == 'Completed'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void saveSettings() {
    Get.snackbar(
      'Settings Saved',
      'AI management settings updated successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      colorText: darkBlue,
      margin: const EdgeInsets.all(15),
    );
  }
}
