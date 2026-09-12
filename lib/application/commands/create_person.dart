import '../../core/result/validation_result.dart';
import '../../domain/entities/person.dart';
import '../services/person_service.dart';

class CreatePerson {
  final PersonService service;

  CreatePerson(this.service);

  Future<ValidationResult> execute(Person person) {
    return service.savePerson(person);
  }
}
