import 'dart:convert';

import 'package:http/http.dart' as http;

class SwapiClient {
  final http.Client _client;
  final String _baseUrl;
  final Map<String, Map<String, dynamic>> _cache = {};

  SwapiClient({http.Client? client, String baseUrl = 'https://swapi.tech/api'})
    : _client = client ?? http.Client(),
      _baseUrl = _stripTrailingSlash(baseUrl);

  void close() {
    _client.close();
  }

  /// Obtiene planetas (detalles) con paginación.
  ///
  /// Importante: la API aplica rate limiting (HTTP 429). Por defecto, limitamos
  /// las peticiones para que el ejemplo no falle al ejecutarlo.
  Future<List<Map<String, dynamic>>> getAllPlanets({
    int? maxPlanets,
    int perPage = 10,
  }) async {
    final List<Map<String, dynamic>> planets = [];
    String? url = '$_baseUrl/planets?page=1&limit=$perPage';

    while (url != null && (maxPlanets == null || planets.length < maxPlanets)) {
      final json = await _getJson(url);
      final results = (json['results'] as List).cast<Map<String, dynamic>>();

      for (final planetSummary in results) {
        if (maxPlanets != null && planets.length >= maxPlanets) {
          break;
        }
        final planetUrl = planetSummary['url'] as String;
        final planetDetails = await _getJson(planetUrl);
        final properties = _extractProperties(planetDetails);
        planets.add(properties);
      }

      url = json['next'] as String?;
    }

    return planets;
  }

  Future<Map<String, dynamic>> getPlanetById(int id) async {
    final json = await _getJson('$_baseUrl/planets/$id');
    return _extractProperties(json);
  }

  Future<Map<String, dynamic>> getPersonById(int id) async {
    final json = await _getJson('$_baseUrl/people/$id');
    return _extractProperties(json);
  }

  Future<Map<String, dynamic>> getVehicleById(int id) async {
    final json = await _getJson('$_baseUrl/vehicles/$id');
    return _extractProperties(json);
  }

  Future<Map<String, dynamic>> getFilmByUrl(String url) async {
    final json = await _getJson(url);
    return _extractProperties(json);
  }

  Future<Map<String, dynamic>> getByUrl(String url) async {
    final json = await _getJson(url);
    return _extractProperties(json);
  }

  /// Obtiene los habitantes de un planeta buscando en la lista de personas.
  /// swapi.tech no tiene el campo 'residents' en los planetas, así que
  /// buscamos personas cuyo homeworld coincida con el planeta.
  Future<List<Map<String, dynamic>>> getResidentsOfPlanet(
    int planetId, {
    int? maxResidents,
    int maxPeopleToScan = 30,
    int perPage = 10,
  }) async {
    final List<Map<String, dynamic>> residents = [];
    String? url = '$_baseUrl/people?page=1&limit=$perPage';

    // Primero obtenemos la URL del planeta para comparar
    final planet = await getPlanetById(planetId);
    final planetUrl = planet['url'] as String?;

    if (planetUrl == null) return residents;

    int scanned = 0;

    while (url != null && scanned < maxPeopleToScan) {
      final json = await _getJson(url);
      final results = (json['results'] as List).cast<Map<String, dynamic>>();

      for (final personSummary in results) {
        if (scanned >= maxPeopleToScan) {
          break;
        }
        if (maxResidents != null && residents.length >= maxResidents) {
          return residents;
        }

        scanned++;
        final personUrl = personSummary['url'] as String;
        final person = await getByUrl(personUrl);
        final homeworld = person['homeworld'] as String?;

        if (homeworld != null && _sameResourceUrl(homeworld, planetUrl)) {
          residents.add(person);
        }
      }

      url = json['next'] as String?;
    }

    return residents;
  }

  /// Extrae las propiedades del recurso desde la estructura de swapi.tech.
  /// swapi.tech envuelve los datos en result.properties
  Map<String, dynamic> _extractProperties(Map<String, dynamic> json) {
    if (json.containsKey('result')) {
      final result = json['result'] as Map<String, dynamic>;
      if (result.containsKey('properties')) {
        return result['properties'] as Map<String, dynamic>;
      }
    }
    // Fallback: devolver el json tal cual si no tiene la estructura esperada
    return json;
  }

  Future<Map<String, dynamic>> _getJson(String url) async {
    final normalizedUrl = _stripTrailingSlash(url);
    final cached = _cache[normalizedUrl];
    if (cached != null) {
      return cached;
    }

    final uri = Uri.parse(normalizedUrl);

    // Rate limit: reintentos con backoff simple.
    const maxAttempts = 5;
    Duration delay = const Duration(milliseconds: 400);

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw Exception(
            'Respuesta inesperada (no es JSON objeto) en $normalizedUrl',
          );
        }
        _cache[normalizedUrl] = decoded;
        return decoded;
      }

      if (response.statusCode == 429 && attempt < maxAttempts) {
        final retryAfter = response.headers['retry-after'];
        final seconds = retryAfter != null ? int.tryParse(retryAfter) : null;
        final wait = seconds != null ? Duration(seconds: seconds) : delay;
        await Future<void>.delayed(wait);
        delay *= 2;
        continue;
      }

      throw Exception('HTTP ${response.statusCode} al pedir $normalizedUrl');
    }

    // No debería llegar aquí.
    throw Exception(
      'No se pudo pedir $normalizedUrl tras $maxAttempts intentos',
    );
  }

  static String _stripTrailingSlash(String url) {
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }

  static bool _sameResourceUrl(String a, String b) {
    try {
      final ua = Uri.parse(a);
      final ub = Uri.parse(b);
      return _stripTrailingSlash(ua.path) == _stripTrailingSlash(ub.path);
    } on FormatException {
      // Si alguna URL está mal formada, comparamos como strings normalizados.
      return _stripTrailingSlash(a) == _stripTrailingSlash(b);
    }
  }
}

Map<String, dynamic> pickFields(Map<String, dynamic> json, List<String> keys) {
  final out = <String, dynamic>{};
  for (final key in keys) {
    out[key] = json[key];
  }
  return out;
}
