import '../entities/card_entity.dart';

abstract class CardRepository {
  // Change Future -> Stream
  Stream<List<CardEntity>> getCards();
}
