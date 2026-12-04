import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:techbridge/data/models/interest.dart';
import 'package:techbridge/data/models/residue.dart';
import 'package:techbridge/data/repositories/auth_repository.dart';
import 'package:techbridge/data/repositories/interest_repository.dart';
import 'package:techbridge/data/repositories/residue_repository.dart';
import 'package:techbridge/data/services/mock/mock_api_client.dart';
import 'package:techbridge/data/services/session_store.dart';
import 'package:techbridge/ui/auth/login_view_model.dart';
import 'package:techbridge/ui/interests/interests_view_model.dart';
import 'package:techbridge/ui/marketplace/marketplace_view_model.dart';
import 'package:techbridge/ui/profile/profile_view_model.dart';
import 'package:techbridge/ui/residue_detail/residue_detail_view_model.dart';
import 'package:techbridge/ui/residue_form/residue_form_view_model.dart';

void main() {
  late MockApiClient api;
  late SessionStore session;
  late AuthRepository auth;

  setUp(() {
    api = MockApiClient(latency: Duration.zero);
    session = SessionStore();
    auth = AuthRepository(api, session);
  });

  test('LoginViewModel: erro traduzido e sessão iniciada no sucesso', () async {
    final vm = LoginViewModel(auth);
    expect(await vm.login('demo@techbridge.com', 'errada'), isFalse);
    expect(vm.error, 'E-mail ou senha inválidos.');
    expect(await vm.login(LoginViewModel.demoEmail, LoginViewModel.demoPassword), isTrue);
    expect(session.company?.companyName, 'TechBridge Demo Indústria');
  });

  test('MarketplaceViewModel: filtro por material', () async {
    await auth.login('demo@techbridge.com', '123456');
    final vm = MarketplaceViewModel(ResidueRepository(api));
    await vm.load();
    final total = vm.residues.length;
    vm.setMaterial('plastic');
    await Future<void>.delayed(Duration.zero);
    await vm.load();
    expect(vm.residues.length, lessThan(total));
    expect(vm.residues.every((r) => r.materialType == 'plastic'), isTrue);
  });

  test('InterestsViewModel: aceitar interesse pendente', () async {
    await auth.login('demo@techbridge.com', '123456');
    final vm = InterestsViewModel(InterestRepository(api));
    await vm.load();
    final pending = vm.received.firstWhere((i) => i.status == InterestStatus.pending);
    expect(await vm.accept(pending), isNull);
    expect(vm.received.firstWhere((i) => i.id == pending.id).status, InterestStatus.accepted);
    // O outro interesse pendente no mesmo resíduo não pode mais ser aceito.
    final other = vm.received.firstWhere(
        (i) => i.status == InterestStatus.pending && i.residueId == pending.residueId);
    expect(await vm.accept(other), 'O resíduo não está mais disponível.');
  });

  test('ResidueFormViewModel: prévia de CO₂', () {
    final vm = ResidueFormViewModel(ResidueRepository(api));
    vm.setMaterial('aluminum');
    vm.setQuantity('10');
    expect(vm.co2Preview, 90.0);
    vm.setUnit('t');
    expect(vm.co2Preview, 90000.0);
  });

  test('ResidueDetailViewModel: aviso de interesse enviado persiste ao reabrir', () async {
    final me = await auth.login('demo@techbridge.com', '123456');
    final residues = ResidueRepository(api);
    final interests = InterestRepository(api);
    final target = (await residues.marketplace(const ResidueFilter())).first;
    final vm = ResidueDetailViewModel(residues, interests, target.id, me.id);
    await vm.load();
    expect(vm.canShowInterest, isTrue);
    expect(await vm.sendInterest('teste'), isTrue);
    vm.dispose();

    final reopened = ResidueDetailViewModel(residues, interests, target.id, me.id);
    await reopened.load();
    expect(reopened.interestSent, isTrue);
    expect(reopened.canShowInterest, isFalse);
  });

  test('MarketplaceViewModel: resposta de busca antiga é descartada', () async {
    await auth.login('demo@techbridge.com', '123456');
    final stale = await ResidueRepository(api).marketplace();
    expect(stale, isNotEmpty);
    final repo = _ControlledResidueRepository(api);
    final vm = MarketplaceViewModel(repo);
    vm.setSearch('antiga');
    vm.setSearch('nova');
    // A busca nova responde primeiro; a antiga chega depois e deve ser ignorada.
    repo.pending['nova']!.complete([]);
    await Future<void>.delayed(Duration.zero);
    repo.pending['antiga']!.complete(stale);
    await Future<void>.delayed(Duration.zero);
    expect(vm.residues, isEmpty);
    expect(vm.search, 'nova');
  });

  test('ProfileViewModel: expõe a empresa e sai da sessão', () async {
    await auth.login('demo@techbridge.com', '123456');
    final vm = ProfileViewModel(session, auth);
    expect(vm.company?.email, 'demo@techbridge.com');
    vm.logout();
    expect(vm.company, isNull);
    expect(session.isAuthenticated, isFalse);
    vm.dispose();
  });
}

class _ControlledResidueRepository extends ResidueRepository {
  _ControlledResidueRepository(super.api);

  final pending = <String, Completer<List<Residue>>>{};

  @override
  Future<List<Residue>> marketplace([ResidueFilter filter = const ResidueFilter()]) {
    final c = Completer<List<Residue>>();
    pending[filter.search ?? ''] = c;
    return c.future;
  }
}
