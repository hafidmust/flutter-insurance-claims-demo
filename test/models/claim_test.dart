import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claims/models/claim.dart';

void main() {
  group('Claim Model Tests', () {
    test('should create a Claim instance with all required fields', () {
      const claim = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      expect(claim.id, 1);
      expect(claim.claimantId, 101);
      expect(claim.title, 'Vehicle damage');
      expect(claim.description, 'Hit from behind at a traffic light');
    });

    test('should create Claim from JSON correctly', () {
      final json = {
        'id': 2001,
        'userId': 101,
        'title': 'Vehicle damage',
        'body': 'Hit from behind at a traffic light...',
      };

      final claim = Claim.fromJson(json);

      expect(claim.id, 2001);
      expect(claim.claimantId, 101);
      expect(claim.title, 'Vehicle damage');
      expect(claim.description, 'Hit from behind at a traffic light...');
    });

    test('should convert Claim to JSON correctly', () {
      const claim = Claim(
        id: 2001,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light...',
      );

      final json = claim.toJson();

      expect(json['id'], 2001);
      expect(json['userId'], 101);
      expect(json['title'], 'Vehicle damage');
      expect(json['body'], 'Hit from behind at a traffic light...');
    });

    test('should handle equality comparison correctly', () {
      const claim1 = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      const claim2 = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      const claim3 = Claim(
        id: 2,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      expect(claim1, equals(claim2));
      expect(claim1, isNot(equals(claim3)));
    });

    test('should generate correct hash code', () {
      const claim1 = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      const claim2 = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind at a traffic light',
      );

      expect(claim1.hashCode, equals(claim2.hashCode));
    });

    test('should generate correct string representation', () {
      const claim = Claim(
        id: 1,
        claimantId: 101,
        title: 'Vehicle damage',
        description: 'Hit from behind',
      );

      final stringRepresentation = claim.toString();

      expect(stringRepresentation, contains('Claim('));
      expect(stringRepresentation, contains('id: 1'));
      expect(stringRepresentation, contains('claimantId: 101'));
      expect(stringRepresentation, contains('title: Vehicle damage'));
      expect(stringRepresentation, contains('description: Hit from behind'));
    });
  });
}