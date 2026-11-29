import 'dart:ui';
import 'package:flutter/material.dart';
import 'constants/app_colors.dart';
import 'state/app_state.dart';
import 'widgets/app_header.dart';
import 'widgets/cart_bar.dart';
import 'widgets/bottom_nav_bar.dart';
import 'screens/home_screen.dart';
import 'screens/bookings_screen.dart';
import 'screens/native_products_screen.dart';
import 'screens/account_screen.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const UrbanCompanyApp());
}

/// High-performance responsive scroll behavior for web, trackpad, and touch
class SmoothScrollBehavior extends MaterialScrollBehavior {
  const SmoothScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

class UrbanCompanyApp extends StatefulWidget {
  const UrbanCompanyApp({super.key});

  @override
  State<UrbanCompanyApp> createState() => _UrbanCompanyAppState();
}

class _UrbanCompanyAppState extends State<UrbanCompanyApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Urban Company | Home Services & Appliance Repair',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const SmoothScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.ucPurple,
          primary: AppColors.ucPurple,
          surface: Colors.white,
        ),
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Roboto', 'Segoe UI', 'Helvetica Neue', 'Arial', 'sans-serif'],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) => MainWebShell(state: _appState),
      ),
    );
  }
}

class MainWebShell extends StatelessWidget {
  final AppState state;

  const MainWebShell({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    Widget bodyWidget;
    switch (state.activeTabIndex) {
      case 0:
        bodyWidget = HomeScreen(state: state);
        break;
      case 1:
        bodyWidget = BookingsScreen(state: state);
        break;
      case 2:
        bodyWidget = NativeProductsScreen(state: state);
        break;
      case 3:
        bodyWidget = AccountScreen(state: state);
        break;
      default:
        bodyWidget = HomeScreen(state: state);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky WebApp Header
            AppHeader(state: state),

            // Dynamic Main Screen Body
            Expanded(
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  bodyWidget,

                  // Floating Cart Bar (appears when items in cart)
                  if (!state.isCartEmpty)
                    Positioned(
                      bottom: isDesktop ? 24 : 16,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 500, minWidth: 320),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CartFloatingBar(state: state),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Mobile-First Bottom Navigation Bar
      bottomNavigationBar: isDesktop ? null : BottomNavBar(state: state),
    );
  }
}
