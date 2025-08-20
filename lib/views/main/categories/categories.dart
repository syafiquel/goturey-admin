import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cooler_alerts/cooler_alerts.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:goturey_admin/helpers/screen_size.dart';
import 'package:goturey_admin/views/widgets/loading_widget.dart';
import 'package:goturey_admin/constants/color.dart';
import 'package:goturey_admin/constants/enums/status.dart';
import 'package:goturey_admin/helpers/responsive.dart';
import 'package:goturey_admin/resources/assets_manager.dart';
import 'package:goturey_admin/resources/font_manager.dart';
import 'package:goturey_admin/resources/styles_manager.dart';
import 'package:file_picker/file_picker.dart';
import 'package:goturey_admin/views/components/grid_categories.dart';
import 'package:goturey_admin/views/widgets/are_you_sure_dialog.dart';
import 'package:goturey_admin/views/widgets/kcool_alert.dart';
import 'package:goturey_admin/views/widgets/msg_snackbar.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool isImgSelected = false;
  Uint8List? fileBytes;
  String? fileName;
  bool isProcessing = false;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;
  TextEditingController categoryName = TextEditingController();

  // pick image
  Future selectImage() async {
    FilePickerResult? pickedImage = await FilePicker.platform
        .pickFiles(allowMultiple: false, type: FileType.image);

    if (pickedImage == null) {
      return;
    } else {
      setState(() {
        isImgSelected = true;
      });
    }

    setState(() {
      fileBytes = pickedImage.files.first.bytes;
      fileName = pickedImage.files.first.name;
    });
  }

  // reset picked image
  void resetIsImagePicked() {
    setState(() {
      isImgSelected = false;
    });
  }

  // action after uploading category
  uploadDone(BuildContext context) {
    Navigator.of(context).pop();
    setState(() {
      isProcessing = false;
      isImgSelected = false;
      categoryName.clear();
    });
  }

  // upload Category
  Future<void> uploadCategory() async {
    //if category name is empty
    if (categoryName.text.isEmpty || categoryName.text.length < 4) {
      displaySnackBar(
        status: Status.error,
        message: categoryName.text.isEmpty
            ? 'Category name is empty'
            : 'Category name is not valid',
        context: context,
      );
      return;
    }

    setState(() {
      isProcessing = true;
    });
    String? downloadLink;
    try {
      if (fileName == null || fileBytes == null) {
        return;
      }
      final cloudinary = CloudinaryPublic('dlz5d16tq', 'goturey_admin_category');
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(fileBytes!,
            resourceType: CloudinaryResourceType.Image, folder: 'categories', identifier: fileName!),
      );
      downloadLink = response.secureUrl;
      await _firebase.collection('categories').doc(fileName).set(
        {
          'img_url': downloadLink,
          'category': categoryName.text.trim(),
        },
      ).whenComplete(() {
        kCoolAlert(
          message: 'Category uploaded successfully',
          context: context,
          alert: CoolAlertType.success,
          action: uploadDone,
        );
        categoryName.clear();
      });
    } catch (e) {
      kCoolAlert(
        message: 'Category not uploaded successfully',
        context: context,
        alert: CoolAlertType.error,
        action: uploadDone,
      );
    }
  }

  // action after deleting
  void doneDeleting(BuildContext context) {
    Navigator.of(context).pop();
  }

  // delete category
  Future<void> deleteCategory(String id) async {
    Navigator.of(context).pop();
    EasyLoading.show(status: 'loading...');

    try {
      await _firebase
          .collection('categories')
          .doc(id)
          .delete()
          .whenComplete(() {
        EasyLoading.dismiss();
        kCoolAlert(
          message: 'Category deleted successfully',
          context: context,
          alert: CoolAlertType.success,
          action: doneDeleting,
        );
      });
    } catch (e) {
      kCoolAlert(
        message: 'Category not deleted successfully',
        context: context,
        alert: CoolAlertType.error,
        action: doneDeleting,
      );
    }
  }

  // delete dialog
  void deleteDialog({required String id}) {
    areYouSureDialog(
      title: 'Delete Category',
      content: 'Are you sure you want to delete this category?',
      context: context,
      action: deleteCategory,
      isIdInvolved: true,
id: id,
);
}
@override
Widget build(BuildContext context) {
Size size = MediaQuery.of(context).size;
return SingleChildScrollView(
child: Padding(
padding: const EdgeInsets.all(8.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Stack(
children: [
ClipRRect(
borderRadius: BorderRadius.circular(10),
child: isImgSelected
? Image.memory(
fileBytes!,
width: 150,
height: 150,
fit: BoxFit.cover,
)
: Image.asset(
AssetManager.placeholderImg,
width: 150,
),
),
Positioned(
bottom: 5,
right: 10,
child: MouseRegion(
cursor: SystemMouseCursors.click,
child: InkWell(
onTap: () => selectImage(),
child: CircleAvatar(
backgroundColor: gridBg,
child: !isProcessing
? const Icon(
Icons.photo,
color: accentColor,
)
: const LoadingWidget(size: 30),
),
),
),
)
],
),
const SizedBox(width: 10),
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
SizedBox(
width: MediaQuery.of(context).size.width / 5,
child: TextFormField(
autofocus: true,
controller: categoryName,
decoration: const InputDecoration(
hintText: 'Enter category name',
prefixIcon: Icon(
Icons.category_outlined,
color: accentColor,
),
),
),
),
const SizedBox(height: 10),
isImgSelected
? ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: accentColor,
),
onPressed: () =>
!isProcessing ? uploadCategory() : null,
icon: const Icon(Icons.save),
label: Text(
!isProcessing
? 'Upload category'
: 'Uploading...',
),
)
: const SizedBox.shrink(),
],
)
],
),
const SizedBox(height: 10),
const Divider(color: boxBg, thickness: 1.5),
const SizedBox(height: 5),
Text(
'Product Categories',
style: getMediumStyle(
color: Colors.black,
fontSize: FontSize.s16,
),
),
SizedBox(
height: context.screenSize ? size.height / 2.5 : size.height / 2,
child: CategoryGrid(
deleteDialog: deleteDialog,
cxt: context,
),
)
],
),
),
);
}
}
