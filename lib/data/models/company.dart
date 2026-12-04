class Company {
  const Company({
    required this.id,
    required this.companyName,
    required this.city,
    required this.state,
    required this.industry,
    this.email,
    this.createdAt,
  });

  final int id;
  final String companyName;
  final String? email;
  final String city;
  final String state;
  final String industry;
  final DateTime? createdAt;

  String get location => '$city/$state';

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        id: json['id'] as int,
        companyName: json['company_name'] as String,
        email: json['email'] as String?,
        city: json['city'] as String,
        state: json['state'] as String,
        industry: json['industry'] as String,
        createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      );
}

class RegisterRequest {
  const RegisterRequest({
    required this.companyName,
    required this.email,
    required this.password,
    required this.city,
    required this.state,
    required this.industry,
  });

  final String companyName;
  final String email;
  final String password;
  final String city;
  final String state;
  final String industry;

  Map<String, dynamic> toJson() => {
        'company_name': companyName,
        'email': email,
        'password': password,
        'city': city,
        'state': state.toUpperCase(),
        'industry': industry,
      };
}
