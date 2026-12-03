import 'package:uuid/uuid.dart';

var uuid = Uuid();

class Reminder {
  final String id;
  final int hour;
  final int minute;
  bool isOn;

  Reminder({this.hour = 20, this.minute = 0, this.isOn = true})
    : id = uuid.v1();
}
