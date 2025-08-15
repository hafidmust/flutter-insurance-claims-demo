import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claims/bloc/claims_bloc.dart';
import 'package:insurance_claims/bloc/claims_event.dart';
import 'package:insurance_claims/bloc/claims_state.dart';
import 'package:insurance_claims/models/claim.dart';
import 'package:insurance_claims/services/claim_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';

class MockClaimService extends ClaimService {
  final http.Client _client;

  MockClaimService(this._client);

  @override
  Future<List<Claim>> fetchClaims() async {
    final response = await _client.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Claim.fromJson(json)).toList();
    } else {
      throw ClaimServiceException('Failed to load claims');
    }
  }
}

void main() {
  group('ClaimsBloc', () {
    late ClaimsBloc claimsBloc;
    late MockClaimService mockClaimService;

    const mockClaims = [
      Claim(
        id: 1,
        claimantId: 1,
        title: 'Vehicle damage',
        description: 'Car hit from behind',
      ),
      Claim(
        id: 2,
        claimantId: 2,
        title: 'Property damage',
        description: 'Window broken by storm',
      ),
    ];

    setUp(() {
      final mockClient = MockClient((request) async {
        return http.Response(
          json.encode([
            {
              'userId': 1,
              'id': 1,
              'title': 'Vehicle damage',
              'body': 'Car hit from behind',
            },
            {
              'userId': 2,
              'id': 2,
              'title': 'Property damage',
              'body': 'Window broken by storm',
            },
          ]),
          200,
        );
      });
      mockClaimService = MockClaimService(mockClient);
      claimsBloc = ClaimsBloc(claimService: mockClaimService);
    });

    tearDown(() {
      claimsBloc.close();
    });

    test('initial state is ClaimsState.initial', () {
      expect(claimsBloc.state, equals(const ClaimsState.initial()));
    });

    group('ClaimsLoadRequested', () {
      blocTest<ClaimsBloc, ClaimsState>(
        'emits [loading, success] when claims are loaded successfully',
        build: () => claimsBloc,
        act: (bloc) => bloc.add(const ClaimsLoadRequested()),
        expect: () => [
          const ClaimsState(status: ClaimsStatus.loading),
          ClaimsState(
            status: ClaimsStatus.success,
            claims: mockClaims,
            filteredClaims: mockClaims,
          ),
        ],
      );

      blocTest<ClaimsBloc, ClaimsState>(
        'emits [loading, failure] when loading claims fails',
        build: () {
          final failingClient = MockClient((request) async {
            return http.Response('Server Error', 500);
          });
          final failingService = MockClaimService(failingClient);
          return ClaimsBloc(claimService: failingService);
        },
        act: (bloc) => bloc.add(const ClaimsLoadRequested()),
        expect: () => [
          const ClaimsState(status: ClaimsStatus.loading),
          const ClaimsState(
            status: ClaimsStatus.failure,
            errorMessage: 'Failed to load claims',
          ),
        ],
      );
    });

    group('ClaimsRefreshRequested', () {
      blocTest<ClaimsBloc, ClaimsState>(
        'maintains success state when claims are refreshed successfully',
        build: () => claimsBloc,
        seed: () => const ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: mockClaims,
        ),
        act: (bloc) => bloc.add(const ClaimsRefreshRequested()),
        expect: () => [],  // No new state emitted because data is the same
        verify: (bloc) {
          // Verify that the final state is still success with correct data
          expect(bloc.state.status, ClaimsStatus.success);
          expect(bloc.state.claims.length, 2);
          expect(bloc.state.filteredClaims.length, 2);
        },
      );

      blocTest<ClaimsBloc, ClaimsState>(
        'emits failure state when refresh fails',
        build: () {
          final failingClient = MockClient((request) async {
            return http.Response('Server Error', 500);
          });
          final failingService = MockClaimService(failingClient);
          return ClaimsBloc(claimService: failingService);
        },
        seed: () => const ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: mockClaims,
        ),
        act: (bloc) => bloc.add(const ClaimsRefreshRequested()),
        expect: () => [
          const ClaimsState(
            status: ClaimsStatus.failure,
            claims: mockClaims,
            filteredClaims: mockClaims,
            errorMessage: 'Failed to load claims',
          ),
        ],
      );
    });

    group('ClaimsSearchChanged', () {
      blocTest<ClaimsBloc, ClaimsState>(
        'filters claims based on title search query',
        build: () => claimsBloc,
        seed: () => ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: mockClaims,
        ),
        act: (bloc) => bloc.add(const ClaimsSearchChanged('Vehicle')),
        expect: () => [
          const ClaimsState(
            status: ClaimsStatus.success,
            claims: mockClaims,
            filteredClaims: [
              Claim(
                id: 1,
                claimantId: 1,
                title: 'Vehicle damage',
                description: 'Car hit from behind',
              ),
            ],
            searchQuery: 'Vehicle',
          ),
        ],
      );

      blocTest<ClaimsBloc, ClaimsState>(
        'filters claims based on description search query',
        build: () => claimsBloc,
        seed: () => ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: mockClaims,
        ),
        act: (bloc) => bloc.add(const ClaimsSearchChanged('storm')),
        expect: () => [
          const ClaimsState(
            status: ClaimsStatus.success,
            claims: mockClaims,
            filteredClaims: [
              Claim(
                id: 2,
                claimantId: 2,
                title: 'Property damage',
                description: 'Window broken by storm',
              ),
            ],
            searchQuery: 'storm',
          ),
        ],
      );

      blocTest<ClaimsBloc, ClaimsState>(
        'returns all claims when search query is empty',
        build: () => claimsBloc,
        seed: () => const ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: [
            Claim(
              id: 1,
              claimantId: 1,
              title: 'Vehicle damage',
              description: 'Car hit from behind',
            ),
          ],
          searchQuery: 'Vehicle',
        ),
        act: (bloc) => bloc.add(const ClaimsSearchChanged('')),
        expect: () => [
          const ClaimsState(
            status: ClaimsStatus.success,
            claims: mockClaims,
            filteredClaims: mockClaims,
            searchQuery: '',
          ),
        ],
      );

      blocTest<ClaimsBloc, ClaimsState>(
        'returns empty list when no claims match search query',
        build: () => claimsBloc,
        seed: () => ClaimsState(
          status: ClaimsStatus.success,
          claims: mockClaims,
          filteredClaims: mockClaims,
        ),
        act: (bloc) => bloc.add(const ClaimsSearchChanged('nonexistent')),
        expect: () => [
          const ClaimsState(
            status: ClaimsStatus.success,
            claims: mockClaims,
            filteredClaims: [],
            searchQuery: 'nonexistent',
          ),
        ],
      );
    });
  });
}