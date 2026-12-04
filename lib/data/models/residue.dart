import 'company.dart';

enum ResidueStatus { available, reserved, sold, inactive }

class Residue {
  const Residue({
    required this.id,
    required this.title,
    required this.materialType,
    required this.quantity,
    required this.unit,
    required this.city,
    required this.state,
    required this.status,
    required this.companyId,
    this.description,
    this.createdAt,
    this.company,
  });

  final int id;
  final String title;
  final String? description;
  final String materialType;
  final double quantity;
  final String unit;
  final String city;
  final String state;
  final ResidueStatus status;
  final int companyId;
  final DateTime? createdAt;
  final Company? company;

  String get location => '$city/$state';

  factory Residue.fromJson(Map<String, dynamic> json) => Residue(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String?,
        materialType: json['material_type'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String,
        city: json['city'] as String,
        state: json['state'] as String,
        status: ResidueStatus.values.byName(json['status'] as String),
        companyId: (json['company_id'] as int?) ?? 0,
        createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
        company: json['company'] == null
            ? null
            : Company.fromJson(json['company'] as Map<String, dynamic>),
      );
}

/// Corpo de criação/edição (`POST/PUT /residues`).
class ResidueInput {
  const ResidueInput({
    required this.title,
    required this.materialType,
    required this.quantity,
    required this.unit,
    required this.city,
    required this.state,
    this.description,
  });

  final String title;
  final String? description;
  final String materialType;
  final double quantity;
  final String unit;
  final String city;
  final String state;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'material_type': materialType,
        'quantity': quantity,
        'unit': unit,
        'city': city,
        'state': state.toUpperCase(),
      };
}

class ResidueFilter {
  const ResidueFilter({this.search, this.materialType});
  final String? search;
  final String? materialType;

  Map<String, String> toQuery() => {
        if (search != null && search!.trim().length >= 2) 'search': search!.trim(),
        'material_type': ?materialType,
      };
}
