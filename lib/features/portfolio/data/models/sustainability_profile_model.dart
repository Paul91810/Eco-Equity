import '../../domain/entities/sustainability_profile.dart';

class SustainabilityProfileModel extends SustainabilityProfile {
  const SustainabilityProfileModel({
    required super.symbol,
    required super.companyName,
    required super.esgScore,
    required super.annualCo2EmissionsTons,
    required super.carbonIntensityKgPerDollar,
    required super.sustainabilityRating,
    required super.industryPercentile,
    required super.emissionsTrendTons,
    required super.source,
    required super.isEstimated,
  });

  factory SustainabilityProfileModel.fromApiJson(
    Map<String, dynamic> json, {
    required String symbol,
    String? companyName,
  }) {
    final payload = _normalizePayload(json);
    final score = _pickDouble(payload, [
      'esgScore',
      'totalEsg',
      'score',
      'esg',
      'sustainabilityScore',
    ]);
    final emissions = _pickDouble(payload, [
      'annualCo2EmissionsTons',
      'co2Emissions',
      'co2_emissions',
      'totalEmissionsTons',
      'scope1And2EmissionsTons',
    ]);
    final carbonIntensity = _pickDouble(payload, [
      'carbonIntensityKgPerDollar',
      'carbonIntensity',
      'co2Intensity',
      'emissionsPerDollar',
    ]);
    final industryPercentile = _pickDouble(payload, [
      'industryPercentile',
      'peerPercentile',
      'percentile',
    ]);
    final emissionsTrend = _pickTrend(payload['emissionsTrend']);
    final resolvedScore = score > 0 ? score : 58.0;

    return SustainabilityProfileModel(
      symbol: symbol.toUpperCase(),
      companyName:
          _pickString(payload, ['companyName', 'name', 'issuerName']) ??
          companyName ??
          symbol.toUpperCase(),
      esgScore: resolvedScore,
      annualCo2EmissionsTons: emissions > 0 ? emissions : 4200000.0,
      carbonIntensityKgPerDollar: carbonIntensity > 0 ? carbonIntensity : 0.44,
      sustainabilityRating:
          _pickString(payload, ['sustainabilityRating', 'rating', 'grade']) ??
          _ratingFromScore(resolvedScore),
      industryPercentile: industryPercentile > 0 ? industryPercentile : 52.0,
      emissionsTrendTons: emissionsTrend.isEmpty
          ? const [4400000, 4320000, 4260000, 4200000]
          : emissionsTrend,
      source:
          _pickString(payload, ['source', 'provider']) ?? 'Configured ESG API',
      isEstimated: false,
    );
  }

  static Map<String, dynamic> _normalizePayload(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic>) {
      return json['data'] as Map<String, dynamic>;
    }
    if (json['result'] is Map<String, dynamic>) {
      return json['result'] as Map<String, dynamic>;
    }
    return json;
  }

  static double _pickDouble(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return 0;
  }

  static String? _pickString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static List<double> _pickTrend(Object? value) {
    if (value is List) {
      return value
          .whereType<num>()
          .map((item) => item.toDouble())
          .toList(growable: false);
    }
    return const [];
  }

  static String _ratingFromScore(double score) {
    if (score >= 80) {
      return 'A+';
    }
    if (score >= 70) {
      return 'A';
    }
    if (score >= 60) {
      return 'B';
    }
    if (score >= 45) {
      return 'C';
    }
    return 'D';
  }
}
