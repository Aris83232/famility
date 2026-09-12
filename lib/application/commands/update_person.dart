import '../../core/result/validation_result.dart';
import '../../domain/entities/person.dart';
import '../services/person_service.dart';

class UpdatePerson {
  final PersonService service;

  UpdatePerson(this.service);

  Future<ValidationResult> execute(Person person) {
    return service.savePerson(person);
  }
}
