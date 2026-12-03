import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Reminder {
  final String id;
  int hour;
  int minute;
  bool isOn;

  Reminder({this.hour = 20, this.minute = 0, this.isOn = true})
    : id = uuid.v1();
}
