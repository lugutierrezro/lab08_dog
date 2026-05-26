import '../../domain/models/dog.dart';
import '../../domain/ports/dog_repository.dart';

class ManageDogsUseCase {
  final DogRepository repository;

  const ManageDogsUseCase(this.repository);

  // Inserta un perro
  Future<void> addDog(Dog dog) => repository.insert(dog);

  // Lista todos los perros
  Future<List<Dog>> listDogs() => repository.getAll();

  // Edita la información de un perro
  Future<void> editDog(Dog dog) => repository.update(dog);

  // Elimina un perro por su ID
  Future<void> removeDog(int id) => repository.delete(id);

  // Calcula la edad promedio de los perros en el listado
  double calculateAverageAge(List<Dog> dogs) {
    if (dogs.isEmpty) return 0.0;
    return dogs.map((d) => d.age).reduce((a, b) => a + b) / dogs.length;
  }
}
