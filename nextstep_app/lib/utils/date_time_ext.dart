extension ServerDateTime on DateTime {
  String get serverDate => toIso8601String().split('T').first;
  String get serverDateTime => toIso8601String().replaceFirst('T', ' ').split('.').first;
}
