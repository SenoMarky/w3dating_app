import 'package:flutter/material.dart';
import 'package:w3dating_app/main.dart';
import 'package:w3dating_app/services/api_service.dart';

class SideBar extends StatefulWidget {
  const SideBar({Key? key}) : super(key: key);

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final apiService = ApiService();
      final response = await apiService.getMe();
      if (response['success'] == true && mounted) {
        setState(() {
          _userData = response['data'];
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final userName = _userData?['profile']?['first_name'] ?? 'User';
    final userEmail = _userData?['email'] ?? 'user@example.com';
    
    // Get profile photo safely
    String? profilePhoto;
    try {
      final photos = _userData?['photos'];
      if (photos is List && photos.isNotEmpty) {
        profilePhoto = photos[0]['photo_url'];
      }
    } catch (e) {
      profilePhoto = null;
    }

    return Drawer(
      backgroundColor: scheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Profile header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: () => Navigator.pop(context), // Just close drawer
                child: Row(
                  children: [
                    // Profile image
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.primary, width: 2),
                      ),
                      child: ClipOval(
                        child: profilePhoto != null
                          ? Image.network(
                              profilePhoto.startsWith('http')
                                ? profilePhoto
                                : 'http://10.0.2.2:8000$profilePhoto',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: scheme.primary.withOpacity(0.1),
                                  child: Icon(
                                    Icons.person,
                                    color: scheme.primary,
                                  ),
                                );
                              },
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: scheme.primary.withOpacity(0.1),
                                  child: const CircularProgressIndicator.adaptive(),
                                );
                              },
                            )
                          : Container(
                              color: scheme.primary.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                color: scheme.primary,
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name and email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userEmail,
                            style: TextStyle(
                              color: scheme.primary,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // Menu button
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.menu, color: scheme.onSurface),
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: scheme.onSurface.withOpacity(0.08)),
            // Menu items
            _MenuItem(
              icon: Icons.home_outlined,
              label: 'Home',
              onTap: () => Navigator.pushNamed(context, '/home'),
            ),
            _MenuItem(
              icon: Icons.favorite_border,
              label: 'W3Dating Package',
              onTap: () => Navigator.pushNamed(context, '/subscription'),
            ),
            _MenuItem(
              icon: Icons.list_alt,
              label: 'Package List',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.waving_hand_outlined,
              label: 'Welcome',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.grid_view,
              label: 'Components',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => Navigator.pushNamed(context, '/setting'),
            ),
            _MenuItem(
              icon: Icons.person_outline,
              label: 'Profile',
              onTap: () => Navigator.pop(context), // Just close drawer
            ),
            _MenuItem(
              icon: Icons.logout,
              label: 'Logout',
              onTap: () async {
                // Call logout API
                try {
                  final apiService = ApiService();
                  await apiService.logout();
                } catch (e) {
                  print('Logout error: $e');
                }
                // Clear token and navigate to onboarding
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/onboarding', (route) => false);
                }
              },
            ),
            const Spacer(),
            // Dark mode toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Icon(Icons.dark_mode, color: scheme.onSurface.withOpacity(0.6)),
                  const SizedBox(width: 12),
                  Text(
                    'Dark Mode',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: Theme.of(context).brightness == Brightness.dark,
                    onChanged: (v) {
                      try {
                        final app = W3DatingApp.of(context);
                        app.setThemeMode(v ? ThemeMode.dark : ThemeMode.light);
                      } catch (_) {}
                    },
                    activeColor: scheme.primary,
                  ),
                ],
              ),
            ),
            // App version
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    'W3Dating - Dating App',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'App Version 1.1',
                    style: TextStyle(
                      color: scheme.onSurface.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: scheme.onSurface),
      title: Text(
        label,
        style: TextStyle(
          color: scheme.onSurface,
          fontSize: 16,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurface.withOpacity(0.6)),
      onTap: onTap,
    );
  }
}