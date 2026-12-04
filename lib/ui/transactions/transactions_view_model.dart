import '../../core/view_model.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionsViewModel extends BaseViewModel {
  TransactionsViewModel(this._repo);

  final TransactionRepository _repo;

  List<Transaction> sales = [];
  List<Transaction> purchases = [];

  Future<void> load() async {
    await guard(() async {
      final r = await Future.wait([_repo.sales(), _repo.purchases()]);
      sales = r[0];
      purchases = r[1];
    });
  }
}
