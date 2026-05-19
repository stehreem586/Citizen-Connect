import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/firebase_auth_provider.dart';
import '../../features/auth/providers/auth_state.dart';

import 'package:url_launcher/url_launcher.dart';
import '../../core/localization/app_localizations.dart';
import 'loading_dialog.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final profile = ref.watch(userProfileProvider);

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(profile?['full_name'] ?? role?.toUpperCase() ?? 'User'),
            accountEmail: Text(role?.toUpperCase() ?? 'Citizen Connect'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: (profile?['avatar_url'] != null &&
                      profile!['avatar_url'].toString().isNotEmpty)
                  ? NetworkImage(profile['avatar_url'])
                  : null,
              child: (profile?['avatar_url'] == null ||
                      profile!['avatar_url'].toString().isEmpty)
                  ? _buildAvatarIcon(context, role)
                  : null,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            onDetailsPressed: () {
              context.pop(); // Close drawer
              context.push('/profile');
            },
          ),
          if (role != null) ...[
            _buildNavItem(context, AppLocalizations.of(context)!.translate('dashboard'), _getHomeRoute(role), Icons.home),
            if (role == 'admin') ...[
              _buildNavItem(context, 'Manage Departments', '/departments-list', Icons.business), // Keep admin English for now or add keys
              _buildNavItem(context, 'Manage Citizens', '/citizens-list', Icons.people),
              _buildNavItem(context, 'Manage Complaints', '/all-complaints', Icons.list_alt),
              _buildNavItem(context, 'Analytics', '/analytics', Icons.analytics),
              _buildNavItem(context, 'PDF Reports', '/reports', Icons.picture_as_pdf),
            ],
            if (role == 'department') ...[
              _buildNavItem(context, 'Manage Categories', '/manage-categories', Icons.category),
              _buildNavItem(context, 'Manage Complaints', '/department-complaints', Icons.list_alt),
              _buildNavItem(context, 'Warnings', '/department-warnings', Icons.warning_amber_rounded),
              _buildNavItem(context, 'PDF Reports', '/reports', Icons.picture_as_pdf),
            ],
            if (role == 'citizen') ...[
              // citizen_connect key is roughly home/dashboard
              _buildNavItem(context, 'New Complaint', '/new-complaint', Icons.add_circle_outline),
              _buildNavItem(context, AppLocalizations.of(context)!.translate('my_complaints'), '/citizen-home?filter=All', Icons.history),
              _buildNavItem(context, AppLocalizations.of(context)!.translate('how_to_file'), '/how-to-file', Icons.help_outline),
              ListTile(
                leading: const Icon(Icons.video_library, color: Colors.redAccent),
                title: Text(AppLocalizations.of(context)!.translate('video_tutorials')),
                onTap: () {
                  context.pop();
                  _launchURL('https://www.youtube.com/results?search_query=pakistan+citizen+portal+tutorial');
                },
              ),
            ],
          ] else ...[
            const LinearProgressIndicator(),
          ],
          const Spacer(),
          const Divider(),
          // Profile Settings Option
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(AppLocalizations.of(context)!.translate('profile_settings')),
            onTap: () {
              context.pop(); 
              context.push('/profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(AppLocalizations.of(context)!.translate('logout'), style: const TextStyle(color: Colors.red)),
            onTap: () async {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const LoadingDialog(
                  title: 'Logging out...',
                  message: 'Please wait while we sign you out.',
                ),
              );

              // Simulate network delay for effect
              await Future.delayed(const Duration(seconds: 2));

              if (context.mounted) {
                Navigator.of(context).pop();
                await ref.read(authServiceProvider).signOut();
                ref.read(firebaseAuthProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/');
                }
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _getHomeRoute(String? role) {
    switch (role) {
      case 'admin': return '/admin-home';
      case 'department': return '/dept-home';
      case 'citizen': return '/citizen-home';
      default: return '/login';
    }
  }

  Widget _buildNavItem(BuildContext context, String title, String route, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        context.pop(); // Close drawer
        context.push(route);
      },
    );
  }
  
  Widget _buildAvatarIcon(BuildContext context, String? role) {
    IconData icon;
    switch (role) {
      case 'admin':
        icon = Icons.admin_panel_settings;
        break;
      case 'department':
        icon = Icons.apartment;
        break;
      case 'citizen':
      default:
        icon = Icons.person;
    }
    return Icon(icon, size: 40, color: Theme.of(context).primaryColor);
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}
