import "dart:async";
import "dart:convert";

import "package:app1/models/display_a_list_of_posts_model.dart";
import "package:get/get.dart";
import "package:http/http.dart" as http;
import "package:app1/Utils/Urls.dart";
// import './Utils/';

class display_a_list_of_post_constroller extends GetxController {
  var items = <ProfileListModel>[].obs;
  var isLoading = false.obs;
  Map<int, Timer?> timers = {};

  // static String GetPostList = Apis.GetPostList;
  // GET ALL
  Future<void> fetchProfile() async {
    try {
      isLoading(true);
      var res = await http.get(Uri.parse(ApiConstants.GetPostList));

      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);
        items.value = data.map((e) => ProfileListModel.fromJson(e)).toList();
      }
    } finally {
      isLoading(false);
    }
  }

  // Mark item as read
  void markAsRead(int index) {
    if (index >= 0 && index < items.length) {
      items[index].isRead = true;
      pauseTimer(index);
      items.refresh();
    }
  }

  // Start timer for an item
  void startTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];

      // Cancel existing timer if any
      timers[index]?.cancel();

      item.isTimerRunning.value = true;

      timers[index] = Timer.periodic(Duration(seconds: 1), (timer) {
        if (item.remainingTime.value > 0) {
          item.remainingTime.value--;
        } else {
          timer.cancel();
          item.isTimerRunning.value = false;
          timers[index] = null;
        }
      });
    }
  }

  // Pause timer for an item
  void pauseTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];
      timers[index]?.cancel();
      item.isTimerRunning.value = false;
      timers[index] = null;
    }
  }

  // Resume timer for an item
  void resumeTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];
      if (item.remainingTime.value > 0 && !item.isTimerRunning.value) {
        startTimer(index);
      }
    }
  }

  @override
  void onClose() {
    // Cancel all timers when controller is closed
    for (var timer in timers.values) {
      timer?.cancel();
    }
    super.onClose();
  }
}
