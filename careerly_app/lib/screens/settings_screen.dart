import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'account_settings_screen.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;
  final VoidCallback? onLogout;

  const SettingsScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
    this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _toggleDarkMode() {
    widget.onThemeToggle();
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text('Are you sure you want to delete your account? This will permanently delete your account and all your roadmaps. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      final success = await ApiService.deleteAccount();

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account deleted successfully')),
          );
          await AuthService.logout();
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete account')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      // Call the logout callback to notify parent app
      widget.onLogout?.call();
      
      // Pop back to dashboard
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Theme Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'APPEARANCE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                letterSpacing: 1.5,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Theme.of(context).brightness == Brightness.dark ? Icons.dark_mode : Icons.light_mode,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.amber[300] : Theme.of(context).primaryColor,
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.amber[300] : Theme.of(context).primaryColor,
              title: const Text('Dark Mode'),
              subtitle: Text(
                Theme.of(context).brightness == Brightness.dark ? 'Dark theme enabled' : 'Light theme enabled',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              trailing: Switch(
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (_) => _toggleDarkMode(),
                activeThumbColor: Colors.blue[300],
                activeTrackColor: Colors.blue[300]?.withValues(alpha: 0.5),
                inactiveThumbColor: Colors.grey[600],
                inactiveTrackColor: Colors.grey[400],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Notifications Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'NOTIFICATIONS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                letterSpacing: 1.5,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.notifications_outlined,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              title: const Text('Notifications & Reminders'),
              subtitle: Text(
                'Weekly reminders, milestones, smart alerts',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Account Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                letterSpacing: 1.5,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.person_outline,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              title: const Text('Account Settings'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
                );
              },
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.amber[300] : Colors.amber[700],
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.amber[300] : Colors.amber[700],
              title: const Text('Logout'),
              onTap: () => _logout(),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.red[300] : Colors.red[700],
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.red[300] : Colors.red[700],
              title: const Text('Delete Account'),
              onTap: () => _deleteAccount(),
            ),
          ),
          const SizedBox(height: 24),

          // About Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'ABOUT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                letterSpacing: 1.5,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.info_outline,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              title: const Text('App Version'),
              trailing: Text(
                '1.0.0',
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.description_outlined,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              ),
              iconColor: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor,
              title: const Text('Privacy Policy'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).brightness == Brightness.dark ? Colors.blue[300] : Theme.of(context).primaryColor),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Privacy Policy not yet implemented')),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
