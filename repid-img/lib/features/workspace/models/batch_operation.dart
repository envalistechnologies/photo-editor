import 'image_operation.dart';

class BatchOperation {
  final ImageOperation operation;
  final String title;
  final Map<String, dynamic> parameters;
  final List<String> targetImageIds;

  const BatchOperation({
    required this.operation,
    required this.title,
    required this.parameters,
    required this.targetImageIds,
  });
}
