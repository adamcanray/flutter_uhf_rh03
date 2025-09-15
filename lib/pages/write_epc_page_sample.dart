Future<void> _createSampleCsv() async {
  try {
    // Create sample data with current EPCs and placeholder new EPCs
    List<List<dynamic>> csvData = [
      ['EPC'], // Header row with just EPC
    ];

    // Add current EPCs from the reader
    for (var pair in tagPairs) {
      csvData.add([
        '${pair.currentEpc}_NEW',
      ]); // Add a modified version as an example
    }

    // If no tags, add some example EPCs
    if (tagPairs.isEmpty) {
      csvData.add(['300833B2DDD9014000000001']);
      csvData.add(['300833B2DDD9014000000002']);
      csvData.add(['300833B2DDD9014000000003']);
    }

    String csv = const ListToCsvConverter().convert(csvData);

    // Get temporary directory for saving file
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${directory.path}/epc_import_template_$timestamp.csv';

    // Write to file
    final File file = File(path);
    await file.writeAsString(csv);

    // Open the file
    OpenFile.open(path);

    ToastService.showSuccess(context, "Sample CSV template created");
  } catch (e) {
    ToastService.showError(context, "Error creating sample CSV: $e");
  }
}
