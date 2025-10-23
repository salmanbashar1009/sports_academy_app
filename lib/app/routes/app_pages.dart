import 'package:get/get.dart';

import '../modules/Sigin/bindings/sigin_binding.dart';
import '../modules/Sigin/views/sign_in_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/onboarding/views/widgets/onboarding_final_page.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: _Paths.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: _Paths.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.onboardingFinalPage,
      page: () => const OnboardingFinalPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.signIn,
      page: () =>  SignInView(),
      binding: SiginBinding(),
    ),
  ];
}
