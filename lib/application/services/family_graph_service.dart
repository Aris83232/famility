import '../../domain/entities/family_graph.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/partner_relationship_repository.dart';

class FamilyGraphService {
  final PersonRepository personRepository;
  final ParentRelationshipRepository parentRepository;
  final PartnerRelationshipRepository partnerRepository;

  const FamilyGraphService(
    this.personRepository,
    this.parentRepository,
    this.partnerRepository,
  );

  Future<FamilyGraph> getGraph(String familyId) async {
    final people = await personRepository.getByFamilyId(familyId);

    final parentRelationships = await parentRepository.getByFamilyId(familyId);

    final partnerRelationships = await partnerRepository.getByFamilyId(
      familyId,
    );

    return FamilyGraph(
      familyId: familyId,
      people: people,
      parentRelationships: parentRelationships,
      partnerRelationships: partnerRelationships,
    );
  }
}
