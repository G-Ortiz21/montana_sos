import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/app_role.dart';

class RoleCubit extends Cubit<AppRole?> {
  RoleCubit() : super(null);

  void selectRole(AppRole role) => emit(role);
}
