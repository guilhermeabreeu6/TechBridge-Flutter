import '../../../core/impact_calculator.dart';
import '../api_client.dart';
import '../api_exception.dart';
import 'mock_database.dart';

/// Mock do backend LoopIndustrial. Implementa o contrato de `docs/api.md`
/// em memória, com as mesmas regras de negócio do backend FastAPI de referência.
class MockApiClient implements ApiClient {
  MockApiClient({MockDatabase? database, this.latency = const Duration(milliseconds: 350)})
      : db = database ?? MockDatabase();

  final MockDatabase db;
  final Duration latency;

  String? _token;

  @override
  set token(String? value) => _token = value;

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _handle('GET', path, query: query ?? const {});
  @override
  Future<dynamic> post(String path, {Object? body}) => _handle('POST', path, body: body);
  @override
  Future<dynamic> put(String path, {Object? body}) => _handle('PUT', path, body: body);
  @override
  Future<dynamic> patch(String path, {Object? body}) => _handle('PATCH', path, body: body);
  @override
  Future<dynamic> delete(String path) => _handle('DELETE', path);

  // ---------------------------------------------------------------- roteamento

  Future<dynamic> _handle(String method, String path,
      {Map<String, String> query = const {}, Object? body}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final b = body == null ? <String, dynamic>{} : Map<String, dynamic>.from(body as Map);
    final seg = path.split('?').first.split('/').where((s) => s.isNotEmpty).toList();
    int id(int i) => int.tryParse(seg[i]) ?? (throw const ApiException(404, 'Not Found'));

    // Rotas públicas
    if (method == 'POST' && path == '/companies/register') return _register(b);
    if (method == 'POST' && path == '/companies/login') return _login(b);

    final me = _currentCompanyId();
    final route = '$method ${seg.isEmpty ? '' : seg.first}';
    switch (route) {
      case 'GET companies' when seg.length == 2 && seg[1] == 'me':
        return _companyJson(me, withEmail: true);

      case 'GET residues' when seg.length == 1:
        return _marketplace(me, query);
      case 'GET residues' when seg.length == 2 && seg[1] == 'my-residues':
        return db.residues.where((r) => r['company_id'] == me).map(_residueJson).toList().reversed.toList();
      case 'GET residues' when seg.length == 2:
        return _residueJson(_residueOr404(id(1)));
      case 'POST residues' when seg.length == 1:
        return _createResidue(me, b);
      case 'PUT residues' when seg.length == 2:
        return _updateResidue(me, id(1), b);
      case 'PATCH residues' when seg.length == 3 && seg[2] == 'status':
        return _updateResidue(me, id(1), {'status': b['status']});
      case 'DELETE residues' when seg.length == 2:
        return _deleteResidue(me, id(1));

      case 'POST interests' when seg.length == 3 && seg[1] == 'residues':
        return _createInterest(me, id(2), b);
      case 'GET interests' when seg.length == 2 && seg[1] == 'sent':
        return _interestList((i) => i['interested_company_id'] == me);
      case 'GET interests' when seg.length == 2 && seg[1] == 'received':
        return _interestList((i) => i['owner_company_id'] == me);
      case 'PATCH interests' when seg.length == 3 && seg[2] == 'status':
        return _updateInterestStatus(me, id(1), b['status'] as String?);
      case 'PATCH interests' when seg.length == 3 && seg[2] == 'complete':
        return _completeInterest(me, id(1), b['final_notes'] as String?);

      case 'GET transactions' when seg.length == 1:
        return _transactionList((t) => t['seller_company_id'] == me || t['buyer_company_id'] == me);
      case 'GET transactions' when seg.length == 2 && seg[1] == 'sales':
        return _transactionList((t) => t['seller_company_id'] == me);
      case 'GET transactions' when seg.length == 2 && seg[1] == 'purchases':
        return _transactionList((t) => t['buyer_company_id'] == me);

      case 'GET dashboard' when seg.length == 2 && seg[1] == 'summary':
        return _dashboard(me);
      case 'GET impact' when seg.length == 2 && seg[1] == 'summary':
        return _impactSummary(me);
      case 'GET impact' when seg.length == 2 && seg[1] == 'estimate':
        return _impactEstimate(query);
      case 'GET logistics' when seg.length == 3 && seg[1] == 'estimate':
        return _logistics(me, id(2));
      case 'GET reports' when seg.length == 2 && seg[1] == 'pnrs':
        return _pnrs(me);
    }
    throw const ApiException(404, 'Not Found');
  }

