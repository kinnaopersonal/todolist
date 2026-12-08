import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Keeps all users in memory and persists them to local storage (SharedPreferences).
class Repo extends ChangeNotifier {
  Repo._(this._prefs, this._users, this._currentUsername);

  static const _usersKey = 'users';
  static const _currentKey = 'current_user';

  final SharedPreferences _prefs;
  final List<AppUser> _users;
  String? _currentUsername;

  static AppUser _seedUser() => AppUser(
        username: 'jonny',
        password: '12345678',
        fullName: 'John West',
        todos: [
          TodoItem(
            id: 1,
            name:
                'Install the latest Java Development Kit (JDK) and a beginner-friendly code editor like IntelliJ IDEA Community Edition or VS Code, then write a simple "Hello, World!" program to test it',
            status: TodoStatus.done,
          ),
          TodoItem(
            id: 2,
            name:
                'Practice declaring variables, using basic data types, and controlling program flow with `if/else` statements and `for`/`while` loops',
            status: TodoStatus.inProgress,
          ),
          TodoItem(
            id: 3,
            name:
                'Study how Java organizes code using classes and objects, focusing on the four main pillars: encapsulation, inheritance, polymorphism, and abstraction',
            status: TodoStatus.newItem,
          ),
        ],
      );

  static Future<Repo> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    List<AppUser> users;
    if (raw == null) {
      users = [_seedUser()]; // first launch after install
      await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    } else {
      users = (jsonDecode(raw) as List)
          .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final cur = prefs.getString(_currentKey);
    return Repo._(prefs, users, users.any((u) => u.username == cur) ? cur : null);
  }

  AppUser? get currentUser {
    for (final u in _users) {
      if (u.username == _currentUsername) return u;
    }
    return null;
  }

  Future<void> _save() async {
    await _prefs.setString(_usersKey, jsonEncode(_users.map((u) => u.toJson()).toList()));
    if (_currentUsername == null) {
      await _prefs.remove(_currentKey);
    } else {
      await _prefs.setString(_currentKey, _currentUsername!);
    }
    notifyListeners();
  }

  /// Returns an error message, or null on success. Usernames are case-sensitive.
  Future<String?> register(String fullName, String username, String password) async {
    if (_users.any((u) => u.username == username)) return 'Username already exists';
    _users.add(AppUser(username: username, password: password, fullName: fullName));
    await _prefs.setString(_usersKey, jsonEncode(_users.map((u) => u.toJson()).toList()));
    return null; // registration does not log in automatically
  }

  Future<bool> login(String username, String password) async {
    final ok = _users.any((u) => u.username == username && u.password == password);
    if (!ok) return false;
    _currentUsername = username;
    await _save();
    return true;
  }

  Future<void> logout() async {
    _currentUsername = null;
    await _save();
  }

  Future<void> deleteCurrentUser() async {
    _users.removeWhere((u) => u.username == _currentUsername);
    _currentUsername = null;
    await _save();
  }

  Future<void> updateProfile({required String fullName, String? newPassword}) async {
    final u = currentUser!;
    u.fullName = fullName;
    if (newPassword != null && newPassword.isNotEmpty) u.password = newPassword;
    await _save();
  }

  Future<void> addTodo(String name, TodoStatus status) async {
    final u = currentUser!;
    final id = u.todos.isEmpty ? 1 : u.todos.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
    u.todos.add(TodoItem(id: id, name: name, status: status));
    await _save();
  }

  Future<void> updateTodo(int id, {String? name, TodoStatus? status}) async {
    final t = currentUser!.todos.firstWhere((e) => e.id == id);
    if (name != null) t.name = name;
    if (status != null) t.status = status;
    await _save();
  }

  Future<void> deleteTodo(int id) async {
    currentUser!.todos.removeWhere((e) => e.id == id);
    await _save();
  }
}
