import 'package:flutter/material.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';

class PremiumSettingsScreen extends StatefulWidget {
  const PremiumSettingsScreen({super.key});

  @override
  State<PremiumSettingsScreen> createState() => _PremiumSettingsScreenState();
}

class _PremiumSettingsScreenState extends State<PremiumSettingsScreen> {
  bool _darkMode = false;
  bool _notifications = true;
  bool _locationServices = true;
  bool _biometricAuth = false;
  String _language = 'English';
  String _currency = 'USD';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: Text(
              'Save',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance Settings
            _buildSection(
              title: 'Appearance',
              children: [
                _buildSwitchSetting(
                  title: 'Dark Mode',
                  subtitle: 'Switch to dark theme',
                  value: _darkMode,
                  onChanged: (value) => setState(() => _darkMode = value),
                ),
                _buildDropdownSetting(
                  title: 'Language',
                  subtitle: 'Select your preferred language',
                  value: _language,
                  options: ['English', 'Spanish', 'French', 'German'],
                  onChanged: (value) => setState(() => _language = value!),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // Privacy & Security
            _buildSection(
              title: 'Privacy & Security',
              children: [
                _buildSwitchSetting(
                  title: 'Biometric Authentication',
                  subtitle: 'Use fingerprint or face ID',
                  value: _biometricAuth,
                  onChanged: (value) => setState(() => _biometricAuth = value),
                ),
                _buildSwitchSetting(
                  title: 'Location Services',
                  subtitle: 'Allow location access for nearby vendors',
                  value: _locationServices,
                  onChanged: (value) => setState(() => _locationServices = value),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // App Preferences
            _buildSection(
              title: 'App Preferences',
              children: [
                _buildSwitchSetting(
                  title: 'Push Notifications',
                  subtitle: 'Receive notifications about orders and offers',
                  value: _notifications,
                  onChanged: (value) => setState(() => _notifications = value),
                ),
                _buildDropdownSetting(
                  title: 'Currency',
                  subtitle: 'Select your preferred currency',
                  value: _currency,
                  options: ['USD', 'EUR', 'GBP', 'INR'],
                  onChanged: (value) => setState(() => _currency = value!),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // Data Management
            _buildSection(
              title: 'Data Management',
              children: [
                _buildActionSetting(
                  title: 'Clear Cache',
                  subtitle: 'Free up storage space',
                  icon: Icons.cleaning_services,
                  onTap: _clearCache,
                ),
                _buildActionSetting(
                  title: 'Export Data',
                  subtitle: 'Download your account data',
                  icon: Icons.download,
                  onTap: _exportData,
                ),
                _buildActionSetting(
                  title: 'Delete Account',
                  subtitle: 'Permanently delete your account',
                  icon: Icons.delete_forever,
                  onTap: _deleteAccount,
                  isDestructive: true,
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // About
            _buildSection(
              title: 'About',
              children: [
                _buildInfoSetting(
                  title: 'App Version',
                  value: '1.0.0',
                ),
                _buildInfoSetting(
                  title: 'Build Number',
                  value: '2024.01.15',
                ),
                _buildActionSetting(
                  title: 'Terms of Service',
                  subtitle: 'Read our terms and conditions',
                  icon: Icons.description,
                  onTap: _showTerms,
                ),
                _buildActionSetting(
                  title: 'Privacy Policy',
                  subtitle: 'Learn how we protect your data',
                  icon: Icons.privacy_tip,
                  onTap: _showPrivacyPolicy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        ...children,
      ],
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: PremiumTheme.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownSetting({
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: PremiumTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: PremiumTheme.bodySmall.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            DropdownButtonFormField<String>(
              value: value,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: PremiumTheme.spacingM,
                  vertical: PremiumTheme.spacingS,
                ),
              ),
              items: options.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSetting({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isDestructive 
                    ? PremiumTheme.errorRed.withOpacity(0.1)
                    : PremiumTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                icon,
                color: isDestructive 
                    ? PremiumTheme.errorRed
                    : PremiumTheme.primaryBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive 
                          ? PremiumTheme.errorRed
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: PremiumTheme.mediumGrey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSetting({
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: PremiumTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully!'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear all cached data. Continue?'),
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
                  content: Text('Cache cleared successfully!'),
                  backgroundColor: PremiumTheme.successGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: PremiumTheme.primaryBlue,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data export feature coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }

  void _deleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('This action cannot be undone. Are you sure you want to delete your account?'),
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
                  content: Text('Account deletion feature coming soon!'),
                  backgroundColor: PremiumTheme.warningOrange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: PremiumTheme.errorRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showTerms() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terms of Service feature coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }

  void _showPrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Privacy Policy feature coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }
}
