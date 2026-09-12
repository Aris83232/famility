import '../../domain/entities/person.dart';
import '../services/person_service.dart';

class GetPerson {
  final PersonService service;

  GetPerson(this.service);

  Future<Person?> execute(String personId, {bool includeDeleted = false}) {
    return service.getPerson(personId, includeDeleted: includeDeleted);
  }
}
