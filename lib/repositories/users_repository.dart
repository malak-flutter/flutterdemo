import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class UsersResult {
  final List<UserModel> users;
  final bool fromCache;
  const UsersResult(this.users, this.fromCache);
}

class UsersRepository {
  final _api = ApiService();
  final _cache = CacheService();

  Future<UsersResult> getUsers() async {
    try {
      final users = await _api.fetchUsers();
      await _cache.save(users);
      return UsersResult(users, false);
    } catch (_) {
      final cached = await _cache.load();
      if (cached != null) return UsersResult(cached, true);
      rethrow;
    }
  }
}