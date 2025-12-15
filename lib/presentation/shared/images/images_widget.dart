import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ImagesWidget extends StatefulWidget {
  final List<String> images;
  
  // NUEVO: Para mostrar archivos locales antes de guardar
  final List<dynamic>? localFiles; // Puede ser List<XFile> o List<File>

  const ImagesWidget({
    super.key, 
    required this.images,
    this.localFiles,
  });

  @override
  _ImagesWidgetState createState() => _ImagesWidgetState();
}

class _ImagesWidgetState extends State<ImagesWidget> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determinar qué mostrar: archivos locales o URLs guardadas
    final hasLocalFiles = widget.localFiles != null && widget.localFiles!.isNotEmpty;
    final itemCount = hasLocalFiles ? widget.localFiles!.length : widget.images.length;
    
    print('🖼️ ImagesWidget: ${hasLocalFiles ? "Mostrando archivos locales" : "Mostrando URLs guardadas"}');
    print('📋 Total items: $itemCount');
    
    // Si no hay nada que mostrar
    if (itemCount == 0) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported, size: 50, color: Colors.grey[600]),
              SizedBox(height: 8),
              Text(
                'Sin imágenes',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Carrusel
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _controller,
            itemCount: itemCount,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: hasLocalFiles 
                    ? _buildLocalFileImage(widget.localFiles![index])
                    : _buildImage(widget.images[index]),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Indicadores (solo si hay más de 1 imagen)
        if (itemCount > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              itemCount,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? Colors.blueAccent
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // NUEVO: Mostrar archivo local (antes de guardar)
  Widget _buildLocalFileImage(dynamic file) {
    print('📸 Mostrando archivo local...');
    
    try {
      if (kIsWeb) {
        // En Web, usar XFile directamente
        return FutureBuilder<Uint8List>(
          future: file.readAsBytes(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Image.memory(
                snapshot.data!,
                fit: BoxFit.cover,
                width: double.infinity,
              );
            } else if (snapshot.hasError) {
              return _buildErrorWidget('Error cargando imagen local');
            }
            return Center(child: CircularProgressIndicator());
          },
        );
      } else {
        // En móvil/desktop, usar File
        final filePath = file.path;
        return Image.file(
          File(filePath),
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error mostrando archivo local: $error');
            return _buildErrorWidget('Error al cargar imagen local');
          },
        );
      }
    } catch (e) {
      print('❌ Error general con archivo local: $e');
      return _buildErrorWidget('Error al procesar imagen');
    }
  }

  // Método para construir imagen guardada (URL o Base64)
  Widget _buildImage(String imageData) {
    print('🔍 Procesando imagen guardada: ${imageData.substring(0, imageData.length > 50 ? 50 : imageData.length)}...');
    
    try {
      // Caso 1: URL normal (http o https)
      if (imageData.startsWith('http://') || imageData.startsWith('https://')) {
        print('✅ Es una URL válida, usando Image.network');
        
        return Image.network(
          imageData,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error cargando desde URL: $error');
            return _buildErrorWidget('Error al cargar imagen\n${error.toString().split(':').first}');
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              print('✅ Imagen cargada correctamente');
              return child;
            }
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        );
      }

      // Caso 2: Base64 con prefijo (data:image/png;base64,...)
      if (imageData.contains('base64,')) {
        print('✅ Es base64 con prefijo, decodificando...');
        final base64String = imageData.split('base64,').last;
        final Uint8List bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error decodificando base64: $error');
            return _buildErrorWidget('Error al decodificar imagen');
          },
        );
      }

      // Caso 3: Base64 puro (sin prefijo)
      print('⚠️ Intentando como base64 puro...');
      try {
        final Uint8List bytes = base64Decode(imageData);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error mostrando imagen desde bytes: $error');
            return _buildErrorWidget('Formato de imagen inválido');
          },
        );
      } catch (e) {
        print('❌ No es base64 válido: $e');
        return _buildErrorWidget('Formato no reconocido');
      }
    } catch (e) {
      print('❌ Error general cargando imagen: $e');
      return _buildErrorWidget('Error al cargar imagen\n${e.toString()}');
    }
  }

  // Widget de error personalizado
  Widget _buildErrorWidget(String message) {
    return Container(
      color: Colors.grey[300],
      width: double.infinity,
      height: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 50,
            color: Colors.grey[600],
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              message,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}