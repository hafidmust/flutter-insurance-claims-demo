import 'package:equatable/equatable.dart';
import 'package:insurance_claims/models/user.dart';
import '../models/claim.dart';
import '../models/claim_with_user.dart';

enum ClaimsStatus { initial, loading, success, failure }

final class ClaimsState extends Equatable {
  const ClaimsState({
    this.status = ClaimsStatus.initial,
    this.claims = const <Claim>[],
    this.users = const <User>[],
    this.filteredClaims = const <Claim>[],
    this.searchQuery = '',
    this.errorMessage = '',
  });

  const ClaimsState.initial() : this();

  final ClaimsStatus status;
  final List<Claim> claims;
  final List<User> users;
  final List<Claim> filteredClaims;
  final String searchQuery;
  final String errorMessage;

  ClaimsState copyWith({
    ClaimsStatus? status,
    List<Claim>? claims,
    List<User>? users,
    List<Claim>? filteredClaims,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ClaimsState(
      status: status ?? this.status,
      claims: claims ?? this.claims,
      users: users ?? this.users,
      filteredClaims: filteredClaims ?? this.filteredClaims,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  String getClaimantName(int claimantId) {
    final user = users.firstWhere(
      (user) => user.id == claimantId,
      orElse: () => const User(id: -1, name: 'Unknown User'),
    );
    return user.name;
  }

  List<ClaimWithUser> get claimsWithUsers {
    return filteredClaims.map((claim) {
      User? user;
      try {
        user = users.firstWhere((u) => u.id == claim.claimantId);
      } catch (e) {
        user = null;
      }
      return ClaimWithUser(claim: claim, user: user);
    }).toList();
  }

  @override
  List<Object> get props => [
        status,
        claims,
        users,
        filteredClaims,
        searchQuery,
        errorMessage,
      ];
}