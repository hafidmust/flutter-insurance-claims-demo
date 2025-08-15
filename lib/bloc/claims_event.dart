import 'package:equatable/equatable.dart';

abstract class ClaimsEvent extends Equatable {
  const ClaimsEvent();

  @override
  List<Object> get props => [];
}

class ClaimsLoadRequested extends ClaimsEvent {
  const ClaimsLoadRequested();
}

class ClaimsRefreshRequested extends ClaimsEvent {
  const ClaimsRefreshRequested();
}

class ClaimsSearchChanged extends ClaimsEvent {
  const ClaimsSearchChanged(this.query);

  final String query;

  @override
  List<Object> get props => [query];
}