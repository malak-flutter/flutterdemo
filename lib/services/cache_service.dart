import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class CacheService {
  static const _key = 'users_cache';

  Future<void> save(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_key, text);
  }

  Future<List<UserModel>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return null;
    final list = jsonDecode(text) as List;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}