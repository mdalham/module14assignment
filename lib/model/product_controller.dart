import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/product_model.dart';
import '../api/urls.dart';
import 'package:flutter/foundation.dart';

class ProductController {
  List<Data> products = [];
  bool isLoading = true;

  //FETCH ALL PRODUCTS
  Future<void> fetchProducts() async {
    isLoading = true;
    debugPrint("Fetching products...");
    final response = await http.get(Uri.parse(Urls.readProduct));
    debugPrint("Fetch response: ${response.statusCode} - ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      ProductModel model = ProductModel.fromJson(data);
      products = model.data ?? [];
      debugPrint("Fetched ${products.length} products");
    } else {
      products = [];
      debugPrint('Fetch products failed: ${response.statusCode}');
    }

    isLoading = false;
  }

  //CREATE PRODUCT
  Future<bool> createProduct(Data data) async {
    final productCode = DateTime.now().millisecondsSinceEpoch;
    debugPrint("Creating product with code: $productCode");

    final response = await http.post(
      Uri.parse(Urls.createProduct),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "ProductName": data.productName,
        "ProductCode": productCode,
        "Img": data.img,
        "Qty": data.qty,
        "UnitPrice": data.unitPrice,
        "TotalPrice": data.totalPrice,
      }),
    );

    debugPrint("Create response: ${response.statusCode} - ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      debugPrint("Product created successfully");
      return true;
    } else {
      debugPrint(
        'Create product failed: ${response.statusCode} - ${response.body}',
      );
      return false;
    }
  }

  //UPDATE PRODUCT
  Future<bool> updateProduct(Data data) async {
    if (data.sId == null || data.sId!.isEmpty) {
      debugPrint("Update failed: MongoDB _id is null or empty");
      return false;
    }

    final url = Urls.updateProduct(data.sId!);
    debugPrint("Updating product at: $url");
    debugPrint("Product MongoDB _id: ${data.sId}");
    debugPrint("Product code: ${data.productCode}");

    final body = {
      "ProductName": data.productName,
      "ProductCode": data.productCode,
      "Img": data.img,
      "Qty": data.qty,
      "UnitPrice": data.unitPrice,
      "TotalPrice": data.totalPrice,
    };

    debugPrint("Update body: ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    debugPrint("Update response: ${response.statusCode} - ${response.body}");

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      debugPrint("Parsed response: $res");
      return res['status'] == 'success';
    } else {
      debugPrint("HTTP failed: ${response.statusCode}");
      return false;
    }
  }

  //DELETE PRODUCT
  Future<bool> deleteProduct(String id) async {
    final url = Uri.parse(Urls.deleteProduct(id));
    debugPrint("Attempting DELETE request at: $url");
    debugPrint("Product MongoDB _id: $id");

    final response = await http.get(url);
    debugPrint("Delete response: ${response.statusCode} - ${response.body}");

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      debugPrint("Parsed response: $res");
      return res['status'] == 'success';
    } else {
      debugPrint("HTTP failed: ${response.statusCode} - ${response.body}");
      return false;
    }
  }
}
