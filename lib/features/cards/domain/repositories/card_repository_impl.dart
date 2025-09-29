import '../../../../core/services/auth_service.dart';
import '../../data/services/firestore_service.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';

class CardRepositoryImpl implements CardRepository {
  final AuthService auth;              // make final
  final FirestoreService firestoreService; // make final

  // Constructor initializes both fields
  CardRepositoryImpl({
    required this.auth,
    required this.firestoreService,
  });

  @override
  Stream<List<CardEntity>> getCards() {
    final uid = auth.currentUser!.uid; // now safe
    return firestoreService.getUserCards(uid);
  }
}
