import 'package:cuenta/model/admin/producto_model.dart';
import 'package:cuenta/services/admin/deuda/deuda_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ConsultScreen extends StatefulWidget {
  const ConsultScreen({super.key});

  @override
  State<ConsultScreen> createState() => _ConsultScreenState();
}

class _ConsultScreenState extends State<ConsultScreen> {
  bool loading = true;
  List<ProductoModel> deudas = [ProductoModel.fromJson({})];
  
  final NumberFormat _formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
    customPattern: '\u00A4#,##0',
  );

  void getDeudas() async {
    final tempDeuda = await DeudaService.getDeudas();
    setState(() {
      deudas = tempDeuda;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    getDeudas();
  }

  void sendToDetail(String id) {
    context.push('/admin/deuda/$id');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Skeletonizer(
        enabled: loading,
        enableSwitchAnimation: true,
        child: _buildListView(deudas.length, deudas),
      ),
    );
  }

  ListView _buildListView(int itemCount, List<ProductoModel> deudas) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final producto = deudas[index];
        
        return Card(
          margin: EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            onTap: () => sendToDetail(producto.id.toString()),
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.attach_money,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(
              producto.title,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  producto.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  _formatter.format(producto.price),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }
}