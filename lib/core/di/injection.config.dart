// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/assistant/data/assistant_repository.dart' as _i84;
import '../../features/auth/data/auth_repository.dart' as _i726;
import '../../features/categories/data/categories_repository.dart' as _i113;
import '../../features/tasks/data/tasks_repository.dart' as _i590;
import '../network/api_client.dart' as _i557;
import '../network/auth_interceptor.dart' as _i908;
import '../notifications/reminder_service.dart' as _i696;
import 'network_module.dart' as _i567;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    gh.factory<_i908.AuthInterceptor>(() => _i908.AuthInterceptor());
    gh.lazySingleton<_i696.ReminderService>(() => _i696.ReminderService());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(gh<_i908.AuthInterceptor>()),
    );
    gh.lazySingleton<_i557.ApiClient>(() => _i557.ApiClient(gh<_i361.Dio>()));
    gh.lazySingleton<_i84.AssistantRepository>(
      () => _i84.AssistantRepository(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i726.AuthRepository>(
      () => _i726.AuthRepository(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i113.CategoriesRepository>(
      () => _i113.CategoriesRepository(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i590.TasksRepository>(
      () => _i590.TasksRepository(gh<_i557.ApiClient>()),
    );
    return this;
  }
}

class _$NetworkModule extends _i567.NetworkModule {}
