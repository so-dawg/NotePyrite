// import 'dart:async';

import 'package:uuid/uuid.dart';

var uuid = Uuid();

class Reminder {
  final String id;
  final int hour;
  final int minute;
  bool isOn;

  Reminder({required this.hour, required this.minute, this.isOn = true})
    : id = uuid.v1();
}
