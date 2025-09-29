import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CardRepositoryImpl implements CardRepository {
  final FirestoreService firestoreService;
  final FirebaseAuth auth;

  CardRepositoryImpl(this.firestoreService, this.auth);

  @override
  Stream<List<CardEntity>> getCards() {
    final uid = auth.currentUser!.uid;
    return firestoreService.getUserCards(uid);
  }
}
