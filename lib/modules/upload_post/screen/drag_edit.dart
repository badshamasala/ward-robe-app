import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_outfit_model.dart';
import 'package:defalcor/modules/upload_post/controller/upload_post_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ClothingCanvasEditorEdit extends StatefulWidget {
  final List<DraggableClothingEdit> clothings;
  final int? clientId;
  final List<int> selectedClothingids;
  final int outfitId;
  const ClothingCanvasEditorEdit({
    super.key,
    required this.clothings,
    required this.clientId,
    required this.selectedClothingids,
    required this.outfitId,
  });

  @override
  State<ClothingCanvasEditorEdit> createState() =>
      _ClothingCanvasEditorEditState();
}

class _ClothingCanvasEditorEditState extends State<ClothingCanvasEditorEdit> {
  final GlobalKey canvasKey = GlobalKey();
  DraggableClothingEdit? draggingItem;
  double _initialScale = 1.0;

  final double _minScale = 0.5;
  final double _maxScale = 2.5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.white,
        title: const Text("Drag and Reorder"),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 400.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey,
              border: Border.all(color: Colors.black),
            ),
            child: RepaintBoundary(
              key: canvasKey,
              child: Container(
                color: Colors.white,
                child: Stack(
                  children: widget.clothings.map((item) {
                    return Positioned(
                      left: item.position.dx,
                      top: item.position.dy,
                      child: GestureDetector(
                        onScaleStart: (_) {
                          // Store the current scale value when the scaling starts
                          draggingItem = item;
                          _initialScale = item
                              .scale; // This keeps track of the starting scale value for each gesture
                        },
                        onScaleUpdate: (details) {
                          setState(() {
                            // Calculate the new scale based on the initial scale and scale factor from the gesture
                            double newScale = _initialScale * details.scale;

                            // Clamp the scale value between the minimum and maximum scale values
                            item.scale = newScale.clamp(_minScale, _maxScale);

                            // Recalculate the new position after scaling, adjusting based on the focal point delta
                            final newPos =
                                item.position + details.focalPointDelta;

                            // Define the maximum width and height to ensure the item stays within the bounds
                            final maxWidth = MediaQuery.of(context).size.width -
                                (140.sp * item.scale);
                            final maxHeight = 400.h - (140.sp * item.scale);

                            // Update the position, ensuring it stays within bounds
                            item.position = Offset(
                              newPos.dx.clamp(0, maxWidth),
                              newPos.dy.clamp(0, maxHeight),
                            );
                          });
                        },
                        onScaleEnd: (_) {
                          // After the scale ends, we update _initialScale to the current scale
                          // This allows the next gesture to start based on the last known scale value
                          draggingItem = null;

                          // Reset _initialScale so that the next scaling gesture will work properly
                          _initialScale = item
                              .scale; // This keeps the current scale to be used for future gestures
                        },
                        child: Transform.scale(
                          scale: item.scale,
                          alignment: Alignment.topLeft,
                          child: SizedBox(
                            height: 140.sp,
                            width: 140.sp,
                            child: Image.network(
                              item.clothing.userClothing?.clothingImage ?? "",
                              fit: BoxFit.fill,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey,
                                child: const Center(child: Icon(Icons.image)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          GetBuilder<UploadPostController>(builder: (controller) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: Size(100.w, 35.h),
                elevation: 0,
              ),
              onPressed: () async {
                final imageBytes = await _exportCanvasToImage();
                if (imageBytes != null) {
                  controller.editUserOutfit(widget.clientId,
                      widget.selectedClothingids, imageBytes, widget.outfitId);
                }
              },
              child: controller.isEditingOutfit
                  ? loader()
                  : const Text("Edit Outfit"),
            );
          }),
        ],
      ),
    );
  }

  Future<Uint8List?> _exportCanvasToImage() async {
    try {
      RenderRepaintBoundary boundary =
          canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint("Error exporting canvas: $e");
      return null;
    }
  }
}

class DraggableClothingEdit {
  Offset position;
  double scale;
  final UserOutfitModalUserOutfitsUserClothingOutfits clothing;

  DraggableClothingEdit({
    required this.clothing,
    required this.position,
    this.scale = 1.0,
  });
}





// svg
// import 'package:xml/xml.dart' as xml;


 // onPressed: () async {
              //   try {
              //     final svgString =
              //         await generateSvgFromClothings(widget.clothings);
              //     final svgBytes = Uint8List.fromList(
              //         svgString.codeUnits); // Convert to bytes

              //     controller.createUserOutfit(
              //       widget.clientId,
              //       widget.clothing,
              //       svgBytes,
              //     );
              //   } catch (e) {
              //     debugPrint("Error generating SVG: $e");
              //   }
              // },

// String generateSvgFromClothings(List<DraggableClothingEdit> clothings) {
//   final svgBuilder = xml.XmlBuilder();

//   svgBuilder.processing('xml', 'version="1.0" encoding="UTF-8"');
//   svgBuilder.element('svg', nest: () {
//     svgBuilder.attribute('xmlns', 'http://www.w3.org/2000/svg');
//     svgBuilder.attribute('xmlns:xlink',
//         'http://www.w3.org/1999/xlink'); // Define the xlink namespace
//     svgBuilder.attribute('width', '100%');
//     svgBuilder.attribute('height', '100%');

//     for (var item in clothings) {
//       final imageUrl = item.clothing.clothingImage ?? '';
//       final x = item.position.dx;
//       final y = item.position.dy;
//       const size = 140; // base size
//       final scaledSize = size * item.scale;

//       svgBuilder.element('image', nest: () {
//         svgBuilder.attribute(
//             'xlink:href', imageUrl); // Use xlink:href instead of href
//         svgBuilder.attribute('x', x.toStringAsFixed(2));
//         svgBuilder.attribute('y', y.toStringAsFixed(2));
//         svgBuilder.attribute('width', scaledSize.toStringAsFixed(2));
//         svgBuilder.attribute('height', scaledSize.toStringAsFixed(2));
//       });
//     }
//   });

//   return svgBuilder.buildDocument().toXmlString(pretty: true);
// }