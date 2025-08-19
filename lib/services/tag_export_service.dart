import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/tag.dart';

class TagExportService {
  static Future<bool> exportToCSV(List<Tag> tags, String path) async {
    try {
      final file = File(path);
      final sink = file.openWrite();

      // Write header
      sink.writeln('EPC,RSSI,Count,First Seen,Last Seen,TID,User Data');

      // Write data rows
      for (final tag in tags) {
        final firstSeen = tag.firstSeen.toIso8601String();
        final lastSeen = tag.lastSeen.toIso8601String();

        sink.writeln(
          '${tag.epc},${tag.rssi},${tag.count},$firstSeen,$lastSeen,${tag.tid ?? ""},${tag.userData ?? ""}',
        );
      }

      await sink.close();
      return true;
    } catch (e) {
      print('Error exporting to CSV: $e');
      return false;
    }
  }

  static Future<bool> exportToExcel(List<Tag> tags, String path) async {
    // In a real implementation, you would use a library like 'excel' to create a proper Excel file
    // For now, we'll just create a simple CSV as a placeholder
    return exportToCSV(tags, path);
  }

  static Future<bool> postActionToEndpoint(
    String action,
    List<Tag> tags,
    String endpointUrl,
    String apiKey,
  ) async {
    try {
      // Standardize action string to lowercase
      final standardizedAction = action.toLowerCase();

      // Check if the endpoint includes the new unified actions path
      String url = endpointUrl;
      if (!url.contains('/warehouse/actions')) {
        // If the endpoint doesn't already have the correct path, assume it's a base URL
        // and append the warehouse actions path
        if (url.endsWith('/')) {
          url = '${url}api/warehouse/actions';
        } else {
          url = '$url/api/warehouse/actions';
        }
      }

      // Use the new unified API format
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', 'Authorization': apiKey},
        body: jsonEncode({
          'action': standardizedAction, // 'in' or 'out'
          'tags': tags
              .map(
                (tag) => {
                  'epc': tag.epc,
                  'rssi': tag.rssi,
                  'count': tag.count,
                  'firstSeen': tag.firstSeen.toIso8601String(),
                  'lastSeen': tag.lastSeen.toIso8601String(),
                  'tid': tag.tid ?? '',
                  'userData': tag.userData ?? '',
                },
              )
              .toList(),
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      // Parse and log the response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final responseData = jsonDecode(response.body);
          print('Warehouse action response: ${responseData['message']}');

          if (responseData['data'] != null) {
            print('Tags processed: ${responseData['data']['tagsProcessed']}');
          }
        } catch (e) {
          print('Error parsing response JSON: $e');
        }
        return true;
      } else {
        print('API error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error posting action to endpoint: $e');
      return false;
    }
  }

  // New method specifically for scanning a single tag
  static Future<Map<String, dynamic>?> scanSingleTag(
    String action,
    Tag tag,
    String endpointUrl,
    String apiKey, {
    String? itemId,
    int? quantity,
  }) async {
    try {
      // Prepare the endpoint URL
      String url = endpointUrl;
      if (!url.contains('/warehouse/scan')) {
        // If the endpoint doesn't already have the correct path, assume it's a base URL
        if (url.endsWith('/')) {
          url = '${url}api/warehouse/scan';
        } else {
          url = '$url/api/warehouse/scan';
        }
      }

      // Build the request body
      final Map<String, dynamic> requestBody = {
        'rfidTag': tag.epc,
        'action': action.toLowerCase(), // 'check', 'in', or 'out'
      };

      // Add optional parameters if provided
      if (itemId != null) {
        requestBody['itemId'] = itemId;
      }

      if (quantity != null && quantity > 0) {
        requestBody['quantity'] = quantity;
      }

      // Make the API call
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', 'Authorization': apiKey},
        body: jsonEncode(requestBody),
      );

      // Handle the response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('Scan API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error during tag scan: $e');
      return null;
    }
  }
}
