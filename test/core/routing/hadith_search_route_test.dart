import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/app_router.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/logic/enhanced_search_cubit.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/ui/screens/public_search_result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  const analyticsChannel =
      'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.logEvent';
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(
        analyticsChannel,
        (_) async => const StandardMessageCodec().encodeMessage([null]),
      );

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  test(
    'public hadith search opens enhanced results for the submitted query',
    () {
      const query = 'الصلاة';
      final route =
          AppRouter().generateRoute(
                const RouteSettings(
                  name: Routes.publicSearchSCreen,
                  arguments: query,
                ),
              )
              as MaterialPageRoute;

      final provider =
          route.builder(_UnusedBuildContext())
              as BlocProvider<EnhancedSearchCubit>;
      expect(
        provider.child,
        isA<PublicSearchResult>().having(
          (screen) => screen.searchQuery,
          'search query',
          query,
        ),
      );
    },
  );
}

class _UnusedBuildContext extends Fake implements BuildContext {}
