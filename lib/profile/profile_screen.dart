import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:w3dating_app/template/sidebar.dart';
import 'package:w3dating_app/template/super_likes.dart';
import 'package:w3dating_app/profile/setting_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../providers/payment_provider.dart';

class ProfileScreen extends StatefulWidget {
	const ProfileScreen({Key? key}) : super(key: key);

	@override
	State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
	final ApiService _apiService = ApiService();
	final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
	bool _isLoading = true;
	Map<String, dynamic>? _profileData;
	double _completion = 0.0;
	int _currentPage = 0;
	final PageController _pageController = PageController();

	@override
	void initState() {
		super.initState();
		_loadProfile();
		// Refresh subscription status when profile loads
		WidgetsBinding.instance.addPostFrameCallback((_) async {
			if (mounted) {
				final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
				await paymentProvider.refreshSubscriptionStatus();
				print('[Profile] Subscription refreshed - isPremium: ${paymentProvider.isPremium}, days: ${paymentProvider.daysRemaining}');
			}
		});
	}

	@override
	void didChangeDependencies() {
		super.didChangeDependencies();
		// Refresh subscription status every time profile screen comes to foreground
		WidgetsBinding.instance.addPostFrameCallback((_) async {
			if (mounted) {
				final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
				await paymentProvider.refreshSubscriptionStatus();
				print('[Profile] Subscription refreshed on didChangeDependencies');
			}
		});
	}

