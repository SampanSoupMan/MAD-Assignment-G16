import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'model/wellness_view_model.dart';
import 'ui/design.dart';
import 'ui/auth.dart';
import 'ui/tracking.dart';
import 'ui/secondary.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/services/secure_session_storage.dart';
import 'data/services/auth_service.dart';
import 'data/services/dashboard_service.dart';
import 'ui/nearby_map.dart' as nearby_map;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('Bluewell startup - new configuration');

  const supabaseUrl = 'https://vihlpcwayggbbpbctjuk.supabase.co';

  const supabaseKey = 'sb_publishable_nrW8NQnKTGjjBxsbH208pg_Z9UpM---';

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
    authOptions: FlutterAuthClientOptions(
      autoRefreshToken: true,
      localStorage: SecureSessionStorage(
        sessionKey: 'bluewell_session_${Uri.parse(supabaseUrl).host}',
      ),
      pkceAsyncStorage: SecurePkceStorage(),
    ),
  );

  debugPrint('Supabase initialized successfully');

  runApp(const BluewellApp());
}

class BluewellApp extends StatefulWidget {
  const BluewellApp({super.key, this.viewModel, this.enableMapTiles = true});
  final WellnessViewModel? viewModel;
  final bool enableMapTiles;

  @override
  State<BluewellApp> createState() => _BluewellAppState();
}

class _BluewellAppState extends State<BluewellApp> {
  late final WellnessViewModel vm =
      widget.viewModel ??
      WellnessViewModel(
        authService: AuthService(),
        dashboardService: DashboardService(),
      );
  @override
  void dispose() {
    if (widget.viewModel == null) vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bluewell',
    debugShowCheckedModeBanner: false,
    theme: bluewellTheme(),
    home: AnimatedBuilder(
      animation: vm,
      builder: (context, _) =>
          _AppShell(vm: vm, enableMapTiles: widget.enableMapTiles),
    ),
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.vm, required this.enableMapTiles});

  final WellnessViewModel vm;
  final bool enableMapTiles;

  Widget _screen() => switch (vm.screen) {
    AppScreen.login => AccountScreen(vm, register: false),
    AppScreen.register => AccountScreen(vm, register: true),
    AppScreen.personal => PersonalScreen(vm),
    AppScreen.welcome => WelcomeScreen(vm),
    AppScreen.today => TodayScreen(vm),
    AppScreen.water => WaterScreen(vm),
    AppScreen.meals => MealsScreen(vm),
    AppScreen.progress => ProgressScreen(vm),
    AppScreen.profile => ProfileScreen(vm),
    AppScreen.activity => ActivityScreen(vm),
    AppScreen.logMeal => LogMealScreen(vm),
    AppScreen.nearby => nearby_map.NearbyScreen(
      vm,
      enableMapTiles: enableMapTiles,
    ),
    AppScreen.reminders => RemindersScreen(vm),
    AppScreen.gender => GenderScreen(vm),
    AppScreen.cycle => CycleScreen(vm),
    AppScreen.logPeriod => LogPeriodScreen(vm),
    AppScreen.sync => SyncScreen(vm),
  };

  @override
  Widget build(BuildContext context) {
    final cycle =
        vm.screen == AppScreen.cycle || vm.screen == AppScreen.logPeriod;
    final tabbed =
        mainTabs.contains(vm.screen) ||
        const [
          AppScreen.activity,
          AppScreen.logMeal,
          AppScreen.nearby,
          AppScreen.reminders,
        ].contains(vm.screen);
    final canExit =
        !vm.canBack &&
        (vm.screen == AppScreen.today || vm.screen == AppScreen.login);

    return PopScope<Object?>(
      canPop: canExit,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !canExit) vm.back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: const Color(0xFFE2E9FA),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: cycle ? cycleBackground : background,
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          key: ValueKey(vm.screen),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _screen(),
                              const SizedBox(height: 16),
                              CaptionText(
                                vm.hasDashboardService
                                    ? 'BLUEWELL · DEVELOPMENT BUILD'
                                    : 'BLUEWELL · FRONT-END DEMO · SAMPLE DATA',
                                size: 10,
                                align: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (tabbed &&
                          MediaQuery.viewInsetsOf(context).bottom == 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                          child: BluewellNav(vm),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
