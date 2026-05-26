import '../models/dog.dart';

abstract class DogRepository {
  Future<void> insert(Dog dog);
  Future<List<Dog>> getAll();
  Future<void> update(Dog dog);
  Future<void> delete(int id);
}
