import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_image_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:image_picker/image_picker.dart';

/// One thumbnail: picked bytes ([bytes]) or a signed link ([url], no token needed; null when media is unavailable).
class InquiryPhotoThumb {
  final Uint8List? bytes;
  final String? url;
  final String? label;
  const InquiryPhotoThumb({this.bytes, this.url, this.label});
}

/// Row of photo thumbnails with optional remove buttons and an add tile (camera / gallery sheet).
class InquiryPhotosWidget extends StatelessWidget {
  static const double size = 88;

  final List<InquiryPhotoThumb> photos;

  /// Null hides the add tile (answered, or at the limit).
  final void Function(ImageSource source)? onAdd;

  /// Null hides the remove buttons.
  final void Function(int index)? onRemove;
  final bool busy;

  const InquiryPhotosWidget({
    super.key,
    required this.photos,
    this.onAdd,
    this.onRemove,
    this.busy = false,
  });

  Future<void> _chooseSource(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text('iq_photo_camera'.tr),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text('iq_photo_gallery'.tr),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) onAdd?.call(source);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: size,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < photos.length; i++)
            Padding(
              padding: const EdgeInsets.only(
                right: Dimensions.paddingSizeSmall,
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusDefault,
                    ),
                    child: photos[i].bytes != null
                        ? Image.memory(
                            photos[i].bytes!,
                            width: size,
                            height: size,
                            fit: BoxFit.cover,
                            semanticLabel: photos[i].label,
                          )
                        : CustomImageWidget(
                            image: photos[i].url,
                            width: size,
                            height: size,
                            semanticLabel:
                                photos[i].label ?? 'iq_photo_unavailable'.tr,
                          ),
                  ),
                  if (onRemove != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton.filledTonal(
                        tooltip: 'iq_photo_remove'.tr,
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        onPressed: busy ? null : () => onRemove!(i),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                ],
              ),
            ),
          if (onAdd != null)
            Semantics(
              button: true,
              label: 'iq_photo_add'.tr,
              child: InkWell(
                onTap: busy ? null : () => _chooseSource(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusDefault,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: busy
                      ? const CircularProgressIndicator()
                      : Icon(
                          Icons.add_a_photo_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
