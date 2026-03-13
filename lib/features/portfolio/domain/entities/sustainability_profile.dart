class SustainabilityProfile {
  const SustainabilityProfile({
    required this.symbol,
    required this.companyName,
    required this.esgScore,
    required this.annualCo2EmissionsTons,
    required this.carbonIntensityKgPerDollar,
    required this.sustainabilityRating,
    required this.industryPercentile,
    required this.emissionsTrendTons,
    required this.source,
    required this.isEstimated,
  });

  final String symbol;
  final String companyName;
  final double esgScore;
  final double annualCo2EmissionsTons;
  final double carbonIntensityKgPerDollar;
  final String sustainabilityRating;
  final double industryPercentile;
  final List<double> emissionsTrendTons;
  final String source;
  final bool isEstimated;
}
