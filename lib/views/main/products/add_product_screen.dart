import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cooler_alerts/cooler_alerts.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:goturey_admin/resources/assets_manager.dart';
import 'package:goturey_admin/resources/font_manager.dart';
import 'package:goturey_admin/resources/styles_manager.dart';
import 'package:goturey_admin/views/widgets/loading_widget.dart';
import 'package:goturey_admin/views/widgets/kcool_alert.dart';
import 'package:goturey_admin/constants/color.dart';
import 'package:goturey_admin/constants/enums/status.dart';
import 'package:goturey_admin/views/widgets/msg_snackbar.dart';
import 'package:uuid/uuid.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _brandNameController = TextEditingController();

  bool _isImgSelected = false;
  Uint8List? _fileBytes;
  String? _fileName;
  bool _isProcessing = false;
  String? _selectedCategory;
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      QuerySnapshot snapshot = await _firebase.collection('categories').get();
      setState(() {
        _categories = snapshot.docs.map((doc) => doc['category'] as String).toList();
      });
    } catch (e) {
      print('Error fetching categories: $e');
    }
  }

  Future<void> _selectImage() async {
    FilePickerResult? pickedImage = await FilePicker.platform
        .pickFiles(allowMultiple: false, type: FileType.image);

    if (pickedImage == null) {
      return;
    } else {
      setState(() {
        _isImgSelected = true;
      });
    }

    setState(() {
      _fileBytes = pickedImage.files.first.bytes;
      _fileName = pickedImage.files.first.name;
    });
  }

  void _resetIsImagePicked() {
    setState(() {
      _isImgSelected = false;
      _fileBytes = null;
      _fileName = null;
    });
  }

  Future<void> _uploadProduct() async {
    if (_productNameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _brandNameController.text.isEmpty ||
        _selectedCategory == null ||
        _fileBytes == null) {
      displaySnackBar(
        status: Status.error,
        message: 'Please fill all fields and select an image',
        context: context,
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final cloudinary = CloudinaryPublic('dlz5d16tq', 'goturey_admin_product');
      String sanitizedFileName = _fileName!.replaceAll(RegExp(r'[^a-zA-Z0-9_\-\\]'), '_');

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(_fileBytes!,
            resourceType: CloudinaryResourceType.Image, folder: 'products', identifier: sanitizedFileName!),
      );
      String downloadLink = response.secureUrl;

      String productId = const Uuid().v4();

      await _firebase.collection('products').doc(productId).set({
        'prodId': productId,
        'productName': _productNameController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'quantity': int.parse(_quantityController.text.trim()),
        'description': _descriptionController.text.trim(),
        'brandName': _brandNameController.text.trim(),
        'category': _selectedCategory,
        'imgUrls': [downloadLink],
        'uploadDate': DateTime.now(),
        'isFav': false,
        'isApproved': false,
        'vendorId': 'admin', // Assuming admin is the vendor for now
        'sizesAvailable': [], // Add logic for sizes if needed
        'isCharging': false, // Add logic for charging if needed
        'billingAmount': 0.0, // Add logic for billing amount if needed
        'scheduleDate': DateTime.now(), // Add logic for schedule date if needed
      }).whenComplete(() {
        kCoolAlert(
          message: 'Product uploaded successfully',
          context: context,
          alert: CoolAlertType.success,
          action: (BuildContext context) {
            Navigator.of(context).pop();
            Navigator.of(context).pop(); // Go back to products list
          },
        );
        _clearForm();
      });
    } catch (e) {
      kCoolAlert(
        message: 'Product not uploaded successfully: $e',
        context: context,
        alert: CoolAlertType.error,
        action: (BuildContext context) {
          Navigator.of(context).pop();
        },
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _clearForm() {
    _productNameController.clear();
    _priceController.clear();
    _quantityController.clear();
    _descriptionController.clear();
    _brandNameController.clear();
    setState(() {
      _selectedCategory = null;
      _isImgSelected = false;
      _fileBytes = null;
      _fileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image selection
            Center(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _isImgSelected
                        ? Image.memory(
                            _fileBytes!,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            AssetManager.placeholderImg,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 10,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: InkWell(
                        onTap: _selectImage,
                        child: CircleAvatar(
                          backgroundColor: gridBg,
                          child: _isProcessing
                              ? const LoadingWidget(size: 30)
                              : const Icon(
                                  Icons.photo,
                                  color: accentColor,
                                ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Product Name
            TextFormField(
              controller: _productNameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Price
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Quantity
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Brand Name
            TextFormField(
              controller: _brandNameController,
              decoration: const InputDecoration(
                labelText: 'Brand Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Category Dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              hint: const Text('Select Category'),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: _categories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue;
                });
              },
            ),
            const SizedBox(height: 20),

            // Add Product Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _uploadProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isProcessing
                    ? const LoadingWidget()
                    : Text(
                        'Add Product',
                        style: getMediumStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}