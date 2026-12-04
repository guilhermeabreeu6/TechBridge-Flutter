import 'company.dart';
import 'residue.dart';

enum InterestStatus { pending, accepted, rejected, cancelled, completed }

class Interest {
  const Interest({
    required this.id,
    required this.status,
    required this.residueId,
    required this.interestedCompanyId,
    required this.ownerCompanyId,
    required this.createdAt,
    this.message,
    this.residue,
    this.interestedCompany,
    this.ownerCompany,
  });

  final int id;
  final String? message;
  final InterestStatus status;
  final int residueId;
  final int interestedCompanyId;
  final int ownerCompanyId;
  final DateTime createdAt;
  final Residue? residue;
  final Company? interestedCompany;
  final Company? ownerCompany;

  factory Interest.fromJson(Map<String, dynamic> json) => Interest(
        id: json['id'] as int,
        message: json['message'] as String?,
        status: InterestStatus.values.byName(json['status'] as String),
        residueId: json['residue_id'] as int,
        interestedCompanyId: json['interested_company_id'] as int,
        ownerCompanyId: json['owner_company_id'] as int,
        createdAt: DateTime.parse(json['created_at'] as String),
        residue: json['residue'] == null
            ? null
            : Residue.fromJson(json['residue'] as Map<String, dynamic>),
        interestedCompany: json['interested_company'] == null
            ? null
            : Company.fromJson(json['interested_company'] as Map<String, dynamic>),
        ownerCompany: json['owner_company'] == null
            ? null
            : Company.fromJson(json['owner_company'] as Map<String, dynamic>),
      );
}
