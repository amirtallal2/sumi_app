import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/auth/presentation/screens/create_account_screen.dart';
import '../features/auth/presentation/screens/otp_verification_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/booking/presentation/data/booking_data.dart';
import '../features/booking/presentation/screens/book_service_screen.dart';
import '../features/booking/presentation/screens/booking_screen.dart';
import '../features/community/presentation/data/community_data.dart';
import '../features/community/presentation/screens/community_creator_screen.dart';
import '../features/community/presentation/screens/community_creator_reels_screen.dart';
import '../features/community/presentation/screens/community_creator_video_screen.dart';
import '../features/community/presentation/screens/community_post_details_screen.dart';
import '../features/community/presentation/screens/community_profile_screen.dart';
import '../features/community/presentation/screens/community_screen.dart';
import '../features/community/presentation/screens/community_topic_screen.dart';
import '../features/community/presentation/screens/community_video_details_screen.dart';
import '../features/community/presentation/screens/community_video_creators_screen.dart';
import '../features/community/presentation/screens/community_video_screen.dart';
import '../features/community/presentation/screens/tips_tricks_screen.dart';
import '../features/creator_center/presentation/screens/creator_account_screen.dart';
import '../features/creator_center/presentation/screens/creator_center_screen.dart';
import '../features/creator_center/presentation/screens/creator_points_screen.dart';
import '../features/creator_center/presentation/screens/creator_share_win_screen.dart';
import '../features/creator_center/presentation/data/creator_center_data.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/profile/presentation/screens/discount_card_screen.dart';
import '../features/profile/presentation/screens/discount_card_activation_screen.dart';
import '../features/profile/presentation/screens/discount_card_details_screen.dart';
import '../features/profile/presentation/screens/discount_card_request_screen.dart';
import '../features/profile/presentation/screens/help_center_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/profile_settings_screen.dart';
import '../features/profile/presentation/screens/sumi_services_screen.dart';
import '../features/profile/presentation/screens/wallet_screen.dart';
import '../features/profile/presentation/data/profile_data.dart';
import '../features/jobs/presentation/data/jobs_data.dart';
import '../features/jobs/presentation/screens/job_apply_screen.dart';
import '../features/jobs/presentation/screens/job_applications_screen.dart';
import '../features/jobs/presentation/screens/job_details_screen.dart';
import '../features/jobs/presentation/screens/jobs_screen.dart';
import '../features/merchant/presentation/data/merchant_center_data.dart';
import '../features/merchant/presentation/screens/merchant_center_screen.dart';
import '../features/reels/presentation/screens/reels_screen.dart';
import '../features/search/presentation/screens/search_screen.dart';
import '../features/services/presentation/screens/services_screen.dart';
import '../features/store/presentation/data/store_data.dart';
import '../features/store/presentation/screens/cart_screen.dart';
import '../features/store/presentation/screens/order_details_screen.dart';
import '../features/store/presentation/screens/order_tracking_screen.dart';
import '../features/store/presentation/screens/store_message_screen.dart';
import '../features/store/presentation/screens/store_product_details_screen.dart';
import '../features/store/presentation/screens/store_profile_screen.dart';
import '../features/store/presentation/screens/store_reviews_screen.dart';
import '../features/store/presentation/screens/store_screen.dart';
import 'app_routes.dart';
import 'theme/app_theme.dart';

