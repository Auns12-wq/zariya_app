class Charity {
  final int charityId;
  final String name;
  final String? description;
  final String? category;
  final String? location;
  final double rating;
  final double totalRaised;
  final double goalAmount;
  final String? impactDescription;
  final String imageEmoji;
  final double? score;
  final String? reason;
  final String imageUrl;

  Charity({
    required this.charityId,
    required this.name,
    this.description,
    this.category,
    this.location,
    required this.rating,
    required this.totalRaised,
    required this.goalAmount,
    this.impactDescription,
    required this.imageEmoji,
    this.score,
    this.reason,
    required this.imageUrl,
  });

  factory Charity.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Charity(
      charityId: json['charity_id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      description: json['description'] as String?,
      category: json['category'] as String?,
      location: json['location'] as String?,
      rating: toDouble(json['rating']),
      totalRaised: toDouble(json['total_raised']),
      goalAmount: toDouble(json['goal_amount']),
      impactDescription: json['impact_description'] as String?,
      imageEmoji: json['image_emoji'] as String? ?? '❤️',
      score: json['score'] != null ? toDouble(json['score']) : null,
      reason: json['reason'] as String?,
      imageUrl: json['image_url'] as String? ?? '',
    );
  }

  double get progress => goalAmount > 0 ? totalRaised / goalAmount : 0.0;
}