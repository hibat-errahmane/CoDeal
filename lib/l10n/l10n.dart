import 'package:flutter/widgets.dart';
import 'package:codeal/l10n/app_localizations.dart';
import 'package:codeal/l10n/app_localizations_en.dart';

export 'package:codeal/l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEn();
}

extension AppLocalizationsHelpers on AppLocalizations {
  String localizeCategory(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'all':
        return all;
      case 'electronics':
        return catElectronics;
      case 'fashion':
        return catFashion;
      case 'beauty':
        return catBeauty;
      case 'food':
        return catFood;
      case 'home':
        return catHome;
      case 'outdoor':
        return catOutdoor;
      case 'other':
        return catOther;
      default:
        return raw;
    }
  }

  String localizeCondition(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'all':
      case 'all conditions':
        return allConditions;
      case 'new':
        return conditionNew;
      case 'used':
        return conditionUsed;
      case 'refurbished':
        return conditionRefurbished;
      default:
        return raw;
    }
  }

  String authError(String message) {
    switch (message.trim()) {
      case 'Enter a valid email, such as name@example.com.':
        return invalidEmailError;
      case 'Password is required.':
        return passwordRequiredError;
      default:
        return message;
    }
  }

  String sellerPromotionMessage(String message) {
    switch (message.trim()) {
      case 'Promotion published successfully.':
        return promotionPublishedSuccessfully;
      case 'Promotion updated successfully.':
        return promotionUpdatedSuccessfully;
      case 'Promotion reactivated successfully.':
        return promotionReactivatedSuccessfully;
      case 'Promotion paused successfully.':
        return promotionPausedSuccessfully;
      case 'Promotion deleted successfully.':
        return promotionDeletedSuccessfully;
      case 'Invalid seller account.':
        return invalidSellerAccount;
      case 'Invalid promotion ownership.':
        return invalidPromotionOwnership;
      default:
        return message;
    }
  }

  String profileError(String message) {
    switch (message.trim()) {
      case 'Full name is required.':
        return fullNameRequired;
      case 'Enter a valid Algerian phone number.':
        return enterValidAlgerianPhone;
      case 'Please select both a wilaya and a commune.':
      case 'Please select both wilaya and commune.':
        return selectBothWilayaAndCommune;
      case 'Please load your profile first.':
        return pleaseLoadProfileFirst;
      case 'This action is only available for sellers.':
        return sellerActionOnly;
      case 'Store name is required.':
        return storeNameRequiredMsg;
      case 'Please select a store category.':
        return storeCategoryRequiredMsg;
      case 'Please select your store location.':
        return storeLocationRequiredMsg;
      case 'Your account does not use password authentication.':
        return passwordAuthNotAvailable;
      case 'Enter your current password.':
        return currentPasswordRequired;
      case 'Your password must contain at least 8 characters, an uppercase letter, a lowercase letter and a number.':
        return passwordRequirementsMsg;
      case 'Passwords do not match.':
        return passwordsDoNotMatchMsg;
      case 'Choose a different password.':
        return chooseDifferentPassword;
      case 'Your current password is incorrect.':
        return currentPasswordIncorrect;
      case 'Please choose a stronger password.':
        return chooseStrongerPassword;
      case 'Check your internet connection.':
        return checkInternetConnectionMsg;
      case 'Too many requests. Please try again later.':
        return tooManyRequestsMsg;
      case 'User account not found.':
        return userAccountNotFound;
      case 'This account has been disabled.':
        return accountDisabledMsg;
      case 'Please sign in again to continue.':
        return signInAgainToContinue;
      case 'Your account session has changed.':
        return sessionChangedMsg;
      case 'You do not have permission to perform this action.':
        return noPermissionAction;
      case 'Service unavailable. Please try again.':
        return serviceUnavailableMsg;
      case 'Your profile could not be found.':
        return profileNotFoundMsg;
      case 'Unable to access your profile.':
        return unableToAccessProfile;
      default:
        return message;
    }
  }
}
