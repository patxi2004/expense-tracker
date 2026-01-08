import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FirebaseService {
  FirebaseService._private();
  static final FirebaseService instance = FirebaseService._private();

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = const FlutterSecureStorage();
  
  static const String _rememberMeKey = 'remember_me';
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign in with email
  Future<UserCredential> signInWithEmail(String email, String password, {bool rememberMe = false}) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    
    if (rememberMe) {
      await _storage.write(key: _rememberMeKey, value: 'true');
      await _storage.write(key: _emailKey, value: email);
      await _storage.write(key: _passwordKey, value: password);
    }
    
    return credential;
  }

  // Sign up with email
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return credential;
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await _storage.delete(key: _rememberMeKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _passwordKey);
  }

  // Check if user was previously logged in
  Future<bool> checkRememberMe() async {
    return await _storage.read(key: _rememberMeKey) == 'true';
  }

  // Auto login if credentials exist
  Future<UserCredential?> tryAutoLogin() async {
    final rememberMe = await checkRememberMe();
    if (!rememberMe) return null;

    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    
    if (email != null && password != null) {
      return await signInWithEmail(email, password);
    }
    return null;
  }

  // Get user's expenses collection
  CollectionReference<Map<String, dynamic>> expensesCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('expenses');
  }
}
