import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../health/models/health_model.dart';

/// Loads the saved health alerts shown on the health-notification page.
class HealthNotificationController
    extends AsyncController<List<HealthAlertModel>> {
  HealthNotificationController({
    AsyncLoader<List<HealthAlertModel>>? loader,
  }) : super(
         loader ?? () => AppBindings.production().healthApi.getAlerts(),
       );
}
