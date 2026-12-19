import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CoDeal'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Ïº┘äÏ╣Ï▒Ï¿┘èÏ®'**
  String get arabic;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @dzdCurrency.
  ///
  /// In en, this message translates to:
  /// **'DZD'**
  String get dzdCurrency;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Buy Together. Save More.'**
  String get welcomeTagline;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Good things. Better together.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover local deals, join your people and unlock better prices as a group.'**
  String get welcomeSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @alreadyHaveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccountSignIn;

  /// No description provided for @welcomeFooter.
  ///
  /// In en, this message translates to:
  /// **'Verified sellers. Real savings. Buyers pay sellers outside CoDeal.'**
  String get welcomeFooter;

  /// No description provided for @selectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedLabel;

  /// No description provided for @joinCoDeal.
  ///
  /// In en, this message translates to:
  /// **'Join CoDeal'**
  String get joinCoDeal;

  /// No description provided for @howWillYouUseCoDeal.
  ///
  /// In en, this message translates to:
  /// **'How will you use CoDeal?'**
  String get howWillYouUseCoDeal;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your role to get started. Both roles use the same secure sign in.'**
  String get chooseRoleSubtitle;

  /// No description provided for @customerRole.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerRole;

  /// No description provided for @customerRoleDesc.
  ///
  /// In en, this message translates to:
  /// **'Discover deals, buy multiple units and save with your buying groups.'**
  String get customerRoleDesc;

  /// No description provided for @sellerRole.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerRole;

  /// No description provided for @sellerRoleDesc.
  ///
  /// In en, this message translates to:
  /// **'Create promotions, manage your store and fulfil group orders.'**
  String get sellerRoleDesc;

  /// No description provided for @continueAsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Continue as Customer'**
  String get continueAsCustomer;

  /// No description provided for @continueAsSeller.
  ///
  /// In en, this message translates to:
  /// **'Continue as Seller'**
  String get continueAsSeller;

  /// No description provided for @chooseAccountType.
  ///
  /// In en, this message translates to:
  /// **'Choose your account type'**
  String get chooseAccountType;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to CoDeal.'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, such as name@example.com.'**
  String get invalidEmailError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequiredError;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfile;

  /// No description provided for @continueProfileSetup.
  ///
  /// In en, this message translates to:
  /// **'Continue profile setup'**
  String get continueProfileSetup;

  /// No description provided for @loadingAccount.
  ///
  /// In en, this message translates to:
  /// **'Loading your account...'**
  String get loadingAccount;

  /// No description provided for @unableToLoadAccount.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your account'**
  String get unableToLoadAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirmMessage;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @logOutSellerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your seller account?'**
  String get logOutSellerConfirm;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navMyGroups.
  ///
  /// In en, this message translates to:
  /// **'My Groups'**
  String get navMyGroups;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navPromotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get navPromotions;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get navBusiness;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @groupDetails.
  ///
  /// In en, this message translates to:
  /// **'Group details'**
  String get groupDetails;

  /// No description provided for @backToSellerGroups.
  ///
  /// In en, this message translates to:
  /// **'Back to Seller Groups'**
  String get backToSellerGroups;

  /// No description provided for @backToMyGroups.
  ///
  /// In en, this message translates to:
  /// **'Back to My Groups'**
  String get backToMyGroups;

  /// No description provided for @cancelledGroupHeader.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledGroupHeader;

  /// No description provided for @cancelledGroupReason.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {actor}. All reservations released. No buyer orders were created. This group is closed.'**
  String cancelledGroupReason(String actor);

  /// No description provided for @cancellationSourceNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'not recorded'**
  String get cancellationSourceNotRecorded;

  /// No description provided for @orderConfirmedHeader.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get orderConfirmedHeader;

  /// No description provided for @orderCreatedAfterAcceptance.
  ///
  /// In en, this message translates to:
  /// **'{orderId} ┬À Created automatically after seller acceptance. No checkout or payment step.'**
  String orderCreatedAfterAcceptance(String orderId);

  /// No description provided for @productQuantitySummary.
  ///
  /// In en, this message translates to:
  /// **'{product} ┬À {quantity} units'**
  String productQuantitySummary(String product, int quantity);

  /// No description provided for @protectedPriceOrderTotals.
  ///
  /// In en, this message translates to:
  /// **'Protected unit price {unitPrice} ┬À Order total {total} ┬À Free delivery'**
  String protectedPriceOrderTotals(String unitPrice, String total);

  /// No description provided for @sellerLocationSummary.
  ///
  /// In en, this message translates to:
  /// **'Seller: {seller} ┬À {location}'**
  String sellerLocationSummary(String seller, String location);

  /// No description provided for @nextPreparing.
  ///
  /// In en, this message translates to:
  /// **'Next: Preparing'**
  String get nextPreparing;

  /// No description provided for @sellerPreparingOrder.
  ///
  /// In en, this message translates to:
  /// **'Your seller is preparing your order. You will receive an update when it is ready for delivery or pickup.'**
  String get sellerPreparingOrder;

  /// No description provided for @trackDelivery.
  ///
  /// In en, this message translates to:
  /// **'Track delivery'**
  String get trackDelivery;

  /// No description provided for @pickupTracking.
  ///
  /// In en, this message translates to:
  /// **'Pickup tracking'**
  String get pickupTracking;

  /// No description provided for @orderTracking.
  ///
  /// In en, this message translates to:
  /// **'Order tracking'**
  String get orderTracking;

  /// No description provided for @preparingPickupSelected.
  ///
  /// In en, this message translates to:
  /// **'Preparing ┬À Pickup selected'**
  String get preparingPickupSelected;

  /// No description provided for @preparingDeliverySelected.
  ///
  /// In en, this message translates to:
  /// **'Preparing ┬À Delivery selected'**
  String get preparingDeliverySelected;

  /// No description provided for @orderIdProductQuantity.
  ///
  /// In en, this message translates to:
  /// **'{orderId} ┬À {product} ┬À {quantity} units'**
  String orderIdProductQuantity(String orderId, String product, int quantity);

  /// No description provided for @protectedTotalAtLocation.
  ///
  /// In en, this message translates to:
  /// **'Protected total {total} ┬À {location}'**
  String protectedTotalAtLocation(String total, String location);

  /// No description provided for @pickupCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup code ┬À {code}'**
  String pickupCodeLabel(String code);

  /// No description provided for @pickupCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Share this code only at handover. Collect within the agreed seller opening hours.'**
  String get pickupCodeInstructions;

  /// No description provided for @orderTimeline.
  ///
  /// In en, this message translates to:
  /// **'Order timeline'**
  String get orderTimeline;

  /// No description provided for @targetReachedTimeline.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Target Reached ┬À Both targets satisfied'**
  String get targetReachedTimeline;

  /// No description provided for @sellerConfirmedTimeline.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Seller Confirmed ┬À Stock reserved'**
  String get sellerConfirmedTimeline;

  /// No description provided for @orderConfirmedTimeline.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Order Confirmed ┬À Created automatically'**
  String get orderConfirmedTimeline;

  /// No description provided for @preparingTimeline.
  ///
  /// In en, this message translates to:
  /// **'ÔùÅ Preparing ┬À Seller packing units'**
  String get preparingTimeline;

  /// No description provided for @outForDeliveryTimeline.
  ///
  /// In en, this message translates to:
  /// **'Ôùï Out for delivery / Ready for collection'**
  String get outForDeliveryTimeline;

  /// No description provided for @completedTimeline.
  ///
  /// In en, this message translates to:
  /// **'Ôùï Completed ┬À After receipt confirmation'**
  String get completedTimeline;

  /// No description provided for @confirmCollectedComplete.
  ///
  /// In en, this message translates to:
  /// **'Confirm collected and complete'**
  String get confirmCollectedComplete;

  /// No description provided for @confirmDeliveredComplete.
  ///
  /// In en, this message translates to:
  /// **'Confirm delivered and complete'**
  String get confirmDeliveredComplete;

  /// No description provided for @orderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get orderCompleted;

  /// No description provided for @deliveredCollectedCompleted.
  ///
  /// In en, this message translates to:
  /// **'Delivered / Collected ÔåÆ Completed'**
  String get deliveredCollectedCompleted;

  /// No description provided for @orderReceiptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{orderId} ┬À Receipt confirmed. Your order is complete.'**
  String orderReceiptConfirmed(String orderId);

  /// No description provided for @yourOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'Your order summary'**
  String get yourOrderSummary;

  /// No description provided for @productUnitPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'{product} ┬À {quantity} ├ù {unitPrice}'**
  String productUnitPriceSummary(
    String product,
    int quantity,
    String unitPrice,
  );

  /// No description provided for @totalAndSavings.
  ///
  /// In en, this message translates to:
  /// **'Total {total} ┬À Saved {savings}'**
  String totalAndSavings(String total, String savings);

  /// No description provided for @orderRecordNotReceipt.
  ///
  /// In en, this message translates to:
  /// **'This is an order record, not a payment receipt.'**
  String get orderRecordNotReceipt;

  /// No description provided for @everyStepComplete.
  ///
  /// In en, this message translates to:
  /// **'Every step complete'**
  String get everyStepComplete;

  /// No description provided for @orderLifecycleCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Forming ÔåÆ Target Reached\nÔ£ô Awaiting Seller ÔåÆ Seller Confirmed\nÔ£ô Order Confirmed ÔåÆ Preparing\nÔ£ô Delivered/Collected ÔåÆ Completed'**
  String get orderLifecycleCompleteSummary;

  /// No description provided for @feedbackFormOpened.
  ///
  /// In en, this message translates to:
  /// **'Feedback form opened.'**
  String get feedbackFormOpened;

  /// No description provided for @rateProductAndSeller.
  ///
  /// In en, this message translates to:
  /// **'Rate product and seller'**
  String get rateProductAndSeller;

  /// No description provided for @backToMyOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to my orders'**
  String get backToMyOrders;

  /// No description provided for @orderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummaryTitle;

  /// No description provided for @orderIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Order {orderId}'**
  String orderIdLabel(String orderId);

  /// No description provided for @protectedOrderPrice.
  ///
  /// In en, this message translates to:
  /// **'Your protected order price'**
  String get protectedOrderPrice;

  /// No description provided for @unitPriceCalculation.
  ///
  /// In en, this message translates to:
  /// **'{quantity} units ├ù {unitPrice} = {total}'**
  String unitPriceCalculation(int quantity, String unitPrice, String total);

  /// No description provided for @originalAndSavings.
  ///
  /// In en, this message translates to:
  /// **'Original: {original} ┬À Savings: {savings}'**
  String originalAndSavings(String original, String savings);

  /// No description provided for @deliveryFreeOrPickup.
  ///
  /// In en, this message translates to:
  /// **'Delivery: free, or pickup in {location}'**
  String deliveryFreeOrPickup(String location);

  /// No description provided for @orderCreatedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Order created automatically'**
  String get orderCreatedAutomatically;

  /// No description provided for @orderCreatedPolicy.
  ///
  /// In en, this message translates to:
  /// **'Seller acceptance creates one order per buyer. CoDeal never processes payments. Buyers pay sellers outside CoDeal.'**
  String get orderCreatedPolicy;

  /// No description provided for @viewConfirmedOrder.
  ///
  /// In en, this message translates to:
  /// **'View confirmed order'**
  String get viewConfirmedOrder;

  /// No description provided for @sellerGroupNameSummary.
  ///
  /// In en, this message translates to:
  /// **'{seller} ┬À {group}'**
  String sellerGroupNameSummary(String seller, String group);

  /// No description provided for @sellerGroupDetails.
  ///
  /// In en, this message translates to:
  /// **'Seller group details'**
  String get sellerGroupDetails;

  /// No description provided for @joinedGroup.
  ///
  /// In en, this message translates to:
  /// **'Joined group'**
  String get joinedGroup;

  /// No description provided for @availableGroup.
  ///
  /// In en, this message translates to:
  /// **'Available group'**
  String get availableGroup;

  /// No description provided for @createYourGroup.
  ///
  /// In en, this message translates to:
  /// **'Create your group'**
  String get createYourGroup;

  /// No description provided for @groupCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Created \"{group}\"!'**
  String groupCreatedSuccess(String group);

  /// No description provided for @nextDealHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your next deal is out there.'**
  String get nextDealHeadline;

  /// No description provided for @nextDealSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore promotions and find something worth sharing.'**
  String get nextDealSubtitle;

  /// No description provided for @inviteYourPeople.
  ///
  /// In en, this message translates to:
  /// **'Invite your people'**
  String get inviteYourPeople;

  /// No description provided for @shareGroup.
  ///
  /// In en, this message translates to:
  /// **'Share group'**
  String get shareGroup;

  /// No description provided for @greatSoundShared.
  ///
  /// In en, this message translates to:
  /// **'Great sound is\nbetter shared.'**
  String get greatSoundShared;

  /// No description provided for @moreUnitsReachTier.
  ///
  /// In en, this message translates to:
  /// **'{remaining} more committed units reach the {target}-unit tier at {price} per unit.'**
  String moreUnitsReachTier(int remaining, int target, String price);

  /// No description provided for @groupTierPrice.
  ///
  /// In en, this message translates to:
  /// **'{target}+ group units ┬À {price} / unit'**
  String groupTierPrice(int target, String price);

  /// No description provided for @groupPeopleGoalUnits.
  ///
  /// In en, this message translates to:
  /// **'{people} people ┬À goal {targetPeople} ┬À {committed}/{targetUnits} units'**
  String groupPeopleGoalUnits(
    int people,
    int targetPeople,
    int committed,
    int targetUnits,
  );

  /// No description provided for @groupInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Your group invite link'**
  String get groupInviteLink;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied to clipboard!'**
  String get inviteLinkCopied;

  /// No description provided for @orInviteWith.
  ///
  /// In en, this message translates to:
  /// **'Or invite with'**
  String get orInviteWith;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @openingMessages.
  ///
  /// In en, this message translates to:
  /// **'Opening Messages...'**
  String get openingMessages;

  /// No description provided for @openingEmail.
  ///
  /// In en, this message translates to:
  /// **'Opening Email...'**
  String get openingEmail;

  /// No description provided for @openingShareOptions.
  ///
  /// In en, this message translates to:
  /// **'Opening share options...'**
  String get openingShareOptions;

  /// No description provided for @groupInvitePolicy.
  ///
  /// In en, this message translates to:
  /// **'Both targets are required. Buyers settle directly with sellers outside CoDeal.'**
  String get groupInvitePolicy;

  /// No description provided for @saveAmountPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Save {price}/unit'**
  String saveAmountPerUnit(String price);

  /// No description provided for @groupPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'Current tier: {currentPrice} ┬À Target tier: {targetPrice} ┬À Total: {total}'**
  String groupPriceSummary(
    String currentPrice,
    String targetPrice,
    String total,
  );

  /// No description provided for @sellerBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get sellerBusinessDetails;

  /// No description provided for @sellerActivePromotions.
  ///
  /// In en, this message translates to:
  /// **'Active\npromotions'**
  String get sellerActivePromotions;

  /// No description provided for @sellerGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get sellerGroups;

  /// No description provided for @sellerParticipatingBuyers.
  ///
  /// In en, this message translates to:
  /// **'Participating\nbuyers'**
  String get sellerParticipatingBuyers;

  /// No description provided for @businessVerificationState.
  ///
  /// In en, this message translates to:
  /// **'Business verification ┬À {state}'**
  String businessVerificationState(String state);

  /// No description provided for @sellerStartVerification.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get sellerStartVerification;

  /// No description provided for @sellerCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get sellerCategory;

  /// No description provided for @sellerContactSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact support@codeal.example'**
  String get sellerContactSupportEmail;

  /// No description provided for @sellerBusinessWorkspaceSummary.
  ///
  /// In en, this message translates to:
  /// **'Business workspace ┬À {storeName}\nOnly your business\'s promotions appear here.'**
  String sellerBusinessWorkspaceSummary(String storeName);

  /// No description provided for @sellerProfileStoreSaved.
  ///
  /// In en, this message translates to:
  /// **'Store & profile details saved.'**
  String get sellerProfileStoreSaved;

  /// No description provided for @sellerEditProfileAndStore.
  ///
  /// In en, this message translates to:
  /// **'Edit profile & store'**
  String get sellerEditProfileAndStore;

  /// No description provided for @sellerPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get sellerPersonalDetails;

  /// No description provided for @sellerStoreDetails.
  ///
  /// In en, this message translates to:
  /// **'Store details'**
  String get sellerStoreDetails;

  /// No description provided for @sellerStoreName.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get sellerStoreName;

  /// No description provided for @sellerDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sellerDescription;

  /// No description provided for @sellerWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get sellerWebsite;

  /// No description provided for @sellerStoreAddress.
  ///
  /// In en, this message translates to:
  /// **'Store address'**
  String get sellerStoreAddress;

  /// No description provided for @sellerCityCommune.
  ///
  /// In en, this message translates to:
  /// **'City / commune'**
  String get sellerCityCommune;

  /// No description provided for @sellerSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get sellerSaveChanges;

  /// No description provided for @sellerBusinessVerified.
  ///
  /// In en, this message translates to:
  /// **'Business verified'**
  String get sellerBusinessVerified;

  /// No description provided for @sellerVerifiedBusiness.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get sellerVerifiedBusiness;

  /// No description provided for @sellerPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending verification'**
  String get sellerPendingVerification;

  /// No description provided for @sellerVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get sellerVerifiedBadge;

  /// No description provided for @sellerBusinessIsVerified.
  ///
  /// In en, this message translates to:
  /// **'Your business is verified'**
  String get sellerBusinessIsVerified;

  /// No description provided for @sellerApprovalDate.
  ///
  /// In en, this message translates to:
  /// **'22 Oct, 09:00'**
  String get sellerApprovalDate;

  /// No description provided for @sellerApprovedDescription.
  ///
  /// In en, this message translates to:
  /// **'Approved {date}. Your store now shows a verified-business badge.'**
  String sellerApprovedDescription(String date);

  /// No description provided for @sellerApplicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Application #{applicationId}\n{address}\n{email}'**
  String sellerApplicationDetails(
    String applicationId,
    String address,
    String email,
  );

  /// No description provided for @sellerDocumentsVerified.
  ///
  /// In en, this message translates to:
  /// **'Business registration ┬À verified\nRepresentative ID ┬À verified\nAddress proof ┬À verified'**
  String get sellerDocumentsVerified;

  /// No description provided for @sellerWhatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next?'**
  String get sellerWhatHappensNext;

  /// No description provided for @sellerVerifiedNextSteps.
  ///
  /// In en, this message translates to:
  /// **'You can publish promotions and accept group orders. Keep your details current; material changes may require another review.'**
  String get sellerVerifiedNextSteps;

  /// No description provided for @sellerGoToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to seller dashboard'**
  String get sellerGoToDashboard;

  /// No description provided for @sellerUpdateVerificationDetails.
  ///
  /// In en, this message translates to:
  /// **'Update verification details'**
  String get sellerUpdateVerificationDetails;

  /// No description provided for @sellerUpdateDocuments.
  ///
  /// In en, this message translates to:
  /// **'Update documents'**
  String get sellerUpdateDocuments;

  /// No description provided for @sellerChangesRequired.
  ///
  /// In en, this message translates to:
  /// **'CHANGES REQUIRED'**
  String get sellerChangesRequired;

  /// No description provided for @sellerDocumentNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'One document needs attention'**
  String get sellerDocumentNeedsAttention;

  /// No description provided for @sellerAddressDocumentUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your address document is not readable. Upload a clearer copy with the full business address and issue date visible.'**
  String get sellerAddressDocumentUnreadable;

  /// No description provided for @sellerDocumentsAcceptedWithAddressIssue.
  ///
  /// In en, this message translates to:
  /// **'Business registration ┬À accepted\nRepresentative ID ┬À accepted\nAddress proof ┬À replace blurry image'**
  String get sellerDocumentsAcceptedWithAddressIssue;

  /// No description provided for @sellerReplaceAddressProof.
  ///
  /// In en, this message translates to:
  /// **'Replace address proof'**
  String get sellerReplaceAddressProof;

  /// No description provided for @sellerVerificationSupportContacted.
  ///
  /// In en, this message translates to:
  /// **'Verification support contacted.'**
  String get sellerVerificationSupportContacted;

  /// No description provided for @sellerContactVerificationSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact verification support'**
  String get sellerContactVerificationSupport;

  /// No description provided for @sellerBusinessVerification.
  ///
  /// In en, this message translates to:
  /// **'Business verification'**
  String get sellerBusinessVerification;

  /// No description provided for @sellerVerificationStepsDetails.
  ///
  /// In en, this message translates to:
  /// **'1 Business details ÔåÆ 2 Documents ÔåÆ 3 Review'**
  String get sellerVerificationStepsDetails;

  /// No description provided for @sellerBuildTrust.
  ///
  /// In en, this message translates to:
  /// **'Build trust with every group.'**
  String get sellerBuildTrust;

  /// No description provided for @sellerVerificationIntro.
  ///
  /// In en, this message translates to:
  /// **'Your legal business information is used to verify your store. Required fields are marked *.'**
  String get sellerVerificationIntro;

  /// No description provided for @sellerLegalBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Legal business name *'**
  String get sellerLegalBusinessName;

  /// No description provided for @sellerBusinessType.
  ///
  /// In en, this message translates to:
  /// **'Business type *'**
  String get sellerBusinessType;

  /// No description provided for @sellerRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number *'**
  String get sellerRegistrationNumber;

  /// No description provided for @sellerTaxId.
  ///
  /// In en, this message translates to:
  /// **'Tax identification number *'**
  String get sellerTaxId;

  /// No description provided for @sellerRegisteredAddress.
  ///
  /// In en, this message translates to:
  /// **'Registered address *'**
  String get sellerRegisteredAddress;

  /// No description provided for @sellerBusinessEmail.
  ///
  /// In en, this message translates to:
  /// **'Business email *'**
  String get sellerBusinessEmail;

  /// No description provided for @sellerBusinessPhone.
  ///
  /// In en, this message translates to:
  /// **'Business phone *'**
  String get sellerBusinessPhone;

  /// No description provided for @sellerRetailer.
  ///
  /// In en, this message translates to:
  /// **'Registered retailer'**
  String get sellerRetailer;

  /// No description provided for @sellerWholesaler.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler'**
  String get sellerWholesaler;

  /// No description provided for @sellerManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get sellerManufacturer;

  /// No description provided for @sellerContinueToDocuments.
  ///
  /// In en, this message translates to:
  /// **'Continue to documents'**
  String get sellerContinueToDocuments;

  /// No description provided for @sellerSaveAndFinishLater.
  ///
  /// In en, this message translates to:
  /// **'Save and finish later'**
  String get sellerSaveAndFinishLater;

  /// No description provided for @sellerSubmitForVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get sellerSubmitForVerification;

  /// No description provided for @sellerUploadAddressProofToContinue.
  ///
  /// In en, this message translates to:
  /// **'Upload address proof to continue'**
  String get sellerUploadAddressProofToContinue;

  /// No description provided for @sellerBusinessDocuments.
  ///
  /// In en, this message translates to:
  /// **'Business documents'**
  String get sellerBusinessDocuments;

  /// No description provided for @sellerVerificationStepsDocuments.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Details ÔåÆ 2 Documents ÔåÆ 3 Review'**
  String get sellerVerificationStepsDocuments;

  /// No description provided for @sellerVerifyBusiness.
  ///
  /// In en, this message translates to:
  /// **'Verify your business.'**
  String get sellerVerifyBusiness;

  /// No description provided for @sellerDocumentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Use clear, complete documents that match your business name and registered address.'**
  String get sellerDocumentsIntro;

  /// No description provided for @sellerBusinessRegistrationDocument.
  ///
  /// In en, this message translates to:
  /// **'Business registration *'**
  String get sellerBusinessRegistrationDocument;

  /// No description provided for @sellerUploadedFileSummary.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Uploaded ┬À {format} ┬À {size}'**
  String sellerUploadedFileSummary(String format, String size);

  /// No description provided for @sellerCommercialRegisterHelp.
  ///
  /// In en, this message translates to:
  /// **'Commercial register ┬À all pages visible'**
  String get sellerCommercialRegisterHelp;

  /// No description provided for @sellerReplaceDocument.
  ///
  /// In en, this message translates to:
  /// **'Replace document'**
  String get sellerReplaceDocument;

  /// No description provided for @sellerRegistrationFileSelected.
  ///
  /// In en, this message translates to:
  /// **'Business registration file selected.'**
  String get sellerRegistrationFileSelected;

  /// No description provided for @sellerRepresentativeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Representative identity *'**
  String get sellerRepresentativeIdentity;

  /// No description provided for @sellerGovernmentIdHelp.
  ///
  /// In en, this message translates to:
  /// **'Government-issued ID ┬À front and back'**
  String get sellerGovernmentIdHelp;

  /// No description provided for @sellerRepresentativeFileSelected.
  ///
  /// In en, this message translates to:
  /// **'Representative ID file selected.'**
  String get sellerRepresentativeFileSelected;

  /// No description provided for @sellerAddressProof.
  ///
  /// In en, this message translates to:
  /// **'Proof of business address *'**
  String get sellerAddressProof;

  /// No description provided for @sellerAddressProofHelp.
  ///
  /// In en, this message translates to:
  /// **'Utility bill or lease ┬À issued within 3 months'**
  String get sellerAddressProofHelp;

  /// No description provided for @sellerAddressProofUploaded.
  ///
  /// In en, this message translates to:
  /// **'Ô£ô Uploaded ┬À PDF ┬À 0.9 MB'**
  String get sellerAddressProofUploaded;

  /// No description provided for @sellerUploadRequired.
  ///
  /// In en, this message translates to:
  /// **'Upload required'**
  String get sellerUploadRequired;

  /// No description provided for @sellerReplaceAddressDocument.
  ///
  /// In en, this message translates to:
  /// **'Replace address document'**
  String get sellerReplaceAddressDocument;

  /// No description provided for @sellerUploadAddressDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload address document'**
  String get sellerUploadAddressDocument;

  /// No description provided for @sellerAcceptedFileTypes.
  ///
  /// In en, this message translates to:
  /// **'Accepted: PDF, JPG or PNG ┬À up to 10 MB per document'**
  String get sellerAcceptedFileTypes;

  /// No description provided for @sellerConfirmDetailsAccurate.
  ///
  /// In en, this message translates to:
  /// **'I confirm these details are accurate.'**
  String get sellerConfirmDetailsAccurate;

  /// No description provided for @sellerDocumentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Documents are shared only with the verification team and are not visible on your public store profile.'**
  String get sellerDocumentPrivacy;

  /// No description provided for @sellerVerificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Verification status'**
  String get sellerVerificationStatus;

  /// No description provided for @sellerInReview.
  ///
  /// In en, this message translates to:
  /// **'IN REVIEW'**
  String get sellerInReview;

  /// No description provided for @sellerApplicationInReview.
  ///
  /// In en, this message translates to:
  /// **'Your application is in review'**
  String get sellerApplicationInReview;

  /// No description provided for @sellerSubmittedReviewPending.
  ///
  /// In en, this message translates to:
  /// **'Submitted just now. You do not need to resubmit while the review is pending.'**
  String get sellerSubmittedReviewPending;

  /// No description provided for @sellerDocumentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Business registration ┬À received\nRepresentative ID ┬À received\nAddress proof ┬À received'**
  String get sellerDocumentsReceived;

  /// No description provided for @sellerReviewCompletedNextSteps.
  ///
  /// In en, this message translates to:
  /// **'We will notify you when the review is complete. Your store remains unverified until approval. You can keep preparing promotions as drafts.'**
  String get sellerReviewCompletedNextSteps;

  /// No description provided for @sellerBackToBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to business profile'**
  String get sellerBackToBusinessProfile;

  /// No description provided for @adminDashboardLabel.
  ///
  /// In en, this message translates to:
  /// **'ADMIN DASHBOARD'**
  String get adminDashboardLabel;

  /// No description provided for @adminMarketManagement.
  ///
  /// In en, this message translates to:
  /// **'MARKETPLACE MANAGEMENT'**
  String get adminMarketManagement;

  /// No description provided for @adminWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String adminWelcome(String name);

  /// No description provided for @adminHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your buyers, sellers and marketplace promotions.'**
  String get adminHomeDescription;

  /// No description provided for @adminNameFallback.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminNameFallback;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Marketplace overview'**
  String get adminOverview;

  /// No description provided for @adminAccountStatistics.
  ///
  /// In en, this message translates to:
  /// **'Account statistics'**
  String get adminAccountStatistics;

  /// No description provided for @adminTotalBuyers.
  ///
  /// In en, this message translates to:
  /// **'Total buyers'**
  String get adminTotalBuyers;

  /// No description provided for @adminTotalSellers.
  ///
  /// In en, this message translates to:
  /// **'Total sellers'**
  String get adminTotalSellers;

  /// No description provided for @adminTotalAccounts.
  ///
  /// In en, this message translates to:
  /// **'Total accounts'**
  String get adminTotalAccounts;

  /// No description provided for @adminSuspendedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Suspended accounts'**
  String get adminSuspendedAccounts;

  /// No description provided for @adminQuickManagement.
  ///
  /// In en, this message translates to:
  /// **'Quick management'**
  String get adminQuickManagement;

  /// No description provided for @adminChooseManagementSection.
  ///
  /// In en, this message translates to:
  /// **'Choose a section to manage'**
  String get adminChooseManagementSection;

  /// No description provided for @adminManageBuyers.
  ///
  /// In en, this message translates to:
  /// **'Manage buyers'**
  String get adminManageBuyers;

  /// No description provided for @adminManageCustomersDescription.
  ///
  /// In en, this message translates to:
  /// **'View and manage customer accounts'**
  String get adminManageCustomersDescription;

  /// No description provided for @adminManageSellers.
  ///
  /// In en, this message translates to:
  /// **'Manage sellers'**
  String get adminManageSellers;

  /// No description provided for @adminManageSellersDescription.
  ///
  /// In en, this message translates to:
  /// **'View and manage seller accounts'**
  String get adminManageSellersDescription;

  /// No description provided for @adminManagePromotions.
  ///
  /// In en, this message translates to:
  /// **'Manage promotions'**
  String get adminManagePromotions;

  /// No description provided for @adminManagePromotionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and moderate listings'**
  String get adminManagePromotionsDescription;

  /// No description provided for @adminSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get adminSignOutConfirm;

  /// No description provided for @adminLoadDashboardError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load dashboard statistics.'**
  String get adminLoadDashboardError;

  /// No description provided for @adminLoadAccountsError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load accounts. Check Firebase permissions.'**
  String get adminLoadAccountsError;

  /// No description provided for @adminAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and manage {accountType} accounts.'**
  String adminAccountsSubtitle(String accountType);

  /// No description provided for @adminSearchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search accounts...'**
  String get adminSearchAccounts;

  /// No description provided for @adminAccountsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} accounts found'**
  String adminAccountsFound(int count);

  /// No description provided for @adminNoAccountsFound.
  ///
  /// In en, this message translates to:
  /// **'No accounts found.'**
  String get adminNoAccountsFound;

  /// No description provided for @adminSuspendAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Suspend account?'**
  String get adminSuspendAccountQuestion;

  /// No description provided for @adminReactivateAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reactivate account?'**
  String get adminReactivateAccountQuestion;

  /// No description provided for @adminConfirmSuspendAccount.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to suspend {name}?'**
  String adminConfirmSuspendAccount(String name);

  /// No description provided for @adminConfirmRestoreAccount.
  ///
  /// In en, this message translates to:
  /// **'Do you want to restore access for {name}?'**
  String adminConfirmRestoreAccount(String name);

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminSuspend;

  /// No description provided for @adminReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get adminReactivate;

  /// No description provided for @adminAccountSuspendedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account suspended successfully.'**
  String get adminAccountSuspendedSuccess;

  /// No description provided for @adminAccountReactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account reactivated successfully.'**
  String get adminAccountReactivatedSuccess;

  /// No description provided for @adminUnableToUpdateAccount.
  ///
  /// In en, this message translates to:
  /// **'Unable to update account: {error}'**
  String adminUnableToUpdateAccount(String error);

  /// No description provided for @adminAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get adminAccountDetails;

  /// No description provided for @adminPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get adminPhone;

  /// No description provided for @adminRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get adminRole;

  /// No description provided for @adminCommune.
  ///
  /// In en, this message translates to:
  /// **'Commune'**
  String get adminCommune;

  /// No description provided for @adminStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get adminStore;

  /// No description provided for @adminStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminStatus;

  /// No description provided for @adminNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get adminNotProvided;

  /// No description provided for @adminUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get adminUnknownUser;

  /// No description provided for @adminDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get adminDetails;

  /// No description provided for @adminUnableToLoadPromotions.
  ///
  /// In en, this message translates to:
  /// **'Unable to load promotions. Check Firebase permissions.'**
  String get adminUnableToLoadPromotions;

  /// No description provided for @adminPromotionPausedBySeller.
  ///
  /// In en, this message translates to:
  /// **'This promotion was paused by its seller.'**
  String get adminPromotionPausedBySeller;

  /// No description provided for @adminHidePromotionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Hide promotion?'**
  String get adminHidePromotionQuestion;

  /// No description provided for @adminRestorePromotionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restore promotion?'**
  String get adminRestorePromotionQuestion;

  /// No description provided for @adminPromotionHiddenExplanation.
  ///
  /// In en, this message translates to:
  /// **'This promotion will no longer be available to buyers.'**
  String get adminPromotionHiddenExplanation;

  /// No description provided for @adminPromotionRestoredExplanation.
  ///
  /// In en, this message translates to:
  /// **'This promotion will become visible again.'**
  String get adminPromotionRestoredExplanation;

  /// No description provided for @adminHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get adminHide;

  /// No description provided for @adminRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get adminRestore;

  /// No description provided for @adminPromotionHiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Promotion hidden successfully.'**
  String get adminPromotionHiddenSuccess;

  /// No description provided for @adminPromotionRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Promotion restored successfully.'**
  String get adminPromotionRestoredSuccess;

  /// No description provided for @adminUnableToUpdatePromotion.
  ///
  /// In en, this message translates to:
  /// **'Unable to update promotion: {error}'**
  String adminUnableToUpdatePromotion(String error);

  /// No description provided for @adminPromotionsManagement.
  ///
  /// In en, this message translates to:
  /// **'Promotions Management'**
  String get adminPromotionsManagement;

  /// No description provided for @adminReviewPromotionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and manage marketplace listings.'**
  String get adminReviewPromotionsSubtitle;

  /// No description provided for @adminNoPromotions.
  ///
  /// In en, this message translates to:
  /// **'No promotions available.'**
  String get adminNoPromotions;

  /// No description provided for @adminUnknownPromotion.
  ///
  /// In en, this message translates to:
  /// **'Untitled promotion'**
  String get adminUnknownPromotion;

  /// No description provided for @adminUnknownSeller.
  ///
  /// In en, this message translates to:
  /// **'Unknown seller'**
  String get adminUnknownSeller;

  /// No description provided for @adminSellerValue.
  ///
  /// In en, this message translates to:
  /// **'Seller: {seller}'**
  String adminSellerValue(String seller);

  /// No description provided for @adminCategoryValue.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String adminCategoryValue(String category);

  /// No description provided for @adminHiddenByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Hidden by admin'**
  String get adminHiddenByAdmin;

  /// No description provided for @adminPausedBySeller.
  ///
  /// In en, this message translates to:
  /// **'Paused by seller'**
  String get adminPausedBySeller;

  /// No description provided for @adminPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get adminPublished;

  /// No description provided for @adminBuyerManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Buyers Management'**
  String get adminBuyerManagementTitle;

  /// No description provided for @adminSellerManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Sellers Management'**
  String get adminSellerManagementTitle;

  /// No description provided for @adminSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminSuspended;

  /// No description provided for @adminOtherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get adminOtherCategory;

  /// No description provided for @adminOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverviewTab;

  /// No description provided for @adminBuyersTab.
  ///
  /// In en, this message translates to:
  /// **'Buyers'**
  String get adminBuyersTab;

  /// No description provided for @adminSellersTab.
  ///
  /// In en, this message translates to:
  /// **'Sellers'**
  String get adminSellersTab;

  /// No description provided for @adminPromotionsTab.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get adminPromotionsTab;

  /// No description provided for @onboardingFindDeal.
  ///
  /// In en, this message translates to:
  /// **'Find your next great deal'**
  String get onboardingFindDeal;

  /// No description provided for @onboardingHeadphonesName.
  ///
  /// In en, this message translates to:
  /// **'Soundcore Q45 Headphones'**
  String get onboardingHeadphonesName;

  /// No description provided for @onboardingExampleSeller.
  ///
  /// In en, this message translates to:
  /// **'Verdant Market ┬À Alger Centre, Alger'**
  String get onboardingExampleSeller;

  /// No description provided for @onboardingTierUnits.
  ///
  /// In en, this message translates to:
  /// **'{count}+ units'**
  String onboardingTierUnits(int count);

  /// No description provided for @onboardingTierSummary.
  ///
  /// In en, this message translates to:
  /// **'Total group {total} ┬À Unit {price} ┬À Save {saving}'**
  String onboardingTierSummary(int total, String price, String saving);

  /// No description provided for @onboardingOneUnit.
  ///
  /// In en, this message translates to:
  /// **'1 unit'**
  String get onboardingOneUnit;

  /// No description provided for @onboardingBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get onboardingBuyNow;

  /// No description provided for @onboardingJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get onboardingJoin;

  /// No description provided for @onboardingEverydayTote.
  ///
  /// In en, this message translates to:
  /// **'Everyday Canvas Tote'**
  String get onboardingEverydayTote;

  /// No description provided for @onboardingToteTier.
  ///
  /// In en, this message translates to:
  /// **'6+ group units ┬À {price} / unit'**
  String onboardingToteTier(String price);

  /// No description provided for @onboardingMembersUnits.
  ///
  /// In en, this message translates to:
  /// **'{members} members ┬À {units}/{target} units'**
  String onboardingMembersUnits(int members, int units, int target);

  /// No description provided for @onboardingGroupPriceExplanation.
  ///
  /// In en, this message translates to:
  /// **'You buy 1 unit. Together, {units} units unlock {price} per unit for everyone.'**
  String onboardingGroupPriceExplanation(int units, String price);

  /// No description provided for @onboardingMorePeople.
  ///
  /// In en, this message translates to:
  /// **'More people. Less to pay.'**
  String get onboardingMorePeople;

  /// No description provided for @onboardingBuyTogether.
  ///
  /// In en, this message translates to:
  /// **'Buy together to save more'**
  String get onboardingBuyTogether;

  /// No description provided for @onboardingWeekendToteCircle.
  ///
  /// In en, this message translates to:
  /// **'Weekend tote circle'**
  String get onboardingWeekendToteCircle;

  /// No description provided for @onboardingOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get onboardingOnTheWay;

  /// No description provided for @onboardingGroupTargetReached.
  ///
  /// In en, this message translates to:
  /// **'Group target reached'**
  String get onboardingGroupTargetReached;

  /// No description provided for @onboardingCommittedUnits.
  ///
  /// In en, this message translates to:
  /// **'{committed} of {target} units committed'**
  String onboardingCommittedUnits(int committed, int target);

  /// No description provided for @onboardingSellerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Seller confirmed'**
  String get onboardingSellerConfirmed;

  /// No description provided for @onboardingOrderBeingPrepared.
  ///
  /// In en, this message translates to:
  /// **'Your order is being prepared'**
  String get onboardingOrderBeingPrepared;

  /// No description provided for @onboardingOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get onboardingOutForDelivery;

  /// No description provided for @onboardingFollowOrder.
  ///
  /// In en, this message translates to:
  /// **'Follow your order in My Groups'**
  String get onboardingFollowOrder;

  /// No description provided for @profileSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your profile has been saved.'**
  String get profileSavedSuccess;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profile.'**
  String get profileLoadError;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get yourLocation;

  /// No description provided for @buyerNoDealsFound.
  ///
  /// In en, this message translates to:
  /// **'No deals found'**
  String get buyerNoDealsFound;

  /// No description provided for @buyerChangeSearchOrFilters.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters.'**
  String get buyerChangeSearchOrFilters;

  /// No description provided for @buyerUnableToLoadDeals.
  ///
  /// In en, this message translates to:
  /// **'Unable to load deals'**
  String get buyerUnableToLoadDeals;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @locationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load locations. Please try again.'**
  String get locationLoadError;

  /// No description provided for @communeLabel.
  ///
  /// In en, this message translates to:
  /// **'Commune'**
  String get communeLabel;

  /// No description provided for @selectWilaya.
  ///
  /// In en, this message translates to:
  /// **'Select your wilaya'**
  String get selectWilaya;

  /// No description provided for @selectCommune.
  ///
  /// In en, this message translates to:
  /// **'Select your commune'**
  String get selectCommune;

  /// No description provided for @selectWilayaFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a wilaya first'**
  String get selectWilayaFirst;

  /// No description provided for @buyerRequestParticipantsRequired.
  ///
  /// In en, this message translates to:
  /// **'At least two participants are required.'**
  String get buyerRequestParticipantsRequired;

  /// No description provided for @buyerRequestValidInitialQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid initial quantity.'**
  String get buyerRequestValidInitialQuantity;

  /// No description provided for @buyerRequestQuantityExceedsTarget.
  ///
  /// In en, this message translates to:
  /// **'Your quantity cannot exceed the group target.'**
  String get buyerRequestQuantityExceedsTarget;

  /// No description provided for @buyerRequestFutureDeadline.
  ///
  /// In en, this message translates to:
  /// **'Please select a future deadline.'**
  String get buyerRequestFutureDeadline;

  /// No description provided for @buyerRequestPublishedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Buyer request published successfully!'**
  String get buyerRequestPublishedSuccess;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @conditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Like New'**
  String get conditionLikeNew;

  /// No description provided for @conditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// No description provided for @continueToGroupSetup.
  ///
  /// In en, this message translates to:
  /// **'Continue to group setup'**
  String get continueToGroupSetup;

  /// No description provided for @buyerRequestParticipantsStep.
  ///
  /// In en, this message translates to:
  /// **'Participants and quantity'**
  String get buyerRequestParticipantsStep;

  /// No description provided for @buyerRequestSetExactGroupSize.
  ///
  /// In en, this message translates to:
  /// **'Set an exact group size.'**
  String get buyerRequestSetExactGroupSize;

  /// No description provided for @buyerRequestCapacityExplanation.
  ///
  /// In en, this message translates to:
  /// **'Exact participant capacity AND target units must both be reached. Count people and units separately.'**
  String get buyerRequestCapacityExplanation;

  /// No description provided for @buyerRequestParticipantGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Participant goal ┬À separate from units'**
  String get buyerRequestParticipantGoalHint;

  /// No description provided for @buyerRequestCommittedQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Your committed quantity ┬À units'**
  String get buyerRequestCommittedQuantityHint;

  /// No description provided for @buyerRequestTargetQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Target total group quantity ┬À units'**
  String get buyerRequestTargetQuantityHint;

  /// No description provided for @quantityUnits.
  ///
  /// In en, this message translates to:
  /// **'{quantity} units'**
  String quantityUnits(int quantity);

  /// No description provided for @buyerRequestWilayaLabel.
  ///
  /// In en, this message translates to:
  /// **'Wilaya for this publication'**
  String get buyerRequestWilayaLabel;

  /// No description provided for @enterWilayaHint.
  ///
  /// In en, this message translates to:
  /// **'Enter wilaya'**
  String get enterWilayaHint;

  /// No description provided for @buyerRequestCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City / commune for this publication'**
  String get buyerRequestCityLabel;

  /// No description provided for @enterCityOrCommuneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter city or commune'**
  String get enterCityOrCommuneHint;

  /// No description provided for @buyerRequestOfferDelivery.
  ///
  /// In en, this message translates to:
  /// **'Offer delivery for this publication'**
  String get buyerRequestOfferDelivery;

  /// No description provided for @buyerRequestReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get buyerRequestReviewAction;

  /// No description provided for @buyerRequestReviewStep.
  ///
  /// In en, this message translates to:
  /// **'Check before publishing'**
  String get buyerRequestReviewStep;

  /// No description provided for @buyerRequestReadyToCoordinate.
  ///
  /// In en, this message translates to:
  /// **'Ready to coordinate?'**
  String get buyerRequestReadyToCoordinate;

  /// No description provided for @buyerRequestGoalSummary.
  ///
  /// In en, this message translates to:
  /// **'Goal: {participants} participants ┬À 1 person committed'**
  String buyerRequestGoalSummary(int participants);

  /// No description provided for @buyerRequestCommitmentSummary.
  ///
  /// In en, this message translates to:
  /// **'Your commitment: {quantity} units ┬À Target: {target} units'**
  String buyerRequestCommitmentSummary(int quantity, int target);

  /// No description provided for @buyerRequestLocationSummary.
  ///
  /// In en, this message translates to:
  /// **'Location: {city}, {wilaya}'**
  String buyerRequestLocationSummary(String city, String wilaya);

  /// No description provided for @buyerRequestDeadlineSummary.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {deadline}'**
  String buyerRequestDeadlineSummary(String deadline);

  /// No description provided for @buyerRequestWorkspaceLive.
  ///
  /// In en, this message translates to:
  /// **'BUYER WORKSPACE ┬À LIVE'**
  String get buyerRequestWorkspaceLive;

  /// No description provided for @buyerRequestPublishedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your request is published!'**
  String get buyerRequestPublishedHeadline;

  /// No description provided for @buyerRequestPublishedParticipants.
  ///
  /// In en, this message translates to:
  /// **'1 participant ┬À goal {goal} ┬À {quantity}/{target} units committed'**
  String buyerRequestPublishedParticipants(int goal, int quantity, int target);

  /// No description provided for @buyerRequestPublishedExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your request has been saved in CoDeal. Other buyers can discover it and coordinate their quantities.'**
  String get buyerRequestPublishedExplanation;

  /// No description provided for @buyerRequestPublicationReference.
  ///
  /// In en, this message translates to:
  /// **'Publication reference'**
  String get buyerRequestPublicationReference;

  /// No description provided for @backToBuyerWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Back to buyer workspace'**
  String get backToBuyerWorkspace;

  /// No description provided for @leftGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Left group and released committed units.'**
  String get leftGroupSuccess;

  /// No description provided for @cancelGroupQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this group?'**
  String get cancelGroupQuestion;

  /// No description provided for @cancelGroupExplanation.
  ///
  /// In en, this message translates to:
  /// **'This will close the group for everyone. Only the group creator or the promotion seller can cancel it.'**
  String get cancelGroupExplanation;

  /// No description provided for @keepGroup.
  ///
  /// In en, this message translates to:
  /// **'Keep group'**
  String get keepGroup;

  /// No description provided for @cancelGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel group'**
  String get cancelGroupAction;

  /// No description provided for @groupCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Group cancelled by the {actor}.'**
  String groupCancelledBy(String actor);

  /// No description provided for @commitmentIncreaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your commitment has been increased.'**
  String get commitmentIncreaseSuccess;

  /// No description provided for @groupCreatorActor.
  ///
  /// In en, this message translates to:
  /// **'group creator'**
  String get groupCreatorActor;

  /// No description provided for @sellerNameFallback.
  ///
  /// In en, this message translates to:
  /// **'Unknown seller'**
  String get sellerNameFallback;

  /// No description provided for @promotionEndsDate.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String promotionEndsDate(String date);

  /// No description provided for @noActivePromotionsForGroups.
  ///
  /// In en, this message translates to:
  /// **'No active promotions available right now.'**
  String get noActivePromotionsForGroups;

  /// No description provided for @promotionHasNoGroupTiers.
  ///
  /// In en, this message translates to:
  /// **'This promotion has no group quantity tiers.'**
  String get promotionHasNoGroupTiers;

  /// No description provided for @createGroupTagline.
  ///
  /// In en, this message translates to:
  /// **'A little teamwork. A much better price.'**
  String get createGroupTagline;

  /// No description provided for @choosePromotion.
  ///
  /// In en, this message translates to:
  /// **'Choose a promotion'**
  String get choosePromotion;

  /// No description provided for @activePromotionsWithTiersOnly.
  ///
  /// In en, this message translates to:
  /// **'Only active promotions with group tiers and available stock are listed.'**
  String get activePromotionsWithTiersOnly;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameLabel;

  /// No description provided for @selectedGroupPrice.
  ///
  /// In en, this message translates to:
  /// **'Selected group price'**
  String get selectedGroupPrice;

  /// No description provided for @targetUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Target units:'**
  String get targetUnitsLabel;

  /// No description provided for @participantCapacitySeparate.
  ///
  /// In en, this message translates to:
  /// **'Participant capacity ┬À separate from units'**
  String get participantCapacitySeparate;

  /// No description provided for @minimumParticipantsValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a goal of at least 2 participants.'**
  String get minimumParticipantsValidation;

  /// No description provided for @yourWilayaForGroup.
  ///
  /// In en, this message translates to:
  /// **'Your wilaya for this group'**
  String get yourWilayaForGroup;

  /// No description provided for @yourCityForGroup.
  ///
  /// In en, this message translates to:
  /// **'Your city for this group'**
  String get yourCityForGroup;

  /// No description provided for @yourPersonalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Your personal quantity'**
  String get yourPersonalQuantity;

  /// No description provided for @groupInitialCommitmentSummary.
  ///
  /// In en, this message translates to:
  /// **'1 member ┬À {quantity}/{target} units ┬À {remaining} more units needed\nYour subtotal: {subtotal} (Conditional on {target} group units.)'**
  String groupInitialCommitmentSummary(
    int quantity,
    int target,
    int remaining,
    String subtotal,
  );

  /// No description provided for @groupDeliverySubtotalSummary.
  ///
  /// In en, this message translates to:
  /// **'{delivery} ┬À Your {quantity} units cost {subtotal} at {target} committed units.'**
  String groupDeliverySubtotalSummary(
    String delivery,
    int quantity,
    String subtotal,
    int target,
  );

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite Friends'**
  String get inviteFriends;

  /// No description provided for @openGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Open Group Chat'**
  String get openGroupChat;

  /// No description provided for @groupCommitmentRules.
  ///
  /// In en, this message translates to:
  /// **'Group Commitment Rules'**
  String get groupCommitmentRules;

  /// No description provided for @groupLifecycleStatus.
  ///
  /// In en, this message translates to:
  /// **'Group Lifecycle Status'**
  String get groupLifecycleStatus;

  /// No description provided for @connectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Connection Help'**
  String get connectionHelp;

  /// No description provided for @joinedGroupWelcome.
  ///
  /// In en, this message translates to:
  /// **'You\'re in! Welcome to {group}. {actor} is included in the totals below.'**
  String joinedGroupWelcome(String group, String actor);

  /// No description provided for @targetReachedBothGoalsMet.
  ///
  /// In en, this message translates to:
  /// **'Target Reached ┬À Both goals met'**
  String get targetReachedBothGoalsMet;

  /// No description provided for @expiredCommitmentsReleased.
  ///
  /// In en, this message translates to:
  /// **'Expired ┬À Commitments released'**
  String get expiredCommitmentsReleased;

  /// No description provided for @cancelledGroupClosed.
  ///
  /// In en, this message translates to:
  /// **'Cancelled ┬À Group closed'**
  String get cancelledGroupClosed;

  /// No description provided for @formingCurrentStep.
  ///
  /// In en, this message translates to:
  /// **'1 Forming ┬À current step'**
  String get formingCurrentStep;

  /// No description provided for @groupLifecycleStages.
  ///
  /// In en, this message translates to:
  /// **'Target Reached ÔåÆ Awaiting Seller ÔåÆ Seller Confirmed ÔåÆ Order Confirmed ÔåÆ Preparing ÔåÆ Delivered/Collected ÔåÆ Completed'**
  String get groupLifecycleStages;

  /// No description provided for @groupDeadlinePolicy.
  ///
  /// In en, this message translates to:
  /// **'If either target is missing at the deadline, the group expires. Seller rejection releases commitments.'**
  String get groupDeadlinePolicy;

  /// No description provided for @deliveryAtLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery available ┬À pickup at {location}.'**
  String deliveryAtLocation(String location);

  /// No description provided for @pickupAtLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup only ┬À collect at {location}.'**
  String pickupAtLocation(String location);

  /// No description provided for @createdByAtLocation.
  ///
  /// In en, this message translates to:
  /// **'Created by {creator} ┬À {location}'**
  String createdByAtLocation(String creator, String location);

  /// No description provided for @committedUnitsOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{committed} / {target} units committed'**
  String committedUnitsOfTarget(int committed, int target);

  /// No description provided for @currentUserName.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String currentUserName(String name);

  /// No description provided for @capacityFullJoiningClosed.
  ///
  /// In en, this message translates to:
  /// **'Capacity full - {participants}/{participantTarget} participants. {committed}/{unitTarget} units committed. {remaining} units still needed. New joining is closed. Existing members may increase quantities.'**
  String capacityFullJoiningClosed(
    int participants,
    int participantTarget,
    int committed,
    int unitTarget,
    int remaining,
  );

  /// No description provided for @increaseMyQuantityAction.
  ///
  /// In en, this message translates to:
  /// **'Increase my quantity ┬À add {quantity} units'**
  String increaseMyQuantityAction(int quantity);

  /// No description provided for @leaveGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Leave group...'**
  String get leaveGroupAction;

  /// No description provided for @openChatAction.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get openChatAction;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'Group members'**
  String get groupMembers;

  /// No description provided for @groupParticipantCapacity.
  ///
  /// In en, this message translates to:
  /// **'{participants} participants ┬À capacity {capacity}'**
  String groupParticipantCapacity(int participants, int capacity);

  /// No description provided for @groupCreatorQuantity.
  ///
  /// In en, this message translates to:
  /// **'Group creator ┬À {quantity} units'**
  String groupCreatorQuantity(int quantity);

  /// No description provided for @quantityPrice.
  ///
  /// In en, this message translates to:
  /// **'{quantity} units ┬À {price}'**
  String quantityPrice(int quantity, String price);

  /// No description provided for @reviewBuyerCommitmentsNote.
  ///
  /// In en, this message translates to:
  /// **'Review buyer commitments and pricing. Accepting the group creates buyer orders; buyers settle outside CoDeal.'**
  String get reviewBuyerCommitmentsNote;

  /// No description provided for @protectedPriceAcceptanceNote.
  ///
  /// In en, this message translates to:
  /// **'Your committed price is protected. Seller acceptance automatically creates orders. Buyers settle outside CoDeal.'**
  String get protectedPriceAcceptanceNote;

  /// No description provided for @groupFormingHeader.
  ///
  /// In en, this message translates to:
  /// **'Group forming'**
  String get groupFormingHeader;

  /// No description provided for @collectingCommitments.
  ///
  /// In en, this message translates to:
  /// **'Collecting commitments'**
  String get collectingCommitments;

  /// No description provided for @groupNeedsTargets.
  ///
  /// In en, this message translates to:
  /// **'{group} is still forming. The group needs {units} units and {participants} participants to reach its goals.'**
  String groupNeedsTargets(String group, int units, int participants);

  /// No description provided for @dealProductName.
  ///
  /// In en, this message translates to:
  /// **'Deal: {product}'**
  String dealProductName(String product);

  /// No description provided for @groupTargetReachedHeader.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get groupTargetReachedHeader;

  /// No description provided for @bothTargetsSatisfiedSummary.
  ///
  /// In en, this message translates to:
  /// **'{group} ┬À Both targets satisfied. {participants} exact participants and {units} committed units.'**
  String bothTargetsSatisfiedSummary(String group, int participants, int units);

  /// No description provided for @bothTargetsJoiningLocked.
  ///
  /// In en, this message translates to:
  /// **'Both targets reached ┬À Joining locked'**
  String get bothTargetsJoiningLocked;

  /// No description provided for @unitPriceLocked.
  ///
  /// In en, this message translates to:
  /// **'{price} / unit locked'**
  String unitPriceLocked(String price);

  /// No description provided for @currentAndTargetUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Current and target: {price}/unit'**
  String currentAndTargetUnitPrice(String price);

  /// No description provided for @finalTierUnitsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Final pricing tier ┬À {units} units remaining'**
  String finalTierUnitsRemaining(int units);

  /// No description provided for @yourGroupTotal.
  ///
  /// In en, this message translates to:
  /// **'Your group total: {total}'**
  String yourGroupTotal(String total);

  /// No description provided for @noChangesAfterGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'No new members or quantity changes after success.'**
  String get noChangesAfterGroupSuccess;

  /// No description provided for @viewSellerResponseStatus.
  ///
  /// In en, this message translates to:
  /// **'View seller response status'**
  String get viewSellerResponseStatus;

  /// No description provided for @groupDetailsBackAction.
  ///
  /// In en, this message translates to:
  /// **'Back to group details'**
  String get groupDetailsBackAction;

  /// No description provided for @awaitingSellerHeader.
  ///
  /// In en, this message translates to:
  /// **'Awaiting seller'**
  String get awaitingSellerHeader;

  /// No description provided for @groupRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Group rules'**
  String get groupRulesTitle;

  /// No description provided for @awaitingSellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Seller'**
  String get awaitingSellerTitle;

  /// No description provided for @sellerCheckingStock.
  ///
  /// In en, this message translates to:
  /// **'Both targets reached. Joining is locked. {seller} is checking stock and fulfilment.'**
  String sellerCheckingStock(String seller);

  /// No description provided for @yourCommitmentProtected.
  ///
  /// In en, this message translates to:
  /// **'Your commitment is protected'**
  String get yourCommitmentProtected;

  /// No description provided for @committedAtUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Committed at {price} / unit'**
  String committedAtUnitPrice(String price);

  /// No description provided for @sellerResponseWithinHours.
  ///
  /// In en, this message translates to:
  /// **'Seller response due in {hours} hours. No response in time releases commitments automatically.'**
  String sellerResponseWithinHours(int hours);

  /// No description provided for @whatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get whatHappensNext;

  /// No description provided for @sellerResponseOutcomes.
  ///
  /// In en, this message translates to:
  /// **'Acceptance ÔåÆ Seller Confirmed ÔåÆ buyer orders created automatically. Rejection or no response closes the group and releases commitments.'**
  String get sellerResponseOutcomes;

  /// No description provided for @checkingLatestSellerStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking latest seller status...'**
  String get checkingLatestSellerStatus;

  /// No description provided for @refreshSellerResponse.
  ///
  /// In en, this message translates to:
  /// **'Refresh seller response'**
  String get refreshSellerResponse;

  /// No description provided for @viewCommitmentRules.
  ///
  /// In en, this message translates to:
  /// **'View commitment rules'**
  String get viewCommitmentRules;

  /// No description provided for @twoTargetsOneCommitmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Two targets. One clear commitment.'**
  String get twoTargetsOneCommitmentTitle;

  /// No description provided for @twoTargetsRule.
  ///
  /// In en, this message translates to:
  /// **'Success requires EXACT participant capacity and at least the target quantity. Units alone never trigger success.'**
  String get twoTargetsRule;

  /// No description provided for @whileFormingTitle.
  ///
  /// In en, this message translates to:
  /// **'While Forming'**
  String get whileFormingTitle;

  /// No description provided for @whileFormingRule.
  ///
  /// In en, this message translates to:
  /// **'Join once per account. Use whole quantities within available stock. Leave with confirmation or change your quantity. If capacity is full but units are short, only existing members can increase quantities.'**
  String get whileFormingRule;

  /// No description provided for @afterBothTargetsTitle.
  ///
  /// In en, this message translates to:
  /// **'After both targets'**
  String get afterBothTargetsTitle;

  /// No description provided for @afterBothTargetsRule.
  ///
  /// In en, this message translates to:
  /// **'Joining and quantity edits lock. Seller acceptance creates buyer orders automatically. Rejection, expiration or cancellation releases commitments.'**
  String get afterBothTargetsRule;

  /// No description provided for @priceProtectionFulfilmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Price protection and fulfilment'**
  String get priceProtectionFulfilmentTitle;

  /// No description provided for @priceProtectionFulfilmentRule.
  ///
  /// In en, this message translates to:
  /// **'Seller edits cannot raise a committed unit price or reduce stock below reserved units. A changed quantity must be reviewed before confirmation. Delivery is optional; pickup remains available.'**
  String get priceProtectionFulfilmentRule;

  /// No description provided for @noMoneyHandledTitle.
  ///
  /// In en, this message translates to:
  /// **'No money handled by CoDeal'**
  String get noMoneyHandledTitle;

  /// No description provided for @noMoneyHandledRule.
  ///
  /// In en, this message translates to:
  /// **'Buyers pay sellers entirely outside CoDeal. Order totals are informational. The 5% commission is theoretical only and never collected revenue.'**
  String get noMoneyHandledRule;

  /// No description provided for @backToMyGroup.
  ///
  /// In en, this message translates to:
  /// **'Back to my group'**
  String get backToMyGroup;

  /// No description provided for @sellerConfirmedHeader.
  ///
  /// In en, this message translates to:
  /// **'Seller confirmed'**
  String get sellerConfirmedHeader;

  /// No description provided for @sellerConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller Confirmed'**
  String get sellerConfirmedTitle;

  /// No description provided for @sellerAcceptedAllUnits.
  ///
  /// In en, this message translates to:
  /// **'{seller} accepted all {units} units at the agreed price.'**
  String sellerAcceptedAllUnits(String seller, int units);

  /// No description provided for @buyerOrdersCreatedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Buyer orders created automatically'**
  String get buyerOrdersCreatedAutomatically;

  /// No description provided for @ordersCreatedNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Orders created for all committed participants.\nNext: Order Confirmed, then Preparing.\nCoDeal never handles buyer or seller funds.'**
  String get ordersCreatedNextSteps;

  /// No description provided for @openMyConfirmedOrder.
  ///
  /// In en, this message translates to:
  /// **'Open my confirmed order'**
  String get openMyConfirmedOrder;

  /// No description provided for @viewOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'View order summary'**
  String get viewOrderSummary;

  /// No description provided for @sellerRejectedHeader.
  ///
  /// In en, this message translates to:
  /// **'Seller rejected'**
  String get sellerRejectedHeader;

  /// No description provided for @closedNoJoining.
  ///
  /// In en, this message translates to:
  /// **'Closed ┬À No joining'**
  String get closedNoJoining;

  /// No description provided for @sellerRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'The seller could not fulfil the requested stock. Reason: {reason}. Commitments released; no orders created. This group is closed.'**
  String sellerRejectedReason(String reason);

  /// No description provided for @supplierShortage.
  ///
  /// In en, this message translates to:
  /// **'supplier shortage'**
  String get supplierShortage;

  /// No description provided for @plannedTargetPrice.
  ///
  /// In en, this message translates to:
  /// **'Planned target price: {price}/unit.'**
  String plannedTargetPrice(String price);

  /// No description provided for @newGroupFromAvailableDeal.
  ///
  /// In en, this message translates to:
  /// **'Start a new group from an available deal; do not restart this closed group.'**
  String get newGroupFromAvailableDeal;

  /// No description provided for @findAnotherGroup.
  ///
  /// In en, this message translates to:
  /// **'Find another group'**
  String get findAnotherGroup;

  /// No description provided for @expiredGroupHeader.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredGroupHeader;

  /// No description provided for @expiredGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'{group} ┬À Deadline passed before both targets were reached. All commitments released. Closed groups cannot be joined.'**
  String expiredGroupSummary(String group);

  /// No description provided for @leaveGroupQuestion.
  ///
  /// In en, this message translates to:
  /// **'Leave this group?'**
  String get leaveGroupQuestion;

  /// No description provided for @leaveGroupExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your {quantity} committed units will be released. Your place and agreed price will not be reserved. You can leave only while the group is Forming.'**
  String leaveGroupExplanation(int quantity);

  /// No description provided for @afterLeavingGroup.
  ///
  /// In en, this message translates to:
  /// **'After leaving {group}'**
  String afterLeavingGroup(String group);

  /// No description provided for @participantCountChange.
  ///
  /// In en, this message translates to:
  /// **'Participants {before}/{target} ÔåÆ {after}/{target}'**
  String participantCountChange(int before, int target, int after);

  /// No description provided for @committedUnitsChange.
  ///
  /// In en, this message translates to:
  /// **'Committed units {before}/{target} ÔåÆ {after}/{target}'**
  String committedUnitsChange(int before, int target, int after);

  /// No description provided for @bothTargetsStillRequired.
  ///
  /// In en, this message translates to:
  /// **'Both targets will still be required.'**
  String get bothTargetsStillRequired;

  /// No description provided for @stayInGroup.
  ///
  /// In en, this message translates to:
  /// **'Stay in group'**
  String get stayInGroup;

  /// No description provided for @leaveAndReleaseUnits.
  ///
  /// In en, this message translates to:
  /// **'Leave and release {quantity} units'**
  String leaveAndReleaseUnits(int quantity);

  /// No description provided for @increaseQuantityQuestion.
  ///
  /// In en, this message translates to:
  /// **'Increase your quantity?'**
  String get increaseQuantityQuestion;

  /// No description provided for @fullGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'{group} ┬À Capacity full\nParticipants {participants}/{participantTarget} ┬À Units {units}/{unitTarget}'**
  String fullGroupSummary(
    String group,
    int participants,
    int participantTarget,
    int units,
    int unitTarget,
  );

  /// No description provided for @quantityChangeSummary.
  ///
  /// In en, this message translates to:
  /// **'Your quantity: {before} ÔåÆ {after} units'**
  String quantityChangeSummary(int before, int after);

  /// No description provided for @groupUnitsChangeSummary.
  ///
  /// In en, this message translates to:
  /// **'Group units: {before} ÔåÆ {after}/{target}'**
  String groupUnitsChangeSummary(int before, int after, int target);

  /// No description provided for @targetTierPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'Target tier: {price}/unit'**
  String targetTierPriceSummary(String price);

  /// No description provided for @newCommittedTotal.
  ///
  /// In en, this message translates to:
  /// **'New committed total: {total}'**
  String newCommittedTotal(String total);

  /// No description provided for @participantCapacityRemainsExact.
  ///
  /// In en, this message translates to:
  /// **'Participant capacity remains exactly {capacity}.'**
  String participantCapacityRemainsExact(int capacity);

  /// No description provided for @wholeQuantitiesOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Whole quantities only. Reserve the additional units only if stock is still available. If stock changes, keep the original commitment and retry.'**
  String get wholeQuantitiesOnlyNotice;

  /// No description provided for @confirmQuantityBothTargets.
  ///
  /// In en, this message translates to:
  /// **'Confirm {quantity} units ┬À both targets reached'**
  String confirmQuantityBothTargets(int quantity);

  /// No description provided for @keepCurrentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Keep {quantity} units'**
  String keepCurrentQuantity(int quantity);

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get connectionLost;

  /// No description provided for @groupRefreshError.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t refresh the group. Your last saved commitment is unchanged. Check your connection and try again.'**
  String get groupRefreshError;

  /// No description provided for @noDuplicateRequests.
  ///
  /// In en, this message translates to:
  /// **'No duplicate requests'**
  String get noDuplicateRequests;

  /// No description provided for @retrySameRequestExplanation.
  ///
  /// In en, this message translates to:
  /// **'Retry uses the same request. Joining twice cannot create two memberships or duplicate orders.'**
  String get retrySameRequestExplanation;

  /// No description provided for @retryGroupRefresh.
  ///
  /// In en, this message translates to:
  /// **'Retry group refresh'**
  String get retryGroupRefresh;

  /// No description provided for @keepLastSavedView.
  ///
  /// In en, this message translates to:
  /// **'Keep last saved view'**
  String get keepLastSavedView;

  /// No description provided for @authenticatedWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String authenticatedWelcome(String name);

  /// No description provided for @authenticatedSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You are successfully authenticated.'**
  String get authenticatedSuccessMessage;

  /// No description provided for @sellerBusinessTypeRetailer.
  ///
  /// In en, this message translates to:
  /// **'Registered retailer'**
  String get sellerBusinessTypeRetailer;

  /// No description provided for @sellerBusinessTypeWholesaler.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler'**
  String get sellerBusinessTypeWholesaler;

  /// No description provided for @sellerBusinessTypeManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get sellerBusinessTypeManufacturer;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @buyerAccount.
  ///
  /// In en, this message translates to:
  /// **'Buyer Account'**
  String get buyerAccount;

  /// No description provided for @sellerAccount.
  ///
  /// In en, this message translates to:
  /// **'Seller Account'**
  String get sellerAccount;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @thereFallback.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get thereFallback;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Good things.\nBetter together.'**
  String get homeHeadline;

  /// No description provided for @searchDealsHint.
  ///
  /// In en, this message translates to:
  /// **'Search for your next great deal'**
  String get searchDealsHint;

  /// No description provided for @catElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get catElectronics;

  /// No description provided for @catFashion.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get catFashion;

  /// No description provided for @catBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty'**
  String get catBeauty;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @catOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get catOutdoor;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @bannerTitle.
  ///
  /// In en, this message translates to:
  /// **'More people. Less to pay.'**
  String get bannerTitle;

  /// No description provided for @bannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join a group. Unlock the price. Save together.'**
  String get bannerSubtitle;

  /// No description provided for @featuredSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'The deal to get together for'**
  String get featuredSectionTitle;

  /// No description provided for @featuredSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Better prices when we buy together.'**
  String get featuredSectionSubtitle;

  /// No description provided for @filterLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get filterLocation;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get filterPrice;

  /// No description provided for @filterCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get filterCondition;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocations;

  /// No description provided for @selectPriceRange.
  ///
  /// In en, this message translates to:
  /// **'Select Price Range'**
  String get selectPriceRange;

  /// No description provided for @anyPrice.
  ///
  /// In en, this message translates to:
  /// **'Any price'**
  String get anyPrice;

  /// No description provided for @under5000.
  ///
  /// In en, this message translates to:
  /// **'Under 5,000 DZD'**
  String get under5000;

  /// No description provided for @price5kTo15k.
  ///
  /// In en, this message translates to:
  /// **'5,000 - 15,000 DZD'**
  String get price5kTo15k;

  /// No description provided for @price15kTo30k.
  ///
  /// In en, this message translates to:
  /// **'15,000 - 30,000 DZD'**
  String get price15kTo30k;

  /// No description provided for @over30k.
  ///
  /// In en, this message translates to:
  /// **'Over 30,000 DZD'**
  String get over30k;

  /// No description provided for @selectCondition.
  ///
  /// In en, this message translates to:
  /// **'Select Condition'**
  String get selectCondition;

  /// No description provided for @allConditions.
  ///
  /// In en, this message translates to:
  /// **'All conditions'**
  String get allConditions;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// No description provided for @conditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get conditionUsed;

  /// No description provided for @conditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get conditionRefurbished;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get searchResults;

  /// No description provided for @popularRightNow.
  ///
  /// In en, this message translates to:
  /// **'Popular right now'**
  String get popularRightNow;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @dealsFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} deals found'**
  String dealsFoundCount(int count);

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find your next great deal.'**
  String get exploreSubtitle;

  /// No description provided for @searchPromotionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search promotions...'**
  String get searchPromotionsHint;

  /// No description provided for @searchYourPromotionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search your promotions...'**
  String get searchYourPromotionsHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noDealsFound.
  ///
  /// In en, this message translates to:
  /// **'No deals match your filters'**
  String get noDealsFound;

  /// No description provided for @noDealsFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing a filter or searching for something else.'**
  String get noDealsFoundSubtitle;

  /// No description provided for @dealDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Deal details'**
  String get dealDetailsTitle;

  /// No description provided for @unableToLoadPromo.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this promotion.'**
  String get unableToLoadPromo;

  /// No description provided for @noDeadlineSpecified.
  ///
  /// In en, this message translates to:
  /// **'No deadline specified'**
  String get noDeadlineSpecified;

  /// No description provided for @promotionExpired.
  ///
  /// In en, this message translates to:
  /// **'Promotion expired'**
  String get promotionExpired;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String daysLeft(int count);

  /// No description provided for @hoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} hours left'**
  String hoursLeft(int count);

  /// No description provided for @minutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes left'**
  String minutesLeft(int count);

  /// No description provided for @lessThanOneMinuteLeft.
  ///
  /// In en, this message translates to:
  /// **'Less than one minute left'**
  String get lessThanOneMinuteLeft;

  /// No description provided for @deliveryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery available'**
  String get deliveryAvailable;

  /// No description provided for @pickupOnly.
  ///
  /// In en, this message translates to:
  /// **'Pickup only'**
  String get pickupOnly;

  /// No description provided for @verifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified seller'**
  String get verifiedSeller;

  /// No description provided for @groupBuyTiers.
  ///
  /// In en, this message translates to:
  /// **'Group-buy pricing tiers'**
  String get groupBuyTiers;

  /// No description provided for @buyAlone.
  ///
  /// In en, this message translates to:
  /// **'Buy alone'**
  String get buyAlone;

  /// No description provided for @unitsPlus.
  ///
  /// In en, this message translates to:
  /// **'{count}+ units'**
  String unitsPlus(int count);

  /// No description provided for @availableStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units left'**
  String availableStockCount(int count);

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Join group'**
  String get joinGroup;

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get createGroup;

  /// No description provided for @viewGroups.
  ///
  /// In en, this message translates to:
  /// **'View groups'**
  String get viewGroups;

  /// No description provided for @buyingGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buying groups'**
  String get buyingGroupsTitle;

  /// No description provided for @groupsTagline.
  ///
  /// In en, this message translates to:
  /// **'Better deals, your people.'**
  String get groupsTagline;

  /// No description provided for @myGroupsTabCount.
  ///
  /// In en, this message translates to:
  /// **'My Groups ({count})'**
  String myGroupsTabCount(int count);

  /// No description provided for @communityDealsTabCount.
  ///
  /// In en, this message translates to:
  /// **'Community Deals ({count} forming)'**
  String communityDealsTabCount(int count);

  /// No description provided for @publishBuyerRequest.
  ///
  /// In en, this message translates to:
  /// **'Publish a buyer request'**
  String get publishBuyerRequest;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @filterNearly.
  ///
  /// In en, this message translates to:
  /// **'Nearly'**
  String get filterNearly;

  /// No description provided for @filterExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get filterExpired;

  /// No description provided for @filterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get filterCancelled;

  /// No description provided for @noMyGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not joined any {filter} groups yet'**
  String noMyGroupsTitle(String filter);

  /// No description provided for @noCommunityGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No {filter} community deals forming right now'**
  String noCommunityGroupsTitle(String filter);

  /// No description provided for @noPromoGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No {filter} groups for this promotion'**
  String noPromoGroupsTitle(String filter);

  /// No description provided for @noMyGroupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore community deals to join forming groups and unlock lower prices.'**
  String get noMyGroupsSubtitle;

  /// No description provided for @noGroupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse seller promotions to find a deal or create a new group.'**
  String get noGroupsSubtitle;

  /// No description provided for @exploreCommunityDeals.
  ///
  /// In en, this message translates to:
  /// **'Explore Community Deals'**
  String get exploreCommunityDeals;

  /// No description provided for @noNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications.'**
  String get noNewNotifications;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupNotFound;

  /// No description provided for @messageYourGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Message your group...'**
  String get messageYourGroupHint;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Start the conversation.'**
  String get noMessagesYet;

  /// No description provided for @groupChatNotice.
  ///
  /// In en, this message translates to:
  /// **'Group members can participate in this chat.'**
  String get groupChatNotice;

  /// No description provided for @backToGroupDetails.
  ///
  /// In en, this message translates to:
  /// **'{count} participants ┬À Back to group details'**
  String backToGroupDetails(int count);

  /// No description provided for @sellerDashboardHeader.
  ///
  /// In en, this message translates to:
  /// **'SELLER DASHBOARD'**
  String get sellerDashboardHeader;

  /// No description provided for @sellerWorkspaceHeader.
  ///
  /// In en, this message translates to:
  /// **'SELLER WORKSPACE'**
  String get sellerWorkspaceHeader;

  /// No description provided for @yourStorefrontLive.
  ///
  /// In en, this message translates to:
  /// **'Your storefront, live.'**
  String get yourStorefrontLive;

  /// No description provided for @activeCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String activeCountBadge(int count);

  /// No description provided for @createNewPromotion.
  ///
  /// In en, this message translates to:
  /// **'Create Promotion'**
  String get createNewPromotion;

  /// No description provided for @businessProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Profile'**
  String get businessProfileTitle;

  /// No description provided for @managePromotions.
  ///
  /// In en, this message translates to:
  /// **'Manage Promotions'**
  String get managePromotions;

  /// No description provided for @yourActivePromosCount.
  ///
  /// In en, this message translates to:
  /// **'Your {count} active promotions'**
  String yourActivePromosCount(int count);

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications are enabled.'**
  String get notificationsEnabled;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and Support'**
  String get helpAndSupport;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @groupConversations.
  ///
  /// In en, this message translates to:
  /// **'Group conversations'**
  String get groupConversations;

  /// No description provided for @groupConversationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Coordinate delivery, pickup hours, and stock updates directly with your buying groups.'**
  String get groupConversationsSubtitle;

  /// No description provided for @noActiveGroupChats.
  ///
  /// In en, this message translates to:
  /// **'No active group chats yet.'**
  String get noActiveGroupChats;

  /// No description provided for @activePromotionsStat.
  ///
  /// In en, this message translates to:
  /// **'Active promotions'**
  String get activePromotionsStat;

  /// No description provided for @buyingGroupsStat.
  ///
  /// In en, this message translates to:
  /// **'Buying groups'**
  String get buyingGroupsStat;

  /// No description provided for @participatingBuyersStat.
  ///
  /// In en, this message translates to:
  /// **'Participating buyers'**
  String get participatingBuyersStat;

  /// No description provided for @viewPromotions.
  ///
  /// In en, this message translates to:
  /// **'View promotions'**
  String get viewPromotions;

  /// No description provided for @viewGroupsAction.
  ///
  /// In en, this message translates to:
  /// **'View groups'**
  String get viewGroupsAction;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeRole;

  /// No description provided for @accountRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'{role} account'**
  String accountRoleLabel(String role);

  /// No description provided for @signInHeading.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get signInHeading;

  /// No description provided for @signInSupportingText.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep the good deals going.'**
  String get signInSupportingText;

  /// No description provided for @newToCodealSignUp.
  ///
  /// In en, this message translates to:
  /// **'New to CoDeal? Sign up'**
  String get newToCodealSignUp;

  /// No description provided for @signInErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your details'**
  String get signInErrorTitle;

  /// No description provided for @signInErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address and your password to continue.'**
  String get signInErrorDescription;

  /// No description provided for @fieldErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String fieldErrorPrefix(String message);

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @communitySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account, your community.'**
  String get communitySecurityTitle;

  /// No description provided for @communitySecurityDescription.
  ///
  /// In en, this message translates to:
  /// **'Customers and sellers sign in here. Your selected role keeps your workspace in context.'**
  String get communitySecurityDescription;

  /// No description provided for @createAccountHeading.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountHeading;

  /// No description provided for @createAccountSupportingText.
  ///
  /// In en, this message translates to:
  /// **'Join CoDeal and start saving together.'**
  String get createAccountSupportingText;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @emailAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailAddressHint;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'555 123 456'**
  String get phoneNumberHint;

  /// No description provided for @phoneNumberValidationError.
  ///
  /// In en, this message translates to:
  /// **'Enter 9 digits starting with 5, 6 or 7.'**
  String get phoneNumberValidationError;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get confirmPasswordHint;

  /// No description provided for @passwordMinLengthRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordMinLengthRequirement;

  /// No description provided for @passwordUppercaseRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one uppercase letter'**
  String get passwordUppercaseRequirement;

  /// No description provided for @passwordLowercaseRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one lowercase letter'**
  String get passwordLowercaseRequirement;

  /// No description provided for @passwordNumberRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one number'**
  String get passwordNumberRequirement;

  /// No description provided for @passwordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatchError;

  /// No description provided for @agreeToTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeToTermsPrefix;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @andSeparator.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andSeparator;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy.'**
  String get privacyPolicy;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'LetÔÇÖs get you back in.'**
  String get forgotPasswordIntro;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you use for CoDeal. WeÔÇÖll help you reset your password.'**
  String get forgotPasswordDescription;

  /// No description provided for @emailShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailShortLabel;

  /// No description provided for @emailFormatError.
  ///
  /// In en, this message translates to:
  /// **'Error: Enter a valid email, such as name@example.com.'**
  String get emailFormatError;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @privacyAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account details stay private'**
  String get privacyAccountTitle;

  /// No description provided for @checkInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get checkInboxTitle;

  /// No description provided for @resetPrivacyMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, youÔÇÖll receive a reset link. This helps keep your account details private.'**
  String get resetPrivacyMessage;

  /// No description provided for @resetLinkSentMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, you will receive a new reset link.'**
  String get resetLinkSentMessage;

  /// No description provided for @checkSpamTitle.
  ///
  /// In en, this message translates to:
  /// **'HavenÔÇÖt received it?'**
  String get checkSpamTitle;

  /// No description provided for @checkSpamDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your spam folder or try resending. You can also go back and check the email you entered.'**
  String get checkSpamDescription;

  /// No description provided for @resendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Resend reset link'**
  String get resendResetLink;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordTitle;

  /// No description provided for @almostThereTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost there.'**
  String get almostThereTitle;

  /// No description provided for @completeProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to start enjoying better deals together.'**
  String get completeProfileDescription;

  /// No description provided for @completeProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get completeProfileButton;

  /// No description provided for @cancelAndSignOut.
  ///
  /// In en, this message translates to:
  /// **'Cancel and sign out'**
  String get cancelAndSignOut;

  /// No description provided for @connectedWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connected with Google'**
  String get connectedWithGoogle;

  /// No description provided for @invalidEmailAddressError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmailAddressError;

  /// No description provided for @enterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get enterPasswordError;

  /// No description provided for @enterFullNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get enterFullNameError;

  /// No description provided for @validAccountTypeError.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid account type.'**
  String get validAccountTypeError;

  /// No description provided for @termsRequiredError.
  ///
  /// In en, this message translates to:
  /// **'You must accept the terms and privacy policy.'**
  String get termsRequiredError;

  /// No description provided for @algerianPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Algerian phone number.'**
  String get algerianPhoneError;

  /// No description provided for @passwordEightCharsError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 8 characters.'**
  String get passwordEightCharsError;

  /// No description provided for @passwordUppercaseError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain an uppercase letter.'**
  String get passwordUppercaseError;

  /// No description provided for @passwordLowercaseError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a lowercase letter.'**
  String get passwordLowercaseError;

  /// No description provided for @passwordNumberError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a number.'**
  String get passwordNumberError;

  /// No description provided for @accountAlreadyExistsError.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email.'**
  String get accountAlreadyExistsError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get invalidCredentialsError;

  /// No description provided for @accountDisabledError.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get accountDisabledError;

  /// No description provided for @tooManyAttemptsError.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get tooManyAttemptsError;

  /// No description provided for @authMethodDisabledError.
  ///
  /// In en, this message translates to:
  /// **'This authentication method is not enabled.'**
  String get authMethodDisabledError;

  /// No description provided for @authenticationFailedError.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authenticationFailedError;

  /// No description provided for @googleAuthComingSoonError.
  ///
  /// In en, this message translates to:
  /// **'Google authentication is coming soon.'**
  String get googleAuthComingSoonError;

  /// No description provided for @permissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this data.'**
  String get permissionDeniedError;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get unexpectedError;

  /// No description provided for @noAuthenticatedUserError.
  ///
  /// In en, this message translates to:
  /// **'No authenticated user.'**
  String get noAuthenticatedUserError;

  /// No description provided for @networkConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get networkConnectionError;

  /// No description provided for @weakPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Your password is too weak.'**
  String get weakPasswordError;

  /// No description provided for @joinThisGroup.
  ///
  /// In en, this message translates to:
  /// **'Join this group'**
  String get joinThisGroup;

  /// No description provided for @reviewCommitment.
  ///
  /// In en, this message translates to:
  /// **'Review commitment'**
  String get reviewCommitment;

  /// No description provided for @buyerWorkspace.
  ///
  /// In en, this message translates to:
  /// **'BUYER WORKSPACE'**
  String get buyerWorkspace;

  /// No description provided for @defaultSellerName.
  ///
  /// In en, this message translates to:
  /// **'Verdant Market'**
  String get defaultSellerName;

  /// No description provided for @theSeller.
  ///
  /// In en, this message translates to:
  /// **'the seller'**
  String get theSeller;

  /// No description provided for @groupNoUnitsAvailable.
  ///
  /// In en, this message translates to:
  /// **'This group no longer has units available to join.'**
  String get groupNoUnitsAvailable;

  /// No description provided for @joinedGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully joined {group} for {quantity} units!'**
  String joinedGroupSuccess(String group, int quantity);

  /// No description provided for @targetQuantityPrice.
  ///
  /// In en, this message translates to:
  /// **'Target: {quantity} units ┬À {price} DZD / unit'**
  String targetQuantityPrice(int quantity, String price);

  /// No description provided for @groupParticipationSummary.
  ///
  /// In en, this message translates to:
  /// **'{participants} participants ┬À capacity {capacity} ┬À {committed}/{target} units committed'**
  String groupParticipationSummary(
    int participants,
    int capacity,
    int committed,
    int target,
  );

  /// No description provided for @deliveryAndPickupAvailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery available ┬À Pickup also available'**
  String get deliveryAndPickupAvailable;

  /// No description provided for @deliveryUnavailablePickupOnly.
  ///
  /// In en, this message translates to:
  /// **'Delivery not available ┬À Pickup only'**
  String get deliveryUnavailablePickupOnly;

  /// No description provided for @chooseGroupLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location for this group'**
  String get chooseGroupLocation;

  /// No description provided for @receiveOrderLocationHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose where you will receive this order.'**
  String get receiveOrderLocationHelp;

  /// No description provided for @groupWilayaLabel.
  ///
  /// In en, this message translates to:
  /// **'Wilaya for this group'**
  String get groupWilayaLabel;

  /// No description provided for @groupCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City / commune for this group'**
  String get groupCityLabel;

  /// No description provided for @yourQuantityUnits.
  ///
  /// In en, this message translates to:
  /// **'Your quantity ┬À units'**
  String get yourQuantityUnits;

  /// No description provided for @unitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String unitCount(int count);

  /// No description provided for @joinCommitmentSummary.
  ///
  /// In en, this message translates to:
  /// **'{quantity} ├ù {unitPrice} DZD = {subtotal} DZD. After joining: {participants}/{participantTarget} participants and {committed}/{unitTarget} units. Participant capacity is a limit; the unit target controls when the group is full.'**
  String joinCommitmentSummary(
    int quantity,
    String unitPrice,
    String subtotal,
    int participants,
    int participantTarget,
    int committed,
    int unitTarget,
  );

  /// No description provided for @noUnitsAvailableToJoin.
  ///
  /// In en, this message translates to:
  /// **'No units available to join'**
  String get noUnitsAvailableToJoin;

  /// No description provided for @reviewCommitmentAction.
  ///
  /// In en, this message translates to:
  /// **'Review commitment'**
  String get reviewCommitmentAction;

  /// No description provided for @reviewYourCommitment.
  ///
  /// In en, this message translates to:
  /// **'Review your commitment'**
  String get reviewYourCommitment;

  /// No description provided for @groupCapacitySummary.
  ///
  /// In en, this message translates to:
  /// **'{group} ┬À capacity: {capacity} participants'**
  String groupCapacitySummary(String group, int capacity);

  /// No description provided for @yourLocationSummary.
  ///
  /// In en, this message translates to:
  /// **'Your location: {city}, {wilaya}'**
  String yourLocationSummary(String city, String wilaya);

  /// No description provided for @yourCommitmentSummary.
  ///
  /// In en, this message translates to:
  /// **'Your commitment: {quantity} units'**
  String yourCommitmentSummary(int quantity);

  /// No description provided for @targetUnitPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'Target unit price: {price} DZD'**
  String targetUnitPriceSummary(String price);

  /// No description provided for @targetSubtotalSummary.
  ///
  /// In en, this message translates to:
  /// **'Target subtotal: {subtotal} DZD'**
  String targetSubtotalSummary(String subtotal);

  /// No description provided for @deliveryToCityOrPickup.
  ///
  /// In en, this message translates to:
  /// **'Delivery to {city}, or pickup from {seller}.'**
  String deliveryToCityOrPickup(String city, String seller);

  /// No description provided for @noDeliveryCoordinatePickup.
  ///
  /// In en, this message translates to:
  /// **'No delivery is available. Coordinate pickup in {location}.'**
  String noDeliveryCoordinatePickup(String location);

  /// No description provided for @afterJoiningSummary.
  ///
  /// In en, this message translates to:
  /// **'After joining: {participants} participants ┬À capacity {capacity} ┬À {committed}/{target} units'**
  String afterJoiningSummary(
    int participants,
    int capacity,
    int committed,
    int target,
  );

  /// No description provided for @joinPolicyNote.
  ///
  /// In en, this message translates to:
  /// **'Join once per account. Your quantity and agreed price are reserved. Seller acceptance creates orders automatically; no checkout.'**
  String get joinPolicyNote;

  /// No description provided for @confirmAndJoinGroup.
  ///
  /// In en, this message translates to:
  /// **'Confirm and join group'**
  String get confirmAndJoinGroup;

  /// No description provided for @editLocationOrQuantity.
  ///
  /// In en, this message translates to:
  /// **'Edit location or quantity'**
  String get editLocationOrQuantity;

  /// No description provided for @unitsAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units available'**
  String unitsAvailableCount(int count);

  /// No description provided for @totalGroupQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total group quantity'**
  String get totalGroupQuantity;

  /// No description provided for @unitSingular.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get unitSingular;

  /// No description provided for @unitPlural.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unitPlural;

  /// No description provided for @savingsPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Savings per unit'**
  String get savingsPerUnit;

  /// No description provided for @noSavings.
  ///
  /// In en, this message translates to:
  /// **'No savings'**
  String get noSavings;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @chooseThisDeal.
  ///
  /// In en, this message translates to:
  /// **'Choose this deal'**
  String get chooseThisDeal;

  /// No description provided for @promotionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This promotion has expired.'**
  String get promotionExpiredMessage;

  /// No description provided for @outOfStockMessage.
  ///
  /// In en, this message translates to:
  /// **'Currently out of stock.'**
  String get outOfStockMessage;

  /// No description provided for @noProductPhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'No product photo selected'**
  String get noProductPhotoSelected;

  /// No description provided for @chooseAssetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose {asset} photo'**
  String chooseAssetPhoto(String asset);

  /// No description provided for @optionalBundledImageHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional ┬À choose a bundled image. No upload or Storage setup needed.'**
  String get optionalBundledImageHelp;

  /// No description provided for @assetAdjustableDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Adjustable dumbbell'**
  String get assetAdjustableDumbbell;

  /// No description provided for @assetBag.
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get assetBag;

  /// No description provided for @assetBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get assetBottle;

  /// No description provided for @assetCasualBackpack.
  ///
  /// In en, this message translates to:
  /// **'Casual backpack'**
  String get assetCasualBackpack;

  /// No description provided for @assetCoffeeMug.
  ///
  /// In en, this message translates to:
  /// **'Ceramic coffee mug'**
  String get assetCoffeeMug;

  /// No description provided for @assetSunglasses.
  ///
  /// In en, this message translates to:
  /// **'Classic sunglasses'**
  String get assetSunglasses;

  /// No description provided for @assetWristwatch.
  ///
  /// In en, this message translates to:
  /// **'Classic wristwatch'**
  String get assetWristwatch;

  /// No description provided for @assetWoodenChair.
  ///
  /// In en, this message translates to:
  /// **'Wooden chair'**
  String get assetWoodenChair;

  /// No description provided for @assetHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get assetHeadphones;

  /// No description provided for @assetCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get assetCoffee;

  /// No description provided for @assetSilverRing.
  ///
  /// In en, this message translates to:
  /// **'Elegant silver ring'**
  String get assetSilverRing;

  /// No description provided for @assetHoneyJar.
  ///
  /// In en, this message translates to:
  /// **'Honey jar'**
  String get assetHoneyJar;

  /// No description provided for @assetPhone.
  ///
  /// In en, this message translates to:
  /// **'iPhone 13'**
  String get assetPhone;

  /// No description provided for @assetTableLamp.
  ///
  /// In en, this message translates to:
  /// **'Modern table lamp'**
  String get assetTableLamp;

  /// No description provided for @assetSneakers.
  ///
  /// In en, this message translates to:
  /// **'Sport sneakers'**
  String get assetSneakers;

  /// No description provided for @assetToteBag.
  ///
  /// In en, this message translates to:
  /// **'Tote bag'**
  String get assetToteBag;

  /// No description provided for @assetSerum.
  ///
  /// In en, this message translates to:
  /// **'Serum'**
  String get assetSerum;

  /// No description provided for @assetWhiteShirt.
  ///
  /// In en, this message translates to:
  /// **'White shirt'**
  String get assetWhiteShirt;

  /// No description provided for @assetGamingController.
  ///
  /// In en, this message translates to:
  /// **'Wireless gaming controller'**
  String get assetGamingController;

  /// No description provided for @groupUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}+ group units'**
  String groupUnitsLabel(int count);

  /// No description provided for @chooseGroupBuyingOption.
  ///
  /// In en, this message translates to:
  /// **'Choose a group-buying option'**
  String get chooseGroupBuyingOption;

  /// No description provided for @largerQuantityLowerPrice.
  ///
  /// In en, this message translates to:
  /// **'The more units a group commits to, the lower the price may be.'**
  String get largerQuantityLowerPrice;

  /// No description provided for @promotionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This promotion is currently unavailable.'**
  String get promotionUnavailable;

  /// No description provided for @groupPriceDependsOnQuantity.
  ///
  /// In en, this message translates to:
  /// **'Group prices depend on the required quantity being reached.'**
  String get groupPriceDependsOnQuantity;

  /// No description provided for @createGroupWithPromotion.
  ///
  /// In en, this message translates to:
  /// **'Create a group with this promotion'**
  String get createGroupWithPromotion;

  /// No description provided for @noGroupQuantityTiers.
  ///
  /// In en, this message translates to:
  /// **'This promotion has no group quantity tiers.'**
  String get noGroupQuantityTiers;

  /// No description provided for @promotionUnavailableForGroupCreation.
  ///
  /// In en, this message translates to:
  /// **'This promotion is currently unavailable for group creation.'**
  String get promotionUnavailableForGroupCreation;

  /// No description provided for @viewGroupActivity.
  ///
  /// In en, this message translates to:
  /// **'View group activity'**
  String get viewGroupActivity;

  /// No description provided for @buyingGroupsForPromotion.
  ///
  /// In en, this message translates to:
  /// **'Buying groups for this promotion'**
  String get buyingGroupsForPromotion;

  /// No description provided for @seeAllCount.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String seeAllCount(int count);

  /// No description provided for @noGroupsStartedForPromotion.
  ///
  /// In en, this message translates to:
  /// **'No groups have started for this promotion yet.'**
  String get noGroupsStartedForPromotion;

  /// No description provided for @pleaseSignInSavePromotions.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to save promotions.'**
  String get pleaseSignInSavePromotions;

  /// No description provided for @unableToSavePromotion.
  ///
  /// In en, this message translates to:
  /// **'Unable to save promotion: {error}'**
  String unableToSavePromotion(String error);

  /// No description provided for @promotionSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion saved successfully!'**
  String get promotionSavedSuccessfully;

  /// No description provided for @savePromotion.
  ///
  /// In en, this message translates to:
  /// **'Save promotion'**
  String get savePromotion;

  /// No description provided for @saveUpToPercent.
  ///
  /// In en, this message translates to:
  /// **'Save up to {percent}% when you buy together.'**
  String saveUpToPercent(String percent);

  /// No description provided for @aboutThisProduct.
  ///
  /// In en, this message translates to:
  /// **'About this product'**
  String get aboutThisProduct;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescriptionAvailable;

  /// No description provided for @conditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionLabel;

  /// No description provided for @stockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockLabel;

  /// No description provided for @deliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryLabel;

  /// No description provided for @promotionDeadline.
  ///
  /// In en, this message translates to:
  /// **'Promotion deadline'**
  String get promotionDeadline;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @emptyDealsTitle.
  ///
  /// In en, this message translates to:
  /// **'No deals found'**
  String get emptyDealsTitle;

  /// No description provided for @changeSearchOrFilters.
  ///
  /// In en, this message translates to:
  /// **'Try another search or change your filters.'**
  String get changeSearchOrFilters;

  /// No description provided for @createPromotion.
  ///
  /// In en, this message translates to:
  /// **'Create promotion'**
  String get createPromotion;

  /// No description provided for @myPromotions.
  ///
  /// In en, this message translates to:
  /// **'My Promotions'**
  String get myPromotions;

  /// No description provided for @manageProductsGroupOffers.
  ///
  /// In en, this message translates to:
  /// **'Manage your products and group offers'**
  String get manageProductsGroupOffers;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @unableToLoadPromotions.
  ///
  /// In en, this message translates to:
  /// **'Unable to load promotions'**
  String get unableToLoadPromotions;

  /// No description provided for @checkConnectionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnectionTryAgain;

  /// No description provided for @noMatchingPromotions.
  ///
  /// In en, this message translates to:
  /// **'No matching promotions'**
  String get noMatchingPromotions;

  /// No description provided for @noPromotionsYet.
  ///
  /// In en, this message translates to:
  /// **'No promotions yet'**
  String get noPromotionsYet;

  /// No description provided for @tryAnotherSearchOrFilter.
  ///
  /// In en, this message translates to:
  /// **'Try another search or filter.'**
  String get tryAnotherSearchOrFilter;

  /// No description provided for @createFirstPromotion.
  ///
  /// In en, this message translates to:
  /// **'Create your first promotion to get started.'**
  String get createFirstPromotion;

  /// No description provided for @fromPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'From {price} / unit'**
  String fromPricePerUnit(String price);

  /// No description provided for @stockAvailabilitySummary.
  ///
  /// In en, this message translates to:
  /// **'{available} / {total} available'**
  String stockAvailabilitySummary(int available, int total);

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @editPromotion.
  ///
  /// In en, this message translates to:
  /// **'Edit promotion'**
  String get editPromotion;

  /// No description provided for @pausePromotion.
  ///
  /// In en, this message translates to:
  /// **'Pause promotion'**
  String get pausePromotion;

  /// No description provided for @reactivatePromotion.
  ///
  /// In en, this message translates to:
  /// **'Reactivate promotion'**
  String get reactivatePromotion;

  /// No description provided for @deletePromotion.
  ///
  /// In en, this message translates to:
  /// **'Delete promotion'**
  String get deletePromotion;

  /// No description provided for @deletePromotionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete promotion?'**
  String get deletePromotionQuestion;

  /// No description provided for @confirmDeletePromotion.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"?'**
  String confirmDeletePromotion(String title);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @promotionPublishedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion published successfully.'**
  String get promotionPublishedSuccessfully;

  /// No description provided for @promotionUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion updated successfully.'**
  String get promotionUpdatedSuccessfully;

  /// No description provided for @promotionReactivatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion reactivated successfully.'**
  String get promotionReactivatedSuccessfully;

  /// No description provided for @promotionPausedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion paused successfully.'**
  String get promotionPausedSuccessfully;

  /// No description provided for @promotionDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Promotion deleted successfully.'**
  String get promotionDeletedSuccessfully;

  /// No description provided for @invalidSellerAccount.
  ///
  /// In en, this message translates to:
  /// **'Invalid seller account.'**
  String get invalidSellerAccount;

  /// No description provided for @invalidPromotionOwnership.
  ///
  /// In en, this message translates to:
  /// **'Invalid promotion ownership.'**
  String get invalidPromotionOwnership;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @allLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocationsTitle;

  /// No description provided for @savedPromotionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Promotions'**
  String get savedPromotionsTitle;

  /// No description provided for @errorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithDetails(String message);

  /// No description provided for @noSavedPromotions.
  ///
  /// In en, this message translates to:
  /// **'No saved promotions yet.'**
  String get noSavedPromotions;

  /// No description provided for @thisPromotionFallback.
  ///
  /// In en, this message translates to:
  /// **'This promotion'**
  String get thisPromotionFallback;

  /// No description provided for @removeSavedPromotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove saved promotion?'**
  String get removeSavedPromotionTitle;

  /// No description provided for @removeSavedPromotionMessage.
  ///
  /// In en, this message translates to:
  /// **'{title} will be removed from your saved list.'**
  String removeSavedPromotionMessage(String title);

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @chooseDeadlineInFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a deadline in the future.'**
  String get chooseDeadlineInFuture;

  /// No description provided for @deadlineOptional.
  ///
  /// In en, this message translates to:
  /// **'Deadline (optional)'**
  String get deadlineOptional;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date & time'**
  String get pickDateTime;

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get noDeadline;

  /// No description provided for @enterProductNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a product name.'**
  String get enterProductNameError;

  /// No description provided for @publishBuyerRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish a buyer request'**
  String get publishBuyerRequestTitle;

  /// No description provided for @buyerRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let sellers know what your group wants to buy.'**
  String get buyerRequestSubtitle;

  /// No description provided for @productDetailsStep.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetailsStep;

  /// No description provided for @groupGoalStep.
  ///
  /// In en, this message translates to:
  /// **'Group goal'**
  String get groupGoalStep;

  /// No description provided for @reviewPublishStep.
  ///
  /// In en, this message translates to:
  /// **'Review & publish'**
  String get reviewPublishStep;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productNameLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @participantGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Participant goal'**
  String get participantGoalLabel;

  /// No description provided for @yourQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Your quantity'**
  String get yourQuantityLabel;

  /// No description provided for @targetGroupQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Target group quantity'**
  String get targetGroupQuantityLabel;

  /// No description provided for @wilayaLabel.
  ///
  /// In en, this message translates to:
  /// **'Wilaya'**
  String get wilayaLabel;

  /// No description provided for @cityCommuneLabel.
  ///
  /// In en, this message translates to:
  /// **'City / Commune'**
  String get cityCommuneLabel;

  /// No description provided for @deliveryPreferred.
  ///
  /// In en, this message translates to:
  /// **'Delivery preferred'**
  String get deliveryPreferred;

  /// No description provided for @publishRequestAction.
  ///
  /// In en, this message translates to:
  /// **'Publish buyer request'**
  String get publishRequestAction;

  /// No description provided for @requestPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Buyer request published'**
  String get requestPublishedTitle;

  /// No description provided for @requestPublishedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your request is now live for sellers and community buyers.'**
  String get requestPublishedSubtitle;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get signedInAs;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @accountPendingSetup.
  ///
  /// In en, this message translates to:
  /// **'Your account is signed in, but its role is not recognized yet.'**
  String get accountPendingSetup;

  /// No description provided for @setGroupDeadline.
  ///
  /// In en, this message translates to:
  /// **'Set a group deadline'**
  String get setGroupDeadline;

  /// No description provided for @optionalOffNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'Optional ┬À off means no deadline'**
  String get optionalOffNoDeadline;

  /// No description provided for @deadlineDateTime.
  ///
  /// In en, this message translates to:
  /// **'Deadline date and time'**
  String get deadlineDateTime;

  /// No description provided for @deadlineWithDate.
  ///
  /// In en, this message translates to:
  /// **'Deadline ┬À {date}'**
  String deadlineWithDate(String date);

  /// No description provided for @statusFormingLabel.
  ///
  /// In en, this message translates to:
  /// **'Forming'**
  String get statusFormingLabel;

  /// No description provided for @statusTargetReachedLabel.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get statusTargetReachedLabel;

  /// No description provided for @participantsProgress.
  ///
  /// In en, this message translates to:
  /// **'Participants ┬À {current}/{target}'**
  String participantsProgress(int current, int target);

  /// No description provided for @committedUnitsProgress.
  ///
  /// In en, this message translates to:
  /// **'Committed units ┬À {current}/{target}'**
  String committedUnitsProgress(int current, int target);

  /// No description provided for @stepOfThree.
  ///
  /// In en, this message translates to:
  /// **'{step} of 3'**
  String stepOfThree(int step);

  /// No description provided for @discoverDealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover deals'**
  String get discoverDealsTitle;

  /// No description provided for @discoverDealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find everyday favourites from local sellers. Explore by location, category and the things you love.'**
  String get discoverDealsSubtitle;

  /// No description provided for @onboarding2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a seller\'s group target and your own quantity separately. The combined units committed by all members unlock the same unit price for everyone.'**
  String get onboarding2Subtitle;

  /// No description provided for @trackGroupOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Track group orders'**
  String get trackGroupOrdersTitle;

  /// No description provided for @trackGroupOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep every group order in view, from seller confirmation to delivery or pickup. Know where things stand, all in one place.'**
  String get trackGroupOrdersSubtitle;

  /// No description provided for @sellerBannerTag.
  ///
  /// In en, this message translates to:
  /// **'YOUR BUSINESS, GROWING TOGETHER'**
  String get sellerBannerTag;

  /// No description provided for @welcomeBackUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeBackUser(String name);

  /// No description provided for @sellerDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your promotions and buying groups in one place.'**
  String get sellerDashboardSubtitle;

  /// No description provided for @yourPromotionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Your promotions'**
  String get yourPromotionsHeading;

  /// No description provided for @noSellerPromotions.
  ///
  /// In en, this message translates to:
  /// **'No promotions found for this seller account.'**
  String get noSellerPromotions;

  /// No description provided for @noSellerPromotionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Published promotions linked to this account will appear here.'**
  String get noSellerPromotionsSubtitle;

  /// No description provided for @reviewBuyingGroupsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Review your buying groups and participant activity'**
  String get reviewBuyingGroupsPrompt;

  /// No description provided for @availableStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} available ┬À {status}'**
  String availableStatusLabel(int count, String status);

  /// No description provided for @buyerWorkspaceHeader.
  ///
  /// In en, this message translates to:
  /// **'BUYER WORKSPACE'**
  String get buyerWorkspaceHeader;

  /// No description provided for @publishRequestHeader.
  ///
  /// In en, this message translates to:
  /// **'Publish a request'**
  String get publishRequestHeader;

  /// No description provided for @groupSetupHeader.
  ///
  /// In en, this message translates to:
  /// **'Group setup'**
  String get groupSetupHeader;

  /// No description provided for @reviewRequestHeader.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get reviewRequestHeader;

  /// No description provided for @step1ProductDetails.
  ///
  /// In en, this message translates to:
  /// **'1 of 3 ┬À Product details'**
  String get step1ProductDetails;

  /// No description provided for @bringBuyersTogether.
  ///
  /// In en, this message translates to:
  /// **'Bring buyers together.'**
  String get bringBuyersTogether;

  /// No description provided for @buyerRequestDesc.
  ///
  /// In en, this message translates to:
  /// **'Publish a buyer request, not a seller promotion. Coordinate demand; the seller defines quantity-based prices.'**
  String get buyerRequestDesc;

  /// No description provided for @enterProductNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter product name'**
  String get enterProductNameHint;

  /// No description provided for @describeLookingForHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you are looking for...'**
  String get describeLookingForHint;

  /// No description provided for @orderManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Order management'**
  String get orderManagementTitle;

  /// No description provided for @ordersWithoutCheckout.
  ///
  /// In en, this message translates to:
  /// **'Your orders, without checkout'**
  String get ordersWithoutCheckout;

  /// No description provided for @noGroupsAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'No groups awaiting seller approval.'**
  String get noGroupsAwaitingApproval;

  /// No description provided for @noOrdersInStatus.
  ///
  /// In en, this message translates to:
  /// **'No orders in this status right now.'**
  String get noOrdersInStatus;

  /// No description provided for @groupRejectedReleased.
  ///
  /// In en, this message translates to:
  /// **'Group rejected and all commitments released.'**
  String get groupRejectedReleased;

  /// No description provided for @approveGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve group'**
  String get approveGroupTitle;

  /// No description provided for @prepareOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare order'**
  String get prepareOrderTitle;

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'Order not found.'**
  String get orderNotFound;

  /// No description provided for @handoverConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Handover confirmed! Order marked Completed.'**
  String get handoverConfirmed;

  /// No description provided for @orderCancelledReleased.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled and reserved units released.'**
  String get orderCancelledReleased;

  /// No description provided for @buyerNotifiedPickup.
  ///
  /// In en, this message translates to:
  /// **'Buyer notified: order is ready for pickup!'**
  String get buyerNotifiedPickup;

  /// No description provided for @validStockNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid stock number.'**
  String get validStockNumber;

  /// No description provided for @inventoryStockSaved.
  ///
  /// In en, this message translates to:
  /// **'Inventory stock saved!'**
  String get inventoryStockSaved;

  /// No description provided for @editBuyAlonePrice.
  ///
  /// In en, this message translates to:
  /// **'Edit Buy alone price'**
  String get editBuyAlonePrice;

  /// No description provided for @editQuantityTierPrice.
  ///
  /// In en, this message translates to:
  /// **'Edit {quantity}+ units price'**
  String editQuantityTierPrice(int quantity);

  /// No description provided for @updateTier.
  ///
  /// In en, this message translates to:
  /// **'Update tier'**
  String get updateTier;

  /// No description provided for @priceTierUpdatedForFutureGroups.
  ///
  /// In en, this message translates to:
  /// **'Price tier updated for future groups.'**
  String get priceTierUpdatedForFutureGroups;

  /// No description provided for @promotionSettings.
  ///
  /// In en, this message translates to:
  /// **'Promotion settings'**
  String get promotionSettings;

  /// No description provided for @freeDeliveryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Free delivery available'**
  String get freeDeliveryAvailable;

  /// No description provided for @promotionStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Promotion status'**
  String get promotionStatusLabel;

  /// No description provided for @draftStatus.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftStatus;

  /// No description provided for @endedStatus.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get endedStatus;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get saveSettings;

  /// No description provided for @createGroupForPromotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Group for This Promotion'**
  String get createGroupForPromotionTitle;

  /// No description provided for @createdGroupForPromotion.
  ///
  /// In en, this message translates to:
  /// **'Created group for this promotion!'**
  String get createdGroupForPromotion;

  /// No description provided for @promotionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Promotion not found.'**
  String get promotionNotFound;

  /// No description provided for @managePromotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Promotion'**
  String get managePromotionTitle;

  /// No description provided for @sellerPromotionTag.
  ///
  /// In en, this message translates to:
  /// **'{seller} ┬À SELLER'**
  String sellerPromotionTag(String seller);

  /// No description provided for @managingBusinessPromotion.
  ///
  /// In en, this message translates to:
  /// **'You\'re managing your business promotion.'**
  String get managingBusinessPromotion;

  /// No description provided for @groupTierBuyAlone.
  ///
  /// In en, this message translates to:
  /// **'Buy alone'**
  String get groupTierBuyAlone;

  /// No description provided for @groupTierQuantityUnits.
  ///
  /// In en, this message translates to:
  /// **'{quantity}+ group units'**
  String groupTierQuantityUnits(int quantity);

  /// No description provided for @unitPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPriceLabel;

  /// No description provided for @oneUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'1 unit'**
  String get oneUnitLabel;

  /// No description provided for @totalGroupQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Total group quantity'**
  String get totalGroupQuantityLabel;

  /// No description provided for @saveTierAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String saveTierAmount(String amount);

  /// No description provided for @editPromotionAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Promotion'**
  String get editPromotionAction;

  /// No description provided for @manageSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Manage Settings'**
  String get manageSettingsAction;

  /// No description provided for @associatedGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Associated groups'**
  String get associatedGroupsTitle;

  /// No description provided for @inventoryStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory & stock'**
  String get inventoryStockTitle;

  /// No description provided for @conditionTitle.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionTitle;

  /// No description provided for @fixedStatus.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fixedStatus;

  /// No description provided for @committedUnitsCount.
  ///
  /// In en, this message translates to:
  /// **'Committed units: {quantity} units'**
  String committedUnitsCount(int quantity);

  /// No description provided for @reservedStatus.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reservedStatus;

  /// No description provided for @availableUnitsCount.
  ///
  /// In en, this message translates to:
  /// **'Available units: {quantity} units'**
  String availableUnitsCount(int quantity);

  /// No description provided for @liveStatus.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveStatus;

  /// No description provided for @stockCannotBeReducedBelowCommitted.
  ///
  /// In en, this message translates to:
  /// **'Stock cannot be reduced below {quantity} committed units.'**
  String stockCannotBeReducedBelowCommitted(int quantity);

  /// No description provided for @saveStock.
  ///
  /// In en, this message translates to:
  /// **'Save stock'**
  String get saveStock;

  /// No description provided for @locationAndFulfilment.
  ///
  /// In en, this message translates to:
  /// **'Location & fulfilment'**
  String get locationAndFulfilment;

  /// No description provided for @conditionsAndGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Conditions & group settings'**
  String get conditionsAndGroupSettings;

  /// No description provided for @groupQuantityBounds.
  ///
  /// In en, this message translates to:
  /// **'ÔÇó {minimum}ÔÇô{maximum} units per group'**
  String groupQuantityBounds(int minimum, int maximum);

  /// No description provided for @freeDeliveryIncluded.
  ///
  /// In en, this message translates to:
  /// **'ÔÇó Free delivery included'**
  String get freeDeliveryIncluded;

  /// No description provided for @bothTargetsRequiredBullet.
  ///
  /// In en, this message translates to:
  /// **'ÔÇó Both exact participant and quantity targets must be reached'**
  String get bothTargetsRequiredBullet;

  /// No description provided for @buyersCanCreateUnitGroups.
  ///
  /// In en, this message translates to:
  /// **'ÔÇó Buyers can create unit groups'**
  String get buyersCanCreateUnitGroups;

  /// No description provided for @sellerCreatesGroups.
  ///
  /// In en, this message translates to:
  /// **'ÔÇó Seller creates groups'**
  String get sellerCreatesGroups;

  /// No description provided for @createdByUser.
  ///
  /// In en, this message translates to:
  /// **'Created by {creator}'**
  String createdByUser(String creator);

  /// No description provided for @manageGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Manage group'**
  String get manageGroupAction;

  /// No description provided for @multiUnitPurchasing.
  ///
  /// In en, this message translates to:
  /// **'Multi-unit purchasing'**
  String get multiUnitPurchasing;

  /// No description provided for @sellerStatusAwaitingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Seller'**
  String get sellerStatusAwaitingAcceptance;

  /// No description provided for @sellerStatusOrderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmed'**
  String get sellerStatusOrderConfirmed;

  /// No description provided for @sellerStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get sellerStatusPreparing;

  /// No description provided for @sellerStatusDeliveredCollected.
  ///
  /// In en, this message translates to:
  /// **'Delivered / Collected'**
  String get sellerStatusDeliveredCollected;

  /// No description provided for @sellerStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sellerStatusCompleted;

  /// No description provided for @sellerStatusGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'{status} ┬À {group}'**
  String sellerStatusGroupLabel(String status, String group);

  /// No description provided for @sellerStatusCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{status} ┬À {count}'**
  String sellerStatusCountLabel(String status, int count);

  /// No description provided for @cancelledRejectedGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'Cancelled / rejected groups ({count})'**
  String cancelledRejectedGroupsCount(int count);

  /// No description provided for @closedGroupsHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} closed groups in history.'**
  String closedGroupsHistoryCount(int count);

  /// No description provided for @committedStockReservedTitle.
  ///
  /// In en, this message translates to:
  /// **'Committed stock stays reserved'**
  String get committedStockReservedTitle;

  /// No description provided for @committedStockReservedDescription.
  ///
  /// In en, this message translates to:
  /// **'Acceptance requires stock for the entire group. Stock cannot fall below reserved units. Price edits affect only future groups.'**
  String get committedStockReservedDescription;

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboard;

  /// No description provided for @sellerUpToDateTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date'**
  String get sellerUpToDateTitle;

  /// No description provided for @refreshAvailabilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Refresh to check current availability. Saved commitments stay protected.'**
  String get refreshAvailabilityDescription;

  /// No description provided for @refreshLatestUpdates.
  ///
  /// In en, this message translates to:
  /// **'Refresh latest updates'**
  String get refreshLatestUpdates;

  /// No description provided for @acceptedGroupOrders.
  ///
  /// In en, this message translates to:
  /// **'Accepted {group} and created {count} buyer orders.'**
  String acceptedGroupOrders(String group, int count);

  /// No description provided for @groupRejectedCommitmentsReleased.
  ///
  /// In en, this message translates to:
  /// **'Group rejected and all commitments released.'**
  String get groupRejectedCommitmentsReleased;

  /// No description provided for @awaitingSellerReviewGroup.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Seller ┬À Review group'**
  String get awaitingSellerReviewGroup;

  /// No description provided for @exactParticipantsProgress.
  ///
  /// In en, this message translates to:
  /// **'Exact participants {current}/{target} ┬À Quantity {quantity}/{quantityTarget}'**
  String exactParticipantsProgress(
    int current,
    int target,
    int quantity,
    int quantityTarget,
  );

  /// No description provided for @bothTargetsReachedJoiningLocked.
  ///
  /// In en, this message translates to:
  /// **'Both targets reached ┬À Joining locked'**
  String get bothTargetsReachedJoiningLocked;

  /// No description provided for @stockAndProtectedPricing.
  ///
  /// In en, this message translates to:
  /// **'Stock and protected pricing'**
  String get stockAndProtectedPricing;

  /// No description provided for @groupProductQuantityPrice.
  ///
  /// In en, this message translates to:
  /// **'{product} ┬À {quantity} ├ù {price}'**
  String groupProductQuantityPrice(String product, int quantity, String price);

  /// No description provided for @groupOrderValueAmount.
  ///
  /// In en, this message translates to:
  /// **'Group order value: {amount}'**
  String groupOrderValueAmount(String amount);

  /// No description provided for @unitsReservedFromStock.
  ///
  /// In en, this message translates to:
  /// **'{quantity} units reserved from {stock}-unit stock'**
  String unitsReservedFromStock(int quantity, int stock);

  /// No description provided for @committedPricesCannotBeRaised.
  ///
  /// In en, this message translates to:
  /// **'Committed prices cannot be raised.'**
  String get committedPricesCannotBeRaised;

  /// No description provided for @buyerCommitmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buyer commitments'**
  String get buyerCommitmentsTitle;

  /// No description provided for @buyerQuantityPrice.
  ///
  /// In en, this message translates to:
  /// **'{buyer} ┬À {quantity} units ┬À {amount}'**
  String buyerQuantityPrice(String buyer, int quantity, String amount);

  /// No description provided for @confirmFulfilmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm fulfilment'**
  String get confirmFulfilmentTitle;

  /// No description provided for @acceptanceCreatesBuyerOrders.
  ///
  /// In en, this message translates to:
  /// **'Acceptance automatically creates {count} buyer orders.'**
  String acceptanceCreatesBuyerOrders(int count);

  /// No description provided for @coDealDoesNotProcessPayments.
  ///
  /// In en, this message translates to:
  /// **'CoDeal never processes payments.'**
  String get coDealDoesNotProcessPayments;

  /// No description provided for @theoreticalCommissionNotCollected.
  ///
  /// In en, this message translates to:
  /// **'Theoretical 5% commission: {amount}. Not collected revenue.'**
  String theoreticalCommissionNotCollected(String amount);

  /// No description provided for @acceptCreateBuyerOrders.
  ///
  /// In en, this message translates to:
  /// **'Accept and create buyer orders'**
  String get acceptCreateBuyerOrders;

  /// No description provided for @rejectStockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reject ┬À stock unavailable'**
  String get rejectStockUnavailable;

  /// No description provided for @reviewStockConflict.
  ///
  /// In en, this message translates to:
  /// **'Review stock conflict'**
  String get reviewStockConflict;

  /// No description provided for @handoverConfirmedOrderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Handover confirmed! Order marked Completed.'**
  String get handoverConfirmedOrderCompleted;

  /// No description provided for @orderCancelledReservedUnitsReleased.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled and reserved units released.'**
  String get orderCancelledReservedUnitsReleased;

  /// No description provided for @sellerCompletedOrderRef.
  ///
  /// In en, this message translates to:
  /// **'Completed ┬À {order}'**
  String sellerCompletedOrderRef(String order);

  /// No description provided for @sellerPreparingOrderRef.
  ///
  /// In en, this message translates to:
  /// **'Preparing ┬À {order}'**
  String sellerPreparingOrderRef(String order);

  /// No description provided for @protectedOrderQuantityPrice.
  ///
  /// In en, this message translates to:
  /// **'{buyer} ┬À {quantity} ├ù {price}'**
  String protectedOrderQuantityPrice(String buyer, int quantity, String price);

  /// No description provided for @protectedOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'Protected order total {amount}'**
  String protectedOrderTotal(String amount);

  /// No description provided for @orderPhaseProgression.
  ///
  /// In en, this message translates to:
  /// **'Seller Confirmed ÔåÆ Order Confirmed ÔåÆ Preparing{completed}'**
  String orderPhaseProgression(String completed);

  /// No description provided for @fulfilmentChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Fulfilment choice'**
  String get fulfilmentChoiceTitle;

  /// No description provided for @pickupAtSellerLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup ┬À {seller}, {location}'**
  String pickupAtSellerLocation(String seller, String location);

  /// No description provided for @openingHoursValue.
  ///
  /// In en, this message translates to:
  /// **'Opening hours ┬À {hours}'**
  String openingHoursValue(String hours);

  /// No description provided for @verifyHandoverCode.
  ///
  /// In en, this message translates to:
  /// **'Verify code {code} at handover.'**
  String verifyHandoverCode(String code);

  /// No description provided for @deliveryOptionalAgreeWithBuyer.
  ///
  /// In en, this message translates to:
  /// **'Delivery is optional; agree it with the buyer.'**
  String get deliveryOptionalAgreeWithBuyer;

  /// No description provided for @buyerPickupReadyNotification.
  ///
  /// In en, this message translates to:
  /// **'Buyer notified: order is ready for pickup!'**
  String get buyerPickupReadyNotification;

  /// No description provided for @pickupNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Pickup notification sent Ô£ô'**
  String get pickupNotificationSent;

  /// No description provided for @readyForPickupNotifyBuyer.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup ┬À notify buyer'**
  String get readyForPickupNotifyBuyer;

  /// No description provided for @handoverCompletedCheck.
  ///
  /// In en, this message translates to:
  /// **'Handover completed Ô£ô'**
  String get handoverCompletedCheck;

  /// No description provided for @confirmHandoverAndComplete.
  ///
  /// In en, this message translates to:
  /// **'Confirm handover and complete'**
  String get confirmHandoverAndComplete;

  /// No description provided for @contactBuyerAction.
  ///
  /// In en, this message translates to:
  /// **'Contact buyer'**
  String get contactBuyerAction;

  /// No description provided for @cancellationAndStockIssues.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and stock issues'**
  String get cancellationAndStockIssues;

  /// No description provided for @cancellationBeforeFulfilmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Record a reason before fulfilment. Notify the buyer and release reserved units once. Settlement arrangements are outside CoDeal.'**
  String get cancellationBeforeFulfilmentDescription;

  /// No description provided for @cancelUnableToFulfil.
  ///
  /// In en, this message translates to:
  /// **'Cancel ┬À unable to fulfil'**
  String get cancelUnableToFulfil;

  /// No description provided for @sellerOrdersSummary.
  ///
  /// In en, this message translates to:
  /// **'{groups} groups awaiting acceptance ┬À {orders} buyer orders\nFilter by fulfilment status below.'**
  String sellerOrdersSummary(int groups, int orders);

  /// No description provided for @allPromotionsFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allPromotionsFilter;

  /// No description provided for @noPromotionsForStatus.
  ///
  /// In en, this message translates to:
  /// **'No {status} promotions yet.'**
  String noPromotionsForStatus(String status);

  /// No description provided for @promotionsOwnedByStore.
  ///
  /// In en, this message translates to:
  /// **'Showing promotions owned by {store} only.'**
  String promotionsOwnedByStore(String store);

  /// No description provided for @associatedGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} associated groups'**
  String associatedGroupsCount(int count);

  /// No description provided for @manageTierAction.
  ///
  /// In en, this message translates to:
  /// **'Manage tier'**
  String get manageTierAction;

  /// No description provided for @tierEditorFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tier 1 ┬À Buy alone'**
  String get tierEditorFirstTitle;

  /// No description provided for @tierEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tier {tier}'**
  String tierEditorTitle(int tier);

  /// No description provided for @minimumGroupUnits.
  ///
  /// In en, this message translates to:
  /// **'Minimum group units'**
  String get minimumGroupUnits;

  /// No description provided for @unitPriceCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price (DZD)'**
  String get unitPriceCurrencyLabel;

  /// No description provided for @saveTier.
  ///
  /// In en, this message translates to:
  /// **'Save tier'**
  String get saveTier;

  /// No description provided for @positiveTierPriceError.
  ///
  /// In en, this message translates to:
  /// **'Set a positive price for each price tier.'**
  String get positiveTierPriceError;

  /// No description provided for @baseAndGroupTierError.
  ///
  /// In en, this message translates to:
  /// **'Set a base price and at least one lower group price tier.'**
  String get baseAndGroupTierError;

  /// No description provided for @promotionDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Promotion saved as draft.'**
  String get promotionDraftSaved;

  /// No description provided for @sellerPromotionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Promotion'**
  String get sellerPromotionEditTitle;

  /// No description provided for @sellerPromotionCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Promotion'**
  String get sellerPromotionCreateTitle;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @goodDealStartsHere.
  ///
  /// In en, this message translates to:
  /// **'A good deal starts here.'**
  String get goodDealStartsHere;

  /// No description provided for @sellerPromotionSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your product and configure quantity-based group prices, stock, condition and delivery options.'**
  String get sellerPromotionSetupDescription;

  /// No description provided for @totalStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Total stock'**
  String get totalStockLabel;

  /// No description provided for @positiveStockValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 unit'**
  String get positiveStockValidation;

  /// No description provided for @stockIntegerInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative integer. Group targets must fit available stock.'**
  String get stockIntegerInstructions;

  /// No description provided for @productPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Product photo (optional)'**
  String get productPhotoOptional;

  /// No description provided for @makeItWorthSharing.
  ///
  /// In en, this message translates to:
  /// **'Make it worth sharing'**
  String get makeItWorthSharing;

  /// No description provided for @groupTierInstructions.
  ///
  /// In en, this message translates to:
  /// **'Group-buy pricing tiers ┬À Buyers choose their personal quantity separately. Configure the total group quantity required for each tier.'**
  String get groupTierInstructions;

  /// No description provided for @tierOneBuyAlone.
  ///
  /// In en, this message translates to:
  /// **'Tier 1 ┬À Buy alone'**
  String get tierOneBuyAlone;

  /// No description provided for @tierNumberGroupUnits.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} ┬À {quantity}+ total group units'**
  String tierNumberGroupUnits(int tier, int quantity);

  /// No description provided for @noGroupRequired.
  ///
  /// In en, this message translates to:
  /// **'No group required'**
  String get noGroupRequired;

  /// No description provided for @tierSavingsPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Save {savings} per unit'**
  String tierSavingsPerUnit(String savings);

  /// No description provided for @removeTierTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove tier'**
  String get removeTierTooltip;

  /// No description provided for @editTierAction.
  ///
  /// In en, this message translates to:
  /// **'Edit tier'**
  String get editTierAction;

  /// No description provided for @addPriceTier.
  ///
  /// In en, this message translates to:
  /// **'Add price tier'**
  String get addPriceTier;

  /// No description provided for @groundRulesHeading.
  ///
  /// In en, this message translates to:
  /// **'Set the ground rules'**
  String get groundRulesHeading;

  /// No description provided for @promotionConditionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Promotion conditions'**
  String get promotionConditionsHeading;

  /// No description provided for @promotionConditionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Set exact participant capacity and target units. Both must be reached. Price edits apply only to future groups; committed prices are protected.'**
  String get promotionConditionsDescription;

  /// No description provided for @allowBuyerCreatedGroups.
  ///
  /// In en, this message translates to:
  /// **'Allow buyer-created groups'**
  String get allowBuyerCreatedGroups;

  /// No description provided for @eligibleBuyersChooseTarget.
  ///
  /// In en, this message translates to:
  /// **'Eligible buyers can choose a target within your limits.'**
  String get eligibleBuyersChooseTarget;

  /// No description provided for @setPromotionDeadline.
  ///
  /// In en, this message translates to:
  /// **'Set a promotion deadline'**
  String get setPromotionDeadline;

  /// No description provided for @optionalPromotionEndDate.
  ///
  /// In en, this message translates to:
  /// **'Optional ┬À off means no promotion end date'**
  String get optionalPromotionEndDate;

  /// No description provided for @sellerLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Seller location'**
  String get sellerLocationLabel;

  /// No description provided for @optionalDeliveryPerPublication.
  ///
  /// In en, this message translates to:
  /// **'Delivery ┬À optional per publication'**
  String get optionalDeliveryPerPublication;

  /// No description provided for @deliveryPickupAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available ┬À Free delivery / pickup'**
  String get deliveryPickupAvailable;

  /// No description provided for @deliveryNotAvailablePickupOnly.
  ///
  /// In en, this message translates to:
  /// **'Not available ┬À Pickup only'**
  String get deliveryNotAvailablePickupOnly;

  /// No description provided for @createInitialGroup.
  ///
  /// In en, this message translates to:
  /// **'Create an initial group'**
  String get createInitialGroup;

  /// No description provided for @publishWithoutSellerGroup.
  ///
  /// In en, this message translates to:
  /// **'Optional ┬À off: Publish without a seller-owned group.'**
  String get publishWithoutSellerGroup;

  /// No description provided for @initialGroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial group name'**
  String get initialGroupNameLabel;

  /// No description provided for @initialGroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Store Launch Crew'**
  String get initialGroupNameHint;

  /// No description provided for @initialUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial units:'**
  String get initialUnitsLabel;

  /// No description provided for @promotionOwnedByBusiness.
  ///
  /// In en, this message translates to:
  /// **'This promotion belongs to {store}. Only your business can edit or manage it.'**
  String promotionOwnedByBusiness(String store);

  /// No description provided for @reviewPromotionChanges.
  ///
  /// In en, this message translates to:
  /// **'Review promotion changes'**
  String get reviewPromotionChanges;

  /// No description provided for @reviewSellerPromotion.
  ///
  /// In en, this message translates to:
  /// **'Review seller promotion'**
  String get reviewSellerPromotion;

  /// No description provided for @savePromotionAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get savePromotionAsDraft;

  /// No description provided for @reviewPromotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Review promotion'**
  String get reviewPromotionTitle;

  /// No description provided for @sellerPromotionStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'SELLER PROMOTION ┬À {store}'**
  String sellerPromotionStoreLabel(String store);

  /// No description provided for @reviewProductOffer.
  ///
  /// In en, this message translates to:
  /// **'Review your product offer'**
  String get reviewProductOffer;

  /// No description provided for @basePricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Base price: {price} / unit'**
  String basePricePerUnit(String price);

  /// No description provided for @conditionCategoryStockSummary.
  ///
  /// In en, this message translates to:
  /// **'{condition} ┬À {category} ┬À {stock} units in stock'**
  String conditionCategoryStockSummary(
    String condition,
    String category,
    int stock,
  );

  /// No description provided for @quantityBasedPriceTiers.
  ///
  /// In en, this message translates to:
  /// **'Quantity-based price tiers'**
  String get quantityBasedPriceTiers;

  /// No description provided for @buyAloneUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'1 unit: {price} each'**
  String buyAloneUnitPrice(String price);

  /// No description provided for @groupTierUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'{quantity}+ units: {price} each (save {savings})'**
  String groupTierUnitPrice(int quantity, String price, String savings);

  /// No description provided for @sellerLocationValue.
  ///
  /// In en, this message translates to:
  /// **'Seller location: {location}'**
  String sellerLocationValue(String location);

  /// No description provided for @deliveryOrPickupAvailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery available ┬À Free delivery / pickup'**
  String get deliveryOrPickupAvailable;

  /// No description provided for @buyerCreatedGroupsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Buyer-created groups allowed'**
  String get buyerCreatedGroupsAllowed;

  /// No description provided for @sellerManagedGroupsOnly.
  ///
  /// In en, this message translates to:
  /// **'Seller-managed groups only'**
  String get sellerManagedGroupsOnly;

  /// No description provided for @initialSellerGroupIncluded.
  ///
  /// In en, this message translates to:
  /// **'Initial seller group included'**
  String get initialSellerGroupIncluded;

  /// No description provided for @noInitialSellerGroup.
  ///
  /// In en, this message translates to:
  /// **'No initial seller group'**
  String get noInitialSellerGroup;

  /// No description provided for @initialGroupAndDeadline.
  ///
  /// In en, this message translates to:
  /// **'{groupStatus} ┬À {deadline}'**
  String initialGroupAndDeadline(String groupStatus, String deadline);

  /// No description provided for @sellerPromotionPolicy.
  ///
  /// In en, this message translates to:
  /// **'You are publishing a seller product promotion, not a buyer request. Buyers coordinate participants and quantities; you define stock, delivery and price tiers.'**
  String get sellerPromotionPolicy;

  /// No description provided for @savePromotionChanges.
  ///
  /// In en, this message translates to:
  /// **'Save promotion changes'**
  String get savePromotionChanges;

  /// No description provided for @publishSellerPromotion.
  ///
  /// In en, this message translates to:
  /// **'Publish seller promotion'**
  String get publishSellerPromotion;

  /// No description provided for @promotionPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion published'**
  String get promotionPublishedTitle;

  /// No description provided for @sellerPromotionLiveLabel.
  ///
  /// In en, this message translates to:
  /// **'SELLER PROMOTION ┬À LIVE'**
  String get sellerPromotionLiveLabel;

  /// No description provided for @yourPromotionIsLive.
  ///
  /// In en, this message translates to:
  /// **'Your promotion is live.'**
  String get yourPromotionIsLive;

  /// No description provided for @promotionUnitsAndLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'{quantity}+ total units ┬À {price} / unit'**
  String promotionUnitsAndLowestPrice(int quantity, String price);

  /// No description provided for @publishedPromotionDetails.
  ///
  /// In en, this message translates to:
  /// **'Your stock, seller quantity tiers and delivery choice are visible in buyer discovery. {initialGroupStatus}'**
  String publishedPromotionDetails(String initialGroupStatus);

  /// No description provided for @initialGroupCreated.
  ///
  /// In en, this message translates to:
  /// **'An initial group has been created.'**
  String get initialGroupCreated;

  /// No description provided for @initialGroupNotCreated.
  ///
  /// In en, this message translates to:
  /// **'No initial group has been created.'**
  String get initialGroupNotCreated;

  /// No description provided for @manageThisPromotion.
  ///
  /// In en, this message translates to:
  /// **'Manage this promotion'**
  String get manageThisPromotion;

  /// No description provided for @doneReturnWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Done & Return to Workspace'**
  String get doneReturnWorkspace;

  /// No description provided for @profileSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile has been saved.'**
  String get profileSavedMessage;

  /// No description provided for @unableToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profile.'**
  String get unableToLoadProfile;

  /// No description provided for @customerAccountUpper.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER ACCOUNT'**
  String get customerAccountUpper;

  /// No description provided for @sellerAccountUpper.
  ///
  /// In en, this message translates to:
  /// **'SELLER ACCOUNT'**
  String get sellerAccountUpper;

  /// No description provided for @enterFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get fullNameRequired;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddressLabel;

  /// No description provided for @phoneNumberOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneNumberOptionalLabel;

  /// No description provided for @enterValidAlgerianPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Algerian phone number.'**
  String get enterValidAlgerianPhone;

  /// No description provided for @selectBothWilayaAndCommune.
  ///
  /// In en, this message translates to:
  /// **'Please select both wilaya and commune.'**
  String get selectBothWilayaAndCommune;

  /// No description provided for @pleaseLoadProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'Please load your profile first.'**
  String get pleaseLoadProfileFirst;

  /// No description provided for @sellerActionOnly.
  ///
  /// In en, this message translates to:
  /// **'This action is only available for sellers.'**
  String get sellerActionOnly;

  /// No description provided for @storeNameRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Store name is required.'**
  String get storeNameRequiredMsg;

  /// No description provided for @storeCategoryRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please select a store category.'**
  String get storeCategoryRequiredMsg;

  /// No description provided for @storeLocationRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please select your store location.'**
  String get storeLocationRequiredMsg;

  /// No description provided for @passwordAuthNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Your account does not use password authentication.'**
  String get passwordAuthNotAvailable;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get currentPasswordRequired;

  /// No description provided for @passwordRequirementsMsg.
  ///
  /// In en, this message translates to:
  /// **'Your password must contain at least 8 characters, an uppercase letter, a lowercase letter and a number.'**
  String get passwordRequirementsMsg;

  /// No description provided for @passwordsDoNotMatchMsg.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatchMsg;

  /// No description provided for @chooseDifferentPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a different password.'**
  String get chooseDifferentPassword;

  /// No description provided for @currentPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get currentPasswordIncorrect;

  /// No description provided for @chooseStrongerPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password.'**
  String get chooseStrongerPassword;

  /// No description provided for @checkInternetConnectionMsg.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get checkInternetConnectionMsg;

  /// No description provided for @tooManyRequestsMsg.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get tooManyRequestsMsg;

  /// No description provided for @userAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'User account not found.'**
  String get userAccountNotFound;

  /// No description provided for @accountDisabledMsg.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get accountDisabledMsg;

  /// No description provided for @signInAgainToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get signInAgainToContinue;

  /// No description provided for @sessionChangedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your account session has changed.'**
  String get sessionChangedMsg;

  /// No description provided for @noPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get noPermissionAction;

  /// No description provided for @serviceUnavailableMsg.
  ///
  /// In en, this message translates to:
  /// **'Service unavailable. Please try again.'**
  String get serviceUnavailableMsg;

  /// No description provided for @profileNotFoundMsg.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be found.'**
  String get profileNotFoundMsg;

  /// No description provided for @unableToAccessProfile.
  ///
  /// In en, this message translates to:
  /// **'Unable to access your profile.'**
  String get unableToAccessProfile;

  /// No description provided for @completeYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeYourProfile;

  /// No description provided for @loadingYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Loading your account...'**
  String get loadingYourAccount;

  /// No description provided for @unableToLoadYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your account'**
  String get unableToLoadYourAccount;

  /// No description provided for @onboardingSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find your next great deal'**
  String get onboardingSearchHint;

  /// No description provided for @onboardingDiscoverDealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover deals'**
  String get onboardingDiscoverDealsTitle;

  /// No description provided for @onboardingDiscoverDealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find everyday favourites from local sellers. Explore by location, category and the things you love.'**
  String get onboardingDiscoverDealsSubtitle;

  /// No description provided for @onboardingBuyTogetherTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy together to save more'**
  String get onboardingBuyTogetherTitle;

  /// No description provided for @onboardingBuyTogetherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a sellerÔÇÖs group target and your own quantity separately. The combined units committed by all members unlock the same unit price for everyone.'**
  String get onboardingBuyTogetherSubtitle;

  /// No description provided for @onboardingTrackOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Track group orders'**
  String get onboardingTrackOrdersTitle;

  /// No description provided for @onboardingTrackOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep every group order in view, from seller confirmation to delivery or pickup. Know where things stand, all in one place.'**
  String get onboardingTrackOrdersSubtitle;

  /// No description provided for @onboardingOneOfThree.
  ///
  /// In en, this message translates to:
  /// **'1 of 3'**
  String get onboardingOneOfThree;

  /// No description provided for @onboardingTwoOfThree.
  ///
  /// In en, this message translates to:
  /// **'2 of 3'**
  String get onboardingTwoOfThree;

  /// No description provided for @onboardingThreeOfThree.
  ///
  /// In en, this message translates to:
  /// **'3 of 3'**
  String get onboardingThreeOfThree;

  /// No description provided for @onboardingDemoProductHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Soundcore Q45 Headphones'**
  String get onboardingDemoProductHeadphones;

  /// No description provided for @onboardingDemoSellerLocation.
  ///
  /// In en, this message translates to:
  /// **'Verdant Market ┬À Alger Centre, Alger'**
  String get onboardingDemoSellerLocation;

  /// No description provided for @onboardingDemoTier1Unit.
  ///
  /// In en, this message translates to:
  /// **'1 unit'**
  String get onboardingDemoTier1Unit;

  /// No description provided for @onboardingDemoTier5Units.
  ///
  /// In en, this message translates to:
  /// **'5+ units'**
  String get onboardingDemoTier5Units;

  /// No description provided for @onboardingDemoTier8Units.
  ///
  /// In en, this message translates to:
  /// **'8+ units'**
  String get onboardingDemoTier8Units;

  /// No description provided for @onboardingDemoTier10Units.
  ///
  /// In en, this message translates to:
  /// **'10+ units'**
  String get onboardingDemoTier10Units;

  /// No description provided for @onboardingDemoTier4Units.
  ///
  /// In en, this message translates to:
  /// **'4 units'**
  String get onboardingDemoTier4Units;

  /// No description provided for @onboardingDemoTier6Units.
  ///
  /// In en, this message translates to:
  /// **'6+ units'**
  String get onboardingDemoTier6Units;

  /// No description provided for @onboardingDemoDetails1.
  ///
  /// In en, this message translates to:
  /// **'Total group 1 ┬À Unit \$149.99 ┬À Save \$0'**
  String get onboardingDemoDetails1;

  /// No description provided for @onboardingDemoDetails5.
  ///
  /// In en, this message translates to:
  /// **'Total group 5 ┬À Unit \$129.99 ┬À Save \$20'**
  String get onboardingDemoDetails5;

  /// No description provided for @onboardingDemoDetails8.
  ///
  /// In en, this message translates to:
  /// **'Total group 8 ┬À Unit \$114.99 ┬À Save \$35'**
  String get onboardingDemoDetails8;

  /// No description provided for @onboardingDemoDetails10.
  ///
  /// In en, this message translates to:
  /// **'Total group 10 ┬À Unit \$99.99 ┬À Save \$50'**
  String get onboardingDemoDetails10;

  /// No description provided for @onboardingDemoDetailsBag1.
  ///
  /// In en, this message translates to:
  /// **'Total group 1 ┬À Unit \$40.00 ┬À Save \$0'**
  String get onboardingDemoDetailsBag1;

  /// No description provided for @onboardingDemoDetailsBag4.
  ///
  /// In en, this message translates to:
  /// **'Total group 4 ┬À Unit \$32.00 ┬À Save \$8'**
  String get onboardingDemoDetailsBag4;

  /// No description provided for @onboardingDemoDetailsBag6.
  ///
  /// In en, this message translates to:
  /// **'Total group 6 ┬À Unit \$28.00 ┬À Save \$12'**
  String get onboardingDemoDetailsBag6;

  /// No description provided for @onboardingDemoDetailsBag10.
  ///
  /// In en, this message translates to:
  /// **'Total group 10 ┬À Unit \$24.00 ┬À Save \$16'**
  String get onboardingDemoDetailsBag10;

  /// No description provided for @onboardingDemoToteName.
  ///
  /// In en, this message translates to:
  /// **'Everyday Canvas Tote'**
  String get onboardingDemoToteName;

  /// No description provided for @onboardingDemoToteOffer.
  ///
  /// In en, this message translates to:
  /// **'6+ group units ┬À \$28 / unit'**
  String get onboardingDemoToteOffer;

  /// No description provided for @onboardingDemoToteMembers.
  ///
  /// In en, this message translates to:
  /// **'4 members ┬À 6/6 units'**
  String get onboardingDemoToteMembers;

  /// No description provided for @onboardingDemoToteHint.
  ///
  /// In en, this message translates to:
  /// **'You buy 1 unit. Together, 6 units unlock \$28 per unit for everyone.'**
  String get onboardingDemoToteHint;

  /// No description provided for @onboardingMorePeopleLessPay.
  ///
  /// In en, this message translates to:
  /// **'More people. Less to pay.'**
  String get onboardingMorePeopleLessPay;

  /// No description provided for @onboardingDemoWeekendToteCircle.
  ///
  /// In en, this message translates to:
  /// **'Weekend tote circle'**
  String get onboardingDemoWeekendToteCircle;

  /// No description provided for @onboardingGroupTargetReachedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'6 of 6 units committed'**
  String get onboardingGroupTargetReachedSubtitle;

  /// No description provided for @onboardingSellerConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your order is being prepared'**
  String get onboardingSellerConfirmedSubtitle;

  /// No description provided for @onboardingOutForDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow your order in My Groups'**
  String get onboardingOutForDeliverySubtitle;

  /// No description provided for @roleJoinCoDeal.
  ///
  /// In en, this message translates to:
  /// **'Join CoDeal'**
  String get roleJoinCoDeal;

  /// No description provided for @roleHowWillYouUse.
  ///
  /// In en, this message translates to:
  /// **'How will you use CoDeal?'**
  String get roleHowWillYouUse;

  /// No description provided for @roleChooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your role to get started. Both roles use the same secure sign in.'**
  String get roleChooseRoleSubtitle;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @roleSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get roleSeller;

  /// No description provided for @roleCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover deals, buy multiple units and save with your buying groups.'**
  String get roleCustomerDescription;

  /// No description provided for @roleSellerDescription.
  ///
  /// In en, this message translates to:
  /// **'Create promotions, manage your store and fulfil group orders.'**
  String get roleSellerDescription;

  /// No description provided for @continueAsRole.
  ///
  /// In en, this message translates to:
  /// **'Continue as {role}'**
  String continueAsRole(String role);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get welcomeBack;

  /// No description provided for @signInToKeepDealsGoing.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep the good deals going.'**
  String get signInToKeepDealsGoing;

  /// No description provided for @customerAccount.
  ///
  /// In en, this message translates to:
  /// **'Customer account'**
  String get customerAccount;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @checkYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Check your details'**
  String get checkYourDetails;

  /// No description provided for @signInDetailsError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address and your password to continue.'**
  String get signInDetailsError;

  /// No description provided for @enterValidEmailExample.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, such as name@example.com.'**
  String get enterValidEmailExample;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @newToCoDealSignUp.
  ///
  /// In en, this message translates to:
  /// **'New to CoDeal? Sign up'**
  String get newToCoDealSignUp;

  /// No description provided for @yourAccountYourCommunity.
  ///
  /// In en, this message translates to:
  /// **'Your account, your community.'**
  String get yourAccountYourCommunity;

  /// No description provided for @signInCommunityBanner.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in keeps your groups, saved deals and orders in one trusted place.'**
  String get signInCommunityBanner;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @joinCoDealFindDeals.
  ///
  /// In en, this message translates to:
  /// **'Join CoDeal and find better deals together.'**
  String get joinCoDealFindDeals;

  /// No description provided for @signUpAsRole.
  ///
  /// In en, this message translates to:
  /// **'Sign up as {role}'**
  String signUpAsRole(String role);

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'555 123 456'**
  String get phoneHint;

  /// No description provided for @passwordMinChars.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordMinChars;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @reenterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reenterPassword;

  /// No description provided for @agreeTermsText.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Privacy Policy'**
  String get agreeTermsText;

  /// No description provided for @termsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the terms to continue.'**
  String get termsRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get enterValidPhoneNumber;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and weÔÇÖll send you a reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @sendResetLinkBtn.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkBtn;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a reset link has been sent.'**
  String get resetLinkSent;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password for your account.'**
  String get resetPasswordSubtitle;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @resetPasswordBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordBtn;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset successfully.'**
  String get passwordResetSuccess;

  /// No description provided for @completeYourProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeYourProfileTitle;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a few details to finish setting up your account.'**
  String get completeProfileSubtitle;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @profileCompleted.
  ///
  /// In en, this message translates to:
  /// **'Profile completed.'**
  String get profileCompleted;

  /// No description provided for @welcomeToCoDeal.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CoDeal'**
  String get welcomeToCoDeal;

  /// No description provided for @iAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get iAlreadyHaveAccount;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get googleSignInFailed;

  /// No description provided for @checkInputs.
  ///
  /// In en, this message translates to:
  /// **'Please check your inputs.'**
  String get checkInputs;

  /// No description provided for @createAccountError.
  ///
  /// In en, this message translates to:
  /// **'Could not create account. Please try again.'**
  String get createAccountError;

  /// No description provided for @signInError.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get signInError;

  /// No description provided for @forgotPasswordPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordPageTitle;

  /// No description provided for @forgotPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you back in.'**
  String get forgotPasswordHeading;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you use for CoDeal. We\'ll help you reset your password.'**
  String get forgotPasswordBody;

  /// No description provided for @sendResetLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkAction;

  /// No description provided for @rememberedPassword.
  ///
  /// In en, this message translates to:
  /// **'Remembered your password? Sign in'**
  String get rememberedPassword;

  /// No description provided for @resetPasswordPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordPageTitle;

  /// No description provided for @resetPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get resetPasswordHeading;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong password for your account.'**
  String get resetPasswordBody;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @resetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordAction;

  /// No description provided for @completeProfilePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfilePageTitle;

  /// No description provided for @completeProfileHeading.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your account'**
  String get completeProfileHeading;

  /// No description provided for @completeProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us a bit more so we can personalize your CoDeal experience.'**
  String get completeProfileBody;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @completeProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get completeProfileAction;

  /// No description provided for @signedInTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in'**
  String get signedInTitle;

  /// No description provided for @signedInBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready.'**
  String get signedInBody;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goToHome;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Join group deals from local sellers and unlock better prices.'**
  String get welcomeBody;

  /// No description provided for @getStartedAction.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStartedAction;

  /// No description provided for @alreadyHaveAccountAction.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyHaveAccountAction;

  /// No description provided for @enterNineDigitsPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter 9 digits starting with 5, 6 or 7.'**
  String get enterNineDigitsPhone;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPassword;

  /// No description provided for @betterDealsYourPeople.
  ///
  /// In en, this message translates to:
  /// **'Better deals, your people.'**
  String get betterDealsYourPeople;

  /// No description provided for @myGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'My Groups ({count})'**
  String myGroupsCount(int count);

  /// No description provided for @discoverCount.
  ///
  /// In en, this message translates to:
  /// **'Discover ({count})'**
  String discoverCount(int count);

  /// No description provided for @groupsJoinedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} groups joined by {name} ┬À {forming} community deals forming'**
  String groupsJoinedSummary(int count, String name, int forming);

  /// No description provided for @promotionGroupsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} groups for this promotion ┬À {forming} forming'**
  String promotionGroupsSummary(int count, int forming);

  /// No description provided for @searchNextGreatDeal.
  ///
  /// In en, this message translates to:
  /// **'Search for your next great deal'**
  String get searchNextGreatDeal;

  /// No description provided for @describeWhatYouWantHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you are looking for...'**
  String get describeWhatYouWantHint;

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String unitsCount(int count);

  /// No description provided for @betterTogether.
  ///
  /// In en, this message translates to:
  /// **'Better together.'**
  String get betterTogether;

  /// No description provided for @inviteGroupBody.
  ///
  /// In en, this message translates to:
  /// **'{remaining} more committed units reach the {target}-unit tier at {price} DZD per unit.'**
  String inviteGroupBody(int remaining, int target, String price);

  /// No description provided for @shareInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Share invite link'**
  String get shareInviteLink;

  /// No description provided for @copyLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLinkAction;

  /// No description provided for @messagesAction.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesAction;

  /// No description provided for @emailAction.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailAction;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @forming.
  ///
  /// In en, this message translates to:
  /// **'Forming'**
  String get forming;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groupsTitle;

  /// No description provided for @sellerWorkspace.
  ///
  /// In en, this message translates to:
  /// **'SELLER WORKSPACE'**
  String get sellerWorkspace;

  /// No description provided for @groupsSummary.
  ///
  /// In en, this message translates to:
  /// **'{groups} groups ┬À {buyers} participating buyers ┬À {promotions} promotions'**
  String groupsSummary(int groups, int buyers, int promotions);

  /// No description provided for @noGroupsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No groups match your filters.'**
  String get noGroupsMatchFilters;

  /// No description provided for @membersUnitsSeparate.
  ///
  /// In en, this message translates to:
  /// **'Members and committed units are counted separately. Each group belongs to one of your promotions.'**
  String get membersUnitsSeparate;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String membersCount(int count);

  /// No description provided for @unitsProgress.
  ///
  /// In en, this message translates to:
  /// **'{committed}/{target} units'**
  String unitsProgress(int committed, int target);

  /// No description provided for @groupMembersUnits.
  ///
  /// In en, this message translates to:
  /// **'{members} members ┬À {committed}/{target} units'**
  String groupMembersUnits(int members, int committed, int target);

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @youAreAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get youAreAllCaughtUp;

  /// No description provided for @noNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any notifications yet. We\'ll let you know when something happens.'**
  String get noNotificationsDescription;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @newNotification.
  ///
  /// In en, this message translates to:
  /// **'New notification'**
  String get newNotification;

  /// No description provided for @buyerHomeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Good things.\nBetter together.'**
  String get buyerHomeHeroTitle;

  /// No description provided for @tryDifferentSearchOrFilters.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters.'**
  String get tryDifferentSearchOrFilters;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @groupUnits.
  ///
  /// In en, this message translates to:
  /// **'group units'**
  String get groupUnits;

  /// No description provided for @unitsPlural.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unitsPlural;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get notificationsLoadError;

  /// No description provided for @notificationView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notificationView;

  /// No description provided for @notifGroupCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'New buying group'**
  String get notifGroupCreatedTitle;

  /// No description provided for @notifGroupCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'A buyer started the group \"{subject}\" on your promotion.'**
  String notifGroupCreatedBody(String subject);

  /// No description provided for @notifMemberJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'New member joined'**
  String get notifMemberJoinedTitle;

  /// No description provided for @notifMemberJoinedBody.
  ///
  /// In en, this message translates to:
  /// **'A buyer joined \"{subject}\".'**
  String notifMemberJoinedBody(String subject);

  /// No description provided for @notifTargetReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Group target reached'**
  String get notifTargetReachedTitle;

  /// No description provided for @notifTargetReachedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{subject}\" reached its target and is waiting for the seller\'s approval.'**
  String notifTargetReachedBody(String subject);

  /// No description provided for @notifSellerConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Group confirmed'**
  String get notifSellerConfirmedTitle;

  /// No description provided for @notifSellerConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'The seller confirmed \"{subject}\".'**
  String notifSellerConfirmedBody(String subject);

  /// No description provided for @notifSellerRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Group rejected'**
  String get notifSellerRejectedTitle;

  /// No description provided for @notifSellerRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The seller rejected \"{subject}\". Your units were released.'**
  String notifSellerRejectedBody(String subject);

  /// No description provided for @notifOrderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get notifOrderConfirmedTitle;

  /// No description provided for @notifOrderConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'The order for \"{subject}\" is confirmed.'**
  String notifOrderConfirmedBody(String subject);

  /// No description provided for @notifPreparingTitle.
  ///
  /// In en, this message translates to:
  /// **'Order being prepared'**
  String get notifPreparingTitle;

  /// No description provided for @notifPreparingBody.
  ///
  /// In en, this message translates to:
  /// **'The seller is preparing the order for \"{subject}\".'**
  String notifPreparingBody(String subject);

  /// No description provided for @notifDeliveredTitle.
  ///
  /// In en, this message translates to:
  /// **'Order delivered'**
  String get notifDeliveredTitle;

  /// No description provided for @notifDeliveredBody.
  ///
  /// In en, this message translates to:
  /// **'The order for \"{subject}\" was delivered.'**
  String notifDeliveredBody(String subject);

  /// No description provided for @notifCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get notifCompletedTitle;

  /// No description provided for @notifCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'The order for \"{subject}\" is complete.'**
  String notifCompletedBody(String subject);

  /// No description provided for @notifGroupCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Group cancelled'**
  String get notifGroupCancelledTitle;

  /// No description provided for @notifGroupCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'\"{subject}\" was cancelled.'**
  String notifGroupCancelledBody(String subject);

  /// No description provided for @notifGroupExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Group expired'**
  String get notifGroupExpiredTitle;

  /// No description provided for @notifGroupExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'\"{subject}\" ended before reaching its target.'**
  String notifGroupExpiredBody(String subject);

  /// No description provided for @notifPromotionHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion hidden'**
  String get notifPromotionHiddenTitle;

  /// No description provided for @notifPromotionHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'An administrator hid your promotion \"{subject}\".'**
  String notifPromotionHiddenBody(String subject);

  /// No description provided for @notifPromotionRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion restored'**
  String get notifPromotionRestoredTitle;

  /// No description provided for @notifPromotionRestoredBody.
  ///
  /// In en, this message translates to:
  /// **'An administrator restored your promotion \"{subject}\".'**
  String notifPromotionRestoredBody(String subject);

  /// No description provided for @notifAccountSuspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get notifAccountSuspendedTitle;

  /// No description provided for @notifAccountSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'An administrator suspended your account.'**
  String get notifAccountSuspendedBody;

  /// No description provided for @notifAccountReactivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account reactivated'**
  String get notifAccountReactivatedTitle;

  /// No description provided for @notifAccountReactivatedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is active again.'**
  String get notifAccountReactivatedBody;

  /// No description provided for @notifVerificationSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification request'**
  String get notifVerificationSubmittedTitle;

  /// No description provided for @notifVerificationSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{subject}\" submitted business verification for review.'**
  String notifVerificationSubmittedBody(String subject);

  /// No description provided for @notifUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notifUnknownTitle;

  /// No description provided for @notifUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'You have a new notification.'**
  String get notifUnknownBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
