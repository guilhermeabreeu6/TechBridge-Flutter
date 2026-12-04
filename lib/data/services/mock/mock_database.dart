/// Banco em memória do mock, com dados de exemplo (seed).
///
/// Registros são `Map<String, dynamic>` no mesmo formato snake_case da API.
class MockDatabase {
  MockDatabase({bool seed = true}) {
    if (seed) _seed();
  }

  final companies = <Map<String, dynamic>>[];
  final passwords = <int, String>{};
  final residues = <Map<String, dynamic>>[];
  final interests = <Map<String, dynamic>>[];
  final transactions = <Map<String, dynamic>>[];

  int _seq = 100;
  int nextId() => ++_seq;

  Map<String, dynamic>? companyById(int id) =>
      companies.where((c) => c['id'] == id).firstOrNull;
  Map<String, dynamic>? residueById(int id) =>
      residues.where((r) => r['id'] == id).firstOrNull;
  Map<String, dynamic>? interestById(int id) =>
      interests.where((i) => i['id'] == id).firstOrNull;

  static String _daysAgo(int d) =>
      DateTime.now().toUtc().subtract(Duration(days: d)).toIso8601String();

  void _seed() {
    void company(int id, String name, String email, String city, String uf, String industry) {
      companies.add({
        'id': id,
        'company_name': name,
        'email': email,
        'city': city,
        'state': uf,
        'industry': industry,
        'created_at': _daysAgo(90),
      });
      passwords[id] = '123456';
    }

    company(1, 'TechBridge Demo Indústria', 'demo@techbridge.com', 'Belo Horizonte', 'MG', 'Metalurgia');
    company(2, 'Construtora Beta', 'compras@beta.com', 'Betim', 'MG', 'Construção civil');
    company(3, 'Têxtil Gama', 'contato@gama.com', 'Divinópolis', 'MG', 'Têxtil');
    company(4, 'Plásticos Delta', 'vendas@delta.com', 'Contagem', 'MG', 'Plásticos');
    company(5, 'Vidraria Épsilon', 'eco@epsilon.com', 'São Paulo', 'SP', 'Vidros');

    void residue(int id, int owner, String title, String material, double qty, String unit,
        String status, String description, {int age = 5}) {
      final c = companyById(owner)!;
      residues.add({
        'id': id,
        'title': title,
        'description': description,
        'material_type': material,
        'quantity': qty,
        'unit': unit,
        'city': c['city'],
        'state': c['state'],
        'status': status,
        'company_id': owner,
        'created_at': _daysAgo(age),
      });
    }

    // Resíduos da empresa demo
    residue(1, 1, 'Retalhos de aço carbono', 'steel', 1200, 'kg', 'available',
        'Sobras de corte a laser, chapas de 2 a 6 mm. Sem óleo.', age: 2);
    residue(2, 1, 'Cavaco de alumínio', 'aluminum', 350, 'kg', 'reserved',
        'Cavaco de usinagem de liga 6061, prensado em fardos.', age: 6);
    residue(3, 1, 'Pallets de madeira usados', 'wood', 800, 'kg', 'sold',
        'Pallets PBR com pequenas avarias.', age: 20);
    residue(4, 1, 'Caixas de papelão', 'cardboard', 150, 'kg', 'inactive',
        'Papelão ondulado de embalagens de insumos.', age: 30);
    // Resíduos de outras empresas (marketplace)
    residue(5, 3, 'Retalhos de tecido de algodão', 'textile', 500, 'kg', 'available',
        'Retalhos 100% algodão, cores variadas. Ideal para isolamento acústico.', age: 1);
    residue(6, 4, 'Aparas de PEAD', 'plastic', 2, 't', 'available',
        'Polietileno de alta densidade moído, limpo, granulometria 8 mm.', age: 3);
    residue(7, 5, 'Caco de vidro incolor', 'glass', 3, 't', 'available',
        'Vidro plano incolor triturado, sem contaminação cerâmica.', age: 4);
    residue(8, 2, 'Borracha de esteiras', 'rubber', 600, 'kg', 'available',
        'Esteiras transportadoras desgastadas, cortadas em tiras.', age: 7);
    residue(9, 4, 'Fios de cobre desencapados', 'copper', 120, 'kg', 'available',
        'Sobras de bobinagem, cobre eletrolítico.', age: 2);
    residue(10, 3, 'Aparas de papel kraft', 'paper', 900, 'kg', 'available',
        'Aparas de embalagens kraft, secas e enfardadas.', age: 9);
    residue(11, 4, 'Aparas de PEBD', 'plastic', 400, 'kg', 'sold',
        'Filme stretch pós-industrial.', age: 25);

    void interest(int id, int residueId, int from, String status, String message, {int age = 1}) {
      final r = residueById(residueId)!;
      interests.add({
        'id': id,
        'message': message,
        'status': status,
        'residue_id': residueId,
        'interested_company_id': from,
        'owner_company_id': r['company_id'],
        'created_at': _daysAgo(age),
      });
    }

    interest(1, 1, 2, 'pending', 'Temos interesse para reforço de estruturas. Retiramos semanalmente.');
    interest(2, 1, 4, 'pending', 'Podemos buscar ainda esta semana?', age: 0);
    interest(3, 2, 2, 'accepted', 'Interesse no lote completo.', age: 4);
    interest(4, 3, 2, 'completed', 'Precisamos de pallets para o canteiro.', age: 18);
    interest(5, 5, 1, 'pending', 'Usaríamos como estopa de limpeza industrial.', age: 1);
    interest(6, 11, 1, 'completed', 'Reaproveitamento em embalagens internas.', age: 23);

    void transaction(int id, int interestId, String notes, int age) {
      final i = interestById(interestId)!;
      final r = residueById(i['residue_id'] as int)!;
      transactions.add({
        'id': id,
        'residue_id': r['id'],
        'interest_id': interestId,
        'seller_company_id': i['owner_company_id'],
        'buyer_company_id': i['interested_company_id'],
        'material_type': r['material_type'],
        'quantity': r['quantity'],
        'unit': r['unit'],
        'status': 'completed',
        'final_notes': notes,
        'completed_at': _daysAgo(age),
      });
    }

    transaction(1, 4, 'Retirada realizada pela Beta com caminhão próprio.', 15);
    transaction(2, 6, 'Entrega em duas viagens.', 21);
  }
}
