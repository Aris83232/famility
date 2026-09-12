import '../services/person_service.dart';

class DeletePerson {
  final PersonService service;

  DeletePerson(this.service);

  Future<void> execute(String personId) {
    return service.deletePerson(personId);
  }
}
