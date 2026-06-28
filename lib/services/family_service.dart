import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../models/family_model.dart';
import '../models/family_member_model.dart';

/// Family management service
class FamilyService {
  final _client = SupabaseConfig.client;

  /// Create family head record
  Future<FamilyModel> createFamily(Map<String, dynamic> familyData) async {
    try {
      final cleanData = Map<String, dynamic>.from(familyData)..remove('email');
      // Insert into families table
      final data = await _client
          .from('families')
          .insert(cleanData)
          .select()
          .single();

      // Mark user as family head in users table
      await markUserAsFamilyHead(cleanData['user_id'] as String);

      return FamilyModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create family: $e');
    }
  }

  /// Get family by user ID
  Future<FamilyModel?> getFamilyByUserId(String userId) async {
    try {
      final data = await _client
          .from('families')
          .select()
          .eq('user_id', userId)
          .single();
      return FamilyModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Update family data
  Future<void> updateFamily(
    String familyId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final cleanUpdates = Map<String, dynamic>.from(updates)..remove('email');
      await _client.from('families').update(cleanUpdates).eq('id', familyId);
    } catch (e) {
      throw Exception('Failed to update family: $e');
    }
  }

  /// Add family member
  Future<FamilyMemberModel> addFamilyMember(
    Map<String, dynamic> memberData,
  ) async {
    try {
      final data = await _client
          .from('family_members')
          .insert(memberData)
          .select()
          .single();
      return FamilyMemberModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add family member: $e');
    }
  }

  /// Get all family members for a family head
  Future<List<FamilyMemberModel>> getFamilyMembers(String familyHeadId) async {
    try {
      final data = await _client
          .from('family_members')
          .select()
          .eq('family_head_id', familyHeadId)
          .order('created_at', ascending: true);

      return (data as List)
          .map((json) => FamilyMemberModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get family members: $e');
    }
  }

  /// Update family member
  Future<void> updateFamilyMember(
    String memberId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('family_members').update(updates).eq('id', memberId);
    } catch (e) {
      throw Exception('Failed to update family member: $e');
    }
  }

  /// Delete family member
  Future<void> deleteFamilyMember(String memberId) async {
    try {
      await _client.from('family_members').delete().eq('id', memberId);
    } catch (e) {
      throw Exception('Failed to delete family member: $e');
    }
  }

  /// Get family member by email
  Future<FamilyMemberModel?> getFamilyMemberByEmail(String email) async {
    try {
      final data = await _client
          .from('family_members')
          .select()
          .eq('email', email)
          .single();
      return FamilyMemberModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Check if email is available (not in users or family_members)
  Future<bool> isEmailAvailable(String email) async {
    try {
      final userExists = await _client
          .from('users')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      if (userExists != null) return false;

      final memberExists = await _client
          .from('family_members')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      return memberExists == null;
    } catch (e) {
      return false;
    }
  }

  /// Mark user as family head in users table
  Future<void> markUserAsFamilyHead(String userId) async {
    try {
      await _client
          .from('users')
          .update({'is_family_head': true})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to mark user as family head: $e');
    }
  }

  /// Link two members as a couple by assigning them a shared couple_id
  Future<void> linkCouple(String member1Id, String member2Id) async {
    try {
      final coupleId = const Uuid().v4();
      await _client
          .from('family_members')
          .update({'couple_id': coupleId, 'marital_status': 'married'})
          .inFilter('id', [member1Id, member2Id]);
    } catch (e) {
      throw Exception('Failed to link couple: $e');
    }
  }

  /// Unlink a member from their partner — clears couple_id on both
  Future<void> unlinkCouple(String memberId) async {
    try {
      final data = await _client
          .from('family_members')
          .select('couple_id')
          .eq('id', memberId)
          .single();

      final coupleId = data['couple_id'] as String?;
      if (coupleId == null) return;

      await _client
          .from('family_members')
          .update({'couple_id': null, 'marital_status': 'unmarried'})
          .eq('couple_id', coupleId);
    } catch (e) {
      throw Exception('Failed to unlink couple: $e');
    }
  }

  /// Get a member's partner (the other member sharing the same couple_id)
  Future<FamilyMemberModel?> getPartner(String memberId) async {
    try {
      final data = await _client
          .from('family_members')
          .select('couple_id')
          .eq('id', memberId)
          .single();

      final coupleId = data['couple_id'] as String?;
      if (coupleId == null) return null;

      final partnerData = await _client
          .from('family_members')
          .select()
          .eq('couple_id', coupleId)
          .neq('id', memberId)
          .maybeSingle();

      if (partnerData == null) return null;
      return FamilyMemberModel.fromJson(partnerData);
    } catch (e) {
      return null;
    }
  }

  /// Get all family members across all families (for admin)
  /// Includes resolved family info for display
  Future<List<Map<String, dynamic>>> getAllMembersWithFamily() async {
    try {
      // Fetch members and families in parallel
      final results = await Future.wait([
        _client.from('family_members').select().order('first_name'),
        _client.from('families').select('user_id, full_name, city, state, country, village_text'),
      ]);

      final members = List<Map<String, dynamic>>.from(results[0] as List);
      final familyIndex = <String, Map<String, dynamic>>{};
      for (final f in results[1] as List) {
        final fm = f as Map<String, dynamic>;
        familyIndex[fm['user_id'] as String] = fm;
      }

      // Attach family info to each member
      for (final m in members) {
        final headId = m['family_head_id'] as String?;
        if (headId != null) m['family'] = familyIndex[headId];
      }

      return members;
    } catch (e) {
      throw Exception('Failed to get all members: $e');
    }
  }

  /// Get all family members with filters (for admin search/filter)
  Future<List<Map<String, dynamic>>> searchMembers({
    String? nameQuery,
    String? mobileQuery,
    String? bloodGroup,
    String? gender,
    String? familyPosition,
    String? villageText,
    String? city,
    String? state,
    String? country,
  }) async {
    try {
      var query = _client.from('family_members').select(
        '*, family:families!family_head_id(full_name, city, state, country)',
      );

      if (bloodGroup != null) {
        query = query.eq('blood_group', bloodGroup);
      }
      if (gender != null) {
        query = query.eq('gender', gender);
      }
      if (familyPosition != null) {
        query = query.eq('family_position', familyPosition);
      }
      if (villageText != null && villageText.isNotEmpty) {
        query = query.ilike('village_text', '%$villageText%');
      }

      final data = await query.order('first_name');
      var results = List<Map<String, dynamic>>.from(data as List);

      // Client-side name/mobile search
      if (nameQuery != null && nameQuery.isNotEmpty) {
        final q = nameQuery.toLowerCase();
        results = results.where((m) {
          final name = '${m['first_name'] ?? ''} ${m['surname_text'] ?? ''}'.toLowerCase();
          return name.contains(q);
        }).toList();
      }
      if (mobileQuery != null && mobileQuery.isNotEmpty) {
        results = results.where((m) {
          return (m['mobile_number'] ?? '').contains(mobileQuery);
        }).toList();
      }
      if (city != null && city.isNotEmpty) {
        results = results.where((m) {
          return (m['city'] ?? '').toLowerCase().contains(city.toLowerCase())
              || ((m['family'] as Map?)?['city'] ?? '').toLowerCase().contains(city.toLowerCase());
        }).toList();
      }
      if (state != null && state.isNotEmpty) {
        results = results.where((m) {
          return (m['state'] ?? '').toLowerCase().contains(state.toLowerCase())
              || ((m['family'] as Map?)?['state'] ?? '').toLowerCase().contains(state.toLowerCase());
        }).toList();
      }
      if (country != null && country.isNotEmpty) {
        results = results.where((m) {
          return (m['country'] ?? '').toLowerCase().contains(country.toLowerCase())
              || ((m['family'] as Map?)?['country'] ?? '').toLowerCase().contains(country.toLowerCase());
        }).toList();
      }

      return results;
    } catch (e) {
      throw Exception('Failed to search members: $e');
    }
  }
}
