import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meeting.dart';
import '../services/meeting_remote.dart';
import 'package:uuid/uuid.dart';
import '../services/notification_service.dart';

class MeetingsProvider with ChangeNotifier {
  final MeetingRemoteService _remote;
  final FirebaseAuth _auth;

  List<Meeting> _meetings = [];
  bool _loading = false;
  StreamSubscription<List<Meeting>>? _sub;
  StreamSubscription<User?>? _authSub;

  List<Meeting> get meetings => _meetings;
  bool get isLoading => _loading;

  MeetingsProvider({MeetingRemoteService? remote, FirebaseAuth? auth})
    : _remote = remote ?? MeetingRemoteService(),
      _auth = auth ?? FirebaseAuth.instance {
    _authSub = _auth.authStateChanges().listen(_onUser);
    _onUser(_auth.currentUser);
  }

  Future<void> _onUser(User? user) async {
    await _sub?.cancel();
    _sub = null;

    if (user == null) {
      //no user logged in
      _meetings = [];
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true; //user logs in
    notifyListeners();
    try {
      _meetings = await _remote.fetchAll(user.uid);
    } catch (_) {}
    _loading = false;
    notifyListeners();

    _sub = _remote.watchAll(user.uid).listen((items) {
      _meetings = items;
      notifyListeners();
    });
  }

  int _notifIdFor(Meeting m) => m.id.hashCode & 0x7fffffff;

  Future<void> add({
    required String title,
    String? description,
    required DateTime startAt,
    required DateTime endAt,
    String? location,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final _uuid = const Uuid();
    final created = Meeting(
      id: _uuid.v4(), // generates unique id
      title: title,
      description: description,
      startAt: startAt,
      endAt: endAt,
      location: location,
      updatedAt: DateTime.now(),
    );
    await _remote.upsert(user.uid, created); //saves to Firebase
    await NotificationService().scheduleNotification(
      id: _notifIdFor(created),
      title: 'Meeting: $title',
      body:
          description ??
          (location == null ? 'Upcoming meeting' : 'At $location'),
      scheduleAt: startAt,
    );
  }

  Future<void> update(Meeting m) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final updated = m.copyWith(updatedAt: DateTime.now());
    await _remote.upsert(user.uid, updated);
    await NotificationService().cancel(_notifIdFor(updated));
    await NotificationService().scheduleNotification(
      id: _notifIdFor(updated),
      title: 'Meeting: ${updated.title}',
      body:
          updated.description ??
          (updated.location == null
              ? 'Upcoming meeting'
              : 'At ${updated.location}'),
      scheduleAt: updated.startAt,
    );
  }

  Future<void> remove(Meeting m) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _remote.delete(user.uid, m.id);
    await NotificationService().cancel(_notifIdFor(m));
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
