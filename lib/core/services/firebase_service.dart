import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser?.uid ?? 'user_local';

  // MÉTODO QUE VOCÊ ESTÁ CHAMANDO NO WAR_TRACKING
  Future<void> updatePlayerStats(int xp, int territories) async {
    await _firestore.collection('users').doc(uid).set({
      'xp': FieldValue.increment(xp),
      'territories': FieldValue.increment(territories),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot> get playerStream => 
      _firestore.collection('users').doc(uid).snapshots();
}