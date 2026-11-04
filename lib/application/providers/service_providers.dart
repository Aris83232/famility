import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/person_validator.dart';
import '../../domain/services/relationship_validator.dart';

import '../commands/create_family.dart';
import '../commands/update_family.dart';
import '../commands/delete_family.dart';
import '../commands/restore_family.dart';

import '../commands/create_person.dart';
import '../commands/update_person.dart';
import '../commands/delete_person.dart';
import '../commands/restore_person.dart';

import '../commands/create_parent_relationship.dart';
import '../commands/update_parent_relationship.dart';
import '../commands/delete_parent_relationship.dart';
import '../commands/restore_parent_relationship.dart';

import '../commands/create_partner_relationship.dart';
import '../commands/update_partner_relationship.dart';
import '../commands/delete_partner_relationship.dart';
import '../commands/restore_partner_relationship.dart';

import '../commands/create_relationship_event.dart';
import '../commands/update_relationship_event.dart';
import '../commands/delete_relationship_event.dart';

import '../queries/get_family.dart';
import '../queries/get_families.dart';

import '../queries/get_person.dart';
import '../queries/get_people.dart';

import '../queries/get_parent_relationship.dart';
import '../queries/get_parent_relationships.dart';

import '../queries/get_partner_relationship.dart';
import '../queries/get_partner_relationships.dart';

import '../queries/get_relationship_event.dart';
import '../queries/get_relationship_events.dart';

import '../services/activity_history_service.dart';
import '../services/family_service.dart';
import '../services/person_service.dart';
import '../services/parent_relationship_service.dart';
import '../services/partner_relationship_service.dart';
import '../services/relationship_event_service.dart';

import 'repository_providers.dart';

// -----------------------------------------------------------------------------
// Validators
// -----------------------------------------------------------------------------

final personValidatorProvider = Provider<PersonValidator>((ref) {
  return const PersonValidator();
});

// -----------------------------------------------------------------------------
// Activity History
// -----------------------------------------------------------------------------

final activityHistoryServiceProvider = Provider<ActivityHistoryService>((ref) {
  return ActivityHistoryService(ref.watch(historyRepositoryProvider));
});

// -----------------------------------------------------------------------------
// Core Services
// -----------------------------------------------------------------------------

final personServiceProvider = Provider<PersonService>((ref) {
  return PersonService(
    ref.watch(personRepositoryProvider),
    validator: ref.watch(personValidatorProvider),
    history: ref.watch(activityHistoryServiceProvider),
  );
});

final familyServiceProvider = Provider<FamilyService>((ref) {
  return FamilyService(
    ref.watch(familyRepositoryProvider),
    history: ref.watch(activityHistoryServiceProvider),
  );
});

final parentRelationshipServiceProvider = Provider<ParentRelationshipService>((
  ref,
) {
  return ParentRelationshipService(
    ref.watch(parentRelationshipRepositoryProvider),
    ref.watch(personRepositoryProvider),
    history: ref.watch(activityHistoryServiceProvider),
  );
});

final partnerRelationshipServiceProvider = Provider<PartnerRelationshipService>(
  (ref) {
    return PartnerRelationshipService(
      ref.watch(partnerRelationshipRepositoryProvider),
      ref.watch(personRepositoryProvider),
      validator: const RelationshipValidator(),
      history: ref.watch(activityHistoryServiceProvider),
    );
  },
);

final relationshipEventServiceProvider = Provider<RelationshipEventService>((
  ref,
) {
  return RelationshipEventService(
    ref.watch(relationshipEventRepositoryProvider),
    parentRepository: ref.watch(parentRelationshipRepositoryProvider),
    partnerRepository: ref.watch(partnerRelationshipRepositoryProvider),
    history: ref.watch(activityHistoryServiceProvider),
  );
});

// -----------------------------------------------------------------------------
// Person Commands and Queries
// -----------------------------------------------------------------------------

final createPersonProvider = Provider<CreatePerson>((ref) {
  return CreatePerson(ref.watch(personServiceProvider));
});

final updatePersonProvider = Provider<UpdatePerson>((ref) {
  return UpdatePerson(ref.watch(personServiceProvider));
});

final deletePersonProvider = Provider<DeletePerson>((ref) {
  return DeletePerson(ref.watch(personServiceProvider));
});

final restorePersonProvider = Provider<RestorePerson>((ref) {
  return RestorePerson(ref.watch(personServiceProvider));
});

final getPersonProvider = Provider<GetPerson>((ref) {
  return GetPerson(ref.watch(personServiceProvider));
});

final getPeopleProvider = Provider<GetPeople>((ref) {
  return GetPeople(ref.watch(personServiceProvider));
});

