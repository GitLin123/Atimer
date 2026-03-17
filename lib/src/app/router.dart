import 'package:go_router/go_router.dart';

import '../presentation/pages/about_page.dart';
import '../presentation/pages/defense_mode_page.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/plan_editor_page.dart';
import '../presentation/pages/pro_page.dart';
import '../presentation/pages/report_page.dart';
import '../presentation/pages/settings_page.dart';
import '../presentation/pages/privacy_page.dart';
import '../presentation/pages/terms_page.dart';
import '../presentation/pages/teleprompter_page.dart';

class AppRoutes {
  static const home = '/';
  static const planEditor = '/plan/:planId';
  static const defenseMode = '/defense/:planId';
  static const teleprompter = '/teleprompter/:planId';
  static const report = '/report/:recordId';
  static const pro = '/pro';
  static const settings = '/settings';
  static const about = '/about';
  static const privacy = '/privacy';
  static const terms = '/terms';
}

GoRouter createRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.planEditor,
        builder: (context, state) {
          final id = state.pathParameters['planId']!;
          return PlanEditorPage(planId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.defenseMode,
        builder: (context, state) {
          final id = state.pathParameters['planId']!;
          return DefenseModePage(planId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.teleprompter,
        builder: (context, state) {
          final id = state.pathParameters['planId']!;
          return TeleprompterPage(planId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.report,
        builder: (context, state) {
          final id = state.pathParameters['recordId']!;
          return ReportPage(recordId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.pro,
        builder: (context, state) => const ProPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const PrivacyPage(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsPage(),
      ),
    ],
  );
}
