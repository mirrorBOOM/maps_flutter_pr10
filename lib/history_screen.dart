import 'package:flutter/material.dart';
import 'services.dart';
import 'models.dart';

class HistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("История маршрутов")),
      body: FutureBuilder<List<HistoryItem>>(
        future: HistoryService.getHistory(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final items = snapshot.data!;
          if (items.isEmpty) return Center(child: Text("История пуста"));
          
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text("${item.startAddress} -> ${item.endAddress}"),
                subtitle: Text("${item.distance}, ${item.duration} \nДата: ${item.date}"),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}