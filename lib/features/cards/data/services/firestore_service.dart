import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/card_entity.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<CardEntity>> getUserCards(String uid) {
    return _db
        .collection("users")
        .doc(uid)
        .collection("cards")
        .snapshots()
        .handleError((error) {
    })
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CardEntity(
          bankName: data["bankName"] ?? "",
          last4Digits: data["last4Digits"] ?? "",
          billingCycleStart: (data["billingCycleStart"] as Timestamp).toDate(),
          billingCycleEnd: (data["billingCycleEnd"] as Timestamp).toDate(),
          paymentDueDate: (data["paymentDate"] as Timestamp).toDate(),
          user: data["user"] ?? "",
        );
      }).toList();
    });
  }
}
