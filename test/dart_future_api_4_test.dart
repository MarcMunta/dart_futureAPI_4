import 'package:test/test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:dart_future_api_4/dart_future_api_4.dart';

void main() {
  test('pickFields devuelve solo las claves pedidas', () {
    final json = {'name': 'Tatooine', 'climate': 'arid', 'diameter': '10465'};
    final picked = pickFields(json, ['name', 'diameter']);
    expect(picked, {'name': 'Tatooine', 'diameter': '10465'});
  });

  test('SwapiClient extrae result.properties correctamente', () async {
    final client = MockClient((request) async {
      return http.Response(
        '{"message":"ok","result":{"properties":{"name":"Tatooine","url":"https://www.swapi.tech/api/planets/1"}}}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final swapi = SwapiClient(
      client: client,
      baseUrl: 'https://swapi.tech/api',
    );
    final planet = await swapi.getPlanetById(1);
    expect(planet['name'], 'Tatooine');
    expect(planet['url'], 'https://www.swapi.tech/api/planets/1');
    swapi.close();
  });

  test('SwapiClient reintenta cuando recibe 429', () async {
    int calls = 0;
    final client = MockClient((request) async {
      calls++;
      if (calls == 1) {
        return http.Response('', 429, headers: {'retry-after': '0'});
      }
      return http.Response(
        '{"message":"ok","result":{"properties":{"name":"Tatooine","url":"https://www.swapi.tech/api/planets/1"}}}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final swapi = SwapiClient(
      client: client,
      baseUrl: 'https://swapi.tech/api',
    );
    final planet = await swapi.getPlanetById(1);
    expect(planet['name'], 'Tatooine');
    expect(calls, 2);
    swapi.close();
  });

  test('SwapiClient cachea respuestas por URL', () async {
    int calls = 0;
    final client = MockClient((request) async {
      calls++;
      return http.Response(
        '{"message":"ok","result":{"properties":{"name":"Tatooine","url":"https://www.swapi.tech/api/planets/1"}}}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final swapi = SwapiClient(
      client: client,
      baseUrl: 'https://swapi.tech/api',
    );
    await swapi.getPlanetById(1);
    await swapi.getPlanetById(1);
    expect(calls, 1);
    swapi.close();
  });
}
