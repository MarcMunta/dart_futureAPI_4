import 'dart:io';

import 'package:dart_future_api_4/dart_future_api_4.dart';

Future<void> main() async {
  final swapi = SwapiClient();

  try {
    await _menuInteractivo(swapi);
  } finally {
    swapi.close();
  }
}

Future<void> _menuInteractivo(SwapiClient swapi) async {
  while (true) {
    stdout.writeln('');
    stdout.writeln('=== Actividad 4 - SWAPI (Future) ===');
    stdout.writeln('a) Listado de planetas');
    stdout.writeln('b) Habitantes de un planeta (por id)');
    stdout.writeln('c) Homeworld de un personaje (por id)');
    stdout.writeln('d) Película de un vehículo (por id)');
    stdout.writeln('x) Salir');

    final opcion = _readLine('Elige opción (a/b/c/d/x): ')?.toLowerCase();
    if (opcion == null || opcion == 'x') {
      stdout.writeln('Saliendo...');
      return;
    }

    try {
      switch (opcion) {
        case 'a':
          final maxPlanets = _readInt('¿Cuántos planetas mostrar? (10): ',
              defaultValue: 10);
          await mostrarListadoPlanetas(swapi, maxPlanets: maxPlanets);
          break;
        case 'b':
          final planetId = _readInt('Id del planeta (ej: 1): ');
          final maxResidents = _readInt('Máx. habitantes a mostrar (10): ',
              defaultValue: 10);
          final maxPeopleToScan =
              _readInt('Máx. personas a escanear (30): ', defaultValue: 30);
          await mostrarHabitantesDePlaneta(
            swapi,
            planetId,
            maxResidents: maxResidents,
            maxPeopleToScan: maxPeopleToScan,
          );
          break;
        case 'c':
          final personId = _readInt('Id del personaje (ej: 1): ');
          await mostrarHomeworldDePersonaje(swapi, personId);
          break;
        case 'd':
          final vehicleId = _readInt('Id del vehículo (ej: 4): ');
          await mostrarPeliculaDeVehiculo(swapi, vehicleId);
          break;
        default:
          stdout.writeln('Opción no válida.');
      }
    } catch (e) {
      stderr.writeln('Error: $e');
    }
  }
}

String? _readLine(String prompt) {
  stdout.write(prompt);
  return stdin.readLineSync();
}

int _readInt(
  String prompt, {
  int? defaultValue,
}) {
  while (true) {
    final raw = _readLine(prompt);

    if (raw == null) {
      if (defaultValue != null) return defaultValue;
      throw Exception('Entrada finalizada (stdin cerrado)');
    }

    final trimmed = raw.trim();
    if (trimmed.isEmpty && defaultValue != null) {
      return defaultValue;
    }

    final parsed = int.tryParse(trimmed);
    if (parsed != null) {
      return parsed;
    }

    stdout.writeln('Introduce un número válido.');
  }
}

Future<void> mostrarListadoPlanetas(
  SwapiClient swapi, {
  int maxPlanets = 10,
}) async {
  final planets = await swapi.getAllPlanets(maxPlanets: maxPlanets);
  for (final p in planets) {
    final fields = pickFields(p, [
      'name',
      'rotation_period',
      'orbital_period',
      'diameter',
      'climate',
    ]);
    print(fields);
  }
}

Future<void> mostrarHabitantesDePlaneta(
  SwapiClient swapi,
  int planetId, {
  int maxResidents = 10,
  int maxPeopleToScan = 30,
}) async {
  final residents = await swapi.getResidentsOfPlanet(
    planetId,
    maxResidents: maxResidents,
    maxPeopleToScan: maxPeopleToScan,
  );

  if (residents.isEmpty) {
    print('No se encontraron habitantes para este planeta');
    return;
  }

  for (final person in residents) {
    final fields = pickFields(person, [
      'name',
      'height',
      'mass',
      'hair_color',
      'skin_color',
    ]);
    print(fields);
  }
}

Future<void> mostrarHomeworldDePersonaje(
  SwapiClient swapi,
  int personId,
) async {
  final person = await swapi.getPersonById(personId);
  final homeworldUrl = person['homeworld'] as String;
  final planet = await swapi.getByUrl(homeworldUrl);
  final fields = pickFields(planet, [
    'name',
    'climate',
    'terrain',
    'population',
    'gravity',
  ]);
  print(fields);
}

Future<void> mostrarPeliculaDeVehiculo(SwapiClient swapi, int vehicleId) async {
  final vehicle = await swapi.getVehicleById(vehicleId);
  final films = (vehicle['films'] as List).cast<String>();

  if (films.isEmpty) {
    return;
  }

  final film = await swapi.getFilmByUrl(films.first);
  final fields = pickFields(film, [
    'title',
    'episode_id',
    'director',
    'producer',
    'release_date',
  ]);
  print(fields);
}
