// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Yaver';

  @override
  String get appTagline => 'Görevlerinde yanındaki yardımcın';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get welcomeBack => 'Tekrar hoş geldin';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get signInSubtitle => 'Görevlerine devam etmek için giriş yap.';

  @override
  String get signUpSubtitle => 'Birkaç saniyede hesabını oluştur.';

  @override
  String get email => 'E-posta';

  @override
  String get emailHint => 'ornek@mail.com';

  @override
  String get password => 'Şifre';

  @override
  String get passwordHint => 'En az 8 karakter';

  @override
  String get noAccountSignUp => 'Hesabın yok mu? Kayıt ol';

  @override
  String get alreadyHaveAccountSignIn => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi girin';

  @override
  String get passwordTooShort => 'Şifre en az 8 karakter olmalı';

  @override
  String get fieldCannotBeEmpty => 'Bu alan boş bırakılamaz';

  @override
  String get sessionExpired =>
      'Oturumunun süresi doldu, lütfen tekrar giriş yap.';

  @override
  String get anErrorOccurred => 'Bir hata oluştu, lütfen tekrar deneyin.';

  @override
  String get connectionError =>
      'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get myTasks => 'Görevlerim';

  @override
  String get addTask => 'Görev ekle';

  @override
  String get editTask => 'Görevi düzenle';

  @override
  String get taskTitleHint => 'Ne yapılması gerekiyor?';

  @override
  String get add => 'Ekle';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get delete => 'Sil';

  @override
  String get emptyTasksTitle => 'Henüz görev yok';

  @override
  String get emptyTasksDescription =>
      'İlk görevini eklemek için + düğmesine dokun.';

  @override
  String get pendingSection => 'Yapılacaklar';

  @override
  String get completedSection => 'Tamamlananlar';

  @override
  String tasksProgress(int done, int total) {
    return '$done/$total görev tamamlandı';
  }

  @override
  String get deleteTaskConfirmation => 'Bu görev silinsin mi?';

  @override
  String get taskDeleted => 'Görev silindi';

  @override
  String get profile => 'Profil';

  @override
  String get language => 'Dil';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get logoutConfirmation => 'Çıkış yapmak istediğine emin misin?';
}
