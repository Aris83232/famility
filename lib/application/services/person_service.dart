import '../../core/result/validation_result.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/person_validator.dart';
import 'activity_history_service.dart';

class PersonService {
  final PersonRepository repository;
  final PersonValidator validator;
  final ActivityHistoryService? history;

  PersonService(
    this.repository, {
    this.validator = const PersonValidator(),
    this.history,
  });

  Future<Person?> getPerson(String personId, {bool includeDeleted = false}) {
    return repository.getById(personId, includeDeleted: includeDeleted);
  }

  Future<List<Person>> getPeople(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return repository.getByFamilyId(familyId, includeDeleted: includeDeleted);
  }

  Future<ValidationResult> validatePerson(Person person) async {
    return validator.validate(person);
  }

  Future<ValidationResult> savePerson(Person person) async {
    final validation = validator.validate(person);

    if (!validation.isValid) {
      return validation;
    }

    final existing = await repository.getById(person.id, includeDeleted: true);

    await repository.save(person);

    await history?.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: person.familyId,
      action: existing == null ? HistoryAction.created : HistoryAction.updated,
      entityType: HistoryEntityType.person,
      entityId: person.id,
      title: existing == null ? 'Person added' : 'Person updated',
      description: person.name,
      personId: person.id,
    );

    return validation;
  }

  Future<void> deletePerson(String personId) async {
    final person = await repository.getById(personId, includeDeleted: true);

    await repository.softDelete(personId);

    if (person != null && !person.isDeleted) {
      await history?.record(
        id: 'history_${DateTime.now().microsecondsSinceEpoch}',
        familyId: person.familyId,
        action: HistoryAction.deleted,
        entityType: HistoryEntityType.person,
        entityId: personId,
        title: 'Person deleted',
        description: person.name,
        personId: personId,
      );
    }
  }

  Future<void> restorePerson(String personId) async {
    final person = await repository.getById(personId, includeDeleted: true);

    await repository.restore(personId);

    if (person != null && person.isDeleted) {
      await history?.record(
        id: 'history_${DateTime.now().microsecondsSinceEpoch}',
        familyId: person.familyId,
        action: HistoryAction.restored,
        entityType: HistoryEntityType.person,
        entityId: personId,
        title: 'Person restored',
        description: person.name,
        personId: personId,
      );
    }
  }
}