	Future<void> _loadProfile() async {
		setState(() => _isLoading = true);
		
		try {
			final response = await _apiService.get('/profile/me');
			print('Profile Response: $response'); // Debug
			
			if (response['success'] == true) {
				final data = response['data'];
				print('Profile Data: $data'); // Debug
				print('Photos: ${data['photos']}'); // Debug
				
				setState(() {
					_profileData = data;
					_completion = (data['profile_completion'] ?? 0) / 100.0;
					_isLoading = false;
				});
			}
		} catch (e) {
			print('Error loading profile: $e'); // Debug
			setState(() => _isLoading = false);
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Failed to load profile: $e')),
				);
			}
		}
	}

	String _getPhotoUrl(String? photoUrl) {
		if (photoUrl == null || photoUrl.isEmpty) return '';
		if (photoUrl.startsWith('http')) return photoUrl;
		final baseUrl = ApiConfig.baseUrl.replaceAll('/api', '');
		return '$baseUrl$photoUrl';
	}

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		
		if (_isLoading) {
			return Scaffold(
				backgroundColor: Theme.of(context).scaffoldBackgroundColor,
				body: const Center(child: CircularProgressIndicator()),
			);
		}

		final profile = _profileData?['profile'] ?? {};
		final photos = (_profileData?['photos'] as List?) ?? [];
		final firstName = profile['first_name'] ?? 'User';
		final age = _profileData?['age'] ?? 0;
		final city = profile['city'] ?? 'Unknown';
		final completionPercent = (_completion * 100).toInt();
		
		// Get first photo
		String? avatarUrl;
		if (photos.isNotEmpty) {
			avatarUrl = _getPhotoUrl(photos[0]['photo_url']);
			print('Avatar URL: $avatarUrl'); // Debug
		} else {
			print('No photos found in profile data'); // Debug
		}

		return Scaffold(
			key: _scaffoldKey,
			backgroundColor: Theme.of(context).scaffoldBackgroundColor,
			drawer: const SideBar(),
			appBar: AppBar(
				backgroundColor: Colors.transparent,
				elevation: 0,
				leading: Padding(
					padding: const EdgeInsets.only(left: 24),
					child: IconButton(
						icon: const Icon(Icons.menu, size: 22),
						onPressed: () => _scaffoldKey.currentState?.openDrawer(),
					),
				),
				title: const Text(
					'Profile',
					style: TextStyle(
						fontSize: 24,
						fontWeight: FontWeight.bold,
					),
				),
				actions: [
					Padding(
						padding: const EdgeInsets.only(right: 20),
						child: InkWell(
							borderRadius: BorderRadius.circular(12),
							onTap: () => Navigator.pushNamed(context, '/filter'),
							child: Container(
								width: 44,
								height: 44,
								decoration: BoxDecoration(
									border: Border.all(
										color: Colors.white24,
										width: 1,
									),
									borderRadius: BorderRadius.circular(8),
								),
								child: const Icon(
									Icons.filter_list,
									size: 24,
									color: Colors.white,
								),
							),
						),
					),
				],
			),
			body: Column(
				children: [
					// 🔥 Header area: Settings - Avatar - Edit sejajar horizontal + avatar diperbesar
					Container(
						width: double.infinity,
						padding: EdgeInsets.symmetric(
							vertical: MediaQuery.of(context).size.height < 800 ? 16 : 26, 
							horizontal: MediaQuery.of(context).size.width < 400 ? 16 : 34
						),
						color: Theme.of(context).scaffoldBackgroundColor,
						child: Column(
							children: [
								Row(
									mainAxisAlignment: MainAxisAlignment.spaceBetween,
									crossAxisAlignment: CrossAxisAlignment.center,
									children: [
										// Settings button
										SizedBox(
											width: 56,
											height: 56,
											child: Material(
												color: Colors.transparent,
												child: InkWell(
													onTap: () => Navigator.push(
														context,
														MaterialPageRoute(builder: (context) => const SettingPage()),
													),
													borderRadius: BorderRadius.circular(28),
													child: CircleAvatar(
														radius: 28,
														backgroundColor: Colors.purple.shade800.withOpacity(0.3),
														child: const Icon(Icons.settings, color: Colors.white, size: 24),
													),
												),
											),
										),

										// Avatar dengan efek pink dan progress
                    Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Efek pink transparan memudar ke luar
                        Container(
                          width: MediaQuery.of(context).size.width < 400 ? 150 : 190,
                          height: MediaQuery.of(context).size.width < 400 ? 150 : 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                        ),

                        // Cincin progress di luar avatar
                        SizedBox(
                          width: MediaQuery.of(context).size.width < 400 ? 135 : 170,
                          height: MediaQuery.of(context).size.width < 400 ? 135 : 170,
                          child: CustomPaint(
                            painter: _ProgressRingPainter(progress: _completion),
                          ),
                        ),

                        // Avatar utama
                        CircleAvatar(
                          radius: MediaQuery.of(context).size.width < 400 ? 60 : 75,
                          backgroundColor: Colors.grey.shade800,
                          child: avatarUrl != null && avatarUrl.isNotEmpty
                            ? ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: avatarUrl,
                                  fit: BoxFit.cover,
                                  width: (MediaQuery.of(context).size.width < 400 ? 60 : 75) * 2,
                                  height: (MediaQuery.of(context).size.width < 400 ? 60 : 75) * 2,
                                  placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                                  errorWidget: (context, url, error) {
                                    print('Image Error: $error for URL: $url'); // Debug
                                    return const Icon(Icons.person, size: 50, color: Colors.white54);
                                  },
                                ),
                              )
                            : const Icon(Icons.person, size: 50, color: Colors.white54),
                        ),

                        // Persentase di bawah avatar menempel
                        Positioned(
                          bottom: -12, // agar menempel ke bawah lingkaran
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.pink.shade400,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color.fromARGB(255, 74, 74, 74),
                                width: 4, // border tipis
                              ),
                            ),
                            child: Text(
                              '$completionPercent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
										// Edit button
										SizedBox(
											width: 56,
											height: 56,
											child: Material(
												color: Colors.transparent,
												child: InkWell(
													onTap: () {
														print('Edit Profile Button Tapped');
														Navigator.pushNamed(context, '/edit_profile').then((result) {
															if (result == true) {
																_loadProfile();
															}
														}).catchError((error) {
															print('Navigation Error: $error');
															ScaffoldMessenger.of(context).showSnackBar(
																SnackBar(content: Text('Navigation Error: $error')),
															);
														});
													},
													borderRadius: BorderRadius.circular(28),
													child: CircleAvatar(
														radius: 28,
														backgroundColor: Colors.purple.shade800.withOpacity(0.3),
														child: const Icon(Icons.edit, color: Colors.white, size: 24),
													),
												),
											),
										),
									],
								),
								const SizedBox(height: 14),
							Text('$firstName, $age', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
							const SizedBox(height: 6),
							Row(
								mainAxisSize: MainAxisSize.min,
								children: [
									const Icon(Icons.location_on, size: 16),
									const SizedBox(width: 6),
									Text(city),
									],
								),
							],
						),
					),



					// Cards row
					Padding(
						padding: EdgeInsets.symmetric(
							horizontal: MediaQuery.of(context).size.width < 400 ? 8 : 12, 
							vertical: 14
						),
						child: Consumer<PaymentProvider>(
							builder: (context, paymentProvider, _) {
								print('=== PROFILE BADGE DEBUG ===');
								print('isPremium: ${paymentProvider.isPremium}');
								print('daysRemaining: ${paymentProvider.daysRemaining}');
								print('subscriptionType: ${paymentProvider.subscriptionType}');
								return Row(
									mainAxisAlignment: MainAxisAlignment.spaceBetween,
									children: [
										_FeatureCard(
											title: '0 Super Likes',
											icon: Icons.star_border,
											onTap: () {
												showModalBottomSheet(
													context: context,
													backgroundColor: Colors.transparent,
													isScrollControlled: true,
													builder: (_) => const SuperLikesSheet(),
												);
											},
										),
										// My Boosts with subscription badge
										Stack(
											clipBehavior: Clip.none,
											children: [
												_FeatureCard(title: 'My Boosts', icon: Icons.rocket_launch, onTap: () {}),
												// Subscription badge
												if (paymentProvider.isPremium && paymentProvider.daysRemaining > 0)
													Positioned(
														right: -8,
														top: -8,
														child: _SubscriptionBadge(
															subscriptionType: paymentProvider.subscriptionType ?? 'Plus',
															daysRemaining: paymentProvider.daysRemaining,
														),
													),
											],
										),
										// Subscriptions - show badge or button based on active subscription
										Stack(
											clipBehavior: Clip.none,
											children: [
												_FeatureCard(
													title: paymentProvider.isPremium && paymentProvider.daysRemaining > 0 ? 'Active Plan' : 'Subscriptions',
													icon: Icons.notifications_none,
													onTap: paymentProvider.isPremium && paymentProvider.daysRemaining > 0
														? null
														: () => Navigator.pushNamed(context, '/subscription'),
												),
												// Show active subscription badge
												if (paymentProvider.isPremium && paymentProvider.daysRemaining > 0)
													Positioned(
														right: -8,
														top: -8,
														child: _SubscriptionBadge(
															subscriptionType: paymentProvider.subscriptionType ?? 'Plus',
															daysRemaining: paymentProvider.daysRemaining,
														),
													),
											],
										),
									],
								);
							},
						),
					),

					// Get Dating Plus section with PageView
					Consumer<PaymentProvider>(
						builder: (context, paymentProvider, _) {
							// Hide section if user has active subscription
							if (paymentProvider.isPremium && paymentProvider.daysRemaining > 0) {
								return const SizedBox.shrink();
							}
							
							return Expanded(
								child: Container(
									width: double.infinity,
									color: const Color(0xFF1B1C23),
									padding: const EdgeInsets.symmetric(vertical: 24),
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.center,
										children: [
											Expanded(
												child: PageView(
													controller: _pageController,
													onPageChanged: (index) {
														setState(() {
															_currentPage = index;
														});
													},
													children: [
														_buildSubscriptionPage(
															title: 'Get Dating Plus',
															buttonText: 'Get Dating Plus',
															buttonColor: theme.primaryColor,
															context: context,
														),
														_buildSubscriptionPage(
															title: 'Get Dating Gold',
															buttonText: 'Get Dating Gold',
															buttonColor: theme.primaryColor,
															context: context,
														),
														_buildSubscriptionPage(
															title: 'Get Dating Platinum',
															buttonText: 'Get Dating Platinum',
															buttonColor: theme.primaryColor,
															context: context,
														),
													],
												),
											),
											const SizedBox(height: 18),
											// dots indicator
											Row(
												mainAxisAlignment: MainAxisAlignment.center,
												children: List.generate(3, (index) {
													return Container(
														margin: const EdgeInsets.symmetric(horizontal: 4),
														width: 8,
														height: 8,
														decoration: BoxDecoration(
															color: _currentPage == index ? Colors.pink.shade300 : Colors.white24,
															shape: BoxShape.circle,
														),
													);
												}),
											),
										],
									),
								),
							);
						},
					),
				],
			),
		);
	}

	Widget _buildSubscriptionPage({
		required String title,
		required String buttonText,
		required Color buttonColor,
		required BuildContext context,
	}) {
		return Padding(
			padding: const EdgeInsets.symmetric(horizontal: 24),
			child: Column(
				mainAxisAlignment: MainAxisAlignment.center,
				children: [
					Text(
						title,
						style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
					),
					const SizedBox(height: 12),
					const Text(
						'Get Unlimited Likes, Passport and more!',
						textAlign: TextAlign.center,
						style: TextStyle(color: Colors.white70),
					),
					const SizedBox(height: 20),
					ElevatedButton(
						style: ElevatedButton.styleFrom(
							backgroundColor: buttonColor,
							padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
							shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
						),
						onPressed: () => Navigator.pushNamed(context, '/subscription'),
						child: Text(buttonText),
					),
				],
			),
		);
	}
}

