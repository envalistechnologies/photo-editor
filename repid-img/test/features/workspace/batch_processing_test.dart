import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/compress/models/selected_image.dart';
import 'package:repidimg/features/workspace/models/batch_job.dart';
import 'package:repidimg/features/workspace/models/batch_operation.dart';
import 'package:repidimg/features/workspace/models/image_operation.dart';
import 'package:repidimg/features/workspace/providers/workspace_controller.dart';

void main() {
  group('Batch Job Model Tests', () {
    test('Constructs BatchJob with default status and calculates progress', () {
      final item1 = BatchJobItem(
        source: const SelectedImage(
          path: '/path/1.jpg',
          name: '1.jpg',
          sizeBytes: 1000,
          width: 800,
          height: 600,
        ),
        status: 'success',
      );
      final item2 = BatchJobItem(
        source: const SelectedImage(
          path: '/path/2.jpg',
          name: '2.jpg',
          sizeBytes: 1000,
          width: 800,
          height: 600,
        ),
        status: 'pending',
      );

      final job = BatchJob(
        id: 'job_1',
        operationTitle: 'Compress',
        items: [item1, item2],
        startedAt: DateTime.now(),
      );

      expect(job.totalCount, equals(2));
      expect(job.completedCount, equals(1));
      expect(job.pendingCount, equals(1));
      expect(job.overallProgress, equals(0.5));
    });
  });

  group('BatchOperation Model Tests', () {
    test('Constructs BatchOperation correctly', () {
      const op = BatchOperation(
        operation: ImageOperation.compress,
        title: 'Compress (75%)',
        parameters: {'quality': 75},
        targetImageIds: ['img_1', 'img_2'],
      );

      expect(op.operation, equals(ImageOperation.compress));
      expect(op.title, equals('Compress (75%)'));
      expect(op.targetImageIds.length, equals(2));
    });
  });

  group('Workspace Multi-Selection & Controller Tests', () {
    late WorkspaceController controller;
    final images = [
      const SelectedImage(
        path: '/path/1.jpg',
        name: '1.jpg',
        sizeBytes: 1000,
        width: 800,
        height: 600,
      ),
      const SelectedImage(
        path: '/path/2.jpg',
        name: '2.jpg',
        sizeBytes: 1200,
        width: 800,
        height: 600,
      ),
      const SelectedImage(
        path: '/path/3.jpg',
        name: '3.jpg',
        sizeBytes: 1400,
        width: 800,
        height: 600,
      ),
    ];

    beforeEach() {
      controller = WorkspaceController();
      controller.initializeWithImages(images);
    }

    test('Initializes with all images selected', () {
      beforeEach();
      expect(controller.images.length, equals(3));
      expect(controller.selectedCount, equals(3));
      expect(controller.isAllSelected, isTrue);
    });

    test('toggleImageSelection toggles single item selection state', () {
      beforeEach();
      final id = controller.images[0].id;
      controller.toggleImageSelection(id);

      expect(controller.selectedCount, equals(2));
      expect(controller.isAllSelected, isFalse);
    });

    test('clearSelection and selectAllImages modify all items', () {
      beforeEach();
      controller.clearSelection();
      expect(controller.selectedCount, equals(0));

      controller.selectAllImages();
      expect(controller.selectedCount, equals(3));
      expect(controller.isAllSelected, isTrue);
    });
  });
}
