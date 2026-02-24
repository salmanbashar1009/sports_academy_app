// ignore_for_file: avoid_print

import 'package:bikelog_strive_app/app/modules/attendees_details/bindings/attendees_details_binding.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/attendees_details_view.dart';
import 'package:bikelog_strive_app/app/modules/setting/modules/views/gps_screen.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/bindings/team_modules_binding.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../modules/add_new_session/bindings/add_new_session_binding.dart';
import '../modules/add_new_session/views/add_new_session_view.dart';
import '../modules/analytics/bindings/analytics_binding.dart';
import '../modules/analytics/views/analytics_view.dart';
import '../modules/auth/forget_password/bindings/forget_password_binding.dart';
import '../modules/auth/forget_password/views/forget_password_view.dart';
import '../modules/auth/reset_password/bindings/reset_password_binding.dart';
import '../modules/auth/reset_password/views/change_password_view.dart';
import '../modules/auth/reset_password/views/reset_password_view.dart';
import '../modules/auth/sign_in/bindings/sigin_binding.dart';
import '../modules/auth/sign_in/views/sign_in_view.dart';
import '../modules/auth/sign_up/bindings/sign_up_binding.dart';
import '../modules/auth/sign_up/views/sign_up_view.dart';
import '../modules/auth/sign_up/views/management_team_sign_up_view.dart';
import '../modules/auth/sign_up/views/player_sign_up_view.dart';
import '../modules/auth/verify_account/bindings/verify_account_binding.dart';
import '../modules/auth/verify_account/views/verify_account_view.dart';
import '../modules/edit_profile/bindings/edit_profile_binding.dart';
import '../modules/edit_profile/views/edit_profile_view.dart';
import '../modules/edit_session/bindings/edit_session_binding.dart';
import '../modules/edit_session/views/edit_session_view.dart';
import '../modules/home/coach/bindings/home_binding.dart';
import '../modules/home/coach/bindings/all_sessions_binding.dart';
import '../modules/home/coach/views/home_view.dart';
import '../modules/home/coach/views/all_sessions_view.dart';
import '../modules/home/player/bindings/player_binding.dart';
import '../modules/home/player/bindings/player_session_details_binding.dart';
import '../modules/home/player/views/player_view.dart';
import '../modules/home/player/views/player_session_details_view.dart';
import '../modules/notification/views/notification_details_view.dart';
import '../modules/player_profile/bindings/player_profile_binding.dart';
import '../modules/player_profile/views/player_profile_view.dart';
import '../modules/medicalinfo/bindings/medicalinfo_binding.dart';
import '../modules/medicalinfo/views/medicalinfo_view.dart';
import '../modules/sports/completed_match/bindings/completed_match_binding.dart';
import '../modules/sports/completed_match/views/completed_match_view.dart';
import '../modules/sports/match/bindings/match_binding.dart';
import '../modules/sports/match/views/match_view.dart';
import '../modules/sports/upcoming_match_view/bindings/upcoming_match_view_binding.dart';
import '../modules/sports/upcoming_match_view/views/upcoming_match_view.dart';
import '../modules/invite_members/bindings/invite_members_binding.dart';
import '../modules/invite_members/views/invite_members_view.dart';
import '../modules/notice_board/modules/bindings/notice_board_modules_binding.dart';
import '../modules/notice_board/modules/views/notice_board_modules_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/onboarding/views/widgets/onboarding_final_page.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/profile_parts/about_us/bindings/about_us_binding.dart';
import '../modules/profile_parts/about_us/views/about_us_view.dart';
import '../modules/profile_parts/edit_team_name/bindings/edit_team_name_binding.dart';
import '../modules/profile_parts/edit_team_name/views/edit_team_name_view.dart';
import '../modules/profile_parts/archive_season/bindings/archive_season_binding.dart';
import '../modules/profile_parts/archive_season/views/archive_season_view.dart';
import '../modules/profile_parts/chat/modules/bindings/chat_modules_binding.dart';
import '../modules/profile_parts/chat/modules/views/chat_modules_view.dart';
import '../modules/profile_parts/player_request/bindings/player_request_binding.dart';
import '../modules/profile_parts/player_request/views/player_request_view.dart'
    show RequestView;
