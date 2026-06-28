import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiExtractionService {
  static Future<Map<String, dynamic>> extractFromImage(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final response = await Supabase.instance.client.functions.invoke(
      'extract-result',
      body: {'image': base64Image},
    );

    if (response.data == null) {
      throw Exception('Extraction service returned no data');
    }

    final data = response.data as Map<String, dynamic>;
    if (data.containsKey('error')) {
      throw Exception(data['error'] as String? ?? 'Extraction failed');
    }
    return data;
  }
}
