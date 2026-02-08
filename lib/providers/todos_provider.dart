import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/todo_item.dart';
import '../services/todo_remote.dart';
import 'package:uuid/uuid.dart';

class TodosProvider with ChangeNotifier {
  final TodoRemoteService _remote;
  final FirebaseAuth _auth;

  List<TodoItem> _items = [];
  bool _loading = false;
  StreamSubscription<List<TodoItem>>? _sub;
  StreamSubscription<User?>? _authSub;

  List<TodoItem> get items => _items;
  bool get isLoading => _loading;

  TodosProvider({TodoRemoteService? remote, FirebaseAuth? auth})
    : _remote = remote ?? TodoRemoteService(),
      _auth = auth ?? FirebaseAuth.instance {
    _authSub = _auth.authStateChanges().listen(_onUser);
    _onUser(_auth.currentUser);
  }

  Future<void> _onUser(User? user) async {
    await _sub?.cancel();
    _sub = null;

    if (user == null) {
      _items = [];
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    try {
      _items = await _remote.fetchAll(user.uid);
    } catch (_) {}
    _loading = false;
    notifyListeners();

    // Add retry logic for connection issues
    _sub = _remote
        .watchAll(user.uid)
        .listen(
          (items) {
            _items = items;
            notifyListeners();
          },
          onError: (error) {
            debugPrint('Todos stream error: $error');
            // Try to reconnect after a delay
            Future.delayed(const Duration(seconds: 5), () {
              if (_auth.currentUser != null) {
                _onUser(_auth.currentUser);
              }
            });
          },
        );
  }

  Future<void> add(String title) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final _uuid = const Uuid();
    final item = TodoItem(
      id: _uuid.v4(), //generates unique id
      title: title,
      updatedAt: DateTime.now(),
    );
    await _remote.upsert(user.uid, item); //saves to Firebase
  }

  Future<void> toggle(TodoItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _remote.upsert(
      user.uid,
      item.copyWith(completed: !item.completed, updatedAt: DateTime.now()),
    );
  }

  Future<void> rename(TodoItem item, String title) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _remote.upsert(
      user.uid,
      item.copyWith(title: title, updatedAt: DateTime.now()),
    );
  }

  Future<void> remove(TodoItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _remote.delete(user.uid, item.id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
