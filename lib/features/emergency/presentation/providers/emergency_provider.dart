import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/emergency_local_datasource.dart';
import '../../data/datasources/emergency_remote_datasource.dart';
import '../../data/models/emergency_info_model.dart';
import '../../data/models/emergency_contact_model.dart';
import '../../data/repositories/emergency_repository.dart';

final emergencyLocalDatasourceProvider = Provider((ref) => EmergencyLocalDatasource());
final emergencyRemoteDatasourceProvider = Provider((ref) => EmergencyRemoteDatasource());

final emergencyRepositoryProvider = Provider((ref) {
  return EmergencyRepository(
    localDatasource: ref.watch(emergencyLocalDatasourceProvider),
    remoteDatasource: ref.watch(emergencyRemoteDatasourceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
  );
});

final emergencyProvider = StateNotifierProvider<EmergencyNotifier, AsyncValue<EmergencyInfo>>((ref) {
  return EmergencyNotifier(ref.watch(emergencyRepositoryProvider));
});

class EmergencyNotifier extends StateNotifier<AsyncValue<EmergencyInfo>> {
  final EmergencyRepository _repository;

  EmergencyNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadEmergencyInfo();
  }

  Future<void> loadEmergencyInfo() async {
    state = const AsyncValue.loading();
    try {
      final info = await _repository.getEmergencyInfo();
      state = AsyncValue.data(info);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateEmergencyInfo(EmergencyInfo info) async {
    try {
      final updated = await _repository.saveEmergencyInfo(info);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addContact(EmergencyContact contact) async {
    state.whenData((info) async {
      final updatedContacts = List<EmergencyContact>.from(info.contacts)..add(contact);
      final updated = info.copyWith(contacts: updatedContacts);
      await updateEmergencyInfo(updated);
    });
  }

  Future<void> updateContact(EmergencyContact contact) async {
    state.whenData((info) async {
      final updatedContacts = info.contacts.map((c) {
        return c.id == contact.id ? contact : c;
      }).toList();
      final updated = info.copyWith(contacts: updatedContacts);
      await updateEmergencyInfo(updated);
    });
  }

  Future<void> deleteContact(String contactId) async {
    state.whenData((info) async {
      final updatedContacts = info.contacts.where((c) => c.id != contactId).toList();
      final updated = info.copyWith(contacts: updatedContacts);
      await updateEmergencyInfo(updated);
    });
  }
}
