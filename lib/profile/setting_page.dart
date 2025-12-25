import 'package:flutter/material.dart';
import 'package:w3dating_app/main.dart';
import 'package:w3dating_app/services/api_service.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({Key? key}) : super(key: key);

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final ApiService _apiService = ApiService();
  
  double maxDistance = 50;
  RangeValues ageRange = const RangeValues(18, 50);
  
  String? _userEmail;
  String? _userCity;
  String? _showMeGender;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final response = await _apiService.getMe();
      print('API Response: $response');
      if (response['success'] == true) {
        final data = response['data'];
        final profile = data['profile'] ?? {};
        final filter = data['filter'] ?? {};
        
        setState(() {
          _userEmail = data['email'] ?? 'user@example.com';
          _userCity = profile['city'] ?? 'Unknown';
          _showMeGender = profile['interested_in']?.isNotEmpty == true 
              ? profile['interested_in'][0] 
              : 'Everyone';
          maxDistance = (filter['distance_max'] ?? 50).toDouble();
          ageRange = RangeValues(
            (filter['age_min'] ?? 18).toDouble(),
            (filter['age_max'] ?? 50).toDouble(),
          );
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }



  Future<void> _saveFilter() async {
    try {
      await _apiService.put('/filter', body: {
        'distance_max': maxDistance.toInt(),
        'age_min': ageRange.start.toInt(),
        'age_max': ageRange.end.toInt(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving settings: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Settings',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            
            _isLoading
                ? const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Account Setting
                    const Text(
                      'Account Setting',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSettingItem(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      value: _userEmail ?? 'Loading...',
                    ),
                    
                    const SizedBox(height: 24),
                    // Discovery Setting
                    const Text(
                      'Discovery Setting',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSettingItem(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                      value: _userCity ?? 'Unknown',
                    ),
                    
                    const SizedBox(height: 24),
                    // Other
                    const Text(
                      'Other',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Maximum Distance
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                             Text(
                               'Maximum Distance',
                               style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                             ),
                              Text(
                              '${maxDistance.toInt()} km',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFFFF3F80),
                              inactiveTrackColor: Colors.white24,
                              thumbColor: const Color(0xFFFF3F80),
                              overlayColor: const Color(0x33FF3F80),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: maxDistance,
                              min: 1,
                              max: 100,
                              onChanged: (value) {
                                setState(() {
                                  maxDistance = value;
                                });
                                _saveFilter();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Show Me
                    _buildSettingItem(
                      title: 'Show Me',
                      value: _showMeGender ?? 'Everyone',
                      showArrow: true,
                    ),
                    
                    // Age Range
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                                Text(
                                  'Age Range',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                                ),
                              Text(
                                '${ageRange.start.toInt()} - ${ageRange.end.toInt()}',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFFFF3F80),
                              inactiveTrackColor: Colors.white24,
                              thumbColor: const Color(0xFFFF3F80),
                              overlayColor: const Color(0x33FF3F80),
                              trackHeight: 4,
                              rangeThumbShape: const RoundRangeSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                            ),
                            child: RangeSlider(
                              values: ageRange,
                              min: 18,
                              max: 70,
                              onChanged: (values) {
                                setState(() {
                                  ageRange = values;
                                });
                                _saveFilter();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Theme mode toggle
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.brightness_6, color: Colors.amber),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dark Mode',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Switch between light and dark theme',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatefulBuilder(
                            builder: (context, setSB) {
                              bool value = Theme.of(context).brightness == Brightness.dark;
                              return Switch(
                                value: value,
                                onChanged: (v) {
                                  try {
                                    final app = W3DatingApp.of(context);
                                    app.setThemeMode(v ? ThemeMode.dark : ThemeMode.light);
                                    setSB(() {});
                                    setState(() {});
                                  } catch (_) {}
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    IconData? icon,
    required String title,
    required String value,
    bool showArrow = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: scheme.onSurface.withOpacity(0.6)),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: scheme.onSurface.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (showArrow)
            Icon(
              Icons.arrow_forward_ios,
              color: scheme.onSurface.withOpacity(0.6),
              size: 16,
            ),
        ],
      ),
    );
  }
}
