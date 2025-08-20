import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:insurance_claims/models/user.dart';
import '../models/claim.dart';

class ClaimService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _endpoint = '$_baseUrl/posts';
  static const String _endpointUser = '$_baseUrl/users';
  //users
  //https://jsonplaceholder.typicode.com/users

  Future<List<Claim>> fetchClaims() async {
    try {
      final response = await http.get(
        Uri.parse(_endpoint),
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
      throw ClaimServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw ClaimServiceException(
        'Invalid response format from server.',
      );
    } catch (e) {
      throw ClaimServiceException(
        'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  Future<Claim> fetchClaimById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_endpoint/$id'),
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
      throw ClaimServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw ClaimServiceException(
        'Invalid response format from server.',
      );
    } catch (e) {
      throw ClaimServiceException(
        'An unexpected error occurred: ${e.toString()}',
      );
    }
  }


  Future<List<User>> fetchUsers() async {
    try {
      final response = await http.get(
        Uri.parse(_endpointUser),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => User.fromJson(json)).toList();
      } else {
        throw ClaimServiceException(
          'Failed to load claims. Status code: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw ClaimServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw ClaimServiceException(
        'Invalid response format from server.',
      );
    } catch (e) {
      throw ClaimServiceException(
        'An unexpected error occurred: ${e.toString()}',
      );
    }
  }
}

class ClaimServiceException implements Exception {
  final String message;
  
  const ClaimServiceException(this.message);
  
  @override
  String toString() => 'ClaimServiceException: $message';
}