  // ---------------------------------------------------------------- auth

  int _currentCompanyId() {
    final t = _token;
    final id = t != null && t.startsWith('mock-token-') ? int.tryParse(t.substring(11)) : null;
    if (id == null || db.companyById(id) == null) {
      throw const ApiException(401, 'Could not validate credentials.');
    }
    return id;
  }

  Map<String, dynamic> _register(Map<String, dynamic> b) {
    final email = (b['email'] as String? ?? '').trim().toLowerCase();
    final password = b['password'] as String? ?? '';
    final name = (b['company_name'] as String? ?? '').trim();
    final state = (b['state'] as String? ?? '').trim();
    if (name.length < 2 || !email.contains('@') || password.length < 6 || state.length != 2) {
      throw const ApiException(422, 'Validation error.');
    }
    if (db.companies.any((c) => c['email'] == email)) {
      throw const ApiException(400, 'Email already registered.');
    }
    final id = db.nextId();
    db.companies.add({
      'id': id,
      'company_name': name,
      'email': email,
      'city': (b['city'] as String? ?? '').trim(),
      'state': state.toUpperCase(),
      'industry': (b['industry'] as String? ?? '').trim(),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    db.passwords[id] = password;
    return _companyJson(id, withEmail: true);
  }

  Map<String, dynamic> _login(Map<String, dynamic> b) {
    final email = (b['email'] as String? ?? '').trim().toLowerCase();
    final company = db.companies.where((c) => c['email'] == email).firstOrNull;
    if (company == null || db.passwords[company['id']] != b['password']) {
      throw const ApiException(401, 'Invalid email or password.');
    }
    return {'access_token': 'mock-token-${company['id']}', 'token_type': 'bearer'};
  }

  // ---------------------------------------------------------------- resíduos

  static const _residueStatuses = ['available', 'reserved', 'sold', 'inactive'];

  Map<String, dynamic> _residueOr404(int id) =>
      db.residueById(id) ?? (throw const ApiException(404, 'Residue not found.'));

  List<Map<String, dynamic>> _marketplace(int me, Map<String, String> q) {
    final status = q['status_value'] ?? 'available';
    final search = q['search']?.toLowerCase();
    final material = q['material_type']?.toLowerCase();
    final city = q['city']?.toLowerCase();
    final state = q['state']?.toUpperCase();
    final minQty = double.tryParse(q['min_quantity'] ?? '');
    return db.residues
        .where((r) => r['company_id'] != me && r['status'] == status)
        .where((r) =>
            search == null ||
            (r['title'] as String).toLowerCase().contains(search) ||
            ((r['description'] as String?) ?? '').toLowerCase().contains(search))
        .where((r) => material == null || r['material_type'] == material)
        .where((r) => city == null || (r['city'] as String).toLowerCase().contains(city))
        .where((r) => state == null || r['state'] == state)
        .where((r) => minQty == null || (r['quantity'] as num) >= minQty)
        .map(_residueJson)
        .toList()
        .reversed
        .toList();
  }

  void _validateResidue(Map<String, dynamic> r) {
    final qty = r['quantity'];
    if ((r['title'] as String? ?? '').trim().length < 2 ||
        (r['material_type'] as String? ?? '').trim().length < 2 ||
        qty is! num ||
        qty <= 0 ||
        (r['unit'] as String? ?? '').isEmpty ||
        (r['city'] as String? ?? '').trim().length < 2 ||
        (r['state'] as String? ?? '').trim().length != 2 ||
        !_residueStatuses.contains(r['status'])) {
      throw const ApiException(422, 'Validation error.');
    }
  }

  Map<String, dynamic> _createResidue(int me, Map<String, dynamic> b) {
    final record = <String, dynamic>{
      'id': db.nextId(),
      'title': b['title'],
      'description': b['description'],
      'material_type': b['material_type'],
      'quantity': (b['quantity'] as num?)?.toDouble(),
      'unit': b['unit'],
      'city': b['city'],
      'state': (b['state'] as String?)?.toUpperCase(),
      'status': 'available',
      'company_id': me,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    _validateResidue(record);
    db.residues.add(record);
    return _residueJson(record);
  }

  Map<String, dynamic> _updateResidue(int me, int id, Map<String, dynamic> b) {
    final r = _residueOr404(id);
    if (r['company_id'] != me) {
      throw const ApiException(403, 'You can only update your own residues.');
    }
    // Reservado/vendido é controlado pela negociação; o dono só alterna disponível ⇄ inativo.
    if (r['status'] == 'reserved' || r['status'] == 'sold') {
      throw const ApiException(400, 'Reserved or sold residues cannot be edited.');
    }
    final newStatus = b['status'];
    if (newStatus != null && newStatus != 'available' && newStatus != 'inactive') {
      throw const ApiException(400, 'Invalid residue status.');
    }
    final updated = {...r};
    for (final key in ['title', 'description', 'material_type', 'quantity', 'unit', 'city', 'state', 'status']) {
      if (b.containsKey(key) && b[key] != null) updated[key] = b[key];
    }
    if (updated['quantity'] is num) updated['quantity'] = (updated['quantity'] as num).toDouble();
    updated['state'] = (updated['state'] as String).toUpperCase();
    _validateResidue(updated);
    r.addAll(updated);
    return _residueJson(r);
  }

  Null _deleteResidue(int me, int id) {
    final r = _residueOr404(id);
    if (r['company_id'] != me) {
      throw const ApiException(403, 'You can only delete your own residues.');
    }
    if (db.transactions.any((t) => t['residue_id'] == id)) {
      throw const ApiException(400, 'Residues with transactions cannot be deleted.');
    }
    db.interests.removeWhere((i) => i['residue_id'] == id);
    db.residues.remove(r);
    return null;
  }

  // ---------------------------------------------------------------- interesses

  Map<String, dynamic> _interestOr404(int id) =>
      db.interestById(id) ?? (throw const ApiException(404, 'Interest not found.'));

  List<Map<String, dynamic>> _interestList(bool Function(Map<String, dynamic>) test) =>
      db.interests.where(test).map(_interestJson).toList().reversed.toList();

  Map<String, dynamic> _createInterest(int me, int residueId, Map<String, dynamic> b) {
    final r = _residueOr404(residueId);
    if (r['status'] != 'available') {
      throw const ApiException(400, 'This residue is not available.');
    }
    if (r['company_id'] == me) {
      throw const ApiException(400, 'You cannot show interest in your own residue.');
    }
    final duplicated = db.interests.any((i) =>
        i['residue_id'] == residueId && i['interested_company_id'] == me && i['status'] == 'pending');
    if (duplicated) {
      throw const ApiException(400, 'You already have a pending interest for this residue.');
    }
    final record = {
      'id': db.nextId(),
      'message': b['message'],
      'status': 'pending',
      'residue_id': residueId,
      'interested_company_id': me,
      'owner_company_id': r['company_id'],
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    db.interests.add(record);
    return _interestJson(record);
  }

  Map<String, dynamic> _updateInterestStatus(int me, int id, String? status) {
    const allowed = ['accepted', 'rejected', 'cancelled'];
    if (status == null || !allowed.contains(status)) {
      throw const ApiException(400, 'Invalid interest status.');
    }
    final i = _interestOr404(id);
    final isOwner = i['owner_company_id'] == me;
    final isSender = i['interested_company_id'] == me;
    if (!isOwner && !isSender) {
      throw const ApiException(403, 'You are not allowed to update this interest.');
    }
    if ((status == 'accepted' || status == 'rejected') && !isOwner) {
      throw const ApiException(403, 'Only the residue owner can accept or reject interests.');
    }
    if (status == 'cancelled' && !isSender) {
      throw const ApiException(403, 'Only the interested company can cancel the interest.');
    }
    if (status == 'cancelled' && i['status'] == 'accepted') {
      throw const ApiException(400, 'Accepted interests cannot be cancelled.');
    }
    // Aceitar, recusar e cancelar só a partir de "pending" (evita resíduo preso em "reserved").
    if (i['status'] != 'pending') {
      throw const ApiException(400, 'Only pending interests can be updated.');
    }
    final r = db.residueById(i['residue_id'] as int)!;
    if (status == 'accepted') {
      if (r['status'] != 'available') {
        throw const ApiException(400, 'Residue is no longer available.');
      }
      r['status'] = 'reserved';
    }
    i['status'] = status;
    return _interestJson(i);
  }

  Map<String, dynamic> _completeInterest(int me, int id, String? notes) {
    final i = _interestOr404(id);
    if (i['owner_company_id'] != me) {
      throw const ApiException(403, 'Only the residue owner can complete this negotiation.');
    }
    if (i['status'] != 'accepted') {
      throw const ApiException(400, 'Only accepted interests can be completed.');
    }
    final r = db.residueById(i['residue_id'] as int)!;
    if (r['status'] != 'reserved') {
      throw const ApiException(400, 'Only reserved residues can be marked as sold.');
    }
    if (db.transactions.any((t) => t['interest_id'] == id)) {
      throw const ApiException(400, 'Transaction already exists for this interest.');
    }
    i['status'] = 'completed';
    r['status'] = 'sold';
    db.transactions.add({
      'id': db.nextId(),
      'residue_id': r['id'],
      'interest_id': id,
      'seller_company_id': i['owner_company_id'],
      'buyer_company_id': i['interested_company_id'],
      'material_type': r['material_type'],
      'quantity': r['quantity'],
      'unit': r['unit'],
      'status': 'completed',
      'final_notes': notes,
      'completed_at': DateTime.now().toUtc().toIso8601String(),
    });
    return _interestJson(i);
  }

  // ---------------------------------------------------------------- transações e indicadores

  List<Map<String, dynamic>> _transactionList(bool Function(Map<String, dynamic>) test) =>
      db.transactions.where(test).map(_transactionJson).toList().reversed.toList();

  Map<String, dynamic> _dashboard(int me) {
    final mine = db.residues.where((r) => r['company_id'] == me).toList();
    int countStatus(String s) => mine.where((r) => r['status'] == s).length;
    final received = db.interests.where((i) => i['owner_company_id'] == me).toList();
    return {
      'total_residues': mine.length,
      'available_residues': countStatus('available'),
      'reserved_residues': countStatus('reserved'),
      'sold_residues': countStatus('sold'),
      'inactive_residues': countStatus('inactive'),
      'sent_interests': db.interests.where((i) => i['interested_company_id'] == me).length,
      'received_interests': received.length,
      'pending_received_interests': received.where((i) => i['status'] == 'pending').length,
      'accepted_received_interests': received.where((i) => i['status'] == 'accepted').length,
      'completed_sales': db.transactions.where((t) => t['seller_company_id'] == me).length,
      'completed_purchases': db.transactions.where((t) => t['buyer_company_id'] == me).length,
    };
  }

  /// Impacto da empresa: considera vendas e compras concluídas (o reaproveitamento
  /// beneficia ambas as pontas da troca).
  Map<String, dynamic> _impactSummary(int me) {
    final done = db.transactions
        .where((t) => t['seller_company_id'] == me || t['buyer_company_id'] == me)
        .toList();
    var qty = 0.0, co2 = 0.0;
    for (final t in done) {
      final q = (t['quantity'] as num).toDouble();
      qty += ImpactCalculator.toKg(q, t['unit'] as String);
      co2 += ImpactCalculator.co2SavedKg(t['material_type'] as String, q, t['unit'] as String);
    }
    return {
      'completed_transactions': done.length,
      'total_sold_quantity': double.parse(qty.toStringAsFixed(2)),
      'estimated_co2_saved_kg': double.parse(co2.toStringAsFixed(2)),
    };
  }

  Map<String, dynamic> _impactEstimate(Map<String, String> q) {
    final material = q['material_type'] ?? 'other';
    final qty = double.tryParse(q['quantity'] ?? '');
    final unit = q['unit'] ?? 'kg';
    if (qty == null || qty <= 0) throw const ApiException(422, 'Validation error.');
    return {
      'material_type': material,
      'quantity_kg': ImpactCalculator.toKg(qty, unit),
      'factor': ImpactCalculator.factorFor(material),
      'estimated_co2_saved_kg': ImpactCalculator.co2SavedKg(material, qty, unit),
    };
  }

  /// Estimativa logística simplificada: distância pela relação entre cidades,
  /// veículo pela carga e fatores médios de custo e emissão por km.
  Map<String, dynamic> _logistics(int me, int residueId) {
    final r = _residueOr404(residueId);
    final buyer = db.companyById(me)!;
    final double distance;
    if (buyer['city'] == r['city']) {
      distance = 8;
    } else if (buyer['state'] == r['state']) {
      distance = 15 + ('${buyer['city']}${r['city']}'.codeUnits.fold(0, (a, b) => a + b) % 70);
    } else {
      distance = 480 + ('${buyer['state']}${r['state']}'.codeUnits.fold(0, (a, b) => a + b) % 300);
    }
    final kg = ImpactCalculator.toKg((r['quantity'] as num).toDouble(), r['unit'] as String);
    final (vehicle, costPerKm, co2PerKm) = kg <= 1000
        ? ('Utilitário (VUC)', 6.5, 0.35)
        : kg <= 6000
            ? ('Caminhão toco', 12.0, 0.84)
            : ('Carreta', 18.0, 1.1);
    return {
      'residue_id': residueId,
      'distance_km': distance,
      'recommended_vehicle': vehicle,
      'estimated_cost_brl': double.parse((distance * costPerKm).toStringAsFixed(2)),
      'transport_co2_kg': double.parse((distance * co2PerKm).toStringAsFixed(2)),
    };
  }

  Map<String, dynamic> _pnrs(int me) {
    final sales = db.transactions.where((t) => t['seller_company_id'] == me).toList();
    var total = 0.0, co2 = 0.0;
    final items = <Map<String, dynamic>>[];
    for (final t in sales) {
      final q = (t['quantity'] as num).toDouble();
      final kg = ImpactCalculator.toKg(q, t['unit'] as String);
      total += kg;
      co2 += ImpactCalculator.co2SavedKg(t['material_type'] as String, q, t['unit'] as String);
      items.add({
        'transaction_id': t['id'],
        'material_type': t['material_type'],
        'quantity_kg': kg,
        'destination_company': db.companyById(t['buyer_company_id'] as int)!['company_name'],
        'completed_at': t['completed_at'],
      });
    }
    return {
      'company_name': db.companyById(me)!['company_name'],
      'generated_at': DateTime.now().toUtc().toIso8601String(),
      'period': '${DateTime.now().year}',
      'total_diverted_kg': double.parse(total.toStringAsFixed(2)),
      'estimated_co2_saved_kg': double.parse(co2.toStringAsFixed(2)),
      'items': items,
    };
  }

  // ---------------------------------------------------------------- serialização

  Map<String, dynamic> _companyJson(int id, {bool withEmail = false}) {
    final c = db.companyById(id)!;
    return {
      'id': c['id'],
      'company_name': c['company_name'],
      if (withEmail) 'email': c['email'],
      'city': c['city'],
      'state': c['state'],
      'industry': c['industry'],
      if (withEmail) 'created_at': c['created_at'],
    };
  }

  Map<String, dynamic> _residueJson(Map<String, dynamic> r) =>
      {...r, 'company': _companyJson(r['company_id'] as int)};

  Map<String, dynamic> _residueSummary(int id) {
    final r = db.residueById(id);
    if (r == null) return {};
    return {
      for (final k in ['id', 'title', 'material_type', 'quantity', 'unit', 'city', 'state', 'status']) k: r[k],
      'company_id': r['company_id'],
    };
  }

  Map<String, dynamic> _interestJson(Map<String, dynamic> i) => {
        ...i,
        'residue': _residueSummary(i['residue_id'] as int),
        'interested_company': _companyJson(i['interested_company_id'] as int, withEmail: true),
        'owner_company': _companyJson(i['owner_company_id'] as int, withEmail: true),
      };

  Map<String, dynamic> _transactionJson(Map<String, dynamic> t) => {
        ...t,
        'residue': _residueSummary(t['residue_id'] as int),
        'seller_company': _companyJson(t['seller_company_id'] as int, withEmail: true),
        'buyer_company': _companyJson(t['buyer_company_id'] as int, withEmail: true),
      };
}
