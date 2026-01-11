## Actividad 4 - Future

### 1) ¿Cómo se realiza una petición asíncrona hacia un servidor?

En Dart, una petición HTTP es asíncrona porque el programa no se queda bloqueado esperando la respuesta: se devuelve un `Future` y se espera con `await` (o con `then`). Normalmente se usa una función `async` y se maneja el resultado cuando llega.

Ejemplo 1 (async/await):

```dart
final response = await http.get(Uri.parse('https://swapi.dev/api/planets/'));
```

Ejemplo 2 (then/catchError):

```dart
http
	.get(Uri.parse('https://swapi.dev/api/people/1/'))
	.then((r) => print(r.body))
	.catchError((e) => print(e));
```

### 2) Uso de API (SWAPI)

Se implementan las consultas pedidas:

a) Listado de planetas.

b) Listado de habitantes de un planeta pasando su id.

c) Dado un personaje, obtener información de su planeta a través de `homeworld`.

d) Dado un vehículo, obtener información de la película donde apareció.

En cada petición se muestran al menos 5 parámetros.
