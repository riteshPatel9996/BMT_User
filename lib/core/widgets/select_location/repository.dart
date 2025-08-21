import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';

final selectLocationRepositoryProvider =
    Provider<SelectLocationRepository>((ref) {
  return SelectLocationRepository(ref.read(httpServiceProvider));
});

class SelectLocationRepository {
  final HttpService httpService;

  SelectLocationRepository(this.httpService);

  /// Get placemark info from coordinates
  Future<List<Placemark>> getPlacemarkFromCoordinates({
    required double latitude,
    required double longitude,
    String language = "en",
    String? country,
  }) async {
    if (!kIsWeb) {
      return placemarkFromCoordinates(latitude, longitude);
    }

    final queryParams = {
      "lat": latitude.toString(),
      "lng": longitude.toString(),
      "language": language,
      if (country != null) "country": country,
    };

    final url = Uri(
      path: "/reverse_geocode",
      queryParameters: queryParams,
    ).toString();

    final response = await httpService.get(url, headers: {
      'User-Agent': 'bookmytask/1.0',
    });

    return response.fold(
      (l) => [],
      (r) {
        if (r.status) {
          final results = r.data["results"] as List<dynamic>? ?? [];
          final placemarks = results
              .map((item) =>
                  _parsePlacemarkFromGoogle(item as Map<String, dynamic>))
              .toList();

          return Future.value(placemarks);
        }
        return Future.value([]);
      },
    );
  }

  /// Get coordinates from address
  Future<Location?> getLocationFromAddress({
    required String address,
    String language = "en",
    String? country,
  }) async {
    if (!kIsWeb) {
      final result = await locationFromAddress(address);
      return result.first;
    }

    final queryParams = {
      "address": address,
      "language": language,
      if (country != null) "country": country,
    };

    final url = Uri(
      path: "/geocode",
      queryParameters: queryParams,
    ).toString();

    final response = await httpService.get(url, headers: {
      'User-Agent': 'bookmytask/1.0',
    });

    return response.fold(
      (l) => null,
      (r) {
        if (r.status) {
          final results = r.data['results'] as List<dynamic>? ?? [];
          final location = results.first;
          final loc = location['geometry']['location'];
          return Location(
            latitude: double.tryParse(loc["lat"].toString()) ?? 0.0,
            longitude: double.tryParse(loc["lng"].toString()) ?? 0.0,
            timestamp: DateTime.now(),
          );
        }
        return Future.value(null);
      },
    );
  }
}

Placemark _parsePlacemarkFromGoogle(Map<String, dynamic> json) {
  final components =
      (json["address_components"] as List?)?.cast<Map<String, dynamic>>() ?? [];

  String? find(List<String> types) {
    final comp = components.firstWhere(
      (c) {
        final cTypes = (c["types"] as List).cast<String>();
        return types.any(cTypes.contains);
      },
      orElse: () => {},
    );
    return comp.isNotEmpty ? comp["long_name"] as String : null;
  }

  // find country short_name safely
  String isoCountryCode = "";
  final countryComp = components.firstWhere(
    (c) => (c["types"] as List).contains("country"),
    orElse: () => {},
  );
  if (countryComp.isNotEmpty) {
    isoCountryCode = countryComp["short_name"] ?? "";
  }

  return Placemark(
    name: find(["premise"]) ?? json["formatted_address"],
    street: find(["route"]),
    subLocality:
        find(["sublocality", "sublocality_level_1", "sublocality_level_2"]),
    locality: find(["locality"]) ??
        find(["administrative_area_level_3"]) ??
        find(["administrative_area_level_2"]),
    subAdministrativeArea: find(["administrative_area_level_2"]),
    administrativeArea: find(["administrative_area_level_1"]),
    postalCode: find(["postal_code"]),
    country: find(["country"]),
    isoCountryCode: isoCountryCode,
  );
}
