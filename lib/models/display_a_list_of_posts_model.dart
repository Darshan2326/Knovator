import 'dart:convert';
import 'dart:math';
import 'package:get/get.dart';

class ProfileListModel {
  int userId;
  int id;
  String title;
  String body;
  bool isRead;
  int timerDuration;
  late RxInt remainingTime;
  late RxBool isTimerRunning;

  ProfileListModel({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
    this.isRead = false,
    int? timerDuration,
  }) : timerDuration = timerDuration ?? _getRandomTimerDuration() {
    remainingTime = RxInt(this.timerDuration);
    isTimerRunning = false.obs;
  }

  static int _getRandomTimerDuration() {
    final durations = [10, 20, 25];
    return durations[Random().nextInt(durations.length)];
  }

  factory ProfileListModel.fromJson(Map<String, dynamic> json) {
    return ProfileListModel(
      userId: json["userId"],
      id: json["id"],
      title: json["title"],
      body: json["body"],
      isRead: false,
    );
  }
}
