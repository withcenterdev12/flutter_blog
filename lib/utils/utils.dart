// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';

String formatDate(String isoString) {
  try {
    final date = DateTime.parse(isoString);
    return DateFormat('MMM d, yyyy').format(date);
  } catch (_) {
    return isoString;
  }
}

Future<String> fetchCreatorName(String uid) async {
  final snapshot = await FirebaseDatabase.instance.ref("users/$uid/name").get();

  if (snapshot.exists) {
    return snapshot.value.toString();
  } else {
    return "Unknown Author";
  }
}

String formatDateTwo(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat('MMM d, yyyy').format(date);
}
