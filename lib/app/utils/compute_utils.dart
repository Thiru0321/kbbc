import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Utility class for running heavy computations off the main thread.
/// Uses Flutter's compute() function to run operations in isolates.
class ComputeUtils {
  /// Parse JSON string in a separate isolate
  static Future<Map<String, dynamic>> parseJson(String jsonString) async {
    if (jsonString.isEmpty) return {};
    return compute(_parseJsonIsolate, jsonString);
  }

  /// Parse a list of JSON strings in a separate isolate
  static Future<List<Map<String, dynamic>>> parseJsonList(String jsonString) async {
    if (jsonString.isEmpty) return [];
    return compute(_parseJsonListIsolate, jsonString);
  }

  /// Decode base64 string in a separate isolate (for large strings)
  static Future<String> decodeBase64(String base64String) async {
    if (base64String.isEmpty) return '';
    return compute(_decodeBase64Isolate, base64String);
  }

  /// Encode string to base64 in a separate isolate
  static Future<String> encodeBase64(String plainString) async {
    if (plainString.isEmpty) return '';
    return compute(_encodeBase64Isolate, plainString);
  }

  /// Parse pipe-delimited records into a list of maps
  static Future<List<Map<String, String>>> parsePipeDelimitedRecords(
    String records,
    List<String> fieldNames,
  ) async {
    if (records.isEmpty) return [];
    return compute(
      _parsePipeDelimitedIsolate,
      _PipeDelimitedParams(records, fieldNames),
    );
  }
}

// Isolate functions must be top-level or static
Map<String, dynamic> _parseJsonIsolate(String jsonString) {
  try {
    return json.decode(jsonString) as Map<String, dynamic>;
  } catch (e) {
    return {};
  }
}

List<Map<String, dynamic>> _parseJsonListIsolate(String jsonString) {
  try {
    final decoded = json.decode(jsonString);
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  } catch (e) {
    return [];
  }
}

String _decodeBase64Isolate(String base64String) {
  try {
    return utf8.decode(base64.decode(base64String));
  } catch (e) {
    return '';
  }
}

String _encodeBase64Isolate(String plainString) {
  try {
    return base64.encode(utf8.encode(plainString));
  } catch (e) {
    return '';
  }
}

class _PipeDelimitedParams {
  final String records;
  final List<String> fieldNames;
  _PipeDelimitedParams(this.records, this.fieldNames);
}

List<Map<String, String>> _parsePipeDelimitedIsolate(_PipeDelimitedParams params) {
  final results = <Map<String, String>>[];
  final recordsList = params.records.split('~');
  
  for (final record in recordsList) {
    if (record.isEmpty) continue;
    
    final fields = record.split('|');
    final map = <String, String>{};
    
    for (int i = 0; i < params.fieldNames.length && i < fields.length; i++) {
      map[params.fieldNames[i]] = fields[i];
    }
    
    results.add(map);
  }
  
  return results;
}
