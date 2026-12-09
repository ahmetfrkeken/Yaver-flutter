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

  @override
  String get taskNoteHint => 'Not ekle (isteğe bağlı)';

  @override
  String get dueDate => 'Son tarih';

  @override
  String get addDueDate => 'Son tarih ekle';

  @override
  String get removeDueDate => 'Son tarihi kaldır';

  @override
  String get today => 'Bugün';

  @override
  String get tomorrow => 'Yarın';

  @override
  String get yesterday => 'Dün';

  @override
  String get priority => 'Öncelik';

  @override
  String get priorityLow => 'Düşük';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityHigh => 'Yüksek';

  @override
  String get category => 'Kategori';

  @override
  String get noCategory => 'Yok';

  @override
  String get newCategory => 'Yeni kategori';

  @override
  String get editCategory => 'Kategoriyi düzenle';

  @override
  String get categoryName => 'Kategori adı';

  @override
  String get categoryColor => 'Renk';

  @override
  String get categories => 'Kategoriler';

  @override
  String get emptyCategoriesTitle => 'Henüz kategori yok';

  @override
  String get emptyCategoriesDescription =>
      'Görevlerini İş, Ev, Okul gibi kategorilere ayırmak için + düğmesine dokun.';

  @override
  String get deleteCategoryConfirmation =>
      'Bu kategori silinsin mi? Görevler silinmez, kategorisiz kalır.';

  @override
  String get categoryDeleted => 'Kategori silindi';

  @override
  String get tags => 'Etiketler';

  @override
  String get tagHint => 'Etiket yaz ve Enter\'a bas';

  @override
  String tooManyTags(int max) {
    return 'En fazla $max etiket eklenebilir';
  }

  @override
  String get allTasksFilter => 'Tümü';

  @override
  String get noTasksForFilterTitle => 'Bu filtreye uyan görev yok';

  @override
  String get noTasksForFilterDescription =>
      'Filtreyi kaldırarak tüm görevleri görebilirsin.';

  @override
  String get clearFilter => 'Filtreyi kaldır';

  @override
  String get assistant => 'Asistan';

  @override
  String get newConversation => 'Yeni sohbet';

  @override
  String get emptyConversationsTitle => 'Henüz sohbet yok';

  @override
  String get emptyConversationsDescription =>
      'Asistana görev ekletebilir, tarihleri değiştirebilir ya da bu hafta neler olduğunu sorabilirsin.';

  @override
  String get deleteConversationConfirmation =>
      'Bu sohbet silinsin mi? Görevlerin etkilenmez.';

  @override
  String get conversationDeleted => 'Sohbet silindi';

  @override
  String get messageHint => 'Asistana yaz…';

  @override
  String get send => 'Gönder';

  @override
  String get assistantTyping => 'Yazıyor…';

  @override
  String get chatEmptyTitle => 'Ne yapmak istersin?';

  @override
  String get chatEmptyDescription => 'Bir öneriye dokun ya da kendin yaz.';

  @override
  String get chatSuggestionAdd => 'Yarın saat 10\'da toplantı ekle';

  @override
  String get chatSuggestionWeek => 'Bu hafta neler var?';

  @override
  String get chatSuggestionDone => 'Tamamladığım görevleri listele';

  @override
  String get deleteProposalTitle => 'Silinecek görevler';

  @override
  String get deleteProposalConfirmed => 'Silindi';

  @override
  String get deleteProposalCancelled => 'Vazgeçildi';

  @override
  String get messageCopied => 'Mesaj kopyalandı';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountTitle => 'Hesabın silinsin mi?';

  @override
  String get deleteAccountDescription =>
      'Görevlerin, kategorilerin, etiketlerin ve asistan sohbetlerin kalıcı olarak silinir. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountPasswordLabel => 'Onaylamak için şifreni gir';

  @override
  String get deleteAccountConfirm => 'Kalıcı olarak sil';

  @override
  String get accountDeleted => 'Hesabın ve tüm verilerin silindi.';

  @override
  String get reminders => 'Hatırlatıcılar';

  @override
  String get remindersDescription => 'Son tarihi olan görevler için';

  @override
  String get reminderDayBefore => 'Bir gün önce';

  @override
  String get reminderDueDay => 'Son gün';

  @override
  String get remindersPermissionDenied =>
      'Bildirim izni kapalı. Hatırlatıcıların gelmesi için telefonun Ayarlar > Yaver > Bildirimler bölümünden izin ver.';

  @override
  String get reminderTodayTitle => 'Bugün son gün';

  @override
  String get reminderTomorrowTitle => 'Yarın son gün';

  @override
  String reminderManyTasks(int count, String titles) {
    return '$count görev: $titles';
  }

  @override
  String get reminderChannelName => 'Görev hatırlatıcıları';
}
