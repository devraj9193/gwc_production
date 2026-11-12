import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:html' as html; // for web preview

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../common_dialog.dart';
import 'common_image_picker.dart';

class CommonFilePicker extends StatefulWidget {
  final String fileType; // pdf | image | all | video
  final bool allowMultiple;
  final Function(List<PlatformFile>)? onFilesSelected;
  final List<PlatformFile>? initialFiles;
  final bool cameraOnly;

  const CommonFilePicker({
    super.key,
    this.fileType = 'all',
    this.allowMultiple = false,
    this.onFilesSelected,
    this.initialFiles, this.cameraOnly = false,
  });

  @override
  State<CommonFilePicker> createState() => _CommonFilePickerState();
}

class _CommonFilePickerState extends State<CommonFilePicker> {
  static final ImagePicker _picker = ImagePicker();

  static Future<MediaPickerResult> pickFiles({
    required BuildContext context,
    String fileType = "image",
    bool allowMultiple = false,
  }) async {
    final completer = Completer<MediaPickerResult>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          margin: EdgeInsets.only(bottom: 2.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "Choose File Source",
                style: TextStyle(
                  fontSize: fontSize13,
                  fontFamily: fontBold,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _sourceCard(
                    context: context,
                    icon: Icons.camera_alt,
                    title: "Camera",
                    color: Colors.orange,
                    onTap: () async {
                      Navigator.pop(context);

                      final files = await _pickFromCamera(
                        allowSingle: !allowMultiple,
                      );

                      completer.complete(
                        MediaPickerResult(
                          files: files,
                          isFromCamera: true,
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 3.w),
                  _sourceCard(
                    context: context,
                    icon: Icons.photo_library,
                    title: "Gallery",
                    color: Colors.blue,
                    onTap: () async {
                      Navigator.pop(context);

                      final files = await _pickFromGallery(
                        allowMultiple: allowMultiple,
                        fileType: fileType,
                      );

                      completer.complete(
                        MediaPickerResult(
                          files: files,
                          isFromCamera: false,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    return completer.future;
  }

  // =====================================================
  // CAMERA
  // =====================================================

  static Future<List<PlatformFile>> _pickFromCamera({
    bool allowSingle = true,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) return [];

      final Uint8List bytes = await image.readAsBytes();

      return [
        PlatformFile(
          name: image.name,
          bytes: bytes,
          size: bytes.length,
          path: image.path,
        ),
      ];
    } catch (e) {
      debugPrint("Camera Pick Error => $e");
      return [];
    }
  }

  // =====================================================
  // GALLERY / WEB / DESKTOP
  // =====================================================

  static Future<List<PlatformFile>> _pickFromGallery({
    required bool allowMultiple,
    required String fileType,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        withData: true,
        type: fileType == "video" ? FileType.video : FileType.custom,
        allowedExtensions:
            fileType == "video" ? null : ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (result == null) {
        return [];
      }

      return result.files;
    } catch (e) {
      debugPrint("Gallery Pick Error => $e");
      return [];
    }
  }

  // =====================================================
  // UI CARD
  // =====================================================

  static Widget _sourceCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 1.5.h,
          horizontal: 1.5.w,
        ),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withAlpha(60),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 3.h,
              backgroundColor: color.withAlpha(40),
              child: Icon(
                icon,
                color: color,
                size: 2.5.h,
              ),
            ),
            SizedBox(width: 1.w),
            Text(
              title,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PlatformFile> selectedFiles = [];

  // Future<void> pickFiles() async {
  //   /// 📄 PDF → direct picker (NO CAMERA / GALLERY)
  //   if (widget.fileType == 'pdf') {
  //     final result = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf'],
  //       allowMultiple: widget.allowMultiple,
  //       withData: true, // 🔥 must for web
  //     );
  //
  //     if (result != null) {
  //       setState(() {
  //         selectedFiles = result.files;
  //       });
  //
  //       widget.onFilesSelected?.call(selectedFiles);
  //     }
  //
  //     return;
  //   }
  //
  //   /// 📸 IMAGE / VIDEO / ALL → show options
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: false,
  //     builder: (_) {
  //       return Container(
  //         padding: const EdgeInsets.all(20),
  //         margin: EdgeInsets.only(bottom: 2.h),
  //         decoration: BoxDecoration(
  //           color: gWhiteColor,
  //           borderRadius: BorderRadius.circular(20),
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Container(
  //               width: 50,
  //               height: 5,
  //               decoration: BoxDecoration(
  //                 color: borderColor,
  //                 borderRadius: BorderRadius.circular(20),
  //               ),
  //             ),
  //             SizedBox(height: 2.h),
  //             Text(
  //               "Choose File Source",
  //               style: TextStyle(
  //                 fontSize: fontSize13,
  //                 fontFamily: fontBold,
  //               ),
  //             ),
  //             SizedBox(height: 2.h),
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 _sourceCard(
  //                   icon: Icons.camera_alt_rounded,
  //                   title: "Camera",
  //                   color: Colors.orange,
  //                   onTap: () async {
  //                     Navigator.pop(context);
  //
  //                     FileType type = FileType.image;
  //
  //                     if (widget.fileType == 'video') {
  //                       type = FileType.video;
  //                     }
  //
  //                     final result = await FilePicker.platform.pickFiles(
  //                       type: type,
  //                       allowMultiple: widget.allowMultiple,
  //                       withData: true,
  //                     );
  //
  //                     if (result != null) {
  //                       setState(() {
  //                         selectedFiles = result.files;
  //                       });
  //
  //                       widget.onFilesSelected?.call(selectedFiles);
  //                     }
  //                   },
  //                 ),
  //                 SizedBox(width: 3.w),
  //                 _sourceCard(
  //                   icon: Icons.photo_library_rounded,
  //                   title: "Gallery",
  //                   color: Colors.blue,
  //                   onTap: () async {
  //                     Navigator.pop(context);
  //
  //                     FileType type = FileType.any;
  //
  //                     if (widget.fileType == 'image') {
  //                       type = FileType.image;
  //                     } else if (widget.fileType == 'video') {
  //                       type = FileType.video;
  //                     }
  //
  //                     final result = await FilePicker.platform.pickFiles(
  //                       type: type,
  //                       allowMultiple: widget.allowMultiple,
  //                       withData: true,
  //                     );
  //
  //                     if (result != null) {
  //                       setState(() {
  //                         selectedFiles = result.files;
  //                       });
  //
  //                       widget.onFilesSelected?.call(selectedFiles);
  //                     }
  //                   },
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget buildFileInfo() {
    if (selectedFiles.isEmpty) {
      return Text(
        "No file chosen",
        style: TextStyle(
          color: gBlackColor,
          fontFamily: fontBook,
          fontSize: fontSize10,
        ),
      );
    }

    return InkWell(
      onTap: _showFilePreview,
      child: Text(
        selectedFiles.length == 1
            ? selectedFiles.first.name
            : "${selectedFiles.length} files selected",
        style: TextStyle(
          color: gBlueColor,
          fontFamily: fontBold,
          fontSize: fontSize11,
          decoration: TextDecoration.underline,
          decorationColor: gBlueColor,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  void _showFilePreview() {
    if (selectedFiles.isEmpty) return;

    /// SINGLE FILE
    if (selectedFiles.length == 1) {
      final file = selectedFiles.first;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => CommonDialog(
          title: file.name,
          width: 60,
          radius: 16,
          content: Padding(
            padding: EdgeInsets.only(bottom: 2.h),
            child: file.extension == "pdf"
                ? const Center(
                    child: Icon(
                      Icons.picture_as_pdf,
                      size: 100,
                      color: Colors.red,
                    ),
                  )
                : file.extension == "mp4"
                    ? const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 100,
                          color: Colors.blue,
                        ),
                      )
                    : Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: InteractiveViewer(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: 70.h),
                              child: Image.memory(
                                file.bytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
          ),
        ),
      );
      return;
    }

    /// MULTIPLE FILES
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CommonDialog(
        title: "${selectedFiles.length} Files Selected",
        width: 60,
        radius: 16,
        content: Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: selectedFiles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (_, index) {
              final file = selectedFiles[index];

              return InkWell(
                onTap: () {
                  if (file.path != null) {
                    html.window.open(file.path!, "_blank");
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: gPrimaryColor.withAlpha(08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: gPrimaryColor.withAlpha(3),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        file.extension == "pdf"
                            ? Icons.picture_as_pdf
                            : file.extension == "mp4"
                                ? Icons.video_file
                                : Icons.image,
                        size: 40,
                        color: gPrimaryColor,
                      ),
                      SizedBox(height: 1.h),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          file.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialFiles != null) {
      selectedFiles = widget.initialFiles!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              final MediaPickerResult result;

              if (widget.cameraOnly) {
                // Open camera directly; skip Camera/Gallery options.
                final files = await _pickFromCamera(
                  allowSingle: !widget.allowMultiple,
                );

                result = MediaPickerResult(
                  files: files,
                  isFromCamera: true,
                );
              } else {
                // Keep existing Camera/Gallery selection.
                result = await pickFiles(
                  context: context,
                  fileType: widget.fileType,
                  allowMultiple: widget.allowMultiple,
                );
              }

              if (!mounted || result.files.isEmpty) return;

              setState(() {
                if (widget.allowMultiple) {
                  selectedFiles = result.files;
                } else {
                  selectedFiles = [result.files.first];
                }
              });

              widget.onFilesSelected?.call(selectedFiles);
            },
            // onTap: () async {
            //   final result = await pickFiles(
            //     context: context,
            //     fileType: widget.fileType,
            //     allowMultiple: widget.allowMultiple,
            //   );
            //
            //   if (result.files.isNotEmpty) {
            //     setState(() {
            //       if (widget.allowMultiple) {
            //         selectedFiles = result.files;
            //       } else {
            //         selectedFiles = [result.files.first];
            //       }
            //     });
            //
            //     widget.onFilesSelected?.call(selectedFiles);
            //   }
            // },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0.8.h, horizontal: 1.w),
              decoration: BoxDecoration(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                border: Border(
                  right: BorderSide(
                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                "Choose File",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize12,
                ),
              ),
            ),
          ),
          SizedBox(width: 0.5.w),
          Expanded(child: buildFileInfo()),
        ],
      ),
    );
  }
}
