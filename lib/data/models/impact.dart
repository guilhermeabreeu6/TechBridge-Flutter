class ImpactSummary {
  const ImpactSummary({
    required this.completedTransactions,
    required this.totalSoldQuantity,
    required this.estimatedCo2SavedKg,
  });

  final int completedTransactions;
  final double totalSoldQuantity;
  final double estimatedCo2SavedKg;

  factory ImpactSummary.fromJson(Map<String, dynamic> j) => ImpactSummary(
        completedTransactions: j['completed_transactions'] as int,
        totalSoldQuantity: (j['total_sold_quantity'] as num).toDouble(),
        estimatedCo2SavedKg: (j['estimated_co2_saved_kg'] as num).toDouble(),
      );
}

class ImpactEstimate {
  const ImpactEstimate({required this.quantityKg, required this.factor, required this.co2SavedKg});

  final double quantityKg;
  final double factor;
  final double co2SavedKg;

  factory ImpactEstimate.fromJson(Map<String, dynamic> j) => ImpactEstimate(
        quantityKg: (j['quantity_kg'] as num).toDouble(),
        factor: (j['factor'] as num).toDouble(),
        co2SavedKg: (j['estimated_co2_saved_kg'] as num).toDouble(),
      );
}

class LogisticsEstimate {
  const LogisticsEstimate({
    required this.distanceKm,
    required this.recommendedVehicle,
    required this.estimatedCostBrl,
    required this.transportCo2Kg,
  });

  final double distanceKm;
  final String recommendedVehicle;
  final double estimatedCostBrl;
  final double transportCo2Kg;

  factory LogisticsEstimate.fromJson(Map<String, dynamic> j) => LogisticsEstimate(
        distanceKm: (j['distance_km'] as num).toDouble(),
        recommendedVehicle: j['recommended_vehicle'] as String,
        estimatedCostBrl: (j['estimated_cost_brl'] as num).toDouble(),
        transportCo2Kg: (j['transport_co2_kg'] as num).toDouble(),
      );
}

class PnrsReportItem {
  const PnrsReportItem({
    required this.transactionId,
    required this.materialType,
    required this.quantityKg,
    required this.destinationCompany,
    required this.completedAt,
  });

  final int transactionId;
  final String materialType;
  final double quantityKg;
  final String destinationCompany;
  final DateTime completedAt;

  factory PnrsReportItem.fromJson(Map<String, dynamic> j) => PnrsReportItem(
        transactionId: j['transaction_id'] as int,
        materialType: j['material_type'] as String,
        quantityKg: (j['quantity_kg'] as num).toDouble(),
        destinationCompany: j['destination_company'] as String,
        completedAt: DateTime.parse(j['completed_at'] as String),
      );
}

class PnrsReport {
  const PnrsReport({
    required this.companyName,
    required this.generatedAt,
    required this.period,
    required this.totalDivertedKg,
    required this.co2SavedKg,
    required this.items,
  });

  final String companyName;
  final DateTime generatedAt;
  final String period;
  final double totalDivertedKg;
  final double co2SavedKg;
  final List<PnrsReportItem> items;

  factory PnrsReport.fromJson(Map<String, dynamic> j) => PnrsReport(
        companyName: j['company_name'] as String,
        generatedAt: DateTime.parse(j['generated_at'] as String),
        period: j['period'] as String,
        totalDivertedKg: (j['total_diverted_kg'] as num).toDouble(),
        co2SavedKg: (j['estimated_co2_saved_kg'] as num).toDouble(),
        items: (j['items'] as List)
            .map((e) => PnrsReportItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
