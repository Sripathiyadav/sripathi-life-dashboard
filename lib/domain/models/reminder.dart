/// The daily reminder of the habits that are still open.
class Reminder {
  const Reminder({this.isOn = false, this.time = '20:00', this.lastShown = ''});

  final bool isOn;

  /// `HH:MM`.
  final String time;

  /// The day it was last shown, so it comes once a day.
  final String lastShown;

  Reminder copyWith({bool? isOn, String? time, String? lastShown}) => Reminder(
    isOn: isOn ?? this.isOn,
    time: time ?? this.time,
    lastShown: lastShown ?? this.lastShown,
  );
}
