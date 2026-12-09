// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Yaver';

  @override
  String get appTagline => 'Your aide for every task';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get createAccount => 'Create account';

  @override
  String get signInSubtitle => 'Sign in to continue with your tasks.';

  @override
  String get signUpSubtitle => 'Create your account in seconds.';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'name@mail.com';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get noAccountSignUp => 'Don\'t have an account? Sign up';

  @override
  String get alreadyHaveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get fieldCannotBeEmpty => 'This field cannot be empty';

  @override
  String get sessionExpired =>
      'Your session has expired, please sign in again.';

  @override
  String get anErrorOccurred => 'Something went wrong, please try again.';

  @override
  String get connectionError =>
      'Couldn\'t reach the server. Check your internet connection.';

  @override
  String get retry => 'Try again';

  @override
  String get myTasks => 'My Tasks';

  @override
  String get addTask => 'Add task';

  @override
  String get editTask => 'Edit task';

  @override
  String get taskTitleHint => 'What needs to be done?';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get emptyTasksTitle => 'No tasks yet';

  @override
  String get emptyTasksDescription =>
      'Tap the + button to add your first task.';

  @override
  String get pendingSection => 'To do';

  @override
  String get completedSection => 'Completed';

  @override
  String tasksProgress(int done, int total) {
    return '$done/$total tasks completed';
  }

  @override
  String get deleteTaskConfirmation => 'Delete this task?';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get logout => 'Log Out';

  @override
  String get logoutConfirmation => 'Are you sure you want to log out?';

  @override
  String get taskNoteHint => 'Add a note (optional)';

  @override
  String get dueDate => 'Due date';

  @override
  String get addDueDate => 'Add due date';

  @override
  String get removeDueDate => 'Remove due date';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get priority => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityHigh => 'High';

  @override
  String get category => 'Category';

  @override
  String get noCategory => 'None';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryColor => 'Color';

  @override
  String get categories => 'Categories';

  @override
  String get emptyCategoriesTitle => 'No categories yet';

  @override
  String get emptyCategoriesDescription =>
      'Tap + to group your tasks into categories like Work, Home or School.';

  @override
  String get deleteCategoryConfirmation =>
      'Delete this category? Its tasks are kept without a category.';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get tags => 'Tags';

  @override
  String get tagHint => 'Type a tag and press Enter';

  @override
  String tooManyTags(int max) {
    return 'You can add up to $max tags';
  }

  @override
  String get allTasksFilter => 'All';

  @override
  String get noTasksForFilterTitle => 'No tasks match this filter';

  @override
  String get noTasksForFilterDescription =>
      'Clear the filter to see all your tasks.';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get assistant => 'Assistant';

  @override
  String get newConversation => 'New chat';

  @override
  String get emptyConversationsTitle => 'No chats yet';

  @override
  String get emptyConversationsDescription =>
      'Ask the assistant to add tasks, change dates or tell you what\'s on this week.';

  @override
  String get deleteConversationConfirmation =>
      'Delete this chat? Your tasks won\'t be affected.';

  @override
  String get conversationDeleted => 'Chat deleted';

  @override
  String get messageHint => 'Message the assistant…';

  @override
  String get send => 'Send';

  @override
  String get assistantTyping => 'Typing…';

  @override
  String get chatEmptyTitle => 'What would you like to do?';

  @override
  String get chatEmptyDescription => 'Tap a suggestion or write your own.';

  @override
  String get chatSuggestionAdd => 'Add a meeting tomorrow at 10';

  @override
  String get chatSuggestionWeek => 'What\'s on this week?';

  @override
  String get chatSuggestionDone => 'List my completed tasks';

  @override
  String get deleteProposalTitle => 'Tasks to delete';

  @override
  String get deleteProposalConfirmed => 'Deleted';

  @override
  String get deleteProposalCancelled => 'Cancelled';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountDescription =>
      'Your tasks, categories, tags and assistant chats will be permanently deleted. This can\'t be undone.';

  @override
  String get deleteAccountPasswordLabel => 'Enter your password to confirm';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get accountDeleted =>
      'Your account and all your data have been deleted.';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersDescription => 'For tasks with a due date';

  @override
  String get reminderDayBefore => 'The day before';

  @override
  String get reminderDueDay => 'On the due date';

  @override
  String get remindersPermissionDenied =>
      'Notifications are turned off. To get reminders, allow them in Settings > Yaver > Notifications.';

  @override
  String get reminderTodayTitle => 'Due today';

  @override
  String get reminderTomorrowTitle => 'Due tomorrow';

  @override
  String reminderManyTasks(int count, String titles) {
    return '$count tasks: $titles';
  }

  @override
  String get reminderChannelName => 'Task reminders';
}
