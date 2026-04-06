import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _darkModeEnabled = false;
  bool _autoUpdatePrices = true;
  bool _weeklyReports = true;
  bool _marketAlerts = true;
  bool _weatherAlerts = true;
  String _selectedLanguage = 'English';
  String _selectedCurrency = 'INR (₹)';
  String _selectedRegion = 'Andhra Pradesh';

  final List<String> _languages = [
    'English',
    'Hindi',
    'Telugu',
    'Tamil',
    'Kannada',
  ];
  final List<String> _currencies = ['INR (₹)', 'USD (\$)', 'EUR (€)'];
  final List<String> _regions = [
    'Andhra Pradesh',
    'Telangana',
    'Karnataka',
    'Tamil Nadu',
    'Kerala',
    'Maharashtra',
    'Gujarat',
    'Rajasthan',
    'Punjab',
    'Haryana',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.shade800,
                      Colors.green.shade600,
                      Colors.green.shade400,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 20,
                      top: 100,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.settings,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSection('Account Settings', [
                  _buildSwitchTile(
                    'Notifications',
                    'Receive push notifications',
                    Icons.notifications_outlined,
                    _notificationsEnabled,
                    (value) => setState(() => _notificationsEnabled = value),
                  ),
                  _buildSwitchTile(
                    'Location Services',
                    'Allow location access for weather updates',
                    Icons.location_on_outlined,
                    _locationEnabled,
                    (value) => setState(() => _locationEnabled = value),
                  ),
                  _buildSwitchTile(
                    'Dark Mode',
                    'Enable dark theme',
                    Icons.dark_mode_outlined,
                    _darkModeEnabled,
                    (value) => setState(() => _darkModeEnabled = value),
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSection('Market Settings', [
                  _buildSwitchTile(
                    'Auto Update Prices',
                    'Automatically refresh market prices',
                    Icons.refresh_outlined,
                    _autoUpdatePrices,
                    (value) => setState(() => _autoUpdatePrices = value),
                  ),
                  _buildSwitchTile(
                    'Market Alerts',
                    'Get notified about price changes',
                    Icons.trending_up_outlined,
                    _marketAlerts,
                    (value) => setState(() => _marketAlerts = value),
                  ),
                  _buildDropdownTile(
                    'Currency',
                    'Select your preferred currency',
                    Icons.currency_rupee_outlined,
                    _selectedCurrency,
                    _currencies,
                    (value) => setState(() => _selectedCurrency = value!),
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSection('Regional Settings', [
                  _buildDropdownTile(
                    'Language',
                    'Choose your preferred language',
                    Icons.language_outlined,
                    _selectedLanguage,
                    _languages,
                    (value) => setState(() => _selectedLanguage = value!),
                  ),
                  _buildDropdownTile(
                    'Region',
                    'Select your farming region',
                    Icons.location_city_outlined,
                    _selectedRegion,
                    _regions,
                    (value) => setState(() => _selectedRegion = value!),
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSection('Notifications', [
                  _buildSwitchTile(
                    'Weekly Reports',
                    'Get weekly farming reports',
                    Icons.report_outlined,
                    _weeklyReports,
                    (value) => setState(() => _weeklyReports = value),
                  ),
                  _buildSwitchTile(
                    'Weather Alerts',
                    'Receive severe weather warnings',
                    Icons.cloud_outlined,
                    _weatherAlerts,
                    (value) => setState(() => _weatherAlerts = value),
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSection('App Information', [
                  _buildInfoTile('Version', '1.0.0', Icons.info_outline, null),
                  _buildInfoTile(
                    'Privacy Policy',
                    'View our privacy policy',
                    Icons.privacy_tip_outlined,
                    () => _showPrivacyPolicy(),
                  ),
                  _buildInfoTile(
                    'Terms of Service',
                    'View terms and conditions',
                    Icons.description_outlined,
                    () => _showTermsOfService(),
                  ),
                  _buildInfoTile(
                    'Help & Support',
                    'Get help and contact support',
                    Icons.help_outline,
                    () => _showHelpSupport(),
                  ),
                ]),
                const SizedBox(height: 24),
                _buildDangerSection(),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.green.shade600,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.green.shade600, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.green,
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.green.shade600, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        items: options.map((String option) {
          return DropdownMenuItem<String>(value: option, child: Text(option));
        }).toList(),
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.green.shade600, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: onTap != null
          ? const Icon(Icons.arrow_forward_ios, size: 16)
          : null,
      onTap: onTap,
    );
  }

  Widget _buildDangerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Danger Zone',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.red.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Clear All Data',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade800,
                  ),
                ),
                subtitle: const Text(
                  'Remove all app data and reset to defaults',
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.red.shade600,
                ),
                onTap: () => _showClearDataDialog(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.logout,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Sign Out',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade800,
                  ),
                ),
                subtitle: const Text('Sign out from your account'),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.red.shade600,
                ),
                onTap: () => _showSignOutDialog(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'FarmTech Privacy Policy\n\n'
            'We respect your privacy and are committed to protecting your personal data. '
            'This privacy policy explains how we collect, use, and protect your information.\n\n'
            '1. Information We Collect\n'
            '• Personal information (name, email, phone)\n'
            '• Location data for weather services\n'
            '• Usage data to improve our services\n\n'
            '2. How We Use Your Information\n'
            '• Provide personalized farming recommendations\n'
            '• Send relevant market updates\n'
            '• Improve our services\n\n'
            '3. Data Protection\n'
            '• We use industry-standard encryption\n'
            '• Your data is never sold to third parties\n'
            '• You can request data deletion at any time\n\n'
            'For more details, visit our website or contact support.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'FarmTech Terms of Service\n\n'
            'By using FarmTech, you agree to these terms:\n\n'
            '1. Acceptance of Terms\n'
            'By accessing and using this application, you accept and agree to be bound by the terms and provision of this agreement.\n\n'
            '2. Use License\n'
            'Permission is granted to temporarily download one copy of FarmTech for personal, non-commercial transitory viewing only.\n\n'
            '3. Disclaimer\n'
            'The materials on FarmTech are provided on an \'as is\' basis. FarmTech makes no warranties, expressed or implied.\n\n'
            '4. Limitations\n'
            'In no event shall FarmTech or its suppliers be liable for any damages arising out of the use or inability to use the materials on FarmTech.\n\n'
            '5. Accuracy of Materials\n'
            'The materials appearing on FarmTech could include technical, typographical, or photographic errors.\n\n'
            'These terms may be updated from time to time. Please check regularly for updates.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need help? We\'re here to assist you!\n\n'
              'Contact Information:\n'
              '📧 Email: support@farmtech.com\n'
              '📞 Phone: +91 12345 67890\n'
              '💬 Chat: Available 24/7 in-app\n\n'
              'Common Issues:\n'
              '• Login problems\n'
              '• Data synchronization\n'
              '• Feature requests\n'
              '• Technical support\n\n'
              'We typically respond within 24 hours.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Opening email client...'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Contact Support'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to clear all app data? This action cannot be undone and will:\n\n'
          '• Remove all your saved preferences\n'
          '• Clear your farming history\n'
          '• Reset the app to default settings\n\n'
          'You will need to set up the app again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('App data cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
