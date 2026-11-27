
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum AuthStatus { unknown, loggedIn, loggedOut }

class AuthController extends ChangeNotifier {
  final FirebaseAuth _auth;
  StreamSubscription<User?>? _subscription;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;

  AuthController({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance {
    _subscription = _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  AuthStatus get status => _status;
  User? get user => _user;
  String? get email => _user?.email;
  bool get isLoading => _status == AuthStatus.unknown;
  bool get isLoggedIn => _status == AuthStatus.loggedIn;
  bool get isLoggedOut => _status == AuthStatus.loggedOut;

  void _onAuthStateChanged(User? user) {
    _user = user;
    _status = user == null ? AuthStatus.loggedOut : AuthStatus.loggedIn;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}
