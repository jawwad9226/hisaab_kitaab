import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hisaab_kitaab/services/photo_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SharedPreferences _prefs;
  bool _isLoading = true;

  // Settings values
  String _businessName = '';
  String _businessPhone = '';
  String _businessAddress = '';
  String _businessLogo = '';
  String _profileImage = '';
  String _theme = 'system';
  String _language = 'en';
  bool _autoSync = true;
  bool _wifiOnlySync = false;
  String _syncFrequency = 'manual';
  bool _appLock = false;
  bool _hideBalances = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _businessName = _prefs.getString('businessName') ?? '';
      _businessPhone = _prefs.getString('businessPhone') ?? '';
      _businessAddress = _prefs.getString('businessAddress') ?? '';
      _businessLogo = _prefs.getString('businessLogo') ?? '';
      _profileImage = _prefs.getString('profileImage') ?? '';
      _theme = _prefs.getString('theme') ?? 'system';
      _language = _prefs.getString('language') ?? 'en';
      _autoSync = _prefs.getBool('autoSync') ?? true;
      _wifiOnlySync = _prefs.getBool('wifiOnlySync') ?? false;
      _syncFrequency = _prefs.getString('syncFrequency') ?? 'manual';
      _appLock = _prefs.getBool('appLock') ?? false;
      _hideBalances = _prefs.getBool('hideBalances') ?? false;
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is bool) {
      await _prefs.setBool(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Section
            _buildSection(
              context,
              'Business Profile',
              [
                _buildImageTile(
                  'Business Logo',
                  _businessLogo,
                  (path) {
                    setState(() => _businessLogo = path);
                    _saveSetting('businessLogo', path);
                  },
                ),
                _buildImageTile(
                  'Profile Image',
                  _profileImage,
                  (path) {
                    setState(() => _profileImage = path);
                    _saveSetting('profileImage', path);
                  },
                ),
                _buildTextFieldTile(
                  'Business Name',
                  _businessName,
                  (value) {
                    setState(() => _businessName = value);
                    _saveSetting('businessName', value);
                  },
                ),
                _buildTextFieldTile(
                  'Phone Number',
                  _businessPhone,
                  (value) {
                    setState(() => _businessPhone = value);
                    _saveSetting('businessPhone', value);
                  },
                ),
                _buildTextFieldTile(
                  'Address',
                  _businessAddress,
                  (value) {
                    setState(() => _businessAddress = value);
                    _saveSetting('businessAddress', value);
                  },
                ),
              ],
            ),

            // App Settings Section
            _buildSection(
              context,
              'App Settings',
              [
                _buildDropdownTile(
                  'Theme',
                  _theme,
                  ['light', 'dark', 'system'],
                  (value) {
                    setState(() => _theme = value);
                    _saveSetting('theme', value);
                    // TODO: Apply theme change
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Theme set to: $value (restart app to apply)')),
                    );
                  },
                ),
                _buildDropdownTile(
                  'Language',
                  _language,
                  ['en', 'hi'],
                  (value) {
                    setState(() => _language = value);
                    _saveSetting('language', value);
                    // TODO: Apply language change
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Language set to: ${value == 'en' ? 'English' : 'Hindi'} (restart app to apply)')),
                    );
                  },
                ),
              ],
            ),

            // Sync Settings Section
            _buildSection(
              context,
              'Sync Settings',
              [
                _buildSwitchTile(
                  'Auto Sync',
                  _autoSync,
                  (value) {
                    setState(() => _autoSync = value);
                    _saveSetting('autoSync', value);
                  },
                ),
                _buildSwitchTile(
                  'WiFi Only',
                  _wifiOnlySync,
                  (value) {
                    setState(() => _wifiOnlySync = value);
                    _saveSetting('wifiOnlySync', value);
                  },
                ),
                _buildSyncFrequencyTile(),
              ],
            ),

            // Security Settings Section
            _buildSection(
              context,
              'Security',
              [
                _buildSwitchTile(
                  'App Lock',
                  _appLock,
                  (value) {
                    setState(() => _appLock = value);
                    _saveSetting('appLock', value);
                  },
                ),
                _buildSwitchTile(
                  'Hide Balances',
                  _hideBalances,
                  (value) {
                    setState(() => _hideBalances = value);
                    _saveSetting('hideBalances', value);
                  },
                ),
              ],
            ),

            // Data Management Section
            _buildSection(
              context,
              'Data Management',
              [
                ListTile(
                  title: const Text('Backup Data'),
                  subtitle: const Text('Export all data'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // TODO: Implement backup
                  },
                ),
                ListTile(
                  title: const Text('Restore Data'),
                  subtitle: const Text('Import from backup'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // TODO: Implement restore
                  },
                ),
                ListTile(
                  title: const Text('Clear Cache'),
                  subtitle: const Text('Free up space'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    _showClearCacheDialog();
                  },
                ),
              ],
            ),

            // About Section
            _buildSection(
              context,
              'About',
              [
                ListTile(
                  title: const Text('App Version'),
                  subtitle: const Text('1.0.0'),
                ),
                ListTile(
                  title: const Text('Developer'),
                  subtitle: const Text('Built with Flutter'),
                ),
                ListTile(
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // TODO: Open privacy policy
                  },
                ),
                ListTile(
                  title: const Text('Terms of Service'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // TODO: Open terms
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  Widget _buildTextFieldTile(
    String label,
    String value,
    Function(String) onChanged,
  ) {
    return ListTile(
      title: Text(label),
      subtitle: TextField(
        controller: TextEditingController(text: value),
        onChanged: onChanged,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ),
    );
  }

  Widget _buildDropdownTile(
    String label,
    String value,
    List<String> options,
    Function(String) onChanged,
  ) {
    return ListTile(
      title: Text(label),
      trailing: DropdownButton<String>(
        value: value,
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      ),
    );
  }

  Widget _buildSwitchTile(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      title: Text(label),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSyncFrequencyTile() {
    final options = {
      'manual': 'Sync only when manually triggered',
      'hourly': 'Sync every hour automatically',
      'realtime': 'Sync immediately when changes are made',
    };

    return ExpansionTile(
      title: const Text('Sync Frequency'),
      subtitle: Text(options[_syncFrequency] ?? ''),
      children: options.entries.map((entry) {
        return RadioListTile<String>(
          title: Text(entry.key),
          subtitle: Text(entry.value),
          value: entry.key,
          groupValue: _syncFrequency,
          onChanged: (value) {
            if (value != null) {
              setState(() => _syncFrequency = value);
              _saveSetting('syncFrequency', value);
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildImageTile(
    String label,
    String imagePath,
    Function(String) onChanged,
  ) {
    return ListTile(
      title: Text(label),
      subtitle: imagePath.isNotEmpty
          ? const Text('Image selected')
          : const Text('No image selected'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imagePath.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.image),
              onPressed: () {
                // TODO: Show image preview
              },
            ),
          IconButton(
            icon: const Icon(Icons.photo_camera),
            onPressed: () async {
              // TODO: Implement image picker
              // For now, just show a placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Image picker coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will delete cached data but keep your transactions intact.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Clear cache
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
