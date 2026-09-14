import '../../domain/entities/family.dart';
import '../services/family_service.dart';

class UpdateFamily {
  final FamilyService service;

  UpdateFamily(this.service);

  Future<void> execute(Family family) {
    return service.saveFamily(family);
  }
}
