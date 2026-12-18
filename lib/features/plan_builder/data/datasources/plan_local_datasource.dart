import '../../../../bootstrap.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/training_plan.dart';
import '../models/training_plan_model.dart';

class PlanLocalDatasource {
  final HiveService _hive;
  PlanLocalDatasource(this._hive);

  TrainingPlan? active() {
    final box = _hive.plansBox;
    final id = box.get(StorageKeys.activePlanId) as String?;
    if (id == null) return null;
    return _hive.get<TrainingPlan?>(id, box, (j) {
      final map = j as Map<String, dynamic>;
      if (((map['v'] as num?)?.toInt() ?? 1) > TrainingPlanModel.version) {
        appLog.w('[plans] plan $id was saved by a newer app version');
        return null;
      }
      return TrainingPlanModel.fromJson(map);
    });
  }

  Future<void> saveActive(TrainingPlan plan) async {
    final box = _hive.plansBox;
    await _hive.put(plan.id, TrainingPlanModel.toJson(plan), box);
    await box.put(StorageKeys.activePlanId, plan.id);
  }

  Future<void> deleteActive() async {
    final box = _hive.plansBox;
    final id = box.get(StorageKeys.activePlanId) as String?;
    if (id != null) await _hive.delete(id, box);
    await box.delete(StorageKeys.activePlanId);
  }
}
