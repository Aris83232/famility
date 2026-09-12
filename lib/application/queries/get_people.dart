import '../../domain/entities/person.dart';
import '../services/person_service.dart';

class GetPeople {
  final PersonService service;

  GetPeople(this.service);

  Future<List<Person>> execute(String familyId, {bool includeDeleted = false}) {
    return service.getPeople(familyId, includeDeleted: includeDeleted);
  }
}
