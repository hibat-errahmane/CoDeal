class GoogleProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;

  const GoogleProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
  });
}
