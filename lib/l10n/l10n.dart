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
}
