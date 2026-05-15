import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user!.updateDisplayName(displayName);

      final user = UserModel(
        uid: cred.user!.uid,
        email: email,
        displayName: displayName,
        photoUrl: 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(displayName)}&background=1DB954&color=fff&size=200',
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(user.uid).set(user.toMap());
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapError(e.code);
    }
  }

  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await getUserById(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _mapError(e.code);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mapError(e.code);
    }
  }

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
    if (data.containsKey('displayName')) {
      await _auth.currentUser?.updateDisplayName(data['displayName']);
    }
  }

  String _mapError(String code) {
    switch (code) {
      case 'email-already-in-use':  return 'Email này đã được đăng ký.';
      case 'weak-password':          return 'Mật khẩu phải có ít nhất 6 ký tự.';
      case 'user-not-found':         return 'Không tìm thấy tài khoản này.';
      case 'wrong-password':         return 'Mật khẩu không chính xác.';
      case 'invalid-email':          return 'Email không hợp lệ.';
      case 'too-many-requests':      return 'Quá nhiều lần thử. Vui lòng thử lại sau.';
      default:                       return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
    }
  }
}