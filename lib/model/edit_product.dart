import 'package:flutter/material.dart';
import '../api/product_model.dart';
import '../model/product_controller.dart';

class AddOrEditProduct extends StatefulWidget {
  final ProductController? productController;
  final Future<void> Function() fetchData;
  final Data? product;

  const AddOrEditProduct({
    super.key,
    this.productController,
    required this.fetchData,
    this.product,
  });

  @override
  State<AddOrEditProduct> createState() => _AddOrEditProductState();
}

class _AddOrEditProductState extends State<AddOrEditProduct> {
  late TextEditingController _nameCtrl;
  late TextEditingController _imgCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _unitPriceCtrl;
  late TextEditingController _totalPriceCtrl;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.productName ?? '');
    _imgCtrl = TextEditingController(text: p?.img ?? '');
    _qtyCtrl = TextEditingController(text: p?.qty?.toString() ?? '');
    _unitPriceCtrl = TextEditingController(text: p?.unitPrice?.toString() ?? '');
    _totalPriceCtrl = TextEditingController(text: p?.totalPrice?.toString() ?? '');

    _qtyCtrl.addListener(_calculateTotalPrice);
    _unitPriceCtrl.addListener(_calculateTotalPrice);
  }

  void _calculateTotalPrice() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    final unitPrice = int.tryParse(_unitPriceCtrl.text) ?? 0;
    _totalPriceCtrl.text = (qty * unitPrice).toString();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _imgCtrl.dispose();
    _qtyCtrl.dispose();
    _unitPriceCtrl.dispose();
    _totalPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    final name = _nameCtrl.text.trim();
    final img = _imgCtrl.text.trim();
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    final unitPrice = int.tryParse(_unitPriceCtrl.text) ?? 0;
    final totalPrice = qty * unitPrice;

    if (name.isEmpty || img.isEmpty || qty <= 0 || unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields correctly")),
      );
      return;
    }

    setState(() => _saving = true);

    final isEditing = widget.product != null;

    final product = Data(
      sId: isEditing ? widget.product!.sId : null,
      productName: name,
      img: img,
      qty: qty,
      unitPrice: unitPrice,
      totalPrice: totalPrice,
      productCode: isEditing ? widget.product!.productCode : null,
    );

    if (!isEditing) product.sId = null;

    bool success;
    if (widget.product != null && widget.product?.sId != null) {
      // Update existing product
      debugPrint("Updating product with _id: ${product.sId}");
      success = await widget.productController!.updateProduct(product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? "Product Updated Successfully" : "Update Failed"),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } else {
      // Create new product
      debugPrint("Creating new product");
      success = await widget.productController!.createProduct(product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? "Product Added Successfully" : "Add Failed"),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }

    if (success) {
      await widget.fetchData();
      if (mounted) Navigator.pop(context);
    }

    if (mounted) setState(() => _saving = false);

  }

  Widget _input(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text, bool enabled = true}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 50,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            Text(
              isEditing ? "Edit Product" : "Add Product",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _input("Name", _nameCtrl),
            const SizedBox(height: 15),
            _input("Image URL", _imgCtrl),
            const SizedBox(height: 15),
            _input("QTY", _qtyCtrl, keyboard: TextInputType.number),
            const SizedBox(height: 15),
            _input("Unit Price", _unitPriceCtrl, keyboard: TextInputType.number),
            const SizedBox(height: 15),
            _input("Total Price", _totalPriceCtrl,
                keyboard: TextInputType.number, enabled: false),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  onPressed: _saving ? null : _saveProduct,
                  child: _saving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    isEditing ? "Update" : "Save",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}