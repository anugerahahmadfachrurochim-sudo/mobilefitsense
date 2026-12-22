import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/notification_repository.dart';
import '../models/notification_feed.dart';

/// Loads the server inbox and can mark it read, backing the notification
/// controls page.
class NotificationControlsController extends AsyncController<NotificationFeed> {
  NotificationControlsController({
    AsyncLoader<NotificationFeed>? loader,
    NotificationRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () =>
                 (repository ?? AppBindings.production().notificationRepository)
                     .list(),
       );

  final NotificationRepository? _repository;

  Future<void> markAllRead() async {
    final repository =
        _repository ?? AppBindings.production().notificationRepository;
    await repository.markAllRead();
    await load();
  }
}