class _FeatureCard extends StatelessWidget {
	final String title;
	final IconData icon;
	final VoidCallback? onTap;

	const _FeatureCard({Key? key, required this.title, required this.icon, this.onTap}) : super(key: key);

	@override
	Widget build(BuildContext context) {
		return Expanded(
			child: Padding(
				padding: const EdgeInsets.symmetric(horizontal: 6),
				child: GestureDetector(
					onTap: onTap,
					child: Container(
						height: 92,
						decoration: BoxDecoration(color: const Color(0xFF222433), borderRadius: BorderRadius.circular(12)),
						child: Stack(
							children: [
								Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: Colors.white70, size: 28), const SizedBox(height: 8), Text(title, style: const TextStyle(color: Colors.white70))],)),
								Positioned(
									bottom: 6,
									right: 6,
									child: CircleAvatar(radius: 12, backgroundColor: Colors.grey.shade800, child: const Icon(Icons.add, size: 16, color: Colors.white70)),
								)
							],
						),
					),
				),
			),
		);
	}
}

class _ProgressRingPainter extends CustomPainter {
	final double progress;
	_ProgressRingPainter({required this.progress});

	@override
	void paint(Canvas canvas, Size size) {
		final center = Offset(size.width / 2, size.height / 2);
		final radius = (size.width / 2) - 6;
		final bgPaint = Paint()..color = const Color.fromARGB(65, 255, 0, 153)..style = PaintingStyle.stroke..strokeWidth = 8;
		final progPaint = Paint()
			..shader = const LinearGradient(colors: [Color(0xFFFF80B0), Color(0xFFFF4DA8)]).createShader(Rect.fromCircle(center: center, radius: radius))
			..style = PaintingStyle.stroke
			..strokeWidth = 8
			..strokeCap = StrokeCap.round;

		canvas.drawCircle(center, radius, bgPaint);
		final sweep = 2 * 3.1415926535 * progress;
		canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -3.1415926535 / 2, sweep, false, progPaint);
	}

	@override
	bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SubscriptionBadge extends StatelessWidget {
	final String subscriptionType;
	final int daysRemaining;

	const _SubscriptionBadge({
		Key? key,
		required this.subscriptionType,
		required this.daysRemaining,
	}) : super(key: key);

	Color _getBadgeColor() {
		switch (subscriptionType.toLowerCase()) {
			case 'plus':
				return const Color(0xFFFF3F80); // Pink
			case 'gold':
				return const Color(0xFFFFB347); // Gold/Yellow
			case 'platinum':
				return const Color(0xFF4A4A4A); // Dark
			default:
				return const Color(0xFFFF3F80);
		}
	}

	@override
	Widget build(BuildContext context) {
		final badgeColor = _getBadgeColor();
		final displayType = subscriptionType.toUpperCase();

		return Container(
			padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
			decoration: BoxDecoration(
				color: badgeColor,
				borderRadius: BorderRadius.circular(20),
				border: Border.all(
					color: Colors.black87,
					width: 2,
				),
				boxShadow: [
					BoxShadow(
						color: badgeColor.withOpacity(0.5),
						blurRadius: 8,
						offset: const Offset(0, 4),
					),
				],
			),
			child: Row(
				mainAxisSize: MainAxisSize.min,
				children: [
					Icon(
						Icons.verified,
						size: 14,
						color: Colors.white,
					),
					const SizedBox(width: 4),
					Text(
						'$displayType • $daysRemaining d',
						style: const TextStyle(
							color: Colors.white,
							fontWeight: FontWeight.bold,
							fontSize: 11,
						),
					),
				],
			),
		);
	}
}