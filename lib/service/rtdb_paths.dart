import 'package:firebase_database/firebase_database.dart';

class RtdbPaths {
  RtdbPaths._();

  static final FirebaseDatabase _db = FirebaseDatabase.instance;

  static DatabaseReference user(String uid) => _db.ref('users/$uid');

  static DatabaseReference devices(String uid) => user(uid).child('devices');

  static DatabaseReference device(String uid, String deviceId) =>
    devices(uid).child(deviceId);

  static DatabaseReference command(String uid, String deviceId) =>
    device(uid, deviceId).child('command');

  static DatabaseReference activities(String uid) => user(uid).child('activities');

  static DatabaseReference notifications(String uid) =>
    user(uid).child('notifications');

  static DatabaseReference connectionState() => _db.ref('.info/connected');
}