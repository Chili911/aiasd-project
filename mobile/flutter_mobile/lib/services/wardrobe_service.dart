import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class WardrobeService {
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static const Map<String, String> defaultAvatar = {
    'gender': 'Female',
    'height': 'Medium',
    'body': 'Medium',
    'skin': '#E8B894',
    'hair': 'Long',
    'hairColor': '#39251D',
    'makeup': 'None',
    'top': 'T-shirt',
    'bottom': 'Jeans',
    'shoes': 'Sneakers',
    'accessory': 'None',
    'clothingColor': '#8B5CF6',
  };

  static Future<String> accountKey() async {
    final profile = await ApiService.getProfile();
    final email = profile['email']?.toString().trim().toLowerCase();

    if (email == null || email.isEmpty) {
      throw Exception('No authenticated account');
    }

    return 'weatherly_$email';
  }

  static Future<Map<String, String>> loadAvatar() async {
    final key = await accountKey();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('${key}_avatar');

    if (raw == null) {
      return Map<String, String>.from(defaultAvatar);
    }

    return {
      ...defaultAvatar,
      ...Map<String, String>.from(jsonDecode(raw)),
    };
  }

  static Future<void> saveAvatar(
    Map<String, String> avatar,
  ) async {
    final key = await accountKey();
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setString(
      '${key}_avatar',
      jsonEncode(avatar),
    );

    if (!saved) {
      throw Exception('Could not save avatar');
    }

    revision.value++;
  }

  static Future<List<Map<String, dynamic>>> loadOutfits() async {
    final key = await accountKey();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('${key}_outfits');

    if (raw == null) return [];

    return (jsonDecode(raw) as List)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> saveOutfit({
    required String name,
    required List<String> items,
    required String city,
    required String date,
    required String condition,
    Map<String, String>? avatar,
  }) async {
    final key = await accountKey();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('${key}_outfits');

    final outfits = raw == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

    outfits.insert(0, {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name,
      'items': items,
      'city': city,
      'date': date,
      'condition': condition,
      'avatar': avatar,
      'savedAt': DateTime.now().toIso8601String(),
    });

    final saved = await prefs.setString(
      '${key}_outfits',
      jsonEncode(outfits),
    );

    if (!saved) {
      throw Exception('Could not save outfit');
    }

    revision.value++;
  }

  static Future<void> deleteOutfit(String id) async {
    final key = await accountKey();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('${key}_outfits');

    if (raw == null) return;

    final outfits = (jsonDecode(raw) as List)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    outfits.removeWhere((item) => item['id'] == id);

    final saved = await prefs.setString(
      '${key}_outfits',
      jsonEncode(outfits),
    );

    if (!saved) {
      throw Exception('Could not delete outfit');
    }

    revision.value++;
  }
}