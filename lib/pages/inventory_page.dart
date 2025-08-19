import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubits/reader_cubit/reader_cubit.dart';
import '../models/models.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  Widget build(BuildContext context) {
    ReaderCubit readerCubit = context.watch<ReaderCubit>();
    List<Tag> tags = readerCubit.tags;

    return Scaffold(
      appBar: AppBar(
        title: const Text("EL-UHF-RH03"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Reader settings',
            onPressed: () {
              if (readerCubit.isScanning) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please stop inventory first"),
                    backgroundColor: Colors.red,
                  ),
                );
              } else {
                context.go('/settings');
              }
            },
          ),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Text "Count tags: X"
          Container(
            height: 40,
            width: MediaQuery.of(context).size.width,
            color: Colors.orange.shade50,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(10),
            child: Text('Count tags: ${tags.length}'),
          ),

          // ListView, list all tags
          Expanded(
            child: ListView.builder(
              itemCount: tags.length,
              itemBuilder: (BuildContext _, int index) {
                Tag tag = tags[index];
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: ListTile(
                    title: Text(tag.epc),
                    trailing: Text('Count: ${tag.count}'),
                    subtitle: Text('RSSI: ${tag.rssi}'),
                    onLongPress: () {},
                  ),
                );
              },
            ),
          ),

          // Buttons
          Container(
            color: Colors.blue.shade50,
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                // Is loop: continous inventory
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Start / stop inventory button
                    Expanded(
                      child: SizedBox(
                        height: 45,
                        child: TextButton(
                          onPressed: readerCubit.startStopInventory,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: readerCubit.isScanning
                                ? Colors.red
                                : Colors.orange,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.rss_feed_rounded, size: 18),
                              const SizedBox(width: 3),
                              Text(readerCubit.isScanning ? 'Stop' : 'Start'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Clear tags
                    Expanded(
                      child: SizedBox(
                        height: 45,
                        child: OutlinedButton(
                          onPressed: readerCubit.clear,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              width: 1,
                              color: Colors.orange,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_rounded, size: 18),
                              SizedBox(width: 3),
                              Text('Clear'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
