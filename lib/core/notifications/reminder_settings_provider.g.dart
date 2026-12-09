// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Profildeki hatırlatıcı ayarları. Değişince kayıt edilir ve hatırlatıcılar yeniden kurulur.

@ProviderFor(ReminderSettingsNotifier)
final reminderSettingsProvider = ReminderSettingsNotifierProvider._();

/// Profildeki hatırlatıcı ayarları. Değişince kayıt edilir ve hatırlatıcılar yeniden kurulur.
final class ReminderSettingsNotifierProvider
    extends $NotifierProvider<ReminderSettingsNotifier, ReminderSettings> {
  /// Profildeki hatırlatıcı ayarları. Değişince kayıt edilir ve hatırlatıcılar yeniden kurulur.
  ReminderSettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSettingsNotifierHash();

  @$internal
  @override
  ReminderSettingsNotifier create() => ReminderSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderSettings>(value),
    );
  }
}

String _$reminderSettingsNotifierHash() =>
    r'b0feadf4893f84991cf3a13320f13a73f5127cd0';

/// Profildeki hatırlatıcı ayarları. Değişince kayıt edilir ve hatırlatıcılar yeniden kurulur.

abstract class _$ReminderSettingsNotifier extends $Notifier<ReminderSettings> {
  ReminderSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReminderSettings, ReminderSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReminderSettings, ReminderSettings>,
              ReminderSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
