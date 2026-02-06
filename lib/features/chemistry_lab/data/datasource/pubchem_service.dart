import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/molecule.dart';

/// Service for interacting with PubChem REST API
/// Handles formula-based compound search and data retrieval
class PubChemService {
  static const String _baseUrl = 'https://pubchem.ncbi.nlm.nih.gov/rest/pug';

  /// Search for a compound by chemical formula
  /// Returns Molecule object with data from PubChem
  ///
  /// Example: searchByFormula('H2O') returns Water molecule data
  ///
  /// Throws Exception if:
  /// - Network request fails
  /// - Formula not found in PubChem database
  /// - JSON parsing fails
  Future<Molecule> searchByFormula(String formula) async {
    try {
      // Construct API endpoint for formula search
      // Format: /compound/formula/{formula}/JSON
      final url = Uri.parse('$_baseUrl/compound/formula/$formula/JSON');

      print('[PubChem] Searching for formula: $formula');

      // Make HTTP GET request with timeout
      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'PubChem API timeout - network too slow, Alrzkyy!',
              );
            },
          );

      // Check HTTP status code
      if (response.statusCode == 200) {
        // Parse JSON response
        final jsonData = json.decode(response.body) as Map<String, dynamic>;

        print('[PubChem] Successfully found compound for $formula');

        // Convert PubChem JSON to Molecule model
        return Molecule.fromPubChemJson(jsonData, formula);
      } else if (response.statusCode == 202) {
        // 202 = Accepted. This comes with a ListKey for async fetching.
        print(
          '[PubChem] Request accepted (202). Starting poll for $formula...',
        );
        final jsonData = json.decode(response.body) as Map<String, dynamic>;

        // Extract ListKey from the response
        // Format: { "Waiting": { "ListKey": "..." } }
        // Or sometimes it's inside IdentifierList.
        // Let's print to be safe, but try to extract 'ListKey'.
        String? listKey;
        if (jsonData.containsKey('Waiting')) {
          listKey = jsonData['Waiting']['ListKey'];
        } else if (jsonData.containsKey('IdentifierList')) {
          listKey = jsonData['IdentifierList']['ListKey'];
        }

        if (listKey == null) {
          throw Exception('PubChem 202 received but no ListKey found.');
        }

        // Poll for the result using the ListKey
        final cid = await _pollForCid(listKey);

        // Fetch full details using the retrieved CID
        print('[PubChem] Polling successful. Fetching details for CID: $cid');
        final detailsJson = await getCompoundDetails(cid);
        return Molecule.fromPubChemJson(detailsJson, formula);
      } else if (response.statusCode == 404) {
        // Formula not found in database
        throw Exception(
          'Molekul tidak valid atau tidak ditemukan di PubChem, Alrzkyy!',
        );
      } else {
        // Other HTTP errors
        throw Exception('PubChem API error: ${response.statusCode}');
      }
    } catch (e) {
      // Re-throw with context
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to search PubChem: $e');
    }
  }

  /// Polls the PubChem API using a ListKey until a result (CID) is ready.
  Future<int> _pollForCid(String listKey) async {
    final storedKeyUrl = Uri.parse(
      '$_baseUrl/compound/listkey/$listKey/cids/JSON',
    );

    // Max attempts (e.g., 10 attempts * 2 seconds = 20 seconds max wait)
    int attempts = 0;
    const maxAttempts = 10;

    while (attempts < maxAttempts) {
      attempts++;
      await Future.delayed(const Duration(seconds: 2));

      print(
        '[PubChem] Polling attempt $attempts/$maxAttempts for ListKey: $listKey',
      );

      try {
        final response = await http.get(storedKeyUrl);

        if (response.statusCode == 200) {
          // Success! Extact CIDs.
          // Format: { "IdentifierList": { "CID": [ 12345 ] } }
          final data = json.decode(response.body) as Map<String, dynamic>;
          final cids = data['IdentifierList']?['CID'] as List?;

          if (cids != null && cids.isNotEmpty) {
            return cids[0] as int;
          } else {
            throw Exception('Polling complete but no CIDs returned.');
          }
        } else if (response.statusCode == 202) {
          // Still waiting... continue loop
          continue;
        } else {
          // Error
          throw Exception('Polling failed with status: ${response.statusCode}');
        }
      } catch (e) {
        print('[PubChem] Polling error: $e');
        // Decide if we want to break or continue. Let's continue for network blips.
        if (attempts >= maxAttempts) rethrow; // If last attempt failed, throw.
      }
    }

    throw Exception('PubChem synthesis timed out. Please try again.');
  }

  /// Get image URL for a compound by CID
  /// Returns PNG image URL from PubChem
  String getImageUrl(int cid) {
    return '$_baseUrl/compound/cid/$cid/PNG';
  }

  /// Get detailed compound information by CID
  /// Useful for fetching additional properties after initial search
  Future<Map<String, dynamic>> getCompoundDetails(int cid) async {
    try {
      final url = Uri.parse('$_baseUrl/compound/cid/$cid/JSON');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to fetch compound details: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to get compound details: $e');
    }
  }
}
