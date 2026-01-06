import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:w3dating_app/welcome/onboarding_page.dart';
import 'package:w3dating_app/welcome/login_page_new.dart';
import 'package:w3dating_app/welcome/register_page.dart';
import 'package:w3dating_app/welcome/first_name.dart';
import 'package:w3dating_app/welcome/enter_birth_date.dart';
import 'package:w3dating_app/welcome/your_gender.dart';
import 'package:w3dating_app/welcome/orientation.dart';
import 'package:w3dating_app/welcome/intrested.dart';
import 'package:w3dating_app/welcome/looking_for.dart';
import 'package:w3dating_app/welcome/recent_pics.dart';
import 'package:w3dating_app/home/main_navigation.dart';
import 'package:w3dating_app/home/home_screen.dart';
import 'package:w3dating_app/home/match_screen_page.dart';
import 'package:w3dating_app/explore/explore_screen.dart';
import 'package:w3dating_app/chat/chat_list.dart';
import 'package:w3dating_app/chat/chat_screen.dart';
import 'package:w3dating_app/wishlist/wishlist_screen.dart';
import 'package:w3dating_app/wishlist/profile_detail.dart';
import 'package:w3dating_app/profile/profile_screen.dart';
import 'package:w3dating_app/profile/edit_profile.dart';
import 'package:w3dating_app/profile/filter.dart';
import 'package:w3dating_app/profile/setting_page.dart';
import 'package:w3dating_app/profile/subscription_page.dart';
import 'package:w3dating_app/payment/payment_screen.dart';
import 'package:w3dating_app/theme/app_theme.dart';
import 'package:w3dating_app/providers/profile_provider.dart';
import 'package:w3dating_app/providers/swipe_provider.dart';
import 'package:w3dating_app/providers/chat_provider.dart';
import 'package:w3dating_app/providers/payment_provider.dart';
import 'package:w3dating_app/services/api_service.dart';

// Custom page route untuk slide dari kanan
class SlidePageRoute<T> extends MaterialPageRoute<T> {
  SlidePageRoute({
    required WidgetBuilder builder,
    RouteSettings? settings,
  }) : super(
    builder: builder,
    settings: settings,
  );

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(animation),
      child: child,
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load token from storage
  final apiService = ApiService();
  await apiService.loadToken();
  
  runApp(W3DatingApp(apiService: apiService));
}

class W3DatingApp extends StatefulWidget {
  final ApiService apiService;
  
  const W3DatingApp({Key? key, required this.apiService}) : super(key: key);

  static _W3DatingAppState of(BuildContext context) => context.findAncestorStateOfType<_W3DatingAppState>()!;

  @override
  State<W3DatingApp> createState() => _W3DatingAppState();
}

class _W3DatingAppState extends State<W3DatingApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  late String _initialRoute;

  @override
  void initState() {
    super.initState();
    // Determine initial route based on token
    _initialRoute = widget.apiService.token != null ? '/home' : '/onboarding';
  }

  void setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => SwipeProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'W3 Dating',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _themeMode,
        initialRoute: _initialRoute,
        onGenerateRoute: (settings) {
          // Routes dengan custom slide transition (detail/nested pages)
          final detailRoutes = {
            '/edit_profile': (BuildContext ctx) => const EditProfile(),
            '/filter': (BuildContext ctx) => const ProfileFilterPage(),
            '/setting': (BuildContext ctx) => const SettingPage(),
            '/subscription': (BuildContext ctx) => const SubscriptionPage(),
            '/payment': (BuildContext ctx) => const PaymentScreen(),
            '/wishlist_profile': (BuildContext ctx) => const ProfileDetail(),
            '/chat_screen': (BuildContext ctx) => const ChatScreenApi(),
          };

          final builder = detailRoutes[settings.name];
          if (builder != null) {
            return SlidePageRoute(
              builder: builder,
              settings: settings,
            );
          }
          return null;
        },
        routes: {
          // Main navigation with IndexedStack (no page transitions)
          '/home': (ctx) => const MainNavigation(),
          '/explore': (ctx) => const MainNavigation(),
          '/chat_list': (ctx) => const MainNavigation(),
          '/wishlist': (ctx) => const MainNavigation(),
          '/profile': (ctx) => const MainNavigation(),
          
          // Auth pages
          '/match_screen': (ctx) => const MatchScreenPage(),
          '/onboarding': (ctx) => const OnboardingPage(),
          '/login': (ctx) => const LoginPage(),
          '/register': (ctx) => const RegisterPage(),
          '/first_name': (ctx) => const FirstNamePage(),
          '/birth_date': (ctx) => const EnterBirthDate(),
          '/your_gender': (ctx) => const YourGenderPage(),
          '/orientation': (ctx) => const OrientationPage(),
          '/interested': (ctx) => const InterestedPage(),
          '/looking_for': (ctx) => const LookingForPage(),
          '/recent_pics': (ctx) => const RecentPicsPage(),
        },
      ),
    );
  }
}
