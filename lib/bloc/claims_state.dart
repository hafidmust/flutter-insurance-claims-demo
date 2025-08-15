import 'package:equatable/equatable.dart';
import '../models/claim.dart';

enum ClaimsStatus { initial, loading, success, failure }

final class ClaimsState extends Equatable {
  const ClaimsState({
    this.status = ClaimsStatus.initial,
    this.claims = const <Claim>[],
    this.filteredClaims = const <Claim>[],
    this.searchQuery = '',
    this.errorMessage = '',
  });

  const ClaimsState.initial() : this();

  final ClaimsStatus status;
  final List<Claim> claims;
  final List<Claim> filteredClaims;
  final String searchQuery;
  final String errorMessage;

  ClaimsState copyWith({
    ClaimsStatus? status,
    List<Claim>? claims,
    List<Claim>? filteredClaims,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ClaimsState(
      status: status ?? this.status,
      claims: claims ?? this.claims,
      filteredClaims: filteredClaims ?? this.filteredClaims,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object> get props => [
        status,
        claims,
        filteredClaims,
        searchQuery,
        errorMessage,
      ];
}