import 'claim.dart';
import 'user.dart';

class ClaimWithUser {
  final Claim claim;
  final User? user;

  const ClaimWithUser({
    required this.claim,
    this.user,
  });

  String get claimantName => user?.name ?? 'Unknown User';
  
  int get id => claim.id;
  int get claimantId => claim.claimantId;
  String get title => claim.title;
  String get description => claim.description;
}