import 'package:dart_future_api_4/dart_future_api_4.dart';

Future<void> main() async {
  final swapi = SwapiClient();

  try {
    print('a)');
    await mostrarListadoPlanetas(swapi, maxPlanets: 10);
    print('b)');
    await mostrarHabitantesDePlaneta(
      swapi,
      1,
      maxResidents: 10,
      maxPeopleToScan: 30,
    );
    print('c)');
    await mostrarHomeworldDePersonaje(swapi, 1);
    print('d)');
    await mostrarPeliculaDeVehiculo(swapi, 4);
  } finally {
    swapi.close();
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
