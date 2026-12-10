abstract class SavedPromotionsState {}

class SavedPromotionsInitial extends SavedPromotionsState {}

class SavedPromotionsLoading extends SavedPromotionsState {}

class SavedPromotionsLoaded extends SavedPromotionsState {
  final List<Map<String, dynamic>> promotions;

  SavedPromotionsLoaded(this.promotions);
}

class SavedPromotionsError extends SavedPromotionsState {
  final String message;

  SavedPromotionsError(this.message);
}
