/// `PreferenceService.PreferencesDto` of GET/PUT /v1/shop/{slug}/me/preferences.
class PreferencesModel {
  /// Order / delivery push: transactional, always on.
  final bool pushOrder;
  final bool marketingAgreed;
  final String? marketingAgreedAt;
  final bool pushMarketing;
  final String? pushMarketingAt;
  final String? marketingVersion;

  const PreferencesModel({
    this.pushOrder = true,
    this.marketingAgreed = false,
    this.marketingAgreedAt,
    this.pushMarketing = false,
    this.pushMarketingAt,
    this.marketingVersion,
  });

  factory PreferencesModel.fromJson(Map<String, dynamic> json) =>
      PreferencesModel(
        pushOrder: json['pushOrder'] != false,
        marketingAgreed: json['marketingAgreed'] == true,
        marketingAgreedAt: json['marketingAgreedAt']?.toString(),
        pushMarketing: json['pushMarketing'] == true,
        pushMarketingAt: json['pushMarketingAt']?.toString(),
        marketingVersion: json['marketingVersion']?.toString(),
      );

  PreferencesModel copyWith({bool? marketingAgreed, bool? pushMarketing}) =>
      PreferencesModel(
        pushOrder: pushOrder,
        marketingAgreed: marketingAgreed ?? this.marketingAgreed,
        marketingAgreedAt: marketingAgreedAt,
        pushMarketing: pushMarketing ?? this.pushMarketing,
        pushMarketingAt: pushMarketingAt,
        marketingVersion: marketingVersion,
      );
}

/// PUT body (`PreferencesForm`). Full replacement: both opt-ins are always sent.
class PreferencesUpdate {
  final bool marketingAgreed;
  final bool pushMarketing;
  final String marketingVersion;

  const PreferencesUpdate({
    required this.marketingAgreed,
    required this.pushMarketing,
    required this.marketingVersion,
  });

  Map<String, dynamic> toJson() => {
    // false is refused (MEM_010): order push cannot be turned off.
    'pushOrder': true,
    'marketingAgreed': marketingAgreed,
    'pushMarketing': pushMarketing,
    'marketingVersion': marketingVersion,
    'source': 'APP',
  };
}

/// `MarketingConsentHistory.EChannel`.
enum ConsentChannel {
  marketing('pref_channel_marketing'),
  push('pref_channel_push'),
  unknown('pref_channel_marketing');

  final String labelKey;
  const ConsentChannel(this.labelKey);

  static ConsentChannel parse(Object? v) => switch (v?.toString()) {
    'MARKETING' => ConsentChannel.marketing,
    'PUSH' => ConsentChannel.push,
    _ => ConsentChannel.unknown,
  };
}

/// `MarketingConsentHistory.ESource`.
enum ConsentSource {
  join('pref_source_join'),
  app('pref_source_app'),
  web('pref_source_web'),
  migration('pref_source_migration'),
  unknown('pref_source_unknown');

  final String labelKey;
  const ConsentSource(this.labelKey);

  static ConsentSource parse(Object? v) => switch (v?.toString()) {
    'JOIN' => ConsentSource.join,
    'APP' => ConsentSource.app,
    'WEB' => ConsentSource.web,
    'MIGRATION' => ConsentSource.migration,
    _ => ConsentSource.unknown,
  };
}

/// `PreferenceService.ConsentHistoryDto` of GET …/me/preferences/history (newest first).
class ConsentHistoryModel {
  final String? id;
  final ConsentChannel channel;
  final bool agreed;
  final String? termsVersion;
  final ConsentSource source;
  final String? changedAt;

  const ConsentHistoryModel({
    this.id,
    this.channel = ConsentChannel.unknown,
    this.agreed = false,
    this.termsVersion,
    this.source = ConsentSource.unknown,
    this.changedAt,
  });

  factory ConsentHistoryModel.fromJson(Map<String, dynamic> json) =>
      ConsentHistoryModel(
        id: json['id']?.toString(),
        channel: ConsentChannel.parse(json['channel']),
        agreed: json['agreed'] == true,
        termsVersion: json['termsVersion']?.toString(),
        source: ConsentSource.parse(json['source']),
        changedAt: json['changedAt']?.toString(),
      );
}
