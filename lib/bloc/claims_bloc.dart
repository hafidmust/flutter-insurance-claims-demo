import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/claim.dart';
import '../services/claim_service.dart';
import 'claims_event.dart';
import 'claims_state.dart';

class ClaimsBloc extends Bloc<ClaimsEvent, ClaimsState> {
  ClaimsBloc({
    required ClaimService claimService,
  })  : _claimService = claimService,
        super(const ClaimsState.initial()) {
    on<ClaimsLoadRequested>(_onClaimsLoadRequested);
    on<ClaimsRefreshRequested>(_onClaimsRefreshRequested);
    on<ClaimsSearchChanged>(_onClaimsSearchChanged);
  }

  final ClaimService _claimService;

  Future<void> _onClaimsLoadRequested(
    ClaimsLoadRequested event,
    Emitter<ClaimsState> emit,
  ) async {
    emit(state.copyWith(status: ClaimsStatus.loading));
    
    try {
      final claims = await _claimService.fetchClaims();
      emit(
        state.copyWith(
          status: ClaimsStatus.success,
          claims: claims,
          filteredClaims: claims,
          errorMessage: '',
        ),
      );
    } on ClaimServiceException catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: 'An unexpected error occurred',
        ),
      );
    }

    try {
      final users = await _claimService.fetchUsers();
      emit(
        state.copyWith(
          status: ClaimsStatus.success,
          users: users,
          errorMessage: '',
        ),
      );
    } on ClaimServiceException catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: 'An unexpected error occurred',
        ),
      );
    }
    //gabungin ke model 
  }

  Future<void> _onClaimsRefreshRequested(
    ClaimsRefreshRequested event,
    Emitter<ClaimsState> emit,
  ) async {
    try {
      final claims = await _claimService.fetchClaims();
      emit(
        state.copyWith(
          status: ClaimsStatus.success,
          claims: claims,
          filteredClaims: _filterClaims(claims, state.searchQuery),
          errorMessage: '',
        ),
      );
    } on ClaimServiceException catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          errorMessage: 'An unexpected error occurred',
        ),
      );
    }
  }

  void _onClaimsSearchChanged(
    ClaimsSearchChanged event,
    Emitter<ClaimsState> emit,
  ) {
    final filteredClaims = _filterClaims(state.claims, event.query);
    emit(
      state.copyWith(
        searchQuery: event.query,
        filteredClaims: filteredClaims,
      ),
    );
  }

  List<Claim> _filterClaims(List<Claim> claims, String query) {
    if (query.isEmpty) return claims;
    
    final lowerQuery = query.toLowerCase();
    return claims
        .where((claim) =>
            claim.title.toLowerCase().contains(lowerQuery) ||
            claim.description.toLowerCase().contains(lowerQuery) ||
            claim.id.toString().contains(lowerQuery) ||
            claim.claimantId.toString().contains(lowerQuery))
        .toList();
  }
}