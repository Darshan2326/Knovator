import "dart:convert";

import "package:app1/models/display_a_list_of_posts_model.dart";
import "package:flutter/widgets.dart";
import "package:get/get.dart";
import "package:http/http.dart" as http;
import "package:app1/Utils/Urls.dart";
// import './Utils/';

class NewDetailsScreenControllers extends GetxController {
  var items = <ProfileListModel>[].obs;
  var isLoading = false.obs;

  // NewDetailsScreenControllers(int id);

  // static String GetPostList = Apis.GetPostList;
  // GET ALL
  Future<void> fetchProfile(int id) async {
    try {
      isLoading(true);
      var res = await http.get(
        Uri.parse("${ApiConstants.NewDetailsPost}${id}"),
      );
      debugPrint("URL >>>>>>> ${ApiConstants.NewDetailsPost}${id}");
      debugPrint("Status Code: ${res.statusCode}");
      debugPrint("Response Body: ${res.body}");

      if (res.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(res.body);
        items.value = [ProfileListModel.fromJson(data)];
        debugPrint("Items loaded: ${items.length}");
      } else {
        debugPrint("Error: Status code ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    } finally {
      isLoading(false);
    }
  }
}
