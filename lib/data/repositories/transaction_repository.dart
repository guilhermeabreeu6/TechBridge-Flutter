import '../models/transaction.dart';
import '../services/api_client.dart';

class TransactionRepository {
  TransactionRepository(this._api);

  final ApiClient _api;

  List<Transaction> _list(dynamic json) =>
      (json as List).map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<Transaction>> sales() async => _list(await _api.get('/transactions/sales'));
  Future<List<Transaction>> purchases() async => _list(await _api.get('/transactions/purchases'));
}
