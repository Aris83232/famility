import '../entities/partner_relationship.dart';

class PartnerGroup {
  final String firstPersonId;
  final String secondPersonId;

  final List<PartnerRelationship> relationships;

  PartnerGroup({
    required this.firstPersonId,
    required this.secondPersonId,
    required List<PartnerRelationship> relationships,
  }) : relationships = List.unmodifiable(relationships);

  List<String> get personIds =>
      List.unmodifiable([firstPersonId, secondPersonId]);

  int get relationshipCount => relationships.length;

  bool containsPerson(String personId) {
    return firstPersonId == personId || secondPersonId == personId;
  }

  String? otherPersonId(String personId) {
    if (personId == firstPersonId) {
      return secondPersonId;
    }

    if (personId == secondPersonId) {
      return firstPersonId;
    }

    return null;
  }
}