// -----------------------------------------------------------------------------
// Family Commands and Queries
// -----------------------------------------------------------------------------

final createFamilyProvider = Provider<CreateFamily>((ref) {
  return CreateFamily(ref.watch(familyServiceProvider));
});

final updateFamilyProvider = Provider<UpdateFamily>((ref) {
  return UpdateFamily(ref.watch(familyServiceProvider));
});

final deleteFamilyProvider = Provider<DeleteFamily>((ref) {
  return DeleteFamily(ref.watch(familyServiceProvider));
});

final restoreFamilyProvider = Provider<RestoreFamily>((ref) {
  return RestoreFamily(ref.watch(familyServiceProvider));
});

final getFamilyProvider = Provider<GetFamily>((ref) {
  return GetFamily(ref.watch(familyServiceProvider));
});

final getFamiliesProvider = Provider<GetFamilies>((ref) {
  return GetFamilies(ref.watch(familyServiceProvider));
});

// -----------------------------------------------------------------------------
// Parent Relationship Commands and Queries
// -----------------------------------------------------------------------------

final createParentRelationshipProvider = Provider<CreateParentRelationship>((
  ref,
) {
  return CreateParentRelationship(ref.watch(parentRelationshipServiceProvider));
});

final updateParentRelationshipProvider = Provider<UpdateParentRelationship>((
  ref,
) {
  return UpdateParentRelationship(ref.watch(parentRelationshipServiceProvider));
});

final deleteParentRelationshipProvider = Provider<DeleteParentRelationship>((
  ref,
) {
  return DeleteParentRelationship(ref.watch(parentRelationshipServiceProvider));
});

final restoreParentRelationshipProvider = Provider<RestoreParentRelationship>((
  ref,
) {
  return RestoreParentRelationship(
    ref.watch(parentRelationshipServiceProvider),
  );
});

final getParentRelationshipProvider = Provider<GetParentRelationship>((ref) {
  return GetParentRelationship(ref.watch(parentRelationshipServiceProvider));
});

final getParentRelationshipsProvider = Provider<GetParentRelationships>((ref) {
  return GetParentRelationships(ref.watch(parentRelationshipServiceProvider));
});

// -----------------------------------------------------------------------------
// Partner Relationship Commands and Queries
// -----------------------------------------------------------------------------

final createPartnerRelationshipProvider = Provider<CreatePartnerRelationship>((
  ref,
) {
  return CreatePartnerRelationship(
    ref.watch(partnerRelationshipServiceProvider),
  );
});

final updatePartnerRelationshipProvider = Provider<UpdatePartnerRelationship>((
  ref,
) {
  return UpdatePartnerRelationship(
    ref.watch(partnerRelationshipServiceProvider),
  );
});

final deletePartnerRelationshipProvider = Provider<DeletePartnerRelationship>((
  ref,
) {
  return DeletePartnerRelationship(
    ref.watch(partnerRelationshipServiceProvider),
  );
});

final restorePartnerRelationshipProvider = Provider<RestorePartnerRelationship>(
  (ref) {
    return RestorePartnerRelationship(
      ref.watch(partnerRelationshipServiceProvider),
    );
  },
);

final getPartnerRelationshipProvider = Provider<GetPartnerRelationship>((ref) {
  return GetPartnerRelationship(ref.watch(partnerRelationshipServiceProvider));
});

final getPartnerRelationshipsProvider = Provider<GetPartnerRelationships>((
  ref,
) {
  return GetPartnerRelationships(ref.watch(partnerRelationshipServiceProvider));
});

// -----------------------------------------------------------------------------
// Relationship Event Commands and Queries
// -----------------------------------------------------------------------------

final createRelationshipEventProvider = Provider<CreateRelationshipEvent>((
  ref,
) {
  return CreateRelationshipEvent(ref.watch(relationshipEventServiceProvider));
});

final updateRelationshipEventProvider = Provider<UpdateRelationshipEvent>((
  ref,
) {
  return UpdateRelationshipEvent(ref.watch(relationshipEventServiceProvider));
});

final deleteRelationshipEventProvider = Provider<DeleteRelationshipEvent>((
  ref,
) {
  return DeleteRelationshipEvent(ref.watch(relationshipEventServiceProvider));
});

final getRelationshipEventProvider = Provider<GetRelationshipEvent>((ref) {
  return GetRelationshipEvent(ref.watch(relationshipEventServiceProvider));
});

final getRelationshipEventsProvider = Provider<GetRelationshipEvents>((ref) {
  return GetRelationshipEvents(ref.watch(relationshipEventServiceProvider));
});
