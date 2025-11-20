class Urls {
  static const String baseURL = "http://35.73.30.144:2008/api/v1";
  static const String readProduct = '$baseURL/ReadProduct';
  static const String createProduct = '$baseURL/CreateProduct';
  static String updateProduct(String id) => '$baseURL/UpdateProduct/$id';
  static String deleteProduct(String id) => '$baseURL/DeleteProduct/$id';
}