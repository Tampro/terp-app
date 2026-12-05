/// Membership of this shop (member-service MemberDto). All fields optional.
class MemberModel {
  final String? customerId;
  final String? shopSlug;
  final String? status;
  final String? joinedAt;
  final bool marketingAgreed;
  final bool ageVerified;

  const MemberModel({
    this.customerId,
    this.shopSlug,
    this.status,
    this.joinedAt,
    this.marketingAgreed = false,
    this.ageVerified = false,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) => MemberModel(
    customerId: json['customerId']?.toString(),
    shopSlug: json['shopSlug']?.toString(),
    status: json['status']?.toString(),
    joinedAt: json['joinedAt']?.toString(),
    marketingAgreed: json['marketingAgreed'] == true,
    ageVerified: json['ageVerified'] == true,
  );
}

/// Join form (member-service JoinForm): terms and privacy must be true.
class JoinBody {
  final bool marketingAgreed;
  final String termsVersion;
  final String privacyVersion;

  const JoinBody({
    required this.marketingAgreed,
    required this.termsVersion,
    required this.privacyVersion,
  });

  Map<String, dynamic> toJson() => {
    'termsAgreed': true,
    'privacyAgreed': true,
    'marketingAgreed': marketingAgreed,
    'termsVersion': termsVersion,
    'privacyVersion': privacyVersion,
  };
}
