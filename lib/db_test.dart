import 'dart:async';
import 'package:flutter/widgets.dart';
import 'domain/models/dog.dart';
import 'infrastructure/adapters/sqflite_dog_repository.dart';
import 'application/use_cases/manage_dogs_use_case.dart';

void main() async {
  // Evita errores asegurándose de que los bindings de Flutter estén inicializados.
  WidgetsFlutterBinding.ensureInitialized();

  // Configuración de la arquitectura hexagonal
  final repository = SqfliteDogRepository();
  final useCase = ManageDogsUseCase(repository);

  // Crear un Dog
  var fido = const Dog(
    id: 0,
    name: 'Fido',
    age: 35,
  );

  // Inserta un dog en la base de datos
  print('--- Insertando a Fido ---');
  await useCase.addDog(fido);

  // Imprime la lista de dogs (solamente Fido por ahora)
  print('--- Lista de perros inicial ---');
  print(await useCase.listDogs());

  // Actualiza la edad de Fido y lo guarda en la base de datos
  print('--- Actualizando edad de Fido ---');
  fido = Dog(
    id: fido.id,
    name: fido.name,
    age: fido.age + 7,
  );

  await useCase.editDog(fido);

  // Imprime la información de Fido actualizada
  print('--- Lista de perros después de actualizar ---');
  print(await useCase.listDogs());

  // Elimina a Fido de la base de datos
  print('--- Eliminando a Fido ---');
  await useCase.removeDog(fido.id);

  // Imprime la lista de dos (vacía)
  print('--- Lista de perros final ---');
  print(await useCase.listDogs());
}
