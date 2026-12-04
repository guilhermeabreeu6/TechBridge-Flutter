import '../../core/labels.dart';
import '../../core/view_model.dart';
import '../../data/models/interest.dart';
import '../../data/repositories/interest_repository.dart';

class InterestsViewModel extends BaseViewModel {
  InterestsViewModel(this._repo);

  final InterestRepository _repo;

  List<Interest> received = [];
  List<Interest> sent = [];

  /// Id do interesse com ação em andamento (para mostrar spinner no card).
  int? busyId;

  Future<void> load() async {
    await guard(() async {
      final r = await Future.wait([_repo.received(), _repo.sent()]);
      received = r[0];
      sent = r[1];
    });
  }

  Future<String?> _act(int id, Future<void> Function() action) async {
    busyId = id;
    notify();
    try {
      await action();
      await load();
      // A ação deu certo, mas a lista não recarregou: avisa em vez de mostrar sucesso.
      if (error != null) return 'Ação concluída, mas não foi possível atualizar a lista: $error';
      return null;
    } catch (e) {
      return Labels.error(e);
    } finally {
      busyId = null;
      notify();
    }
  }

  Future<String?> accept(Interest i) => _act(i.id, () => _repo.setStatus(i.id, InterestStatus.accepted));
  Future<String?> reject(Interest i) => _act(i.id, () => _repo.setStatus(i.id, InterestStatus.rejected));
  Future<String?> cancel(Interest i) => _act(i.id, () => _repo.setStatus(i.id, InterestStatus.cancelled));
  Future<String?> complete(Interest i, String? notes) => _act(i.id, () => _repo.complete(i.id, notes));
}
