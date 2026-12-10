// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Lost & Found';

  @override
  String get reportItem => 'Report Item';

  @override
  String get delete => 'Delete';

  @override
  String get itemName => 'Item Name';

  @override
  String get description => 'Description';

  @override
  String get itemStatus => 'Item Status';

  @override
  String get lost => 'Lost';

  @override
  String get found => 'Found';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterItemName => 'Enter item name';

  @override
  String get enterDescription =>
      'Enter item characteristics & include NIM 20240801200';

  @override
  String get itemNameRequired => 'Item name cannot be empty';

  @override
  String get descriptionRequired => 'Description cannot be empty';

  @override
  String get nimRequiredInDescription =>
      'Description must include NIM 20240801200';

  @override
  String get splashSubtitle =>
      'Campus Lost & Found Reporting and Item Tracking Service';

  @override
  String get enterSystem => 'Enter Lost & Found';

  @override
  String get studentIdentity => 'Student Identity';

  @override
  String get studentNameLabel => 'Name';

  @override
  String get nimLabel => 'Student ID (NIM)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get evenNim => 'Even NIM (#200)';

  @override
  String get packetLabel => 'Exam Packet';

  @override
  String get packetValue => 'Packet 3 (Set B)';

  @override
  String get navItems => 'Items';

  @override
  String get navReport => 'Report';

  @override
  String get navSummary => 'Summary & Settings';

  @override
  String get getIncidentLocation => 'Get Campus Location (GPS)';

  @override
  String get fetchingLocation => 'Fetching GPS coordinates...';

  @override
  String get locationCaptured => 'Incident coordinates captured';

  @override
  String get locationFallback => 'Using campus fallback coordinates';

  @override
  String get submitReport => 'Submit Report';

  @override
  String get reportAddedSuccess => 'Report submitted & saved successfully';

  @override
  String get reportDeletedSuccess => 'Report deleted successfully';

  @override
  String get statusUpdatedSuccess => 'Item status updated';

  @override
  String get dataSyncedSuccess => 'Synced initial reports from REST API';

  @override
  String get itemDetailTitle => 'Item Detail';

  @override
  String get markAsFound => 'Mark as Found';

  @override
  String get markAsLost => 'Mark as Lost';

  @override
  String get summaryTitle => 'Summary & Settings';

  @override
  String get totalReports => 'Total Reports';

  @override
  String get language => 'Language';

  @override
  String get english => 'English (EN)';

  @override
  String get indonesian => 'Indonesian (ID)';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get studentProfile => 'Student Profile';

  @override
  String get noItemsYet => 'No lost or found items reported yet.';

  @override
  String get syncFromApi => 'Reset & Sync from API';

  @override
  String get confirmDeleteTitle => 'Delete Report?';

  @override
  String get confirmDeleteMessage =>
      'Are you sure you want to delete this item report?';

  @override
  String get cancel => 'Cancel';

  @override
  String get coordinatesLabel => 'Last Seen Coordinates';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get reportId => 'Report ID';

  @override
  String get apiError => 'Network error occurred, changes saved locally';

  @override
  String get filterAll => 'All';
}
