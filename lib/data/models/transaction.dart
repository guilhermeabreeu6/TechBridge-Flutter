import 'company.dart';
import 'residue.dart';

class Transaction {
  const Transaction({
    required this.id,
    required this.residueId,
    required this.interestId,
    required this.sellerCompanyId,
    required this.buyerCompanyId,
    required this.materialType,
    required this.quantity,
    required this.unit,
    required this.status,
    required this.completedAt,
    this.finalNotes,
    this.residue,
    this.sellerCompany,
    this.buyerCompany,
  });

  final int id;
  final int residueId;
  final int interestId;
  final int sellerCompanyId;
  final int buyerCompanyId;
  final String materialType;
  final double quantity;
  final String unit;
  final String status;
  final String? finalNotes;
  final DateTime completedAt;
  final Residue? residue;
  final Company? sellerCompany;
  final Company? buyerCompany;

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as int,
        residueId: json['residue_id'] as int,
        interestId: json['interest_id'] as int,
        sellerCompanyId: json['seller_company_id'] as int,
        buyerCompanyId: json['buyer_company_id'] as int,
        materialType: json['material_type'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String,
        status: json['status'] as String,
        finalNotes: json['final_notes'] as String?,
        completedAt: DateTime.parse(json['completed_at'] as String),
        residue: json['residue'] == null
            ? null
            : Residue.fromJson(json['residue'] as Map<String, dynamic>),
        sellerCompany: json['seller_company'] == null
            ? null
            : Company.fromJson(json['seller_company'] as Map<String, dynamic>),
        buyerCompany: json['buyer_company'] == null
            ? null
            : Company.fromJson(json['buyer_company'] as Map<String, dynamic>),
      );
}
