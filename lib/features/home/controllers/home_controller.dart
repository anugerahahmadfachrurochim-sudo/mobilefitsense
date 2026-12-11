import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/home_repository.dart';
import '../models/home_model.dart';

class HomeController extends AsyncController<HomeModel> {
  HomeController({AsyncLoader<HomeModel>? loader, HomeRepository? repository})
    : super(
        loader ??
            (repository ?? AppBindings.production().homeRepository).getHome,
      );
}
