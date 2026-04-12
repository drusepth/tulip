import 'package:dio/dio.dart';

class ParsedAddress {
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? postcode;
  final double? latitude;
  final double? longitude;
  final String? displayName;

  ParsedAddress({
    this.address,
    this.city,
    this.state,
    this.country,
    this.postcode,
    this.latitude,
    this.longitude,
    this.displayName,
  });
}

class NominatimService {
  static final _dio = Dio(BaseOptions(
    baseUrl: 'https://nominatim.openstreetmap.org',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'User-Agent': 'Tulip Travel App',
      'Accept': 'application/json',
    },
  ));

  /// Parse a free-text address query into structured components.
  /// Returns null if the address could not be found.
  static Future<ParsedAddress?> parseAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    try {
      final response = await _dio.get<List<dynamic>>(
        '/search',
        queryParameters: {
          'q': trimmed,
          'format': 'json',
          'addressdetails': '1',
          'limit': '1',
        },
      );

      final data = response.data;
      if (data == null || data.isEmpty) return null;

      final result = data[0] as Map<String, dynamic>;
      final addr = (result['address'] as Map<String, dynamic>?) ?? {};

      final streetParts = <String>[
        if (addr['house_number'] != null) addr['house_number'] as String,
        if (addr['road'] != null) addr['road'] as String,
      ];

      final city = addr['city'] as String? ??
          addr['town'] as String? ??
          addr['village'] as String? ??
          addr['municipality'] as String? ??
          addr['hamlet'] as String?;

      return ParsedAddress(
        address: streetParts.isNotEmpty ? streetParts.join(' ') : null,
        city: city,
        state: addr['state'] as String?,
        country: addr['country'] as String?,
        postcode: addr['postcode'] as String?,
        latitude: double.tryParse(result['lat']?.toString() ?? ''),
        longitude: double.tryParse(result['lon']?.toString() ?? ''),
        displayName: result['display_name'] as String?,
      );
    } on DioException {
      return null;
    }
  }
}
