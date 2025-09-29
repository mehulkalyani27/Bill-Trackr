import 'package:equatable/equatable.dart';
import '../../../domain/entities/card_entity.dart';

abstract class CardState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CardInitial extends CardState {}

class CardLoading extends CardState {}

class CardLoaded extends CardState {
  final List<CardEntity> cards;
  CardLoaded(this.cards);

  @override
  List<Object?> get props => [cards];
}

class CardError extends CardState {
  final String message;
  CardError(this.message);

  @override
  List<Object?> get props => [message];
}
