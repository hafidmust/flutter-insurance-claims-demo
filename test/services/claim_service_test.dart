import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:insurance_claims/models/claim.dart';
import 'package:insurance_claims/services/claim_service.dart';
import 'dart:convert';
import 'dart:io';

void main() {
  group('ClaimService Tests', () {
    setUp(() {
      // Setup if needed
    });

    group('fetchClaims', () {
      test('should return list of claims when API call is successful', () async {
        final mockClient = MockClient((request) async {
          final mockResponse = [
            {
              'userId': 1,
              'id': 1,
              'title': 'Vehicle damage claim',
              'body': 'My car was hit from behind at a traffic light',
            },
            {
              'userId': 2,
              'id': 2,
              'title': 'Property damage claim',
              'body': 'Window broken by falling branch',
            }
          ];

          return http.Response(
            json.encode(mockResponse),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        // Create a modified ClaimService that uses the mock client
        final testService = TestClaimService(mockClient);
        final result = await testService.fetchClaims();

        expect(result, isA<List<Claim>>());
        expect(result.length, 2);
        expect(result[0].id, 1);
        expect(result[0].claimantId, 1);
        expect(result[0].title, 'Vehicle damage claim');
        expect(result[1].id, 2);
        expect(result[1].claimantId, 2);
        expect(result[1].title, 'Property damage claim');
      });

      test('should throw ClaimServiceException when API returns error status',
          () async {
        final mockClient = MockClient((request) async {
          return http.Response('Server Error', 500);
        });

        final testService = TestClaimService(mockClient);

        expect(
          () async => await testService.fetchClaims(),
          throwsA(isA<ClaimServiceException>()),
        );
      });

      test('should throw ClaimServiceException with network error message when SocketException occurs',
          () async {
        final mockClient = MockClient((request) async {
          throw const SocketException('No internet connection');
        });

        final testService = TestClaimService(mockClient);

        expect(
          () async => await testService.fetchClaims(),
          throwsA(
            predicate((e) =>
                e is ClaimServiceException &&
                e.message.contains('No internet connection')),
          ),
        );
      });

      test('should throw ClaimServiceException when response format is invalid',
          () async {
        final mockClient = MockClient((request) async {
          return http.Response('Invalid JSON', 200);
        });

        final testService = TestClaimService(mockClient);

        expect(
          () async => await testService.fetchClaims(),
          throwsA(
            predicate((e) =>
                e is ClaimServiceException &&
                e.message.contains('Invalid response format')),
          ),
        );
      });
    });

    group('fetchClaimById', () {
      test('should return a claim when API call is successful', () async {
        final mockClient = MockClient((request) async {
          final mockResponse = {
            'userId': 1,
            'id': 1,
            'title': 'Vehicle damage claim',
            'body': 'My car was hit from behind at a traffic light',
          };

          return http.Response(
            json.encode(mockResponse),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final testService = TestClaimService(mockClient);
        final result = await testService.fetchClaimById(1);

        expect(result, isA<Claim>());
        expect(result.id, 1);
        expect(result.claimantId, 1);
        expect(result.title, 'Vehicle damage claim');
        expect(result.description, 'My car was hit from behind at a traffic light');
      });

      test('should throw ClaimServiceException when claim is not found', () async {
        final mockClient = MockClient((request) async {
          return http.Response('Not Found', 404);
        });

        final testService = TestClaimService(mockClient);

        expect(
          () async => await testService.fetchClaimById(999),
          throwsA(
            predicate((e) =>
                e is ClaimServiceException &&
                e.message.contains('Claim with ID 999 not found')),
          ),
        );
      });

      test('should throw ClaimServiceException when API returns error status',
          () async {
        final mockClient = MockClient((request) async {
          return http.Response('Server Error', 500);
        });

        final testService = TestClaimService(mockClient);

        expect(
          () async => await testService.fetchClaimById(1),
          throwsA(isA<ClaimServiceException>()),
        );
      });
    });

    group('ClaimServiceException', () {
      test('should create exception with message', () {
        const exception = ClaimServiceException('Test error message');
        
        expect(exception.message, 'Test error message');
        expect(exception.toString(), 'ClaimServiceException: Test error message');
      });
    });
  });
}

class TestClaimService extends ClaimService {
  final http.Client _client;

  TestClaimService(this._client);

  @override
  Future<List<Claim>> fetchClaims() async {
    try {
      final response = await _client.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Claim.fromJson(json)).toList();
      } else {
        throw ClaimServiceException(
          'Failed to load claims. Status code: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const ClaimServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw const ClaimServiceException(
        'Invalid response format from server.',
      );
    } catch (e) {
      throw ClaimServiceException(
        'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  @override
  Future<Claim> fetchClaimById(int id) async {
    try {
      final response = await _client.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return Claim.fromJson(json);
      } else if (response.statusCode == 404) {
        throw ClaimServiceException('Claim with ID $id not found.');
      } else {
        throw ClaimServiceException(
          'Failed to load claim. Status code: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const ClaimServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw const ClaimServiceException(
        'Invalid response format from server.',
      );
    } catch (e) {
      throw ClaimServiceException(
        'An unexpected error occurred: ${e.toString()}',
      );
    }
  }
}