class DashboardSummary {
  const DashboardSummary({
    required this.totalResidues,
    required this.availableResidues,
    required this.reservedResidues,
    required this.soldResidues,
    required this.inactiveResidues,
    required this.sentInterests,
    required this.receivedInterests,
    required this.pendingReceivedInterests,
    required this.acceptedReceivedInterests,
    required this.completedSales,
    required this.completedPurchases,
  });

  final int totalResidues;
  final int availableResidues;
  final int reservedResidues;
  final int soldResidues;
  final int inactiveResidues;
  final int sentInterests;
  final int receivedInterests;
  final int pendingReceivedInterests;
  final int acceptedReceivedInterests;
  final int completedSales;
  final int completedPurchases;

  factory DashboardSummary.fromJson(Map<String, dynamic> j) => DashboardSummary(
        totalResidues: j['total_residues'] as int,
        availableResidues: j['available_residues'] as int,
        reservedResidues: j['reserved_residues'] as int,
        soldResidues: j['sold_residues'] as int,
        inactiveResidues: j['inactive_residues'] as int,
        sentInterests: j['sent_interests'] as int,
        receivedInterests: j['received_interests'] as int,
        pendingReceivedInterests: j['pending_received_interests'] as int,
        acceptedReceivedInterests: j['accepted_received_interests'] as int,
        completedSales: j['completed_sales'] as int,
        completedPurchases: j['completed_purchases'] as int,
      );
}
