import 'package:app1/screens/display_a_list_of_posts/controller/display_a_list_of_posts_controller.dart';
import 'package:app1/screens/new_detail_screen/view/new_detail_screen.dart';
import 'package:app1/screens/new_detail_screen/controller/new_details_screen_controllers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class DisplayAListOfPosts extends StatelessWidget {
  DisplayAListOfPosts({super.key});

  final controllers = Get.put(display_a_list_of_post_constroller());
  final detailController = Get.put(NewDetailsScreenControllers());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text("List")),
      body: Obx(() {
        if (controllers.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controllers.items.length,
          itemBuilder: (context, index) {
            var item = controllers.items[index];

            return VisibilityDetector(
              key: Key('post-${item.id}'),
              onVisibilityChanged: (visibility) {
                if (visibility.visibleFraction > 0.5) {
                  controllers.resumeTimer(index);
                } else {
                  controllers.pauseTimer(index);
                }
              },
              child: Card(
                color: item.isRead ? Colors.white : Colors.yellow[100],
                child: ListTile(
                  title: Text(item.id.toString()),
                  subtitle: Text(item.title.toString()),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer, color: Colors.grey),
                      SizedBox(width: 4),
                      Obx(
                        () => Text(
                          '${item.remainingTime.value}s',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    controllers.markAsRead(index);
                    detailController.fetchProfile(item.id);
                    Get.to(NewDetailScreen(id: item.id))?.then((_) {
                      controllers.resumeTimer(index);
                    });
                    debugPrint("USER ID >>>> ${item.id}");
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