class SumiApp extends StatelessWidget {
  const SumiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سومي',
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
        AppRoutes.signIn: (_) => const SignInScreen(),
        AppRoutes.createAccount: (_) => const CreateAccountScreen(),
        AppRoutes.otp: (_) => const OtpVerificationScreen(),
        AppRoutes.createAccountOtp: (_) =>
            const OtpVerificationScreen(flow: OtpVerificationFlow.signUp),
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.reels: (_) => const ReelsScreen(),
        AppRoutes.store: (_) => const StoreScreen(),
        AppRoutes.storeProfile: (_) => const StoreProfileScreen(),
        AppRoutes.storeReviews: (_) => const StoreReviewsScreen(),
        AppRoutes.homeGuest: (_) =>
            const HomeScreen(variant: HomeScreenVariant.guest),
        AppRoutes.homeQuickLogin: (_) =>
            const HomeScreen(variant: HomeScreenVariant.quickLogin),
        AppRoutes.homeAccountReady: (_) =>
            const HomeScreen(variant: HomeScreenVariant.accountReady),
        AppRoutes.homeBiometric: (_) =>
            const HomeScreen(variant: HomeScreenVariant.biometricPermission),
        AppRoutes.homeFaceId: (_) =>
            const HomeScreen(variant: HomeScreenVariant.faceId),
        AppRoutes.homeNotifications: (_) =>
            const HomeScreen(variant: HomeScreenVariant.notificationPermission),
        AppRoutes.homeLocationPermission: (_) =>
            const HomeScreen(variant: HomeScreenVariant.locationPermission),
      },
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.community) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const CommunityScreen(),
          );
        }

        if (settings.name == AppRoutes.profile) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const ProfileScreen(),
          );
        }

        if (settings.name == AppRoutes.profileSettings) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const ProfileSettingsScreen(),
          );
        }

        if (settings.name == AppRoutes.profileEdit) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const EditProfileScreen(),
          );
        }

        if (settings.name == AppRoutes.services) {
          final args = settings.arguments is ServicesScreenArgs
              ? settings.arguments as ServicesScreenArgs
              : const ServicesScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => ServicesScreen(
              initialCategory: args.initialCategory,
              openProvidersDirectly: args.openProvidersDirectly,
            ),
          );
        }

        if (settings.name == AppRoutes.sumiServices) {
          final args = settings.arguments is SumiServicesScreenArgs
              ? settings.arguments as SumiServicesScreenArgs
              : const SumiServicesScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => SumiServicesScreen(initialTab: args.initialTab),
          );
        }

        if (settings.name == AppRoutes.merchantCenter) {
          final args = settings.arguments is MerchantCenterArgs
              ? settings.arguments as MerchantCenterArgs
              : const MerchantCenterArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => MerchantCenterScreen(
              initialTab: args.initialTab,
              initialQuery: args.initialQuery,
            ),
          );
        }

        if (settings.name == AppRoutes.jobs) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const JobsScreen(),
          );
        }

        if (settings.name == AppRoutes.creatorCenter) {
          final args = settings.arguments is CreatorCenterScreenArgs
              ? settings.arguments as CreatorCenterScreenArgs
              : const CreatorCenterScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CreatorCenterScreen(
              highlightedSection: args.highlightedSection,
            ),
          );
        }

        if (settings.name == AppRoutes.creatorAccount) {
          final args = settings.arguments is CreatorAccountScreenArgs
              ? settings.arguments as CreatorAccountScreenArgs
              : const CreatorAccountScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CreatorAccountScreen(
              highlightedSection: args.highlightedSection,
              sourceLabel: args.sourceLabel,
            ),
          );
        }

        if (settings.name == AppRoutes.creatorPoints) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const CreatorPointsScreen(),
          );
        }

        if (settings.name == AppRoutes.creatorShareWin) {
          final args = settings.arguments is CreatorShareWinScreenArgs
              ? settings.arguments as CreatorShareWinScreenArgs
              : const CreatorShareWinScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CreatorShareWinScreen(
              sourceLabel: args.sourceLabel,
              highlightPointsShortcut: args.highlightPointsShortcut,
            ),
          );
        }

        if (settings.name == AppRoutes.jobDetails) {
          final job = settings.arguments is JobListing
              ? settings.arguments as JobListing
              : jobsListings.first;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => JobDetailsScreen(job: job),
          );
        }

        if (settings.name == AppRoutes.jobApply) {
          final job = settings.arguments is JobListing
              ? settings.arguments as JobListing
              : jobsListings.first;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => JobApplyScreen(job: job),
          );
        }

        if (settings.name == AppRoutes.jobApplications) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const JobApplicationsScreen(),
          );
        }

        if (settings.name == AppRoutes.jobApplicationChat) {
          final entry = settings.arguments is JobApplicationEntry
              ? settings.arguments as JobApplicationEntry
              : jobApplicationEntries.first;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => JobApplicationChatScreen(entry: entry),
          );
        }

        if (settings.name == AppRoutes.booking) {
          final category = settings.arguments is String
              ? settings.arguments as String
              : null;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => BookingScreen(initialCategory: category),
          );
        }

        if (settings.name == AppRoutes.bookService) {
          final args = settings.arguments is BookServiceArgs
              ? settings.arguments as BookServiceArgs
              : BookServiceArgs(provider: bookingProviders.first);
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => BookServiceScreen(provider: args.provider),
          );
        }

        if (settings.name == AppRoutes.wallet) {
          final args = settings.arguments is WalletScreenArgs
              ? settings.arguments as WalletScreenArgs
              : const WalletScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => WalletScreen(
              initialFilter: args.initialFilter,
              highlightTransactionTitle: args.highlightTransactionTitle,
            ),
          );
        }

        if (settings.name == AppRoutes.discountCard) {
          final args = settings.arguments is DiscountCardScreenArgs
              ? settings.arguments as DiscountCardScreenArgs
              : const DiscountCardScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => DiscountCardScreen(
              initialCode: args.initialCode,
              highlightHistory: args.highlightHistory,
            ),
          );
        }

        if (settings.name == AppRoutes.discountCardRequest) {
          final args = settings.arguments is DiscountCardRequestArgs
              ? settings.arguments as DiscountCardRequestArgs
              : const DiscountCardRequestArgs(
                  offerCode: 'SUMI25',
                  cardTitle: 'البطاقة الذهبية',
                  priceLabel: 'مجاني',
                );
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => DiscountCardRequestScreen(args: args),
          );
        }

        if (settings.name == AppRoutes.discountCardDetails) {
          final args = settings.arguments is DiscountCardDetailsArgs
              ? settings.arguments as DiscountCardDetailsArgs
              : const DiscountCardDetailsArgs(
                  offerCode: 'SUMI25',
                  cardTitle: 'البطاقة الذهبية',
                  priceLabel: 'مجاني',
                );
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => DiscountCardDetailsScreen(args: args),
          );
        }

        if (settings.name == AppRoutes.discountCardActivation) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const DiscountCardActivationScreen(),
          );
        }

        if (settings.name == AppRoutes.helpCenter) {
          final args = settings.arguments is HelpCenterScreenArgs
              ? settings.arguments as HelpCenterScreenArgs
              : const HelpCenterScreenArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => HelpCenterScreen(
              initialCategory: args.initialCategory,
              initialQuery: args.initialQuery,
              initialDraft: args.initialDraft,
              openComposerOnLoad: args.openComposerOnLoad,
            ),
          );
        }

        if (settings.name == AppRoutes.notifications) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const NotificationsScreen(),
          );
        }

        if (settings.name == AppRoutes.search) {
          final initialQuery = settings.arguments is String
              ? settings.arguments as String
              : '';
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => SearchScreen(initialQuery: initialQuery),
          );
        }

        if (settings.name == AppRoutes.communityProfile) {
          final profile = settings.arguments is CommunityProfileSummary
              ? settings.arguments as CommunityProfileSummary
              : communityProfile;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityProfileScreen(profile: profile),
          );
        }

        if (settings.name == AppRoutes.communityCreator) {
          final profile = settings.arguments is CommunityCreatorProfile
              ? settings.arguments as CommunityCreatorProfile
              : communityCreatorProfile;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityCreatorScreen(profile: profile),
          );
        }

        if (settings.name == AppRoutes.communityVideo) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const CommunityVideoScreen(),
          );
        }

        if (settings.name == AppRoutes.communityVideoCreators) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const CommunityVideoCreatorsScreen(),
          );
        }

        if (settings.name == AppRoutes.communityVideoDetails) {
          final args = settings.arguments is CommunityVideoDetailsArgs
              ? settings.arguments as CommunityVideoDetailsArgs
              : const CommunityVideoDetailsArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityVideoDetailsScreen(entry: args.entry),
          );
        }

        if (settings.name == AppRoutes.communityCreatorReels) {
          final args = settings.arguments is CommunityCreatorReelsArgs
              ? settings.arguments as CommunityCreatorReelsArgs
              : const CommunityCreatorReelsArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityCreatorReelsScreen(
              profile: args.profile,
              initialIndex: args.initialIndex,
            ),
          );
        }

        if (settings.name == AppRoutes.communityCreatorVideo) {
          final args = settings.arguments is CommunityCreatorVideoArgs
              ? settings.arguments as CommunityCreatorVideoArgs
              : const CommunityCreatorVideoArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityCreatorVideoScreen(
              profile: args.profile,
              playlist: args.playlist,
              initialIndex: args.initialIndex,
            ),
          );
        }

        if (settings.name == AppRoutes.communityTips) {
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => const TipsTricksScreen(),
          );
        }

        if (settings.name == AppRoutes.storeProduct) {
          final product = settings.arguments is StoreProduct
              ? settings.arguments as StoreProduct
              : defaultStoreProduct;
          return MaterialPageRoute<void>(
            builder: (_) => StoreProductDetailsScreen(product: product),
            settings: settings,
          );
        }

        if (settings.name == AppRoutes.storeMessage) {
          final args = settings.arguments is StoreMessageArgs
              ? settings.arguments as StoreMessageArgs
              : const StoreMessageArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => StoreMessageScreen(args: args),
          );
        }

        if (settings.name == AppRoutes.orderTracking) {
          final args = settings.arguments is OrderTrackingArgs
              ? settings.arguments as OrderTrackingArgs
              : const OrderTrackingArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => OrderTrackingScreen(
              initialQuery: args.initialQuery,
              showDeliveredOnly: args.showDeliveredOnly,
            ),
          );
        }

        if (settings.name == AppRoutes.orderDetails) {
          final order = settings.arguments is StoreOrder
              ? settings.arguments as StoreOrder
              : defaultStoreOrder;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => OrderDetailsScreen(order: order),
          );
        }

        if (settings.name == AppRoutes.communityPostDetails) {
          final args = settings.arguments is CommunityPostDetailsArgs
              ? settings.arguments as CommunityPostDetailsArgs
              : const CommunityPostDetailsArgs();
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityPostDetailsScreen(
              post: args.post,
              initialComment: args.initialComment,
            ),
          );
        }

        if (settings.name == AppRoutes.communityTopic) {
          final topic = settings.arguments is CommunityTopic
              ? settings.arguments as CommunityTopic
              : communityDefaultTopic;
          return _buildBottomUpRoute<void>(
            settings: settings,
            builder: (_) => CommunityTopicScreen(topic: topic),
          );
        }

        if (settings.name == AppRoutes.cart) {
          final product = settings.arguments is StoreProduct
              ? settings.arguments as StoreProduct
              : settings.arguments is CartScreenArgs
              ? (settings.arguments as CartScreenArgs).initialProduct
              : null;
          final initialCoupon = settings.arguments is CartScreenArgs
              ? (settings.arguments as CartScreenArgs).initialCoupon
              : null;
          final startAtPaymentMethods = settings.arguments is CartScreenArgs
              ? (settings.arguments as CartScreenArgs).startAtPaymentMethods
              : false;
          return MaterialPageRoute<void>(
            builder: (_) => CartScreen(
              initialProduct: product,
              initialCoupon: initialCoupon,
              startAtPaymentMethods: startAtPaymentMethods,
            ),
            settings: settings,
          );
        }

        return null;
      },
    );
  }
}

PageRoute<T> _buildBottomUpRoute<T>({
  required RouteSettings settings,
  required WidgetBuilder builder,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
