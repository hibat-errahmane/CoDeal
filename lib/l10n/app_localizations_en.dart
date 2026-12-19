// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CoDeal';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Ïº┘äÏ╣Ï▒Ï¿┘èÏ®';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get finish => 'Finish';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get clear => 'Clear';

  @override
  String get reset => 'Reset';

  @override
  String get tryAgain => 'Try again';

  @override
  String get goBack => 'Go back';

  @override
  String get all => 'All';

  @override
  String get notSet => 'Not set';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get dzdCurrency => 'DZD';

  @override
  String get welcomeTagline => 'Buy Together. Save More.';

  @override
  String get welcomeHeadline => 'Good things. Better together.';

  @override
  String get welcomeSubtitle =>
      'Discover local deals, join your people and unlock better prices as a group.';

  @override
  String get getStarted => 'Get started';

  @override
  String get alreadyHaveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get welcomeFooter =>
      'Verified sellers. Real savings. Buyers pay sellers outside CoDeal.';

  @override
  String get selectedLabel => 'Selected';

  @override
  String get joinCoDeal => 'Join CoDeal';

  @override
  String get howWillYouUseCoDeal => 'How will you use CoDeal?';

  @override
  String get chooseRoleSubtitle =>
      'Choose your role to get started. Both roles use the same secure sign in.';

  @override
  String get customerRole => 'Customer';

  @override
  String get customerRoleDesc =>
      'Discover deals, buy multiple units and save with your buying groups.';

  @override
  String get sellerRole => 'Seller';

  @override
  String get sellerRoleDesc =>
      'Create promotions, manage your store and fulfil group orders.';

  @override
  String get continueAsCustomer => 'Continue as Customer';

  @override
  String get continueAsSeller => 'Continue as Seller';

  @override
  String get chooseAccountType => 'Choose your account type';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to continue to CoDeal.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orDivider => 'or';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get invalidEmailError =>
      'Enter a valid email, such as name@example.com.';

  @override
  String get passwordRequiredError => 'Password is required.';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get continueProfileSetup => 'Continue profile setup';

  @override
  String get loadingAccount => 'Loading your account...';

  @override
  String get unableToLoadAccount => 'Unable to load your account';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out';

  @override
  String get signOutConfirmMessage => 'Are you sure you want to sign out?';

  @override
  String get logOut => 'Log Out';

  @override
  String get logOutSellerConfirm =>
      'Are you sure you want to log out of your seller account?';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navMyGroups => 'My Groups';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navPromotions => 'Promotions';

  @override
  String get navGroups => 'Groups';

  @override
  String get navMessages => 'Messages';

  @override
  String get navBusiness => 'Business';

  @override
  String get myProfile => 'My Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get groupDetails => 'Group details';

  @override
  String get backToSellerGroups => 'Back to Seller Groups';

  @override
  String get backToMyGroups => 'Back to My Groups';

  @override
  String get cancelledGroupHeader => 'Cancelled';

  @override
  String cancelledGroupReason(String actor) {
    return 'Cancelled by $actor. All reservations released. No buyer orders were created. This group is closed.';
  }

  @override
  String get cancellationSourceNotRecorded => 'not recorded';

  @override
  String get orderConfirmedHeader => 'Order confirmed';

  @override
  String orderCreatedAfterAcceptance(String orderId) {
    return '$orderId ┬À Created automatically after seller acceptance. No checkout or payment step.';
  }

  @override
  String productQuantitySummary(String product, int quantity) {
    return '$product ┬À $quantity units';
  }

  @override
  String protectedPriceOrderTotals(String unitPrice, String total) {
    return 'Protected unit price $unitPrice ┬À Order total $total ┬À Free delivery';
  }

  @override
  String sellerLocationSummary(String seller, String location) {
    return 'Seller: $seller ┬À $location';
  }

  @override
  String get nextPreparing => 'Next: Preparing';

  @override
  String get sellerPreparingOrder =>
      'Your seller is preparing your order. You will receive an update when it is ready for delivery or pickup.';

  @override
  String get trackDelivery => 'Track delivery';

  @override
  String get pickupTracking => 'Pickup tracking';

  @override
  String get orderTracking => 'Order tracking';

  @override
  String get preparingPickupSelected => 'Preparing ┬À Pickup selected';

  @override
  String get preparingDeliverySelected => 'Preparing ┬À Delivery selected';

  @override
  String orderIdProductQuantity(String orderId, String product, int quantity) {
    return '$orderId ┬À $product ┬À $quantity units';
  }

  @override
  String protectedTotalAtLocation(String total, String location) {
    return 'Protected total $total ┬À $location';
  }

  @override
  String pickupCodeLabel(String code) {
    return 'Pickup code ┬À $code';
  }

  @override
  String get pickupCodeInstructions =>
      'Share this code only at handover. Collect within the agreed seller opening hours.';

  @override
  String get orderTimeline => 'Order timeline';

  @override
  String get targetReachedTimeline =>
      'Ô£ô Target Reached ┬À Both targets satisfied';

  @override
  String get sellerConfirmedTimeline =>
      'Ô£ô Seller Confirmed ┬À Stock reserved';

  @override
  String get orderConfirmedTimeline =>
      'Ô£ô Order Confirmed ┬À Created automatically';

  @override
  String get preparingTimeline => 'ÔùÅ Preparing ┬À Seller packing units';

  @override
  String get outForDeliveryTimeline =>
      'Ôùï Out for delivery / Ready for collection';

  @override
  String get completedTimeline => 'Ôùï Completed ┬À After receipt confirmation';

  @override
  String get confirmCollectedComplete => 'Confirm collected and complete';

  @override
  String get confirmDeliveredComplete => 'Confirm delivered and complete';

  @override
  String get orderCompleted => 'Order completed';

  @override
  String get deliveredCollectedCompleted =>
      'Delivered / Collected ÔåÆ Completed';

  @override
  String orderReceiptConfirmed(String orderId) {
    return '$orderId ┬À Receipt confirmed. Your order is complete.';
  }

  @override
  String get yourOrderSummary => 'Your order summary';

  @override
  String productUnitPriceSummary(
    String product,
    int quantity,
    String unitPrice,
  ) {
    return '$product ┬À $quantity ├ù $unitPrice';
  }

  @override
  String totalAndSavings(String total, String savings) {
    return 'Total $total ┬À Saved $savings';
  }

  @override
  String get orderRecordNotReceipt =>
      'This is an order record, not a payment receipt.';

  @override
  String get everyStepComplete => 'Every step complete';

  @override
  String get orderLifecycleCompleteSummary =>
      'Ô£ô Forming ÔåÆ Target Reached\nÔ£ô Awaiting Seller ÔåÆ Seller Confirmed\nÔ£ô Order Confirmed ÔåÆ Preparing\nÔ£ô Delivered/Collected ÔåÆ Completed';

  @override
  String get feedbackFormOpened => 'Feedback form opened.';

  @override
  String get rateProductAndSeller => 'Rate product and seller';

  @override
  String get backToMyOrders => 'Back to my orders';

  @override
  String get orderSummaryTitle => 'Order summary';

  @override
  String orderIdLabel(String orderId) {
    return 'Order $orderId';
  }

  @override
  String get protectedOrderPrice => 'Your protected order price';

  @override
  String unitPriceCalculation(int quantity, String unitPrice, String total) {
    return '$quantity units ├ù $unitPrice = $total';
  }

  @override
  String originalAndSavings(String original, String savings) {
    return 'Original: $original ┬À Savings: $savings';
  }

  @override
  String deliveryFreeOrPickup(String location) {
    return 'Delivery: free, or pickup in $location';
  }

  @override
  String get orderCreatedAutomatically => 'Order created automatically';

  @override
  String get orderCreatedPolicy =>
      'Seller acceptance creates one order per buyer. CoDeal never processes payments. Buyers pay sellers outside CoDeal.';

  @override
  String get viewConfirmedOrder => 'View confirmed order';

  @override
  String sellerGroupNameSummary(String seller, String group) {
    return '$seller ┬À $group';
  }

  @override
  String get sellerGroupDetails => 'Seller group details';

  @override
  String get joinedGroup => 'Joined group';

  @override
  String get availableGroup => 'Available group';

  @override
  String get createYourGroup => 'Create your group';

  @override
  String groupCreatedSuccess(String group) {
    return 'Created \"$group\"!';
  }

  @override
  String get nextDealHeadline => 'Your next deal is out there.';

  @override
  String get nextDealSubtitle =>
      'Explore promotions and find something worth sharing.';

  @override
  String get inviteYourPeople => 'Invite your people';

  @override
  String get shareGroup => 'Share group';

  @override
  String get greatSoundShared => 'Great sound is\nbetter shared.';

  @override
  String moreUnitsReachTier(int remaining, int target, String price) {
    return '$remaining more committed units reach the $target-unit tier at $price per unit.';
  }

  @override
  String groupTierPrice(int target, String price) {
    return '$target+ group units ┬À $price / unit';
  }

  @override
  String groupPeopleGoalUnits(
    int people,
    int targetPeople,
    int committed,
    int targetUnits,
  ) {
    return '$people people ┬À goal $targetPeople ┬À $committed/$targetUnits units';
  }

  @override
  String get groupInviteLink => 'Your group invite link';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get inviteLinkCopied => 'Invite link copied to clipboard!';

  @override
  String get orInviteWith => 'Or invite with';

  @override
  String get messages => 'Messages';

  @override
  String get email => 'Email';

  @override
  String get more => 'More';

  @override
  String get openingMessages => 'Opening Messages...';

  @override
  String get openingEmail => 'Opening Email...';

  @override
  String get openingShareOptions => 'Opening share options...';

  @override
  String get groupInvitePolicy =>
      'Both targets are required. Buyers settle directly with sellers outside CoDeal.';

  @override
  String saveAmountPerUnit(String price) {
    return 'Save $price/unit';
  }

  @override
  String groupPriceSummary(
    String currentPrice,
    String targetPrice,
    String total,
  ) {
    return 'Current tier: $currentPrice ┬À Target tier: $targetPrice ┬À Total: $total';
  }

  @override
  String get sellerBusinessDetails => 'Business details';

  @override
  String get sellerActivePromotions => 'Active\npromotions';

  @override
  String get sellerGroups => 'Groups';

  @override
  String get sellerParticipatingBuyers => 'Participating\nbuyers';

  @override
  String businessVerificationState(String state) {
    return 'Business verification ┬À $state';
  }

  @override
  String get sellerStartVerification => 'Start';

  @override
  String get sellerCategory => 'Category';

  @override
  String get sellerContactSupportEmail => 'Contact support@codeal.example';

  @override
  String sellerBusinessWorkspaceSummary(String storeName) {
    return 'Business workspace ┬À $storeName\nOnly your business\'s promotions appear here.';
  }

  @override
  String get sellerProfileStoreSaved => 'Store & profile details saved.';

  @override
  String get sellerEditProfileAndStore => 'Edit profile & store';

  @override
  String get sellerPersonalDetails => 'Personal details';

  @override
  String get sellerStoreDetails => 'Store details';

  @override
  String get sellerStoreName => 'Store name';

  @override
  String get sellerDescription => 'Description';

  @override
  String get sellerWebsite => 'Website';

  @override
  String get sellerStoreAddress => 'Store address';

  @override
  String get sellerCityCommune => 'City / commune';

  @override
  String get sellerSaveChanges => 'Save changes';

  @override
  String get sellerBusinessVerified => 'Business verified';

  @override
  String get sellerVerifiedBusiness => 'Verified business';

  @override
  String get sellerPendingVerification => 'Pending verification';

  @override
  String get sellerVerifiedBadge => 'VERIFIED';

  @override
  String get sellerBusinessIsVerified => 'Your business is verified';

  @override
  String get sellerApprovalDate => '22 Oct, 09:00';

  @override
  String sellerApprovedDescription(String date) {
    return 'Approved $date. Your store now shows a verified-business badge.';
  }

  @override
  String sellerApplicationDetails(
    String applicationId,
    String address,
    String email,
  ) {
    return 'Application #$applicationId\n$address\n$email';
  }

  @override
  String get sellerDocumentsVerified =>
      'Business registration ┬À verified\nRepresentative ID ┬À verified\nAddress proof ┬À verified';

  @override
  String get sellerWhatHappensNext => 'What happens next?';

  @override
  String get sellerVerifiedNextSteps =>
      'You can publish promotions and accept group orders. Keep your details current; material changes may require another review.';

  @override
  String get sellerGoToDashboard => 'Go to seller dashboard';

  @override
  String get sellerUpdateVerificationDetails => 'Update verification details';

  @override
  String get sellerUpdateDocuments => 'Update documents';

  @override
  String get sellerChangesRequired => 'CHANGES REQUIRED';

  @override
  String get sellerDocumentNeedsAttention => 'One document needs attention';

  @override
  String get sellerAddressDocumentUnreadable =>
      'Your address document is not readable. Upload a clearer copy with the full business address and issue date visible.';

  @override
  String get sellerDocumentsAcceptedWithAddressIssue =>
      'Business registration ┬À accepted\nRepresentative ID ┬À accepted\nAddress proof ┬À replace blurry image';

  @override
  String get sellerReplaceAddressProof => 'Replace address proof';

  @override
  String get sellerVerificationSupportContacted =>
      'Verification support contacted.';

  @override
  String get sellerContactVerificationSupport => 'Contact verification support';

  @override
  String get sellerBusinessVerification => 'Business verification';

  @override
  String get sellerVerificationStepsDetails =>
      '1 Business details ÔåÆ 2 Documents ÔåÆ 3 Review';

  @override
  String get sellerBuildTrust => 'Build trust with every group.';

  @override
  String get sellerVerificationIntro =>
      'Your legal business information is used to verify your store. Required fields are marked *.';

  @override
  String get sellerLegalBusinessName => 'Legal business name *';

  @override
  String get sellerBusinessType => 'Business type *';

  @override
  String get sellerRegistrationNumber => 'Registration number *';

  @override
  String get sellerTaxId => 'Tax identification number *';

  @override
  String get sellerRegisteredAddress => 'Registered address *';

  @override
  String get sellerBusinessEmail => 'Business email *';

  @override
  String get sellerBusinessPhone => 'Business phone *';

  @override
  String get sellerRetailer => 'Registered retailer';

  @override
  String get sellerWholesaler => 'Wholesaler';

  @override
  String get sellerManufacturer => 'Manufacturer';

  @override
  String get sellerContinueToDocuments => 'Continue to documents';

  @override
  String get sellerSaveAndFinishLater => 'Save and finish later';

  @override
  String get sellerSubmitForVerification => 'Submit for verification';

  @override
  String get sellerUploadAddressProofToContinue =>
      'Upload address proof to continue';

  @override
  String get sellerBusinessDocuments => 'Business documents';

  @override
  String get sellerVerificationStepsDocuments =>
      'Ô£ô Details ÔåÆ 2 Documents ÔåÆ 3 Review';

  @override
  String get sellerVerifyBusiness => 'Verify your business.';

  @override
  String get sellerDocumentsIntro =>
      'Use clear, complete documents that match your business name and registered address.';

  @override
  String get sellerBusinessRegistrationDocument => 'Business registration *';

  @override
  String sellerUploadedFileSummary(String format, String size) {
    return 'Ô£ô Uploaded ┬À $format ┬À $size';
  }

  @override
  String get sellerCommercialRegisterHelp =>
      'Commercial register ┬À all pages visible';

  @override
  String get sellerReplaceDocument => 'Replace document';

  @override
  String get sellerRegistrationFileSelected =>
      'Business registration file selected.';

  @override
  String get sellerRepresentativeIdentity => 'Representative identity *';

  @override
  String get sellerGovernmentIdHelp => 'Government-issued ID ┬À front and back';

  @override
  String get sellerRepresentativeFileSelected =>
      'Representative ID file selected.';

  @override
  String get sellerAddressProof => 'Proof of business address *';

  @override
  String get sellerAddressProofHelp =>
      'Utility bill or lease ┬À issued within 3 months';

  @override
  String get sellerAddressProofUploaded => 'Ô£ô Uploaded ┬À PDF ┬À 0.9 MB';

  @override
  String get sellerUploadRequired => 'Upload required';

  @override
  String get sellerReplaceAddressDocument => 'Replace address document';

  @override
  String get sellerUploadAddressDocument => 'Upload address document';

  @override
  String get sellerAcceptedFileTypes =>
      'Accepted: PDF, JPG or PNG ┬À up to 10 MB per document';

  @override
  String get sellerConfirmDetailsAccurate =>
      'I confirm these details are accurate.';

  @override
  String get sellerDocumentPrivacy =>
      'Documents are shared only with the verification team and are not visible on your public store profile.';

  @override
  String get sellerVerificationStatus => 'Verification status';

  @override
  String get sellerInReview => 'IN REVIEW';

  @override
  String get sellerApplicationInReview => 'Your application is in review';

  @override
  String get sellerSubmittedReviewPending =>
      'Submitted just now. You do not need to resubmit while the review is pending.';

  @override
  String get sellerDocumentsReceived =>
      'Business registration ┬À received\nRepresentative ID ┬À received\nAddress proof ┬À received';

  @override
  String get sellerReviewCompletedNextSteps =>
      'We will notify you when the review is complete. Your store remains unverified until approval. You can keep preparing promotions as drafts.';

  @override
  String get sellerBackToBusinessProfile => 'Back to business profile';

  @override
  String get adminDashboardLabel => 'ADMIN DASHBOARD';

  @override
  String get adminMarketManagement => 'MARKETPLACE MANAGEMENT';

  @override
  String adminWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get adminHomeDescription =>
      'Manage your buyers, sellers and marketplace promotions.';

  @override
  String get adminNameFallback => 'Admin';

  @override
  String get adminOverview => 'Marketplace overview';

  @override
  String get adminAccountStatistics => 'Account statistics';

  @override
  String get adminTotalBuyers => 'Total buyers';

  @override
  String get adminTotalSellers => 'Total sellers';

  @override
  String get adminTotalAccounts => 'Total accounts';

  @override
  String get adminSuspendedAccounts => 'Suspended accounts';

  @override
  String get adminQuickManagement => 'Quick management';

  @override
  String get adminChooseManagementSection => 'Choose a section to manage';

  @override
  String get adminManageBuyers => 'Manage buyers';

  @override
  String get adminManageCustomersDescription =>
      'View and manage customer accounts';

  @override
  String get adminManageSellers => 'Manage sellers';

  @override
  String get adminManageSellersDescription => 'View and manage seller accounts';

  @override
  String get adminManagePromotions => 'Manage promotions';

  @override
  String get adminManagePromotionsDescription => 'Review and moderate listings';

  @override
  String get adminSignOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get adminLoadDashboardError => 'Unable to load dashboard statistics.';

  @override
  String get adminLoadAccountsError =>
      'Unable to load accounts. Check Firebase permissions.';

  @override
  String adminAccountsSubtitle(String accountType) {
    return 'View and manage $accountType accounts.';
  }

  @override
  String get adminSearchAccounts => 'Search accounts...';

  @override
  String adminAccountsFound(int count) {
    return '$count accounts found';
  }

  @override
  String get adminNoAccountsFound => 'No accounts found.';

  @override
  String get adminSuspendAccountQuestion => 'Suspend account?';

  @override
  String get adminReactivateAccountQuestion => 'Reactivate account?';

  @override
  String adminConfirmSuspendAccount(String name) {
    return 'Are you sure you want to suspend $name?';
  }

  @override
  String adminConfirmRestoreAccount(String name) {
    return 'Do you want to restore access for $name?';
  }

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminReactivate => 'Reactivate';

  @override
  String get adminAccountSuspendedSuccess => 'Account suspended successfully.';

  @override
  String get adminAccountReactivatedSuccess =>
      'Account reactivated successfully.';

  @override
  String adminUnableToUpdateAccount(String error) {
    return 'Unable to update account: $error';
  }

  @override
  String get adminAccountDetails => 'Account details';

  @override
  String get adminPhone => 'Phone';

  @override
  String get adminRole => 'Role';

  @override
  String get adminCommune => 'Commune';

  @override
  String get adminStore => 'Store';

  @override
  String get adminStatus => 'Status';

  @override
  String get adminNotProvided => 'Not provided';

  @override
  String get adminUnknownUser => 'Unknown user';

  @override
  String get adminDetails => 'Details';

  @override
  String get adminUnableToLoadPromotions =>
      'Unable to load promotions. Check Firebase permissions.';

  @override
  String get adminPromotionPausedBySeller =>
      'This promotion was paused by its seller.';

  @override
  String get adminHidePromotionQuestion => 'Hide promotion?';

  @override
  String get adminRestorePromotionQuestion => 'Restore promotion?';

  @override
  String get adminPromotionHiddenExplanation =>
      'This promotion will no longer be available to buyers.';

  @override
  String get adminPromotionRestoredExplanation =>
      'This promotion will become visible again.';

  @override
  String get adminHide => 'Hide';

  @override
  String get adminRestore => 'Restore';

  @override
  String get adminPromotionHiddenSuccess => 'Promotion hidden successfully.';

  @override
  String get adminPromotionRestoredSuccess =>
      'Promotion restored successfully.';

  @override
  String adminUnableToUpdatePromotion(String error) {
    return 'Unable to update promotion: $error';
  }

  @override
  String get adminPromotionsManagement => 'Promotions Management';

  @override
  String get adminReviewPromotionsSubtitle =>
      'Review and manage marketplace listings.';

  @override
  String get adminNoPromotions => 'No promotions available.';

  @override
  String get adminUnknownPromotion => 'Untitled promotion';

  @override
  String get adminUnknownSeller => 'Unknown seller';

  @override
  String adminSellerValue(String seller) {
    return 'Seller: $seller';
  }

  @override
  String adminCategoryValue(String category) {
    return 'Category: $category';
  }

  @override
  String get adminHiddenByAdmin => 'Hidden by admin';

  @override
  String get adminPausedBySeller => 'Paused by seller';

  @override
  String get adminPublished => 'Published';

  @override
  String get adminBuyerManagementTitle => 'Buyers Management';

  @override
  String get adminSellerManagementTitle => 'Sellers Management';

  @override
  String get adminSuspended => 'Suspended';

  @override
  String get adminOtherCategory => 'Other';

  @override
  String get adminOverviewTab => 'Overview';

  @override
  String get adminBuyersTab => 'Buyers';

  @override
  String get adminSellersTab => 'Sellers';

  @override
  String get adminPromotionsTab => 'Promotions';

  @override
  String get onboardingFindDeal => 'Find your next great deal';

  @override
  String get onboardingHeadphonesName => 'Soundcore Q45 Headphones';

  @override
  String get onboardingExampleSeller => 'Verdant Market ┬À Alger Centre, Alger';

  @override
  String onboardingTierUnits(int count) {
    return '$count+ units';
  }

  @override
  String onboardingTierSummary(int total, String price, String saving) {
    return 'Total group $total ┬À Unit $price ┬À Save $saving';
  }

  @override
  String get onboardingOneUnit => '1 unit';

  @override
  String get onboardingBuyNow => 'Buy now';

  @override
  String get onboardingJoin => 'Join';

  @override
  String get onboardingEverydayTote => 'Everyday Canvas Tote';

  @override
  String onboardingToteTier(String price) {
    return '6+ group units ┬À $price / unit';
  }

  @override
  String onboardingMembersUnits(int members, int units, int target) {
    return '$members members ┬À $units/$target units';
  }

  @override
  String onboardingGroupPriceExplanation(int units, String price) {
    return 'You buy 1 unit. Together, $units units unlock $price per unit for everyone.';
  }

  @override
  String get onboardingMorePeople => 'More people. Less to pay.';

  @override
  String get onboardingBuyTogether => 'Buy together to save more';

  @override
  String get onboardingWeekendToteCircle => 'Weekend tote circle';

  @override
  String get onboardingOnTheWay => 'On the way';

  @override
  String get onboardingGroupTargetReached => 'Group target reached';

  @override
  String onboardingCommittedUnits(int committed, int target) {
    return '$committed of $target units committed';
  }

  @override
  String get onboardingSellerConfirmed => 'Seller confirmed';

  @override
  String get onboardingOrderBeingPrepared => 'Your order is being prepared';

  @override
  String get onboardingOutForDelivery => 'Out for delivery';

  @override
  String get onboardingFollowOrder => 'Follow your order in My Groups';

  @override
  String get profileSavedSuccess => 'Your profile has been saved.';

  @override
  String get profileLoadError => 'Unable to load profile.';

  @override
  String get yourLocation => 'Your location';

  @override
  String get buyerNoDealsFound => 'No deals found';

  @override
  String get buyerChangeSearchOrFilters =>
      'Try changing your search or filters.';

  @override
  String get buyerUnableToLoadDeals => 'Unable to load deals';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get locationLoadError => 'Unable to load locations. Please try again.';

  @override
  String get communeLabel => 'Commune';

  @override
  String get selectWilaya => 'Select your wilaya';

  @override
  String get selectCommune => 'Select your commune';

  @override
  String get selectWilayaFirst => 'Select a wilaya first';

  @override
  String get buyerRequestParticipantsRequired =>
      'At least two participants are required.';

  @override
  String get buyerRequestValidInitialQuantity =>
      'Enter a valid initial quantity.';

  @override
  String get buyerRequestQuantityExceedsTarget =>
      'Your quantity cannot exceed the group target.';

  @override
  String get buyerRequestFutureDeadline => 'Please select a future deadline.';

  @override
  String get buyerRequestPublishedSuccess =>
      'Buyer request published successfully!';

  @override
  String get categoryLabel => 'Category';

  @override
  String get conditionLikeNew => 'Like New';

  @override
  String get conditionGood => 'Good';

  @override
  String get continueToGroupSetup => 'Continue to group setup';

  @override
  String get buyerRequestParticipantsStep => 'Participants and quantity';

  @override
  String get buyerRequestSetExactGroupSize => 'Set an exact group size.';

  @override
  String get buyerRequestCapacityExplanation =>
      'Exact participant capacity AND target units must both be reached. Count people and units separately.';

  @override
  String get buyerRequestParticipantGoalHint =>
      'Participant goal ┬À separate from units';

  @override
  String get buyerRequestCommittedQuantityHint =>
      'Your committed quantity ┬À units';

  @override
  String get buyerRequestTargetQuantityHint =>
      'Target total group quantity ┬À units';

  @override
  String quantityUnits(int quantity) {
    return '$quantity units';
  }

  @override
  String get buyerRequestWilayaLabel => 'Wilaya for this publication';

  @override
  String get enterWilayaHint => 'Enter wilaya';

  @override
  String get buyerRequestCityLabel => 'City / commune for this publication';

  @override
  String get enterCityOrCommuneHint => 'Enter city or commune';

  @override
  String get buyerRequestOfferDelivery => 'Offer delivery for this publication';

  @override
  String get buyerRequestReviewAction => 'Review request';

  @override
  String get buyerRequestReviewStep => 'Check before publishing';

  @override
  String get buyerRequestReadyToCoordinate => 'Ready to coordinate?';

  @override
  String buyerRequestGoalSummary(int participants) {
    return 'Goal: $participants participants ┬À 1 person committed';
  }

  @override
  String buyerRequestCommitmentSummary(int quantity, int target) {
    return 'Your commitment: $quantity units ┬À Target: $target units';
  }

  @override
  String buyerRequestLocationSummary(String city, String wilaya) {
    return 'Location: $city, $wilaya';
  }

  @override
  String buyerRequestDeadlineSummary(String deadline) {
    return 'Deadline: $deadline';
  }

  @override
  String get buyerRequestWorkspaceLive => 'BUYER WORKSPACE ┬À LIVE';

  @override
  String get buyerRequestPublishedHeadline => 'Your request is published!';

  @override
  String buyerRequestPublishedParticipants(int goal, int quantity, int target) {
    return '1 participant ┬À goal $goal ┬À $quantity/$target units committed';
  }

  @override
  String get buyerRequestPublishedExplanation =>
      'Your request has been saved in CoDeal. Other buyers can discover it and coordinate their quantities.';

  @override
  String get buyerRequestPublicationReference => 'Publication reference';

  @override
  String get backToBuyerWorkspace => 'Back to buyer workspace';

  @override
  String get leftGroupSuccess => 'Left group and released committed units.';

  @override
  String get cancelGroupQuestion => 'Cancel this group?';

  @override
  String get cancelGroupExplanation =>
      'This will close the group for everyone. Only the group creator or the promotion seller can cancel it.';

  @override
  String get keepGroup => 'Keep group';

  @override
  String get cancelGroupAction => 'Cancel group';

  @override
  String groupCancelledBy(String actor) {
    return 'Group cancelled by the $actor.';
  }

  @override
  String get commitmentIncreaseSuccess => 'Your commitment has been increased.';

  @override
  String get groupCreatorActor => 'group creator';

  @override
  String get sellerNameFallback => 'Unknown seller';

  @override
  String promotionEndsDate(String date) {
    return 'Ends $date';
  }

  @override
  String get noActivePromotionsForGroups =>
      'No active promotions available right now.';

  @override
  String get promotionHasNoGroupTiers =>
      'This promotion has no group quantity tiers.';

  @override
  String get createGroupTagline => 'A little teamwork. A much better price.';

  @override
  String get choosePromotion => 'Choose a promotion';

  @override
  String get activePromotionsWithTiersOnly =>
      'Only active promotions with group tiers and available stock are listed.';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get selectedGroupPrice => 'Selected group price';

  @override
  String get targetUnitsLabel => 'Target units:';

  @override
  String get participantCapacitySeparate =>
      'Participant capacity ┬À separate from units';

  @override
  String get minimumParticipantsValidation =>
      'Enter a goal of at least 2 participants.';

  @override
  String get yourWilayaForGroup => 'Your wilaya for this group';

  @override
  String get yourCityForGroup => 'Your city for this group';

  @override
  String get yourPersonalQuantity => 'Your personal quantity';

  @override
  String groupInitialCommitmentSummary(
    int quantity,
    int target,
    int remaining,
    String subtotal,
  ) {
    return '1 member ┬À $quantity/$target units ┬À $remaining more units needed\nYour subtotal: $subtotal (Conditional on $target group units.)';
  }

  @override
  String groupDeliverySubtotalSummary(
    String delivery,
    int quantity,
    String subtotal,
    int target,
  ) {
    return '$delivery ┬À Your $quantity units cost $subtotal at $target committed units.';
  }

  @override
  String get inviteFriends => 'Invite Friends';

  @override
  String get openGroupChat => 'Open Group Chat';

  @override
  String get groupCommitmentRules => 'Group Commitment Rules';

  @override
  String get groupLifecycleStatus => 'Group Lifecycle Status';

  @override
  String get connectionHelp => 'Connection Help';

  @override
  String joinedGroupWelcome(String group, String actor) {
    return 'You\'re in! Welcome to $group. $actor is included in the totals below.';
  }

  @override
  String get targetReachedBothGoalsMet => 'Target Reached ┬À Both goals met';

  @override
  String get expiredCommitmentsReleased => 'Expired ┬À Commitments released';

  @override
  String get cancelledGroupClosed => 'Cancelled ┬À Group closed';

  @override
  String get formingCurrentStep => '1 Forming ┬À current step';

  @override
  String get groupLifecycleStages =>
      'Target Reached ÔåÆ Awaiting Seller ÔåÆ Seller Confirmed ÔåÆ Order Confirmed ÔåÆ Preparing ÔåÆ Delivered/Collected ÔåÆ Completed';

  @override
  String get groupDeadlinePolicy =>
      'If either target is missing at the deadline, the group expires. Seller rejection releases commitments.';

  @override
  String deliveryAtLocation(String location) {
    return 'Delivery available ┬À pickup at $location.';
  }

  @override
  String pickupAtLocation(String location) {
    return 'Pickup only ┬À collect at $location.';
  }

  @override
  String createdByAtLocation(String creator, String location) {
    return 'Created by $creator ┬À $location';
  }

  @override
  String committedUnitsOfTarget(int committed, int target) {
    return '$committed / $target units committed';
  }

  @override
  String currentUserName(String name) {
    return '$name (you)';
  }

  @override
  String capacityFullJoiningClosed(
    int participants,
    int participantTarget,
    int committed,
    int unitTarget,
    int remaining,
  ) {
    return 'Capacity full - $participants/$participantTarget participants. $committed/$unitTarget units committed. $remaining units still needed. New joining is closed. Existing members may increase quantities.';
  }

  @override
  String increaseMyQuantityAction(int quantity) {
    return 'Increase my quantity ┬À add $quantity units';
  }

  @override
  String get leaveGroupAction => 'Leave group...';

  @override
  String get openChatAction => 'Open Chat';

  @override
  String get groupMembers => 'Group members';

  @override
  String groupParticipantCapacity(int participants, int capacity) {
    return '$participants participants ┬À capacity $capacity';
  }

  @override
  String groupCreatorQuantity(int quantity) {
    return 'Group creator ┬À $quantity units';
  }

  @override
  String quantityPrice(int quantity, String price) {
    return '$quantity units ┬À $price';
  }

  @override
  String get reviewBuyerCommitmentsNote =>
      'Review buyer commitments and pricing. Accepting the group creates buyer orders; buyers settle outside CoDeal.';

  @override
  String get protectedPriceAcceptanceNote =>
      'Your committed price is protected. Seller acceptance automatically creates orders. Buyers settle outside CoDeal.';

  @override
  String get groupFormingHeader => 'Group forming';

  @override
  String get collectingCommitments => 'Collecting commitments';

  @override
  String groupNeedsTargets(String group, int units, int participants) {
    return '$group is still forming. The group needs $units units and $participants participants to reach its goals.';
  }

  @override
  String dealProductName(String product) {
    return 'Deal: $product';
  }

  @override
  String get groupTargetReachedHeader => 'Target reached';

  @override
  String bothTargetsSatisfiedSummary(
    String group,
    int participants,
    int units,
  ) {
    return '$group ┬À Both targets satisfied. $participants exact participants and $units committed units.';
  }

  @override
  String get bothTargetsJoiningLocked =>
      'Both targets reached ┬À Joining locked';

  @override
  String unitPriceLocked(String price) {
    return '$price / unit locked';
  }

  @override
  String currentAndTargetUnitPrice(String price) {
    return 'Current and target: $price/unit';
  }

  @override
  String finalTierUnitsRemaining(int units) {
    return 'Final pricing tier ┬À $units units remaining';
  }

  @override
  String yourGroupTotal(String total) {
    return 'Your group total: $total';
  }

  @override
  String get noChangesAfterGroupSuccess =>
      'No new members or quantity changes after success.';

  @override
  String get viewSellerResponseStatus => 'View seller response status';

  @override
  String get groupDetailsBackAction => 'Back to group details';

  @override
  String get awaitingSellerHeader => 'Awaiting seller';

  @override
  String get groupRulesTitle => 'Group rules';

  @override
  String get awaitingSellerTitle => 'Awaiting Seller';

  @override
  String sellerCheckingStock(String seller) {
    return 'Both targets reached. Joining is locked. $seller is checking stock and fulfilment.';
  }

  @override
  String get yourCommitmentProtected => 'Your commitment is protected';

  @override
  String committedAtUnitPrice(String price) {
    return 'Committed at $price / unit';
  }

  @override
  String sellerResponseWithinHours(int hours) {
    return 'Seller response due in $hours hours. No response in time releases commitments automatically.';
  }

  @override
  String get whatHappensNext => 'What happens next';

  @override
  String get sellerResponseOutcomes =>
      'Acceptance ÔåÆ Seller Confirmed ÔåÆ buyer orders created automatically. Rejection or no response closes the group and releases commitments.';

  @override
  String get checkingLatestSellerStatus => 'Checking latest seller status...';

  @override
  String get refreshSellerResponse => 'Refresh seller response';

  @override
  String get viewCommitmentRules => 'View commitment rules';

  @override
  String get twoTargetsOneCommitmentTitle =>
      'Two targets. One clear commitment.';

  @override
  String get twoTargetsRule =>
      'Success requires EXACT participant capacity and at least the target quantity. Units alone never trigger success.';

  @override
  String get whileFormingTitle => 'While Forming';

  @override
  String get whileFormingRule =>
      'Join once per account. Use whole quantities within available stock. Leave with confirmation or change your quantity. If capacity is full but units are short, only existing members can increase quantities.';

  @override
  String get afterBothTargetsTitle => 'After both targets';

  @override
  String get afterBothTargetsRule =>
      'Joining and quantity edits lock. Seller acceptance creates buyer orders automatically. Rejection, expiration or cancellation releases commitments.';

  @override
  String get priceProtectionFulfilmentTitle =>
      'Price protection and fulfilment';

  @override
  String get priceProtectionFulfilmentRule =>
      'Seller edits cannot raise a committed unit price or reduce stock below reserved units. A changed quantity must be reviewed before confirmation. Delivery is optional; pickup remains available.';

  @override
  String get noMoneyHandledTitle => 'No money handled by CoDeal';

  @override
  String get noMoneyHandledRule =>
      'Buyers pay sellers entirely outside CoDeal. Order totals are informational. The 5% commission is theoretical only and never collected revenue.';

  @override
  String get backToMyGroup => 'Back to my group';

  @override
  String get sellerConfirmedHeader => 'Seller confirmed';

  @override
  String get sellerConfirmedTitle => 'Seller Confirmed';

  @override
  String sellerAcceptedAllUnits(String seller, int units) {
    return '$seller accepted all $units units at the agreed price.';
  }

  @override
  String get buyerOrdersCreatedAutomatically =>
      'Buyer orders created automatically';

  @override
  String get ordersCreatedNextSteps =>
      'Orders created for all committed participants.\nNext: Order Confirmed, then Preparing.\nCoDeal never handles buyer or seller funds.';

  @override
  String get openMyConfirmedOrder => 'Open my confirmed order';

  @override
  String get viewOrderSummary => 'View order summary';

  @override
  String get sellerRejectedHeader => 'Seller rejected';

  @override
  String get closedNoJoining => 'Closed ┬À No joining';

  @override
  String sellerRejectedReason(String reason) {
    return 'The seller could not fulfil the requested stock. Reason: $reason. Commitments released; no orders created. This group is closed.';
  }

  @override
  String get supplierShortage => 'supplier shortage';

  @override
  String plannedTargetPrice(String price) {
    return 'Planned target price: $price/unit.';
  }

  @override
  String get newGroupFromAvailableDeal =>
      'Start a new group from an available deal; do not restart this closed group.';

  @override
  String get findAnotherGroup => 'Find another group';

  @override
  String get expiredGroupHeader => 'Expired';

  @override
  String expiredGroupSummary(String group) {
    return '$group ┬À Deadline passed before both targets were reached. All commitments released. Closed groups cannot be joined.';
  }

  @override
  String get leaveGroupQuestion => 'Leave this group?';

  @override
  String leaveGroupExplanation(int quantity) {
    return 'Your $quantity committed units will be released. Your place and agreed price will not be reserved. You can leave only while the group is Forming.';
  }

  @override
  String afterLeavingGroup(String group) {
    return 'After leaving $group';
  }

  @override
  String participantCountChange(int before, int target, int after) {
    return 'Participants $before/$target ÔåÆ $after/$target';
  }

  @override
  String committedUnitsChange(int before, int target, int after) {
    return 'Committed units $before/$target ÔåÆ $after/$target';
  }

  @override
  String get bothTargetsStillRequired => 'Both targets will still be required.';

  @override
  String get stayInGroup => 'Stay in group';

  @override
  String leaveAndReleaseUnits(int quantity) {
    return 'Leave and release $quantity units';
  }

  @override
  String get increaseQuantityQuestion => 'Increase your quantity?';

  @override
  String fullGroupSummary(
    String group,
    int participants,
    int participantTarget,
    int units,
    int unitTarget,
  ) {
    return '$group ┬À Capacity full\nParticipants $participants/$participantTarget ┬À Units $units/$unitTarget';
  }

  @override
  String quantityChangeSummary(int before, int after) {
    return 'Your quantity: $before ÔåÆ $after units';
  }

  @override
  String groupUnitsChangeSummary(int before, int after, int target) {
    return 'Group units: $before ÔåÆ $after/$target';
  }

  @override
  String targetTierPriceSummary(String price) {
    return 'Target tier: $price/unit';
  }

  @override
  String newCommittedTotal(String total) {
    return 'New committed total: $total';
  }

  @override
  String participantCapacityRemainsExact(int capacity) {
    return 'Participant capacity remains exactly $capacity.';
  }

  @override
  String get wholeQuantitiesOnlyNotice =>
      'Whole quantities only. Reserve the additional units only if stock is still available. If stock changes, keep the original commitment and retry.';

  @override
  String confirmQuantityBothTargets(int quantity) {
    return 'Confirm $quantity units ┬À both targets reached';
  }

  @override
  String keepCurrentQuantity(int quantity) {
    return 'Keep $quantity units';
  }

  @override
  String get connectionLost => 'Connection lost';

  @override
  String get groupRefreshError =>
      'I couldn\'t refresh the group. Your last saved commitment is unchanged. Check your connection and try again.';

  @override
  String get noDuplicateRequests => 'No duplicate requests';

  @override
  String get retrySameRequestExplanation =>
      'Retry uses the same request. Joining twice cannot create two memberships or duplicate orders.';

  @override
  String get retryGroupRefresh => 'Retry group refresh';

  @override
  String get keepLastSavedView => 'Keep last saved view';

  @override
  String authenticatedWelcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get authenticatedSuccessMessage =>
      'You are successfully authenticated.';

  @override
  String get sellerBusinessTypeRetailer => 'Registered retailer';

  @override
  String get sellerBusinessTypeWholesaler => 'Wholesaler';

  @override
  String get sellerBusinessTypeManufacturer => 'Manufacturer';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get location => 'Location';

  @override
  String get buyerAccount => 'Buyer Account';

  @override
  String get sellerAccount => 'Seller Account';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get thereFallback => 'there';

  @override
  String get homeHeadline => 'Good things.\nBetter together.';

  @override
  String get searchDealsHint => 'Search for your next great deal';

  @override
  String get catElectronics => 'Electronics';

  @override
  String get catFashion => 'Fashion';

  @override
  String get catBeauty => 'Beauty';

  @override
  String get catFood => 'Food';

  @override
  String get catHome => 'Home';

  @override
  String get catOutdoor => 'Outdoor';

  @override
  String get catOther => 'Other';

  @override
  String get bannerTitle => 'More people. Less to pay.';

  @override
  String get bannerSubtitle => 'Join a group. Unlock the price. Save together.';

  @override
  String get featuredSectionTitle => 'The deal to get together for';

  @override
  String get featuredSectionSubtitle => 'Better prices when we buy together.';

  @override
  String get filterLocation => 'Location';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterPrice => 'Price';

  @override
  String get filterCondition => 'Condition';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get allLocations => 'All locations';

  @override
  String get selectPriceRange => 'Select Price Range';

  @override
  String get anyPrice => 'Any price';

  @override
  String get under5000 => 'Under 5,000 DZD';

  @override
  String get price5kTo15k => '5,000 - 15,000 DZD';

  @override
  String get price15kTo30k => '15,000 - 30,000 DZD';

  @override
  String get over30k => 'Over 30,000 DZD';

  @override
  String get selectCondition => 'Select Condition';

  @override
  String get allConditions => 'All conditions';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionUsed => 'Used';

  @override
  String get conditionRefurbished => 'Refurbished';

  @override
  String get searchResults => 'Search results';

  @override
  String get popularRightNow => 'Popular right now';

  @override
  String get viewAll => 'View all';

  @override
  String dealsFoundCount(int count) {
    return '$count deals found';
  }

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSubtitle => 'Find your next great deal.';

  @override
  String get searchPromotionsHint => 'Search promotions...';

  @override
  String get searchYourPromotionsHint => 'Search your promotions...';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noDealsFound => 'No deals match your filters';

  @override
  String get noDealsFoundSubtitle =>
      'Try clearing a filter or searching for something else.';

  @override
  String get dealDetailsTitle => 'Deal details';

  @override
  String get unableToLoadPromo => 'Unable to load this promotion.';

  @override
  String get noDeadlineSpecified => 'No deadline specified';

  @override
  String get promotionExpired => 'Promotion expired';

  @override
  String daysLeft(int count) {
    return '$count days left';
  }

  @override
  String hoursLeft(int count) {
    return '$count hours left';
  }

  @override
  String minutesLeft(int count) {
    return '$count minutes left';
  }

  @override
  String get lessThanOneMinuteLeft => 'Less than one minute left';

  @override
  String get deliveryAvailable => 'Delivery available';

  @override
  String get pickupOnly => 'Pickup only';

  @override
  String get verifiedSeller => 'Verified seller';

  @override
  String get groupBuyTiers => 'Group-buy pricing tiers';

  @override
  String get buyAlone => 'Buy alone';

  @override
  String unitsPlus(int count) {
    return '$count+ units';
  }

  @override
  String availableStockCount(int count) {
    return '$count units left';
  }

  @override
  String get joinGroup => 'Join group';

  @override
  String get createGroup => 'Create group';

  @override
  String get viewGroups => 'View groups';

  @override
  String get buyingGroupsTitle => 'Buying groups';

  @override
  String get groupsTagline => 'Better deals, your people.';

  @override
  String myGroupsTabCount(int count) {
    return 'My Groups ($count)';
  }

  @override
  String communityDealsTabCount(int count) {
    return 'Community Deals ($count forming)';
  }

  @override
  String get publishBuyerRequest => 'Publish a buyer request';

  @override
  String get filterActive => 'Active';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get filterNearly => 'Nearly';

  @override
  String get filterExpired => 'Expired';

  @override
  String get filterCancelled => 'Cancelled';

  @override
  String noMyGroupsTitle(String filter) {
    return 'You have not joined any $filter groups yet';
  }

  @override
  String noCommunityGroupsTitle(String filter) {
    return 'No $filter community deals forming right now';
  }

  @override
  String noPromoGroupsTitle(String filter) {
    return 'No $filter groups for this promotion';
  }

  @override
  String get noMyGroupsSubtitle =>
      'Explore community deals to join forming groups and unlock lower prices.';

  @override
  String get noGroupsSubtitle =>
      'Browse seller promotions to find a deal or create a new group.';

  @override
  String get exploreCommunityDeals => 'Explore Community Deals';

  @override
  String get noNewNotifications => 'No new notifications.';

  @override
  String get groupNotFound => 'Group not found';

  @override
  String get messageYourGroupHint => 'Message your group...';

  @override
  String get noMessagesYet => 'No messages yet. Start the conversation.';

  @override
  String get groupChatNotice => 'Group members can participate in this chat.';

  @override
  String backToGroupDetails(int count) {
    return '$count participants ┬À Back to group details';
  }

  @override
  String get sellerDashboardHeader => 'SELLER DASHBOARD';

  @override
  String get sellerWorkspaceHeader => 'SELLER WORKSPACE';

  @override
  String get yourStorefrontLive => 'Your storefront, live.';

  @override
  String activeCountBadge(int count) {
    return '$count active';
  }

  @override
  String get createNewPromotion => 'Create Promotion';

  @override
  String get businessProfileTitle => 'Business Profile';

  @override
  String get managePromotions => 'Manage Promotions';

  @override
  String yourActivePromosCount(int count) {
    return 'Your $count active promotions';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsEnabled => 'Notifications are enabled.';

  @override
  String get settings => 'Settings';

  @override
  String get helpAndSupport => 'Help and Support';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get groupConversations => 'Group conversations';

  @override
  String get groupConversationsSubtitle =>
      'Coordinate delivery, pickup hours, and stock updates directly with your buying groups.';

  @override
  String get noActiveGroupChats => 'No active group chats yet.';

  @override
  String get activePromotionsStat => 'Active promotions';

  @override
  String get buyingGroupsStat => 'Buying groups';

  @override
  String get participatingBuyersStat => 'Participating buyers';

  @override
  String get viewPromotions => 'View promotions';

  @override
  String get viewGroupsAction => 'View groups';

  @override
  String get navSaved => 'Saved';

  @override
  String get changeRole => 'Change';

  @override
  String accountRoleLabel(String role) {
    return '$role account';
  }

  @override
  String get signInHeading => 'Welcome back.';

  @override
  String get signInSupportingText => 'Sign in to keep the good deals going.';

  @override
  String get newToCodealSignUp => 'New to CoDeal? Sign up';

  @override
  String get signInErrorTitle => 'Check your details';

  @override
  String get signInErrorDescription =>
      'Enter a valid email address and your password to continue.';

  @override
  String fieldErrorPrefix(String message) {
    return 'Error: $message';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get communitySecurityTitle => 'Your account, your community.';

  @override
  String get communitySecurityDescription =>
      'Customers and sellers sign in here. Your selected role keeps your workspace in context.';

  @override
  String get createAccountHeading => 'Create your account';

  @override
  String get createAccountSupportingText =>
      'Join CoDeal and start saving together.';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailAddressHint => 'Enter your email address';

  @override
  String get phoneNumberHint => '555 123 456';

  @override
  String get phoneNumberValidationError =>
      'Enter 9 digits starting with 5, 6 or 7.';

  @override
  String get createPasswordHint => 'Create a password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Confirm your password';

  @override
  String get passwordMinLengthRequirement => 'At least 8 characters';

  @override
  String get passwordUppercaseRequirement => 'At least one uppercase letter';

  @override
  String get passwordLowercaseRequirement => 'At least one lowercase letter';

  @override
  String get passwordNumberRequirement => 'At least one number';

  @override
  String get passwordMismatchError => 'Passwords do not match.';

  @override
  String get agreeToTermsPrefix => 'I agree to the ';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get andSeparator => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy.';

  @override
  String get forgotPasswordIntro => 'LetÔÇÖs get you back in.';

  @override
  String get forgotPasswordDescription =>
      'Enter the email you use for CoDeal. WeÔÇÖll help you reset your password.';

  @override
  String get emailShortLabel => 'Email';

  @override
  String get emailFormatError =>
      'Error: Enter a valid email, such as name@example.com.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get privacyAccountTitle => 'Your account details stay private';

  @override
  String get checkInboxTitle => 'Check your inbox';

  @override
  String get resetPrivacyMessage =>
      'If an account exists for this email, youÔÇÖll receive a reset link. This helps keep your account details private.';

  @override
  String get resetLinkSentMessage =>
      'If an account exists for this email, you will receive a new reset link.';

  @override
  String get checkSpamTitle => 'HavenÔÇÖt received it?';

  @override
  String get checkSpamDescription =>
      'Check your spam folder or try resending. You can also go back and check the email you entered.';

  @override
  String get resendResetLink => 'Resend reset link';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get useDifferentEmail => 'Use a different email';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get almostThereTitle => 'Almost there.';

  @override
  String get completeProfileDescription =>
      'Complete your profile to start enjoying better deals together.';

  @override
  String get completeProfileButton => 'Complete profile';

  @override
  String get cancelAndSignOut => 'Cancel and sign out';

  @override
  String get connectedWithGoogle => 'Connected with Google';

  @override
  String get invalidEmailAddressError => 'Enter a valid email address.';

  @override
  String get enterPasswordError => 'Please enter your password.';

  @override
  String get enterFullNameError => 'Please enter your full name.';

  @override
  String get validAccountTypeError => 'Please select a valid account type.';

  @override
  String get termsRequiredError =>
      'You must accept the terms and privacy policy.';

  @override
  String get algerianPhoneError => 'Enter a valid Algerian phone number.';

  @override
  String get passwordEightCharsError =>
      'Password must contain at least 8 characters.';

  @override
  String get passwordUppercaseError =>
      'Password must contain an uppercase letter.';

  @override
  String get passwordLowercaseError =>
      'Password must contain a lowercase letter.';

  @override
  String get passwordNumberError => 'Password must contain a number.';

  @override
  String get accountAlreadyExistsError =>
      'An account already exists with this email.';

  @override
  String get invalidCredentialsError => 'Invalid email or password.';

  @override
  String get accountDisabledError => 'This account has been disabled.';

  @override
  String get tooManyAttemptsError =>
      'Too many attempts. Please try again later.';

  @override
  String get authMethodDisabledError =>
      'This authentication method is not enabled.';

  @override
  String get authenticationFailedError =>
      'Authentication failed. Please try again.';

  @override
  String get googleAuthComingSoonError =>
      'Google authentication is coming soon.';

  @override
  String get permissionDeniedError =>
      'You do not have permission to access this data.';

  @override
  String get unexpectedError => 'An unexpected error occurred.';

  @override
  String get noAuthenticatedUserError => 'No authenticated user.';

  @override
  String get networkConnectionError => 'Check your internet connection.';

  @override
  String get weakPasswordError => 'Your password is too weak.';

  @override
  String get joinThisGroup => 'Join this group';

  @override
  String get reviewCommitment => 'Review commitment';

  @override
  String get buyerWorkspace => 'BUYER WORKSPACE';

  @override
  String get defaultSellerName => 'Verdant Market';

  @override
  String get theSeller => 'the seller';

  @override
  String get groupNoUnitsAvailable =>
      'This group no longer has units available to join.';

  @override
  String joinedGroupSuccess(String group, int quantity) {
    return 'Successfully joined $group for $quantity units!';
  }

  @override
  String targetQuantityPrice(int quantity, String price) {
    return 'Target: $quantity units ┬À $price DZD / unit';
  }

  @override
  String groupParticipationSummary(
    int participants,
    int capacity,
    int committed,
    int target,
  ) {
    return '$participants participants ┬À capacity $capacity ┬À $committed/$target units committed';
  }

  @override
  String get deliveryAndPickupAvailable =>
      'Delivery available ┬À Pickup also available';

  @override
  String get deliveryUnavailablePickupOnly =>
      'Delivery not available ┬À Pickup only';

  @override
  String get chooseGroupLocation => 'Choose location for this group';

  @override
  String get receiveOrderLocationHelp =>
      'Choose where you will receive this order.';

  @override
  String get groupWilayaLabel => 'Wilaya for this group';

  @override
  String get groupCityLabel => 'City / commune for this group';

  @override
  String get yourQuantityUnits => 'Your quantity ┬À units';

  @override
  String unitCount(int count) {
    return '$count units';
  }

  @override
  String joinCommitmentSummary(
    int quantity,
    String unitPrice,
    String subtotal,
    int participants,
    int participantTarget,
    int committed,
    int unitTarget,
  ) {
    return '$quantity ├ù $unitPrice DZD = $subtotal DZD. After joining: $participants/$participantTarget participants and $committed/$unitTarget units. Participant capacity is a limit; the unit target controls when the group is full.';
  }

  @override
  String get noUnitsAvailableToJoin => 'No units available to join';

  @override
  String get reviewCommitmentAction => 'Review commitment';

  @override
  String get reviewYourCommitment => 'Review your commitment';

  @override
  String groupCapacitySummary(String group, int capacity) {
    return '$group ┬À capacity: $capacity participants';
  }

  @override
  String yourLocationSummary(String city, String wilaya) {
    return 'Your location: $city, $wilaya';
  }

  @override
  String yourCommitmentSummary(int quantity) {
    return 'Your commitment: $quantity units';
  }

  @override
  String targetUnitPriceSummary(String price) {
    return 'Target unit price: $price DZD';
  }

  @override
  String targetSubtotalSummary(String subtotal) {
    return 'Target subtotal: $subtotal DZD';
  }

  @override
  String deliveryToCityOrPickup(String city, String seller) {
    return 'Delivery to $city, or pickup from $seller.';
  }

  @override
  String noDeliveryCoordinatePickup(String location) {
    return 'No delivery is available. Coordinate pickup in $location.';
  }

  @override
  String afterJoiningSummary(
    int participants,
    int capacity,
    int committed,
    int target,
  ) {
    return 'After joining: $participants participants ┬À capacity $capacity ┬À $committed/$target units';
  }

  @override
  String get joinPolicyNote =>
      'Join once per account. Your quantity and agreed price are reserved. Seller acceptance creates orders automatically; no checkout.';

  @override
  String get confirmAndJoinGroup => 'Confirm and join group';

  @override
  String get editLocationOrQuantity => 'Edit location or quantity';

  @override
  String unitsAvailableCount(int count) {
    return '$count units available';
  }

  @override
  String get totalGroupQuantity => 'Total group quantity';

  @override
  String get unitSingular => 'unit';

  @override
  String get unitPlural => 'units';

  @override
  String get savingsPerUnit => 'Savings per unit';

  @override
  String get noSavings => 'No savings';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get chooseThisDeal => 'Choose this deal';

  @override
  String get promotionExpiredMessage => 'This promotion has expired.';

  @override
  String get outOfStockMessage => 'Currently out of stock.';

  @override
  String get noProductPhotoSelected => 'No product photo selected';

  @override
  String chooseAssetPhoto(String asset) {
    return 'Choose $asset photo';
  }

  @override
  String get optionalBundledImageHelp =>
      'Optional ┬À choose a bundled image. No upload or Storage setup needed.';

  @override
  String get assetAdjustableDumbbell => 'Adjustable dumbbell';

  @override
  String get assetBag => 'Bag';

  @override
  String get assetBottle => 'Bottle';

  @override
  String get assetCasualBackpack => 'Casual backpack';

  @override
  String get assetCoffeeMug => 'Ceramic coffee mug';

  @override
  String get assetSunglasses => 'Classic sunglasses';

  @override
  String get assetWristwatch => 'Classic wristwatch';

  @override
  String get assetWoodenChair => 'Wooden chair';

  @override
  String get assetHeadphones => 'Headphones';

  @override
  String get assetCoffee => 'Coffee';

  @override
  String get assetSilverRing => 'Elegant silver ring';

  @override
  String get assetHoneyJar => 'Honey jar';

  @override
  String get assetPhone => 'iPhone 13';

  @override
  String get assetTableLamp => 'Modern table lamp';

  @override
  String get assetSneakers => 'Sport sneakers';

  @override
  String get assetToteBag => 'Tote bag';

  @override
  String get assetSerum => 'Serum';

  @override
  String get assetWhiteShirt => 'White shirt';

  @override
  String get assetGamingController => 'Wireless gaming controller';

  @override
  String groupUnitsLabel(int count) {
    return '$count+ group units';
  }

  @override
  String get chooseGroupBuyingOption => 'Choose a group-buying option';

  @override
  String get largerQuantityLowerPrice =>
      'The more units a group commits to, the lower the price may be.';

  @override
  String get promotionUnavailable => 'This promotion is currently unavailable.';

  @override
  String get groupPriceDependsOnQuantity =>
      'Group prices depend on the required quantity being reached.';

  @override
  String get createGroupWithPromotion => 'Create a group with this promotion';

  @override
  String get noGroupQuantityTiers =>
      'This promotion has no group quantity tiers.';

  @override
  String get promotionUnavailableForGroupCreation =>
      'This promotion is currently unavailable for group creation.';

  @override
  String get viewGroupActivity => 'View group activity';

  @override
  String get buyingGroupsForPromotion => 'Buying groups for this promotion';

  @override
  String seeAllCount(int count) {
    return 'See all ($count)';
  }

  @override
  String get noGroupsStartedForPromotion =>
      'No groups have started for this promotion yet.';

  @override
  String get pleaseSignInSavePromotions => 'Please sign in to save promotions.';

  @override
  String unableToSavePromotion(String error) {
    return 'Unable to save promotion: $error';
  }

  @override
  String get promotionSavedSuccessfully => 'Promotion saved successfully!';

  @override
  String get savePromotion => 'Save promotion';

  @override
  String saveUpToPercent(String percent) {
    return 'Save up to $percent% when you buy together.';
  }

  @override
  String get aboutThisProduct => 'About this product';

  @override
  String get noDescriptionAvailable => 'No description available.';

  @override
  String get conditionLabel => 'Condition';

  @override
  String get stockLabel => 'Stock';

  @override
  String get deliveryLabel => 'Delivery';

  @override
  String get promotionDeadline => 'Promotion deadline';

  @override
  String get clearAll => 'Clear all';

  @override
  String get emptyDealsTitle => 'No deals found';

  @override
  String get changeSearchOrFilters =>
      'Try another search or change your filters.';

  @override
  String get createPromotion => 'Create promotion';

  @override
  String get myPromotions => 'My Promotions';

  @override
  String get manageProductsGroupOffers =>
      'Manage your products and group offers';

  @override
  String get total => 'Total';

  @override
  String get active => 'Active';

  @override
  String get paused => 'Paused';

  @override
  String get expired => 'Expired';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get unableToLoadPromotions => 'Unable to load promotions';

  @override
  String get checkConnectionTryAgain => 'Check your connection and try again.';

  @override
  String get noMatchingPromotions => 'No matching promotions';

  @override
  String get noPromotionsYet => 'No promotions yet';

  @override
  String get tryAnotherSearchOrFilter => 'Try another search or filter.';

  @override
  String get createFirstPromotion =>
      'Create your first promotion to get started.';

  @override
  String fromPricePerUnit(String price) {
    return 'From $price / unit';
  }

  @override
  String stockAvailabilitySummary(int available, int total) {
    return '$available / $total available';
  }

  @override
  String get manage => 'Manage';

  @override
  String get editPromotion => 'Edit promotion';

  @override
  String get pausePromotion => 'Pause promotion';

  @override
  String get reactivatePromotion => 'Reactivate promotion';

  @override
  String get deletePromotion => 'Delete promotion';

  @override
  String get deletePromotionQuestion => 'Delete promotion?';

  @override
  String confirmDeletePromotion(String title) {
    return 'Are you sure you want to delete \"$title\"?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get promotionPublishedSuccessfully =>
      'Promotion published successfully.';

  @override
  String get promotionUpdatedSuccessfully => 'Promotion updated successfully.';

  @override
  String get promotionReactivatedSuccessfully =>
      'Promotion reactivated successfully.';

  @override
  String get promotionPausedSuccessfully => 'Promotion paused successfully.';

  @override
  String get promotionDeletedSuccessfully => 'Promotion deleted successfully.';

  @override
  String get invalidSellerAccount => 'Invalid seller account.';

  @override
  String get invalidPromotionOwnership => 'Invalid promotion ownership.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get allLocationsTitle => 'All locations';

  @override
  String get savedPromotionsTitle => 'Saved Promotions';

  @override
  String errorWithDetails(String message) {
    return 'Error: $message';
  }

  @override
  String get noSavedPromotions => 'No saved promotions yet.';

  @override
  String get thisPromotionFallback => 'This promotion';

  @override
  String get removeSavedPromotionTitle => 'Remove saved promotion?';

  @override
  String removeSavedPromotionMessage(String title) {
    return '$title will be removed from your saved list.';
  }

  @override
  String get removeAction => 'Remove';

  @override
  String get chooseDeadlineInFuture => 'Choose a deadline in the future.';

  @override
  String get deadlineOptional => 'Deadline (optional)';

  @override
  String get pickDateTime => 'Pick date & time';

  @override
  String get noDeadline => 'No deadline';

  @override
  String get enterProductNameError => 'Please enter a product name.';

  @override
  String get publishBuyerRequestTitle => 'Publish a buyer request';

  @override
  String get buyerRequestSubtitle =>
      'Let sellers know what your group wants to buy.';

  @override
  String get productDetailsStep => 'Product details';

  @override
  String get groupGoalStep => 'Group goal';

  @override
  String get reviewPublishStep => 'Review & publish';

  @override
  String get productNameLabel => 'Product name';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get participantGoalLabel => 'Participant goal';

  @override
  String get yourQuantityLabel => 'Your quantity';

  @override
  String get targetGroupQuantityLabel => 'Target group quantity';

  @override
  String get wilayaLabel => 'Wilaya';

  @override
  String get cityCommuneLabel => 'City / Commune';

  @override
  String get deliveryPreferred => 'Delivery preferred';

  @override
  String get publishRequestAction => 'Publish buyer request';

  @override
  String get requestPublishedTitle => 'Buyer request published';

  @override
  String get requestPublishedSubtitle =>
      'Your request is now live for sellers and community buyers.';

  @override
  String get signedInAs => 'Signed in as';

  @override
  String get roleLabel => 'Role';

  @override
  String get accountPendingSetup =>
      'Your account is signed in, but its role is not recognized yet.';

  @override
  String get setGroupDeadline => 'Set a group deadline';

  @override
  String get optionalOffNoDeadline => 'Optional ┬À off means no deadline';

  @override
  String get deadlineDateTime => 'Deadline date and time';

  @override
  String deadlineWithDate(String date) {
    return 'Deadline ┬À $date';
  }

  @override
  String get statusFormingLabel => 'Forming';

  @override
  String get statusTargetReachedLabel => 'Target reached';

  @override
  String participantsProgress(int current, int target) {
    return 'Participants ┬À $current/$target';
  }

  @override
  String committedUnitsProgress(int current, int target) {
    return 'Committed units ┬À $current/$target';
  }

  @override
  String stepOfThree(int step) {
    return '$step of 3';
  }

  @override
  String get discoverDealsTitle => 'Discover deals';

  @override
  String get discoverDealsSubtitle =>
      'Find everyday favourites from local sellers. Explore by location, category and the things you love.';

  @override
  String get onboarding2Subtitle =>
      'Choose a seller\'s group target and your own quantity separately. The combined units committed by all members unlock the same unit price for everyone.';

  @override
  String get trackGroupOrdersTitle => 'Track group orders';

  @override
  String get trackGroupOrdersSubtitle =>
      'Keep every group order in view, from seller confirmation to delivery or pickup. Know where things stand, all in one place.';

  @override
  String get sellerBannerTag => 'YOUR BUSINESS, GROWING TOGETHER';

  @override
  String welcomeBackUser(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get sellerDashboardSubtitle =>
      'Track your promotions and buying groups in one place.';

  @override
  String get yourPromotionsHeading => 'Your promotions';

  @override
  String get noSellerPromotions =>
      'No promotions found for this seller account.';

  @override
  String get noSellerPromotionsSubtitle =>
      'Published promotions linked to this account will appear here.';

  @override
  String get reviewBuyingGroupsPrompt =>
      'Review your buying groups and participant activity';

  @override
  String availableStatusLabel(int count, String status) {
    return '$count available ┬À $status';
  }

  @override
  String get buyerWorkspaceHeader => 'BUYER WORKSPACE';

  @override
  String get publishRequestHeader => 'Publish a request';

  @override
  String get groupSetupHeader => 'Group setup';

  @override
  String get reviewRequestHeader => 'Review request';

  @override
  String get step1ProductDetails => '1 of 3 ┬À Product details';

  @override
  String get bringBuyersTogether => 'Bring buyers together.';

  @override
  String get buyerRequestDesc =>
      'Publish a buyer request, not a seller promotion. Coordinate demand; the seller defines quantity-based prices.';

  @override
  String get enterProductNameHint => 'Enter product name';

  @override
  String get describeLookingForHint => 'Describe what you are looking for...';

  @override
  String get orderManagementTitle => 'Order management';

  @override
  String get ordersWithoutCheckout => 'Your orders, without checkout';

  @override
  String get noGroupsAwaitingApproval => 'No groups awaiting seller approval.';

  @override
  String get noOrdersInStatus => 'No orders in this status right now.';

  @override
  String get groupRejectedReleased =>
      'Group rejected and all commitments released.';

  @override
  String get approveGroupTitle => 'Approve group';

  @override
  String get prepareOrderTitle => 'Prepare order';

  @override
  String get orderNotFound => 'Order not found.';

  @override
  String get handoverConfirmed => 'Handover confirmed! Order marked Completed.';

  @override
  String get orderCancelledReleased =>
      'Order cancelled and reserved units released.';

  @override
  String get buyerNotifiedPickup =>
      'Buyer notified: order is ready for pickup!';

  @override
  String get validStockNumber => 'Enter a valid stock number.';

  @override
  String get inventoryStockSaved => 'Inventory stock saved!';

  @override
  String get editBuyAlonePrice => 'Edit Buy alone price';

  @override
  String editQuantityTierPrice(int quantity) {
    return 'Edit $quantity+ units price';
  }

  @override
  String get updateTier => 'Update tier';

  @override
  String get priceTierUpdatedForFutureGroups =>
      'Price tier updated for future groups.';

  @override
  String get promotionSettings => 'Promotion settings';

  @override
  String get freeDeliveryAvailable => 'Free delivery available';

  @override
  String get promotionStatusLabel => 'Promotion status';

  @override
  String get draftStatus => 'Draft';

  @override
  String get endedStatus => 'Ended';

  @override
  String get saveSettings => 'Save settings';

  @override
  String get createGroupForPromotionTitle => 'Create Group for This Promotion';

  @override
  String get createdGroupForPromotion => 'Created group for this promotion!';

  @override
  String get promotionNotFound => 'Promotion not found.';

  @override
  String get managePromotionTitle => 'Manage Promotion';

  @override
  String sellerPromotionTag(String seller) {
    return '$seller ┬À SELLER';
  }

  @override
  String get managingBusinessPromotion =>
      'You\'re managing your business promotion.';

  @override
  String get groupTierBuyAlone => 'Buy alone';

  @override
  String groupTierQuantityUnits(int quantity) {
    return '$quantity+ group units';
  }

  @override
  String get unitPriceLabel => 'Unit price';

  @override
  String get oneUnitLabel => '1 unit';

  @override
  String get totalGroupQuantityLabel => 'Total group quantity';

  @override
  String saveTierAmount(String amount) {
    return 'Save $amount';
  }

  @override
  String get editPromotionAction => 'Edit Promotion';

  @override
  String get manageSettingsAction => 'Manage Settings';

  @override
  String get associatedGroupsTitle => 'Associated groups';

  @override
  String get inventoryStockTitle => 'Inventory & stock';

  @override
  String get conditionTitle => 'Condition';

  @override
  String get fixedStatus => 'Fixed';

  @override
  String committedUnitsCount(int quantity) {
    return 'Committed units: $quantity units';
  }

  @override
  String get reservedStatus => 'Reserved';

  @override
  String availableUnitsCount(int quantity) {
    return 'Available units: $quantity units';
  }

  @override
  String get liveStatus => 'Live';

  @override
  String stockCannotBeReducedBelowCommitted(int quantity) {
    return 'Stock cannot be reduced below $quantity committed units.';
  }

  @override
  String get saveStock => 'Save stock';

  @override
  String get locationAndFulfilment => 'Location & fulfilment';

  @override
  String get conditionsAndGroupSettings => 'Conditions & group settings';

  @override
  String groupQuantityBounds(int minimum, int maximum) {
    return 'ÔÇó $minimumÔÇô$maximum units per group';
  }

  @override
  String get freeDeliveryIncluded => 'ÔÇó Free delivery included';

  @override
  String get bothTargetsRequiredBullet =>
      'ÔÇó Both exact participant and quantity targets must be reached';

  @override
  String get buyersCanCreateUnitGroups => 'ÔÇó Buyers can create unit groups';

  @override
  String get sellerCreatesGroups => 'ÔÇó Seller creates groups';

  @override
  String createdByUser(String creator) {
    return 'Created by $creator';
  }

  @override
  String get manageGroupAction => 'Manage group';

  @override
  String get multiUnitPurchasing => 'Multi-unit purchasing';

  @override
  String get sellerStatusAwaitingAcceptance => 'Awaiting Seller';

  @override
  String get sellerStatusOrderConfirmed => 'Order Confirmed';

  @override
  String get sellerStatusPreparing => 'Preparing';

  @override
  String get sellerStatusDeliveredCollected => 'Delivered / Collected';

  @override
  String get sellerStatusCompleted => 'Completed';

  @override
  String sellerStatusGroupLabel(String status, String group) {
    return '$status ┬À $group';
  }

  @override
  String sellerStatusCountLabel(String status, int count) {
    return '$status ┬À $count';
  }

  @override
  String cancelledRejectedGroupsCount(int count) {
    return 'Cancelled / rejected groups ($count)';
  }

  @override
  String closedGroupsHistoryCount(int count) {
    return '$count closed groups in history.';
  }

  @override
  String get committedStockReservedTitle => 'Committed stock stays reserved';

  @override
  String get committedStockReservedDescription =>
      'Acceptance requires stock for the entire group. Stock cannot fall below reserved units. Price edits affect only future groups.';

  @override
  String get backToDashboard => 'Back to dashboard';

  @override
  String get sellerUpToDateTitle => 'You\'re up to date';

  @override
  String get refreshAvailabilityDescription =>
      'Refresh to check current availability. Saved commitments stay protected.';

  @override
  String get refreshLatestUpdates => 'Refresh latest updates';

  @override
  String acceptedGroupOrders(String group, int count) {
    return 'Accepted $group and created $count buyer orders.';
  }

  @override
  String get groupRejectedCommitmentsReleased =>
      'Group rejected and all commitments released.';

  @override
  String get awaitingSellerReviewGroup => 'Awaiting Seller ┬À Review group';

  @override
  String exactParticipantsProgress(
    int current,
    int target,
    int quantity,
    int quantityTarget,
  ) {
    return 'Exact participants $current/$target ┬À Quantity $quantity/$quantityTarget';
  }

  @override
  String get bothTargetsReachedJoiningLocked =>
      'Both targets reached ┬À Joining locked';

  @override
  String get stockAndProtectedPricing => 'Stock and protected pricing';

  @override
  String groupProductQuantityPrice(String product, int quantity, String price) {
    return '$product ┬À $quantity ├ù $price';
  }

  @override
  String groupOrderValueAmount(String amount) {
    return 'Group order value: $amount';
  }

  @override
  String unitsReservedFromStock(int quantity, int stock) {
    return '$quantity units reserved from $stock-unit stock';
  }

  @override
  String get committedPricesCannotBeRaised =>
      'Committed prices cannot be raised.';

  @override
  String get buyerCommitmentsTitle => 'Buyer commitments';

  @override
  String buyerQuantityPrice(String buyer, int quantity, String amount) {
    return '$buyer ┬À $quantity units ┬À $amount';
  }

  @override
  String get confirmFulfilmentTitle => 'Confirm fulfilment';

  @override
  String acceptanceCreatesBuyerOrders(int count) {
    return 'Acceptance automatically creates $count buyer orders.';
  }

  @override
  String get coDealDoesNotProcessPayments => 'CoDeal never processes payments.';

  @override
  String theoreticalCommissionNotCollected(String amount) {
    return 'Theoretical 5% commission: $amount. Not collected revenue.';
  }

  @override
  String get acceptCreateBuyerOrders => 'Accept and create buyer orders';

  @override
  String get rejectStockUnavailable => 'Reject ┬À stock unavailable';

  @override
  String get reviewStockConflict => 'Review stock conflict';

  @override
  String get handoverConfirmedOrderCompleted =>
      'Handover confirmed! Order marked Completed.';

  @override
  String get orderCancelledReservedUnitsReleased =>
      'Order cancelled and reserved units released.';

  @override
  String sellerCompletedOrderRef(String order) {
    return 'Completed ┬À $order';
  }

  @override
  String sellerPreparingOrderRef(String order) {
    return 'Preparing ┬À $order';
  }

  @override
  String protectedOrderQuantityPrice(String buyer, int quantity, String price) {
    return '$buyer ┬À $quantity ├ù $price';
  }

  @override
  String protectedOrderTotal(String amount) {
    return 'Protected order total $amount';
  }

  @override
  String orderPhaseProgression(String completed) {
    return 'Seller Confirmed ÔåÆ Order Confirmed ÔåÆ Preparing$completed';
  }

  @override
  String get fulfilmentChoiceTitle => 'Fulfilment choice';

  @override
  String pickupAtSellerLocation(String seller, String location) {
    return 'Pickup ┬À $seller, $location';
  }

  @override
  String openingHoursValue(String hours) {
    return 'Opening hours ┬À $hours';
  }

  @override
  String verifyHandoverCode(String code) {
    return 'Verify code $code at handover.';
  }

  @override
  String get deliveryOptionalAgreeWithBuyer =>
      'Delivery is optional; agree it with the buyer.';

  @override
  String get buyerPickupReadyNotification =>
      'Buyer notified: order is ready for pickup!';

  @override
  String get pickupNotificationSent => 'Pickup notification sent Ô£ô';

  @override
  String get readyForPickupNotifyBuyer => 'Ready for pickup ┬À notify buyer';

  @override
  String get handoverCompletedCheck => 'Handover completed Ô£ô';

  @override
  String get confirmHandoverAndComplete => 'Confirm handover and complete';

  @override
  String get contactBuyerAction => 'Contact buyer';

  @override
  String get cancellationAndStockIssues => 'Cancellation and stock issues';

  @override
  String get cancellationBeforeFulfilmentDescription =>
      'Record a reason before fulfilment. Notify the buyer and release reserved units once. Settlement arrangements are outside CoDeal.';

  @override
  String get cancelUnableToFulfil => 'Cancel ┬À unable to fulfil';

  @override
  String sellerOrdersSummary(int groups, int orders) {
    return '$groups groups awaiting acceptance ┬À $orders buyer orders\nFilter by fulfilment status below.';
  }

  @override
  String get allPromotionsFilter => 'All';

  @override
  String noPromotionsForStatus(String status) {
    return 'No $status promotions yet.';
  }

  @override
  String promotionsOwnedByStore(String store) {
    return 'Showing promotions owned by $store only.';
  }

  @override
  String associatedGroupsCount(int count) {
    return '$count associated groups';
  }

  @override
  String get manageTierAction => 'Manage tier';

  @override
  String get tierEditorFirstTitle => 'Edit Tier 1 ┬À Buy alone';

  @override
  String tierEditorTitle(int tier) {
    return 'Edit Tier $tier';
  }

  @override
  String get minimumGroupUnits => 'Minimum group units';

  @override
  String get unitPriceCurrencyLabel => 'Unit price (DZD)';

  @override
  String get saveTier => 'Save tier';

  @override
  String get positiveTierPriceError =>
      'Set a positive price for each price tier.';

  @override
  String get baseAndGroupTierError =>
      'Set a base price and at least one lower group price tier.';

  @override
  String get promotionDraftSaved => 'Promotion saved as draft.';

  @override
  String get sellerPromotionEditTitle => 'Edit Promotion';

  @override
  String get sellerPromotionCreateTitle => 'Create Promotion';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get goodDealStartsHere => 'A good deal starts here.';

  @override
  String get sellerPromotionSetupDescription =>
      'Add your product and configure quantity-based group prices, stock, condition and delivery options.';

  @override
  String get totalStockLabel => 'Total stock';

  @override
  String get positiveStockValidation => 'Enter at least 1 unit';

  @override
  String get stockIntegerInstructions =>
      'Enter a non-negative integer. Group targets must fit available stock.';

  @override
  String get productPhotoOptional => 'Product photo (optional)';

  @override
  String get makeItWorthSharing => 'Make it worth sharing';

  @override
  String get groupTierInstructions =>
      'Group-buy pricing tiers ┬À Buyers choose their personal quantity separately. Configure the total group quantity required for each tier.';

  @override
  String get tierOneBuyAlone => 'Tier 1 ┬À Buy alone';

  @override
  String tierNumberGroupUnits(int tier, int quantity) {
    return 'Tier $tier ┬À $quantity+ total group units';
  }

  @override
  String get noGroupRequired => 'No group required';

  @override
  String tierSavingsPerUnit(String savings) {
    return 'Save $savings per unit';
  }

  @override
  String get removeTierTooltip => 'Remove tier';

  @override
  String get editTierAction => 'Edit tier';

  @override
  String get addPriceTier => 'Add price tier';

  @override
  String get groundRulesHeading => 'Set the ground rules';

  @override
  String get promotionConditionsHeading => 'Promotion conditions';

  @override
  String get promotionConditionsDescription =>
      'Set exact participant capacity and target units. Both must be reached. Price edits apply only to future groups; committed prices are protected.';

  @override
  String get allowBuyerCreatedGroups => 'Allow buyer-created groups';

  @override
  String get eligibleBuyersChooseTarget =>
      'Eligible buyers can choose a target within your limits.';

  @override
  String get setPromotionDeadline => 'Set a promotion deadline';

  @override
  String get optionalPromotionEndDate =>
      'Optional ┬À off means no promotion end date';

  @override
  String get sellerLocationLabel => 'Seller location';

  @override
  String get optionalDeliveryPerPublication =>
      'Delivery ┬À optional per publication';

  @override
  String get deliveryPickupAvailable => 'Available ┬À Free delivery / pickup';

  @override
  String get deliveryNotAvailablePickupOnly => 'Not available ┬À Pickup only';

  @override
  String get createInitialGroup => 'Create an initial group';

  @override
  String get publishWithoutSellerGroup =>
      'Optional ┬À off: Publish without a seller-owned group.';

  @override
  String get initialGroupNameLabel => 'Initial group name';

  @override
  String get initialGroupNameHint => 'e.g. Store Launch Crew';

  @override
  String get initialUnitsLabel => 'Initial units:';

  @override
  String promotionOwnedByBusiness(String store) {
    return 'This promotion belongs to $store. Only your business can edit or manage it.';
  }

  @override
  String get reviewPromotionChanges => 'Review promotion changes';

  @override
  String get reviewSellerPromotion => 'Review seller promotion';

  @override
  String get savePromotionAsDraft => 'Save as draft';

  @override
  String get reviewPromotionTitle => 'Review promotion';

  @override
  String sellerPromotionStoreLabel(String store) {
    return 'SELLER PROMOTION ┬À $store';
  }

  @override
  String get reviewProductOffer => 'Review your product offer';

  @override
  String basePricePerUnit(String price) {
    return 'Base price: $price / unit';
  }

  @override
  String conditionCategoryStockSummary(
    String condition,
    String category,
    int stock,
  ) {
    return '$condition ┬À $category ┬À $stock units in stock';
  }

  @override
  String get quantityBasedPriceTiers => 'Quantity-based price tiers';

  @override
  String buyAloneUnitPrice(String price) {
    return '1 unit: $price each';
  }

  @override
  String groupTierUnitPrice(int quantity, String price, String savings) {
    return '$quantity+ units: $price each (save $savings)';
  }

  @override
  String sellerLocationValue(String location) {
    return 'Seller location: $location';
  }

  @override
  String get deliveryOrPickupAvailable =>
      'Delivery available ┬À Free delivery / pickup';

  @override
  String get buyerCreatedGroupsAllowed => 'Buyer-created groups allowed';

  @override
  String get sellerManagedGroupsOnly => 'Seller-managed groups only';

  @override
  String get initialSellerGroupIncluded => 'Initial seller group included';

  @override
  String get noInitialSellerGroup => 'No initial seller group';

  @override
  String initialGroupAndDeadline(String groupStatus, String deadline) {
    return '$groupStatus ┬À $deadline';
  }

  @override
  String get sellerPromotionPolicy =>
      'You are publishing a seller product promotion, not a buyer request. Buyers coordinate participants and quantities; you define stock, delivery and price tiers.';

  @override
  String get savePromotionChanges => 'Save promotion changes';

  @override
  String get publishSellerPromotion => 'Publish seller promotion';

  @override
  String get promotionPublishedTitle => 'Promotion published';

  @override
  String get sellerPromotionLiveLabel => 'SELLER PROMOTION ┬À LIVE';

  @override
  String get yourPromotionIsLive => 'Your promotion is live.';

  @override
  String promotionUnitsAndLowestPrice(int quantity, String price) {
    return '$quantity+ total units ┬À $price / unit';
  }

  @override
  String publishedPromotionDetails(String initialGroupStatus) {
    return 'Your stock, seller quantity tiers and delivery choice are visible in buyer discovery. $initialGroupStatus';
  }

  @override
  String get initialGroupCreated => 'An initial group has been created.';

  @override
  String get initialGroupNotCreated => 'No initial group has been created.';

  @override
  String get manageThisPromotion => 'Manage this promotion';

  @override
  String get doneReturnWorkspace => 'Done & Return to Workspace';

  @override
  String get profileSavedMessage => 'Your profile has been saved.';

  @override
  String get unableToLoadProfile => 'Unable to load profile.';

  @override
  String get customerAccountUpper => 'CUSTOMER ACCOUNT';

  @override
  String get sellerAccountUpper => 'SELLER ACCOUNT';

  @override
  String get enterFullNameHint => 'Enter your full name';

  @override
  String get fullNameRequired => 'Full name is required.';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get phoneNumberOptionalLabel => 'Phone number (optional)';

  @override
  String get enterValidAlgerianPhone => 'Enter a valid Algerian phone number.';

  @override
  String get selectBothWilayaAndCommune =>
      'Please select both wilaya and commune.';

  @override
  String get pleaseLoadProfileFirst => 'Please load your profile first.';

  @override
  String get sellerActionOnly => 'This action is only available for sellers.';

  @override
  String get storeNameRequiredMsg => 'Store name is required.';

  @override
  String get storeCategoryRequiredMsg => 'Please select a store category.';

  @override
  String get storeLocationRequiredMsg => 'Please select your store location.';

  @override
  String get passwordAuthNotAvailable =>
      'Your account does not use password authentication.';

  @override
  String get currentPasswordRequired => 'Enter your current password.';

  @override
  String get passwordRequirementsMsg =>
      'Your password must contain at least 8 characters, an uppercase letter, a lowercase letter and a number.';

  @override
  String get passwordsDoNotMatchMsg => 'Passwords do not match.';

  @override
  String get chooseDifferentPassword => 'Choose a different password.';

  @override
  String get currentPasswordIncorrect => 'Your current password is incorrect.';

  @override
  String get chooseStrongerPassword => 'Please choose a stronger password.';

  @override
  String get checkInternetConnectionMsg => 'Check your internet connection.';

  @override
  String get tooManyRequestsMsg => 'Too many requests. Please try again later.';

  @override
  String get userAccountNotFound => 'User account not found.';

  @override
  String get accountDisabledMsg => 'This account has been disabled.';

  @override
  String get signInAgainToContinue => 'Please sign in again to continue.';

  @override
  String get sessionChangedMsg => 'Your account session has changed.';

  @override
  String get noPermissionAction =>
      'You do not have permission to perform this action.';

  @override
  String get serviceUnavailableMsg => 'Service unavailable. Please try again.';

  @override
  String get profileNotFoundMsg => 'Your profile could not be found.';

  @override
  String get unableToAccessProfile => 'Unable to access your profile.';

  @override
  String get completeYourProfile => 'Complete your profile';

  @override
  String get loadingYourAccount => 'Loading your account...';

  @override
  String get unableToLoadYourAccount => 'Unable to load your account';

  @override
  String get onboardingSearchHint => 'Find your next great deal';

  @override
  String get onboardingDiscoverDealsTitle => 'Discover deals';

  @override
  String get onboardingDiscoverDealsSubtitle =>
      'Find everyday favourites from local sellers. Explore by location, category and the things you love.';

  @override
  String get onboardingBuyTogetherTitle => 'Buy together to save more';

  @override
  String get onboardingBuyTogetherSubtitle =>
      'Choose a sellerÔÇÖs group target and your own quantity separately. The combined units committed by all members unlock the same unit price for everyone.';

  @override
  String get onboardingTrackOrdersTitle => 'Track group orders';

  @override
  String get onboardingTrackOrdersSubtitle =>
      'Keep every group order in view, from seller confirmation to delivery or pickup. Know where things stand, all in one place.';

  @override
  String get onboardingOneOfThree => '1 of 3';

  @override
  String get onboardingTwoOfThree => '2 of 3';

  @override
  String get onboardingThreeOfThree => '3 of 3';

  @override
  String get onboardingDemoProductHeadphones => 'Soundcore Q45 Headphones';

  @override
  String get onboardingDemoSellerLocation =>
      'Verdant Market ┬À Alger Centre, Alger';

  @override
  String get onboardingDemoTier1Unit => '1 unit';

  @override
  String get onboardingDemoTier5Units => '5+ units';

  @override
  String get onboardingDemoTier8Units => '8+ units';

  @override
  String get onboardingDemoTier10Units => '10+ units';

  @override
  String get onboardingDemoTier4Units => '4 units';

  @override
  String get onboardingDemoTier6Units => '6+ units';

  @override
  String get onboardingDemoDetails1 =>
      'Total group 1 ┬À Unit \$149.99 ┬À Save \$0';

  @override
  String get onboardingDemoDetails5 =>
      'Total group 5 ┬À Unit \$129.99 ┬À Save \$20';

  @override
  String get onboardingDemoDetails8 =>
      'Total group 8 ┬À Unit \$114.99 ┬À Save \$35';

  @override
  String get onboardingDemoDetails10 =>
      'Total group 10 ┬À Unit \$99.99 ┬À Save \$50';

  @override
  String get onboardingDemoDetailsBag1 =>
      'Total group 1 ┬À Unit \$40.00 ┬À Save \$0';

  @override
  String get onboardingDemoDetailsBag4 =>
      'Total group 4 ┬À Unit \$32.00 ┬À Save \$8';

  @override
  String get onboardingDemoDetailsBag6 =>
      'Total group 6 ┬À Unit \$28.00 ┬À Save \$12';

  @override
  String get onboardingDemoDetailsBag10 =>
      'Total group 10 ┬À Unit \$24.00 ┬À Save \$16';

  @override
  String get onboardingDemoToteName => 'Everyday Canvas Tote';

  @override
  String get onboardingDemoToteOffer => '6+ group units ┬À \$28 / unit';

  @override
  String get onboardingDemoToteMembers => '4 members ┬À 6/6 units';

  @override
  String get onboardingDemoToteHint =>
      'You buy 1 unit. Together, 6 units unlock \$28 per unit for everyone.';

  @override
  String get onboardingMorePeopleLessPay => 'More people. Less to pay.';

  @override
  String get onboardingDemoWeekendToteCircle => 'Weekend tote circle';

  @override
  String get onboardingGroupTargetReachedSubtitle => '6 of 6 units committed';

  @override
  String get onboardingSellerConfirmedSubtitle =>
      'Your order is being prepared';

  @override
  String get onboardingOutForDeliverySubtitle =>
      'Follow your order in My Groups';

  @override
  String get roleJoinCoDeal => 'Join CoDeal';

  @override
  String get roleHowWillYouUse => 'How will you use CoDeal?';

  @override
  String get roleChooseRoleSubtitle =>
      'Choose your role to get started. Both roles use the same secure sign in.';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleSeller => 'Seller';

  @override
  String get roleCustomerDescription =>
      'Discover deals, buy multiple units and save with your buying groups.';

  @override
  String get roleSellerDescription =>
      'Create promotions, manage your store and fulfil group orders.';

  @override
  String continueAsRole(String role) {
    return 'Continue as $role';
  }

  @override
  String get welcomeBack => 'Welcome back.';

  @override
  String get signInToKeepDealsGoing => 'Sign in to keep the good deals going.';

  @override
  String get customerAccount => 'Customer account';

  @override
  String get change => 'Change';

  @override
  String get checkYourDetails => 'Check your details';

  @override
  String get signInDetailsError =>
      'Enter a valid email address and your password to continue.';

  @override
  String get enterValidEmailExample =>
      'Enter a valid email, such as name@example.com.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get newToCoDealSignUp => 'New to CoDeal? Sign up';

  @override
  String get yourAccountYourCommunity => 'Your account, your community.';

  @override
  String get signInCommunityBanner =>
      'Your sign-in keeps your groups, saved deals and orders in one trusted place.';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get joinCoDealFindDeals =>
      'Join CoDeal and find better deals together.';

  @override
  String signUpAsRole(String role) {
    return 'Sign up as $role';
  }

  @override
  String get fullName => 'Full name';

  @override
  String get enterYourFullName => 'Enter your full name';

  @override
  String get phoneHint => '555 123 456';

  @override
  String get passwordMinChars => 'At least 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get reenterPassword => 'Re-enter your password';

  @override
  String get agreeTermsText => 'I agree to the Terms and Privacy Policy';

  @override
  String get termsRequired => 'You must accept the terms to continue.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get enterValidPhoneNumber => 'Enter a valid phone number.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and weÔÇÖll send you a reset link.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get sendResetLinkBtn => 'Send reset link';

  @override
  String get resetLinkSent =>
      'If an account exists for this email, a reset link has been sent.';

  @override
  String get resetPasswordSubtitle => 'Create a new password for your account.';

  @override
  String get newPassword => 'New password';

  @override
  String get resetPasswordBtn => 'Reset password';

  @override
  String get passwordResetSuccess =>
      'Your password has been reset successfully.';

  @override
  String get completeYourProfileTitle => 'Complete your profile';

  @override
  String get completeProfileSubtitle =>
      'Add a few details to finish setting up your account.';

  @override
  String get continueBtn => 'Continue';

  @override
  String get profileCompleted => 'Profile completed.';

  @override
  String get welcomeToCoDeal => 'Welcome to CoDeal';

  @override
  String get iAlreadyHaveAccount => 'I already have an account';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get googleSignInCancelled => 'Google sign-in was cancelled.';

  @override
  String get googleSignInFailed => 'Google sign-in failed. Please try again.';

  @override
  String get checkInputs => 'Please check your inputs.';

  @override
  String get createAccountError =>
      'Could not create account. Please try again.';

  @override
  String get signInError => 'Could not sign in. Please try again.';

  @override
  String get forgotPasswordPageTitle => 'Forgot password';

  @override
  String get forgotPasswordHeading => 'Let\'s get you back in.';

  @override
  String get forgotPasswordBody =>
      'Enter the email you use for CoDeal. We\'ll help you reset your password.';

  @override
  String get sendResetLinkAction => 'Send reset link';

  @override
  String get rememberedPassword => 'Remembered your password? Sign in';

  @override
  String get resetPasswordPageTitle => 'Reset password';

  @override
  String get resetPasswordHeading => 'Create a new password';

  @override
  String get resetPasswordBody => 'Choose a strong password for your account.';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get resetPasswordAction => 'Reset password';

  @override
  String get completeProfilePageTitle => 'Complete your profile';

  @override
  String get completeProfileHeading => 'Finish setting up your account';

  @override
  String get completeProfileBody =>
      'Tell us a bit more so we can personalize your CoDeal experience.';

  @override
  String get continueAction => 'Continue';

  @override
  String get completeProfileAction => 'Complete profile';

  @override
  String get signedInTitle => 'You\'re signed in';

  @override
  String get signedInBody => 'Your account is ready.';

  @override
  String get goToHome => 'Go to home';

  @override
  String get welcomeBody =>
      'Join group deals from local sellers and unlock better prices.';

  @override
  String get getStartedAction => 'Get started';

  @override
  String get alreadyHaveAccountAction => 'I already have an account';

  @override
  String get enterNineDigitsPhone => 'Enter 9 digits starting with 5, 6 or 7.';

  @override
  String get finishSetup => 'Finish setup';

  @override
  String get createPassword => 'Create password';

  @override
  String get betterDealsYourPeople => 'Better deals, your people.';

  @override
  String myGroupsCount(int count) {
    return 'My Groups ($count)';
  }

  @override
  String discoverCount(int count) {
    return 'Discover ($count)';
  }

  @override
  String groupsJoinedSummary(int count, String name, int forming) {
    return '$count groups joined by $name ┬À $forming community deals forming';
  }

  @override
  String promotionGroupsSummary(int count, int forming) {
    return '$count groups for this promotion ┬À $forming forming';
  }

  @override
  String get searchNextGreatDeal => 'Search for your next great deal';

  @override
  String get describeWhatYouWantHint => 'Describe what you are looking for...';

  @override
  String unitsCount(int count) {
    return '$count units';
  }

  @override
  String get betterTogether => 'Better together.';

  @override
  String inviteGroupBody(int remaining, int target, String price) {
    return '$remaining more committed units reach the $target-unit tier at $price DZD per unit.';
  }

  @override
  String get shareInviteLink => 'Share invite link';

  @override
  String get copyLinkAction => 'Copy Link';

  @override
  String get messagesAction => 'Messages';

  @override
  String get emailAction => 'Email';

  @override
  String get shareAction => 'Share';

  @override
  String get forming => 'Forming';

  @override
  String get completed => 'Completed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get sellerWorkspace => 'SELLER WORKSPACE';

  @override
  String groupsSummary(int groups, int buyers, int promotions) {
    return '$groups groups ┬À $buyers participating buyers ┬À $promotions promotions';
  }

  @override
  String get noGroupsMatchFilters => 'No groups match your filters.';

  @override
  String get membersUnitsSeparate =>
      'Members and committed units are counted separately. Each group belongs to one of your promotions.';

  @override
  String membersCount(int count) {
    return '$count members';
  }

  @override
  String unitsProgress(int committed, int target) {
    return '$committed/$target units';
  }

  @override
  String groupMembersUnits(int members, int committed, int target) {
    return '$members members ┬À $committed/$target units';
  }

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get youAreAllCaughtUp => 'You\'re all caught up!';

  @override
  String get noNotificationsDescription =>
      'You don\'t have any notifications yet. We\'ll let you know when something happens.';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get newNotification => 'New notification';

  @override
  String get buyerHomeHeroTitle => 'Good things.\nBetter together.';

  @override
  String get tryDifferentSearchOrFilters =>
      'Try changing your search or filters.';

  @override
  String get priceLabel => 'Price';

  @override
  String get categoryAll => 'All';

  @override
  String get groupUnits => 'group units';

  @override
  String get unitsPlural => 'units';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsLoadError => 'Could not load notifications.';

  @override
  String get notificationView => 'View';

  @override
  String get notifGroupCreatedTitle => 'New buying group';

  @override
  String notifGroupCreatedBody(String subject) {
    return 'A buyer started the group \"$subject\" on your promotion.';
  }

  @override
  String get notifMemberJoinedTitle => 'New member joined';

  @override
  String notifMemberJoinedBody(String subject) {
    return 'A buyer joined \"$subject\".';
  }

  @override
  String get notifTargetReachedTitle => 'Group target reached';

  @override
  String notifTargetReachedBody(String subject) {
    return '\"$subject\" reached its target and is waiting for the seller\'s approval.';
  }

  @override
  String get notifSellerConfirmedTitle => 'Group confirmed';

  @override
  String notifSellerConfirmedBody(String subject) {
    return 'The seller confirmed \"$subject\".';
  }

  @override
  String get notifSellerRejectedTitle => 'Group rejected';

  @override
  String notifSellerRejectedBody(String subject) {
    return 'The seller rejected \"$subject\". Your units were released.';
  }

  @override
  String get notifOrderConfirmedTitle => 'Order confirmed';

  @override
  String notifOrderConfirmedBody(String subject) {
    return 'The order for \"$subject\" is confirmed.';
  }

  @override
  String get notifPreparingTitle => 'Order being prepared';

  @override
  String notifPreparingBody(String subject) {
    return 'The seller is preparing the order for \"$subject\".';
  }

  @override
  String get notifDeliveredTitle => 'Order delivered';

  @override
  String notifDeliveredBody(String subject) {
    return 'The order for \"$subject\" was delivered.';
  }

  @override
  String get notifCompletedTitle => 'Order completed';

  @override
  String notifCompletedBody(String subject) {
    return 'The order for \"$subject\" is complete.';
  }

  @override
  String get notifGroupCancelledTitle => 'Group cancelled';

  @override
  String notifGroupCancelledBody(String subject) {
    return '\"$subject\" was cancelled.';
  }

  @override
  String get notifGroupExpiredTitle => 'Group expired';

  @override
  String notifGroupExpiredBody(String subject) {
    return '\"$subject\" ended before reaching its target.';
  }

  @override
  String get notifPromotionHiddenTitle => 'Promotion hidden';

  @override
  String notifPromotionHiddenBody(String subject) {
    return 'An administrator hid your promotion \"$subject\".';
  }

  @override
  String get notifPromotionRestoredTitle => 'Promotion restored';

  @override
  String notifPromotionRestoredBody(String subject) {
    return 'An administrator restored your promotion \"$subject\".';
  }

  @override
  String get notifAccountSuspendedTitle => 'Account suspended';

  @override
  String get notifAccountSuspendedBody =>
      'An administrator suspended your account.';

  @override
  String get notifAccountReactivatedTitle => 'Account reactivated';

  @override
  String get notifAccountReactivatedBody => 'Your account is active again.';

  @override
  String get notifVerificationSubmittedTitle => 'Verification request';

  @override
  String notifVerificationSubmittedBody(String subject) {
    return '\"$subject\" submitted business verification for review.';
  }

  @override
  String get notifUnknownTitle => 'Notification';

  @override
  String get notifUnknownBody => 'You have a new notification.';
}
