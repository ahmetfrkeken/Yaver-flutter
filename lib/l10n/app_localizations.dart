import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'Yaver'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerinde yanındaki yardımcın'**
  String get appTagline;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get signUp;

  /// No description provided for @welcomeBack.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin'**
  String get welcomeBack;

  /// No description provided for @createAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get createAccount;

  /// No description provided for @signInSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerine devam etmek için giriş yap.'**
  String get signInSubtitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç saniyede hesabını oluştur.'**
  String get signUpSubtitle;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In tr, this message translates to:
  /// **'ornek@mail.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter'**
  String get passwordHint;

  /// No description provided for @noAccountSignUp.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get noAccountSignUp;

  /// No description provided for @alreadyHaveAccountSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? Giriş yap'**
  String get alreadyHaveAccountSignIn;

  /// No description provided for @invalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi girin'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalı'**
  String get passwordTooShort;

  /// No description provided for @fieldCannotBeEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan boş bırakılamaz'**
  String get fieldCannotBeEmpty;

  /// No description provided for @sessionExpired.
  ///
  /// In tr, this message translates to:
  /// **'Oturumunun süresi doldu, lütfen tekrar giriş yap.'**
  String get sessionExpired;

  /// No description provided for @anErrorOccurred.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu, lütfen tekrar deneyin.'**
  String get anErrorOccurred;

  /// No description provided for @connectionError.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.'**
  String get connectionError;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @myTasks.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerim'**
  String get myTasks;

  /// No description provided for @addTask.
  ///
  /// In tr, this message translates to:
  /// **'Görev ekle'**
  String get addTask;

  /// No description provided for @editTask.
  ///
  /// In tr, this message translates to:
  /// **'Görevi düzenle'**
  String get editTask;

  /// No description provided for @taskTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Ne yapılması gerekiyor?'**
  String get taskTitleHint;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @emptyTasksTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz görev yok'**
  String get emptyTasksTitle;

  /// No description provided for @emptyTasksDescription.
  ///
  /// In tr, this message translates to:
  /// **'İlk görevini eklemek için + düğmesine dokun.'**
  String get emptyTasksDescription;

  /// No description provided for @pendingSection.
  ///
  /// In tr, this message translates to:
  /// **'Yapılacaklar'**
  String get pendingSection;

  /// No description provided for @completedSection.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlananlar'**
  String get completedSection;

  /// Görev listesi üstündeki ilerleme metni
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} görev tamamlandı'**
  String tasksProgress(int done, int total);

  /// No description provided for @deleteTaskConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Bu görev silinsin mi?'**
  String get deleteTaskConfirmation;

  /// No description provided for @taskDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Görev silindi'**
  String get taskDeleted;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @languageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get logout;

  /// No description provided for @logoutConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapmak istediğine emin misin?'**
  String get logoutConfirmation;

  /// No description provided for @taskNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle (isteğe bağlı)'**
  String get taskNoteHint;

  /// No description provided for @dueDate.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih'**
  String get dueDate;

  /// No description provided for @addDueDate.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih ekle'**
  String get addDueDate;

  /// No description provided for @removeDueDate.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihi kaldır'**
  String get removeDueDate;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// No description provided for @priority.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get priority;

  /// No description provided for @priorityLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get priorityHigh;

  /// No description provided for @category.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @noCategory.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get noCategory;

  /// No description provided for @newCategory.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kategori'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriyi düzenle'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In tr, this message translates to:
  /// **'Kategori adı'**
  String get categoryName;

  /// No description provided for @categoryColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get categoryColor;

  /// No description provided for @categories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get categories;

  /// No description provided for @emptyCategoriesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kategori yok'**
  String get emptyCategoriesTitle;

  /// No description provided for @emptyCategoriesDescription.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerini İş, Ev, Okul gibi kategorilere ayırmak için + düğmesine dokun.'**
  String get emptyCategoriesDescription;

  /// No description provided for @deleteCategoryConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori silinsin mi? Görevler silinmez, kategorisiz kalır.'**
  String get deleteCategoryConfirmation;

  /// No description provided for @categoryDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Kategori silindi'**
  String get categoryDeleted;

  /// No description provided for @tags.
  ///
  /// In tr, this message translates to:
  /// **'Etiketler'**
  String get tags;

  /// No description provided for @tagHint.
  ///
  /// In tr, this message translates to:
  /// **'Etiket yaz ve Enter\'a bas'**
  String get tagHint;

  /// No description provided for @tooManyTags.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} etiket eklenebilir'**
  String tooManyTags(int max);

  /// No description provided for @allTasksFilter.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get allTasksFilter;

  /// No description provided for @noTasksForFilterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtreye uyan görev yok'**
  String get noTasksForFilterTitle;

  /// No description provided for @noTasksForFilterDescription.
  ///
  /// In tr, this message translates to:
  /// **'Filtreyi kaldırarak tüm görevleri görebilirsin.'**
  String get noTasksForFilterDescription;

  /// No description provided for @clearFilter.
  ///
  /// In tr, this message translates to:
  /// **'Filtreyi kaldır'**
  String get clearFilter;

  /// No description provided for @assistant.
  ///
  /// In tr, this message translates to:
  /// **'Asistan'**
  String get assistant;

  /// No description provided for @newConversation.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sohbet'**
  String get newConversation;

  /// No description provided for @emptyConversationsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz sohbet yok'**
  String get emptyConversationsTitle;

  /// No description provided for @emptyConversationsDescription.
  ///
  /// In tr, this message translates to:
  /// **'Asistana görev ekletebilir, tarihleri değiştirebilir ya da bu hafta neler olduğunu sorabilirsin.'**
  String get emptyConversationsDescription;

  /// No description provided for @deleteConversationConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Bu sohbet silinsin mi? Görevlerin etkilenmez.'**
  String get deleteConversationConfirmation;

  /// No description provided for @conversationDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet silindi'**
  String get conversationDeleted;

  /// No description provided for @messageHint.
  ///
  /// In tr, this message translates to:
  /// **'Asistana yaz…'**
  String get messageHint;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @assistantTyping.
  ///
  /// In tr, this message translates to:
  /// **'Yazıyor…'**
  String get assistantTyping;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne yapmak istersin?'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyDescription.
  ///
  /// In tr, this message translates to:
  /// **'Bir öneriye dokun ya da kendin yaz.'**
  String get chatEmptyDescription;

  /// No description provided for @chatSuggestionAdd.
  ///
  /// In tr, this message translates to:
  /// **'Yarın saat 10\'da toplantı ekle'**
  String get chatSuggestionAdd;

  /// No description provided for @chatSuggestionWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta neler var?'**
  String get chatSuggestionWeek;

  /// No description provided for @chatSuggestionDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamladığım görevleri listele'**
  String get chatSuggestionDone;

  /// No description provided for @deleteProposalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Silinecek görevler'**
  String get deleteProposalTitle;

  /// No description provided for @deleteProposalConfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Silindi'**
  String get deleteProposalConfirmed;

  /// No description provided for @deleteProposalCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeçildi'**
  String get deleteProposalCancelled;

  /// No description provided for @messageCopied.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj kopyalandı'**
  String get messageCopied;

  /// No description provided for @deleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silinsin mi?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountDescription.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerin, kategorilerin, etiketlerin ve asistan sohbetlerin kalıcı olarak silinir. Bu işlem geri alınamaz.'**
  String get deleteAccountDescription;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için şifreni gir'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı olarak sil'**
  String get deleteAccountConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ve tüm verilerin silindi.'**
  String get accountDeleted;

  /// No description provided for @reminders.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcılar'**
  String get reminders;

  /// No description provided for @remindersDescription.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihi olan görevler için'**
  String get remindersDescription;

  /// No description provided for @reminderDayBefore.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün önce'**
  String get reminderDayBefore;

  /// No description provided for @reminderDueDay.
  ///
  /// In tr, this message translates to:
  /// **'Son gün'**
  String get reminderDueDay;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni kapalı. Hatırlatıcıların gelmesi için telefonun Ayarlar > Yaver > Bildirimler bölümünden izin ver.'**
  String get remindersPermissionDenied;

  /// No description provided for @reminderTodayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün son gün'**
  String get reminderTodayTitle;

  /// No description provided for @reminderTomorrowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yarın son gün'**
  String get reminderTomorrowTitle;

  /// Birden çok görevin hatırlatıcı metni; titles görev başlıkları
  ///
  /// In tr, this message translates to:
  /// **'{count} görev: {titles}'**
  String reminderManyTasks(int count, String titles);

  /// No description provided for @reminderChannelName.
  ///
  /// In tr, this message translates to:
  /// **'Görev hatırlatıcıları'**
  String get reminderChannelName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
