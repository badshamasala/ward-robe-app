import 'dart:developer';

import 'package:defalcor/models/highlight_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:video_player/video_player.dart';

class HighlightDetailView extends StatefulWidget {
  final List<HighlightModalHighlightsHighlightPostsPostPostItems?>? postItems;

  const HighlightDetailView({super.key, required this.postItems});

  @override
  _HighlightDetailViewState createState() => _HighlightDetailViewState();
}

class _HighlightDetailViewState extends State<HighlightDetailView> {
  late List<VideoPlayerController> _controllers;
  late List<HighlightModalHighlightsHighlightPostsPostPostItems?> _videoPosts;

  @override
  void initState() {
    super.initState();

    // Filter video posts and store them separately
    _videoPosts =
        widget.postItems!.where((post) => post!.type == 'video').toList();

    // Initialize controllers for video posts
    _controllers = _videoPosts
        .map((post) => VideoPlayerController.networkUrl(Uri.parse(post!.url!)))
        .toList();
    initializeController();
  }

  bool isLoading = true;
  late List<VideoPlayerController?> listOfVideoController;

  initializeController() async {
    listOfVideoController = [];
    // listOfVideoController.addIf(_controllers, item)
    for (var controller in _controllers) {
      try {
        // print("--has error ---------${controller.value.hasError}");
        controller.value.hasError ? null : await controller.initialize();
        listOfVideoController.addIf(
            controller.value.hasError == false, controller);
      } catch (e) {
        log(
          "Erro in initializing $e",
        );
      }
    }
    // print("listOfVideoController-------$listOfVideoController");
    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    // Dispose of video controllers to free up resources
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.postItems == null || widget.postItems!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Highlights')),
        body: const Center(child: Text("No items to display.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white, title: const Text('Highlights')),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : PageView.builder(
              itemCount: widget.postItems?.length ?? 0,
              itemBuilder: (context, index) {
                HighlightModalHighlightsHighlightPostsPostPostItems? post =
                    widget.postItems?[index];

                if (post?.type == 'image') {
                  // Display image if the type is "image"
                  return Image.network(
                    post!.url!,
                    fit: BoxFit.cover,
                  );
                } else if (post?.type == 'video') {
                  // Display video if the type is "video"
                  // Get the correct controller for the video post
                  int videoIndex =
                      _videoPosts.indexOf(post); // Index in the video list

                  if (videoIndex != -1 &&
                      videoIndex < listOfVideoController.length) {
                    // Get the correct controller
                    VideoPlayerController controller = _controllers[videoIndex];

                    // Using FutureBuilder to initialize the video
                    return !controller.value.isInitialized
                        ? const Center(child: CircularProgressIndicator())
                        : /* FutureBuilder<void>(
                future: controller.initialize(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    return */
                        Stack(
                            alignment: Alignment.center,
                            children: [
                              AspectRatio(
                                aspectRatio: controller.value.aspectRatio,
                                child: VideoPlayer(controller),
                              ),
                              IconButton(
                                  onPressed: () {
                                    if (controller.value.isPlaying) {
                                      controller.pause();
                                      return;
                                    }
                                    // setState(() {
                                    controller.play();
                                    // });
                                    // controller.update();
                                  },
                                  icon: controller.value.isPlaying
                                      ? const Offstage()
                                      : const Icon(Icons.play_arrow))
                            ],
                          );
                    /* } else {
                    return const Center(child: CircularProgressIndicator());
                  }
                },
              ); */
                  } else {
                    return const Center(child: Text('Video not playable'));
                  }
                } else {
                  // Fallback for unsupported media types
                  return const Center(child: Text('Unsupported media type'));
                }
              },
            ),
    );
  }
}
