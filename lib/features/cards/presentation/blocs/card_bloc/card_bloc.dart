import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/card_entity.dart';
import '../../../domain/repositories/card_repository.dart';
import 'card_event.dart';
import 'card_state.dart';

class CardBloc extends Bloc<CardEvent, CardState> {
  final CardRepository repository; // ✅ make it final and non-nullable

  CardBloc({required this.repository}) : super(CardInitial()) {
    on<LoadCards>((event, emit) async {
      // ✅ Listen to stream and emit states
      await emit.forEach<List<CardEntity>>(
        repository.getCards(),
        onData: (cards) => CardLoaded(cards),
        onError: (err, stack) => CardError(err.toString()),
      );
    });
  }
}
