import 'dart:convert';
import 'dart:io';
import 'package:cuenta/helpers/interceptor.dart';
import 'package:cuenta/model/admin/producto_model.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class DeudaService {
  static final _dio = Dio()..interceptors.add(AuthInterceptor());
  static final url = 'https://api.escuelajs.co/api/v1';

  static Future<String> saveDeuda(
    String monto,
    String description,
    String provider,
    List<XFile> images,
  ) async {
    try {
      // Obtener una categoría válida
      final categoriesResponse = await _dio.get('$url/categories');
      
      if (categoriesResponse.statusCode != 200 || 
          categoriesResponse.data.isEmpty) {
        return 'No se pudieron obtener las categorías.';
      }
      
      final categoryId = categoriesResponse.data[0]['id'];
      
      // ✅ CONVERTIR IMÁGENES REALES A BASE64
      List<String> imageUrls = [];
      
      if (images.isEmpty) {
        // Si no hay imágenes, usar placeholder
        imageUrls.add("https://placehold.co/640x480/cccccc/333333/png?text=Sin+Imagen");
      } else {
        print('📸 Convirtiendo ${images.length} imágenes a Base64...');
        
        for (var i = 0; i < images.length; i++) {
          try {
            // Leer los bytes de la imagen
            final bytes = await images[i].readAsBytes();
            
            // Convertir a Base64
            final base64String = base64Encode(bytes);
            
            // Crear URL data con prefijo correcto
            // Detectar el tipo de imagen del nombre del archivo
            String mimeType = 'image/jpeg'; // Por defecto
            final extension = images[i].path.split('.').last.toLowerCase();
            
            if (extension == 'png') {
              mimeType = 'image/png';
            } else if (extension == 'gif') {
              mimeType = 'image/gif';
            } else if (extension == 'webp') {
              mimeType = 'image/webp';
            }
            
            // Agregar la imagen en formato data URL
            final dataUrl = 'data:$mimeType;base64,$base64String';
            imageUrls.add(dataUrl);
            
            print('✅ Imagen ${i + 1} convertida (${(bytes.length / 1024).toStringAsFixed(2)} KB)');
          } catch (e) {
            print('❌ Error convirtiendo imagen ${i + 1}: $e');
            // Si falla una imagen, usar placeholder
            imageUrls.add("https://placehold.co/640x480/e74c3c/ffffff/png?text=Error+Imagen+${i + 1}");
          }
        }
      }
      
      print('🖼️ Total de imágenes procesadas: ${imageUrls.length}');
      
      final response = await _dio.post(
        '$url/products',
        data: {
          "title": provider.isEmpty ? "Proveedor sin nombre" : provider,
          "price": int.tryParse(monto) ?? 0,
          "description": description.isEmpty ? "Sin descripción" : description,
          "categoryId": categoryId,
          "images": imageUrls,
        },
      );
      
      print('✅ Respuesta del servidor: ${response.statusCode}');
      
      if (response.statusCode != 201 && response.statusCode != 200) {
        return 'Respuesta inesperada del servidor.';
      }
      
      return 'Guardado correctamente con ${images.length} imagen(es) reales';
    } on DioException catch (e) {
      print('❌ Error DioException: ${e.response?.data}');
      if (e.response != null) {
        return 'Error ${e.response?.statusCode}: ${e.response?.data}';
      }
      return e.error?.toString() ?? 'Error inesperado';
    } catch (e) {
      print('❌ Error general: $e');
      return 'Error inesperado: $e';
    }
  }

  static Future<List<ProductoModel>> getDeudas() async {
    try {
      final response = await _dio.get('$url/products');
      List<ProductoModel> deudas = [];
      
      if (response.statusCode != 200) {
        return [];
      }
      
      for (final item in response.data) {
        deudas.add(ProductoModel.fromJson(item));
      }
      
      return deudas;
    } catch (e) {
      print('❌ Error obteniendo deudas: $e');
      return [];
    }
  }

  static Future<ProductoModel> getDetail(String id) async {
    try {
      final response = await _dio.get('$url/products/$id');
      
      if (response.statusCode != 200) {
        return ProductoModel.fromJson({});
      }
      
      print('📦 Producto obtenido con ${response.data['images']?.length ?? 0} imágenes');
      
      return ProductoModel.fromJson(response.data);
    } catch (e) {
      print('❌ Error obteniendo detalle: $e');
      return ProductoModel.fromJson({});
    }
  }
}