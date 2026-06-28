import '../config/supabase_config.dart';
import '../models/help_request_model.dart';

class SosService {
  final _client = SupabaseConfig.client;

  /// Updates the user's last known location and city
  Future<void> updateUserLocation({
    required String userId,
    required double lat,
    required double lng,
    required String city,
  }) async {
    try {
      await _client.from('user_locations').upsert({
        'user_id': userId,
        'lat': lat,
        'lng': lng,
        'city': city,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update user location: $e');
    }
  }

  /// Checks if the user has an emergency contact registered
  Future<bool> hasEmergencyContact(String userId) async {
    try {
      final data = await _client
          .from('emergency_contacts')
          .select('id')
          .eq('user_id', userId)
          .limit(1);
      return (data as List).isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Adds an emergency contact for the user
  Future<void> addEmergencyContact({
    required String userId,
    required String name,
    required String phone,
  }) async {
    try {
      await _client.from('emergency_contacts').insert({
        'user_id': userId,
        'contact_name': name,
        'contact_phone': phone,
      });
    } catch (e) {
      throw Exception('Failed to add emergency contact: $e');
    }
  }

  /// Creates a new help request (SOS, Urgent, General)
  Future<void> createHelpRequest(HelpRequestModel request) async {
    try {
      await _client.from('help_requests').insert({
        'id': request.id,
        'requester_id': request.requesterId,
        'type': request.type,
        'status': request.status,
        'location_lat': request.locationLat,
        'location_lng': request.locationLng,
        'city': request.city,
        'description': request.description,
        'created_at': request.createdAt.toIso8601String(),
      });
      // In a real scenario, this would trigger a Supabase Edge Function to send Push Notifications
      // via OneSignal to nearby users.
    } catch (e) {
      throw Exception('Failed to create help request: $e');
    }
  }

  /// Gets active help requests for a specific city
  Future<List<HelpRequestModel>> getActiveHelpRequests(String city) async {
    try {
      final data = await _client
          .from('help_requests')
          .select()
          .eq('city', city)
          .eq('status', 'active')
          .order('created_at', ascending: false);

      return (data as List).map((json) => HelpRequestModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get help requests: $e');
    }
  }

  /// Gets local ambassadors (other users in the same city)
  Future<List<Map<String, dynamic>>> getCityAmbassadors(String city) async {
    try {
      // Assuming a join between user_locations and users table
      final data = await _client
          .from('user_locations')
          .select('lat, lng, city, users(id, full_name, profile_image_url, email)')
          .eq('city', city);
          
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw Exception('Failed to get city ambassadors: $e');
    }
  }

  /// Resolves a help request
  Future<void> resolveHelpRequest(String requestId) async {
    try {
      await _client
          .from('help_requests')
          .update({'status': 'resolved'})
          .eq('id', requestId);
    } catch (e) {
      throw Exception('Failed to resolve help request: $e');
    }
  }
}