import '../modules/profile_parts/privacy/bindings/privacy_binding.dart';
import '../modules/profile_parts/privacy/views/privacy_view.dart';
import '../modules/profile_parts/terms_of_service/bindings/terms_of_service_binding.dart';
import '../modules/profile_parts/terms_of_service/views/terms_of_service_view.dart';
import '../modules/setting/modules/bindings/setting_modules_binding.dart';
import '../modules/setting/modules/views/setting_modules_view.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/team/leader_board/modules/bindings/leader_board_modules_binding.dart';
import '../modules/team/leader_board/modules/views/leader_board_modules_view.dart';
import '../modules/calender/calender/views/team_calender_view.dart';
import '../modules/calender/calender/views/player_calender_view.dart';
import '../modules/calender/calender/views/parent_calender_view.dart';
import '../modules/team/match_log/modules/bindings/match_log_modules_binding.dart';
import '../modules/team/match_log/modules/views/match_log_modules_view.dart';
import '../modules/team/match_log_details/modules/bindings/match_log_details_modules_binding.dart';
import '../modules/team/match_log_details/modules/views/match_log_details_modules_view.dart';
import '../modules/team/personal_season/modules/bindings/personal_season_modules_binding.dart';
import '../modules/team/personal_season/modules/views/personal_season_modules_view.dart';
import '../modules/team/personal_season_details/modules/bindings/personal_season_details_modules_binding.dart';
import '../modules/team/personal_season_details/modules/views/personal_season_details_modules_view.dart';
import '../modules/team/team_player_&_profile/modules/views/team_modules_view.dart';
import '../modules/team/training_details/modules/bindings/training_details_modules_binding.dart';
import '../modules/team/training_details/modules/views/training_details_modules_view.dart';
import '../modules/team_management_dashboard/bindings/team_management_dashboard_binding.dart';
import '../modules/team_management_dashboard/views/team_management_dashboard_view.dart';
import '../modules/notification/bindings/notification_binding.dart';
import '../modules/notification/views/notification_view.dart';
import '../modules/session_details/bindings/session_details_binding.dart';
import '../modules/session_details/views/session_details_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: _Paths.home,
      page: () => HomeView(),
      binding: HomeBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(name: _Paths.splash, page: () => const SplashView()),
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
      page: () => SignInView(),
      binding: SiginBinding(),
      transition: Transition.rightToLeft,
    ),
    // GetPage(
    //   name: _Paths.parentSignIn,
    //   page: () => const ParentSignInView(),
    //   transition: Transition.rightToLeft,
    // ),
    GetPage(
      name: _Paths.signUp,
      page: () => SignUpView(),
      binding: SignUpBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.MANAGEMENT_TEAM_SIGN_UP,
      page: () => ManagementTeamSignUpView(),
      binding: SignUpBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.PLAYER_SIGN_UP,
      page: () => PlayerSignUpView(),
      binding: SignUpBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.forgetPassword,
      page: () => const ForgetPasswordView(),
      binding: ForgetPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.verifyAccount,
      page: () => VerifyAccountView(),
      binding: VerifyAccountBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.resetPassword,
      page: () => const ResetPasswordView(),
      binding: ResetPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.CHANGE_PASSWORD_VIEW,
      page: () => const ChangePasswordView(),
      binding: ResetPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.teamManagementDashboard,
      page: () => TeamManagementDashboardView(),
      binding: TeamManagementDashboardBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.addNewSession,
      page: () => const AddNewSessionView(),
      binding: AddNewSessionBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.editSession,
      page: () => const EditSessionView(),
      binding: EditSessionBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.sessionDetails,
      page: () => const SessionDetailsView(),
      binding: SessionDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.profile,
      page: () => ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.editProfile,
      page: () => EditProfileView(),
      binding: EditProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.inviteMembers,
      page: () => const InviteMembersView(),
      binding: InviteMembersBinding(),
    ),
    GetPage(
      name: _Paths.MATCH,
      page: () => const MatchView(),
      binding: MatchBinding(),
    ),
    GetPage(
      name: _Paths.PLAYER_REQUEST,
      page: () => RequestView(),
      binding: PlayerRequestBinding(),
    ),
    GetPage(
      name: _Paths.ABOUT_US,
      page: () => AboutUsView(),
      binding: AboutUsBinding(),
    ),
    GetPage(
      name: _Paths.TERMS_OF_SERVICE,
      page: () => TermsOfServiceView(),
      binding: TermsOfServiceBinding(),
    ),
    GetPage(
      name: _Paths.PRIVACY,
      page: () => PrivacyView(),
      binding: PrivacyBinding(),
    ),
    GetPage(
      name: _Paths.UPCOMING_MATCH_VIEW,
      page: () => const UpcomingMatchView(),
      binding: UpcomingMatchViewBinding(),
    ),
    GetPage(
      name: _Paths.ARCHIVE_SEASON,
      page: () => const ArchiveSeasonView(),
      binding: ArchiveSeasonBinding(),
    ),
    GetPage(
      name: _Paths.ANALYTICS,
      page: () => const AnalyticsView(),
      binding: AnalyticsBinding(),
    ),
    GetPage(
      name: _Paths.COMPLETED_MATCH,
      page: () => const CompletedMatchView(),
      binding: CompletedMatchBinding(),
    ),
    GetPage(
      name: _Paths.MATCH_LOG_MODULES,
      page: () => const MatchLogModulesView(),
      binding: MatchLogModulesBinding(),
    ),
    GetPage(
      name: _Paths.PERSONAL_SEASON_MODULES,
      page: () => PersonalSeasonModulesView(),
      binding: PersonalSeasonModulesBinding(),
    ),
    GetPage(
      name: _Paths.TRAINING_DETAILS_MODULES,
      page: () => TrainingDetailsModulesView(),
      binding: TrainingDetailsModulesBinding(),
    ),
    GetPage(
      name: _Paths.MATCH_LOG_DETAILS_MODULES,
      page: () => MatchLogDetailsModulesView(),
      binding: MatchLogDetailsModulesBinding(),
    ),
    GetPage(
      name: _Paths.PERSONAL_SEASON_DETAILS_MODULES,
      page: () => PersonalSeasonDetailsModulesView(),
      binding: PersonalSeasonDetailsModulesBinding(),
    ),
    GetPage(
      name: _Paths.LEADER_BOARD_MODULES,
      page: () => LeaderBoardModulesView(),
      binding: LeaderBoardModulesBinding(),
    ),
    GetPage(name: _Paths.TEAM_CALENDER, page: () => TeamCalenderView()),
    GetPage(name: _Paths.PLAYER_CALENDER, page: () => PlayerCalenderView()),
    GetPage(name: _Paths.PARENT_CALENDER, page: () => ParentCalenderView()),
    GetPage(
      name: _Paths.NOTICE_BOARD_MODULES,
      page: () => NoticeBoardModulesView(),
      binding: NoticeBoardModulesBinding(),
    ),
    GetPage(
      name: _Paths.PLAYER,
      page: () => const PlayerView(),
      binding: PlayerBinding(),
    ),
    GetPage(
      name: _Paths.PLAYER_SESSION_DETAILS,
      page: () {
        final sessionId = Get.parameters['sessionId'];
        debugPrint('🔍 Route received sessionId: "$sessionId"');
        if (sessionId == null || sessionId.isEmpty) {
          debugPrint('❌ Session ID is null or empty!');
        }
        return PlayerSessionDetailsView(sessionId: sessionId ?? '');
      },
      binding: PlayerSessionDetailsBinding(),
    ),
    GetPage(
      name: _Paths.PLAYER_PROFILE,
      page: () {
        return const PlayerProfileView();
      },
      binding: PlayerProfileBinding(),
    ),
    GetPage(
      name: _Paths.MEDICALINFO,
      page: () => const MedicalinfoView(),
      binding: MedicalinfoBinding(),
    ),
    GetPage(
      name: _Paths.CHAT_MODULES,
      page: () => ChatModulesView(),
      binding: ChatModulesBinding(),
    ),
    GetPage(
      name: _Paths.SETTING_MODULES,
      page: () => SettingModulesView(),
      binding: SettingModulesBinding(),
    ),
    GetPage(
      name: _Paths.GPS_SCREEN,
      page: () => const GpsScreen(),
      binding: SettingModulesBinding(),
    ),
    GetPage(
      name: _Paths.allSessions,
      page: () => const AllSessionsView(),
      binding: AllSessionsBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFICATION,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.NOTIFICATION_DETAILS,
      page: () => NotificationDetailsView(),
      binding: NotificationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.TEAM_MODULES_VIEW,
      page: () => TeamModulesView(),
      binding: TeamModulesBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.ATTENDEES_DETAILS,
      page: () => const AttendeesDetailsView(),
      binding: AttendeesDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.EDIT_TEAM_NAME,
      page: () => const EditTeamNameView(),
      binding: EditTeamNameBinding(),
    ),
  ];
}
