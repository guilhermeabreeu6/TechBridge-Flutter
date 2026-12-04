import 'package:flutter_test/flutter_test.dart';
import 'package:techbridge/data/services/api_exception.dart';
import 'package:techbridge/data/services/mock/mock_api_client.dart';

Matcher apiError(int status) =>
    throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', status));

void main() {
  late MockApiClient api;

  Future<void> loginAs(String email) async {
    final res = await api.post('/companies/login', body: {'email': email, 'password': '123456'});
    api.token = res['access_token'] as String;
  }

  setUp(() => api = MockApiClient(latency: Duration.zero));

  group('auth', () {
    test('login inválido retorna 401', () {
      expect(api.post('/companies/login', body: {'email': 'demo@techbridge.com', 'password': 'x'}),
          apiError(401));
    });

    test('rota protegida sem token retorna 401', () {
      expect(api.get('/residues'), apiError(401));
    });

    test('cadastro com e-mail duplicado retorna 400', () {
      expect(
        api.post('/companies/register', body: {
          'company_name': 'Outra', 'email': 'demo@techbridge.com', 'password': '123456',
          'city': 'BH', 'state': 'MG', 'industry': 'X',
        }),
        apiError(400),
      );
    });

    test('cadastro + login + /me', () async {
      await api.post('/companies/register', body: {
        'company_name': 'Nova Ltda', 'email': 'nova@x.com', 'password': '123456',
        'city': 'Uberlândia', 'state': 'mg', 'industry': 'Química',
      });
      await loginAs('nova@x.com');
      final me = await api.get('/companies/me');
      expect(me['company_name'], 'Nova Ltda');
      expect(me['state'], 'MG');
    });
  });

  group('resíduos', () {
    setUp(() => loginAs('demo@techbridge.com'));

    test('marketplace lista apenas disponíveis de outras empresas', () async {
      final list = await api.get('/residues') as List;
      expect(list, isNotEmpty);
      expect(list.every((r) => r['company_id'] != 1 && r['status'] == 'available'), isTrue);
    });

    test('marketplace filtra por material e busca', () async {
      final glass = await api.get('/residues', query: {'material_type': 'glass'}) as List;
      expect(glass.map((r) => r['material_type']).toSet(), {'glass'});
      final search = await api.get('/residues', query: {'search': 'algodão'}) as List;
      expect(search.single['title'], contains('algodão'));
    });

    test('CRUD do próprio resíduo', () async {
      final created = await api.post('/residues', body: {
        'title': 'Sucata de cobre', 'material_type': 'copper', 'quantity': 50,
        'unit': 'kg', 'city': 'BH', 'state': 'mg',
      });
      expect(created['status'], 'available');
      final id = created['id'];
      final updated = await api.put('/residues/$id', body: {'quantity': 80});
      expect(updated['quantity'], 80.0);
      await api.patch('/residues/$id/status', body: {'status': 'inactive'});
      final mine = await api.get('/residues/my-residues') as List;
      expect(mine.firstWhere((r) => r['id'] == id)['status'], 'inactive');
      await api.delete('/residues/$id');
      expect(api.get('/residues/$id'), apiError(404));
    });

    test('quantidade inválida retorna 422', () {
      expect(
        api.post('/residues', body: {
          'title': 'X1', 'material_type': 'steel', 'quantity': 0,
          'unit': 'kg', 'city': 'BH', 'state': 'MG',
        }),
        apiError(422),
      );
    });

    test('não pode editar resíduo de outra empresa', () {
      expect(api.put('/residues/5', body: {'title': 'Hack'}), apiError(403));
    });
  });

  group('negociação completa', () {
    test('interesse → aceitar → concluir gera transação e marca vendido', () async {
      // Construtora Beta demonstra interesse no resíduo 9 (Plásticos Delta).
      await loginAs('compras@beta.com');
      final interest = await api.post('/interests/residues/9', body: {'message': 'Queremos'});
      expect(interest['status'], 'pending');
      expect(api.post('/interests/residues/9', body: {}), apiError(400)); // duplicado

      // Comprador não pode aceitar o próprio interesse.
      expect(api.patch('/interests/${interest['id']}/status', body: {'status': 'accepted'}),
          apiError(403));

      await loginAs('vendas@delta.com');
      final accepted =
          await api.patch('/interests/${interest['id']}/status', body: {'status': 'accepted'});
      expect(accepted['status'], 'accepted');
      expect((await api.get('/residues/9'))['status'], 'reserved');

      final done = await api.patch('/interests/${interest['id']}/complete', body: {'final_notes': 'ok'});
      expect(done['status'], 'completed');
      expect((await api.get('/residues/9'))['status'], 'sold');
      final sales = await api.get('/transactions/sales') as List;
      expect(sales.first['residue_id'], 9);
      expect(sales.first['final_notes'], 'ok');
    });

    test('não pode demonstrar interesse no próprio resíduo', () async {
      await loginAs('demo@techbridge.com');
      expect(api.post('/interests/residues/1', body: {}), apiError(400));
    });

    test('interesse já aceito não pode ser recusado (resíduo não fica preso)', () async {
      await loginAs('demo@techbridge.com');
      expect(api.patch('/interests/3/status', body: {'status': 'rejected'}), apiError(400));
      expect(api.patch('/interests/1/status', body: {'status': 'pending'}), apiError(400));
    });

    test('dono não edita resíduo reservado nem força status vendido', () async {
      await loginAs('demo@techbridge.com');
      expect(api.put('/residues/2', body: {'title': 'Novo'}), apiError(400));
      expect(api.patch('/residues/1/status', body: {'status': 'sold'}), apiError(400));
    });

    test('interesse aceito não pode ser cancelado', () async {
      await loginAs('compras@beta.com');
      expect(api.patch('/interests/3/status', body: {'status': 'cancelled'}), apiError(400));
    });
  });

  group('indicadores', () {
    setUp(() => loginAs('demo@techbridge.com'));

    test('dashboard reflete o seed', () async {
      final s = await api.get('/dashboard/summary');
      expect(s['total_residues'], 4);
      expect(s['pending_received_interests'], 2);
      expect(s['completed_sales'], 1);
      expect(s['completed_purchases'], 1);
    });

    test('impacto soma vendas e compras', () async {
      final s = await api.get('/impact/summary');
      // 800 kg madeira (0.9) + 400 kg plástico (2.5) = 720 + 1000
      expect(s['estimated_co2_saved_kg'], 1720.0);
      expect(s['completed_transactions'], 2);
    });

    test('relatório PNRS lista as vendas', () async {
      final r = await api.get('/reports/pnrs');
      expect((r['items'] as List).single['destination_company'], 'Construtora Beta');
    });

    test('estimativa logística retorna veículo e custo', () async {
      final l = await api.get('/logistics/estimate/7'); // vidro em SP, 3 t
      expect(l['recommended_vehicle'], 'Caminhão toco');
      expect(l['distance_km'], greaterThan(400));
    });
  });
}
