import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/compress/models/selected_image.dart';
import 'package:repidimg/features/workspace/models/pipeline_step.dart';
import 'package:repidimg/features/workspace/providers/workspace_controller.dart';

void main() {
  group('Sequential Operation Pipeline & WorkspaceController Tests', () {
    late WorkspaceController controller;
    const initialImg = SelectedImage(
      path: '/tmp/original.jpg',
      name: 'original.jpg',
      sizeBytes: 1000000,
      width: 1920,
      height: 1080,
    );

    setUp(() {
      controller = WorkspaceController();
      controller.initializeWithImages([initialImg]);
    });

    test(
      'Initial image state has no history steps and displays source path',
      () {
        final current = controller.currentImage!;
        expect(current.canUndo, isFalse);
        expect(current.stepCount, equals(0));
        expect(current.displayPath, equals('/tmp/original.jpg'));
      },
    );

    test(
      'pushPipelineStep adds step to history stack and updates displayPath',
      () {
        final imgId = controller.currentImage!.id;

        final step1 = PipelineStep(
          id: 'step-1',
          label: 'Crop (16:9)',
          outputPath: '/tmp/step1_crop.jpg',
          width: 1600,
          height: 900,
          sizeBytes: 800000,
          timestamp: DateTime.now(),
        );

        controller.pushPipelineStep(imgId, step1);

        final updated = controller.currentImage!;
        expect(updated.canUndo, isTrue);
        expect(updated.stepCount, equals(1));
        expect(updated.displayPath, equals('/tmp/step1_crop.jpg'));
        expect(updated.summaryLabel, equals('Crop (16:9)'));
      },
    );

    test('Multiple pipeline steps accumulate sequentially in summaryLabel', () {
      final imgId = controller.currentImage!.id;

      final step1 = PipelineStep(
        id: 'step-1',
        label: 'Crop',
        outputPath: '/tmp/step1.jpg',
        width: 1000,
        height: 1000,
        sizeBytes: 500000,
        timestamp: DateTime.now(),
      );

      final step2 = PipelineStep(
        id: 'step-2',
        label: 'Rotate 90°',
        outputPath: '/tmp/step2.jpg',
        width: 1000,
        height: 1000,
        sizeBytes: 480000,
        timestamp: DateTime.now(),
      );

      final step3 = PipelineStep(
        id: 'step-3',
        label: 'Blur (50%)',
        outputPath: '/tmp/step3.jpg',
        width: 1000,
        height: 1000,
        sizeBytes: 450000,
        timestamp: DateTime.now(),
      );

      controller.pushPipelineStep(imgId, step1);
      controller.pushPipelineStep(imgId, step2);
      controller.pushPipelineStep(imgId, step3);

      final current = controller.currentImage!;
      expect(current.stepCount, equals(3));
      expect(current.displayPath, equals('/tmp/step3.jpg'));
      expect(current.summaryLabel, equals('Crop · Rotate 90° · Blur (50%)'));
    });

    test(
      'undoLastOperation pops top step and reverts displayPath to previous step',
      () {
        final imgId = controller.currentImage!.id;

        controller.pushPipelineStep(
          imgId,
          PipelineStep(
            id: 'step-1',
            label: 'Crop',
            outputPath: '/tmp/step1.jpg',
            width: 1000,
            height: 1000,
            sizeBytes: 500000,
            timestamp: DateTime.now(),
          ),
        );

        controller.pushPipelineStep(
          imgId,
          PipelineStep(
            id: 'step-2',
            label: 'Rotate 90°',
            outputPath: '/tmp/step2.jpg',
            width: 1000,
            height: 1000,
            sizeBytes: 480000,
            timestamp: DateTime.now(),
          ),
        );

        // Undo Rotate 90°
        controller.undoLastOperation(imgId);

        final afterFirstUndo = controller.currentImage!;
        expect(afterFirstUndo.stepCount, equals(1));
        expect(afterFirstUndo.displayPath, equals('/tmp/step1.jpg'));
        expect(afterFirstUndo.summaryLabel, equals('Crop'));

        // Undo Crop
        controller.undoLastOperation(imgId);

        final afterSecondUndo = controller.currentImage!;
        expect(afterSecondUndo.canUndo, isFalse);
        expect(afterSecondUndo.stepCount, equals(0));
        expect(afterSecondUndo.displayPath, equals('/tmp/original.jpg'));
      },
    );

    test(
      'resetImageOperations clears history stack and returns to original source',
      () {
        final imgId = controller.currentImage!.id;

        controller.pushPipelineStep(
          imgId,
          PipelineStep(
            id: 'step-1',
            label: 'Crop',
            outputPath: '/tmp/step1.jpg',
            width: 1000,
            height: 1000,
            sizeBytes: 500000,
            timestamp: DateTime.now(),
          ),
        );

        controller.pushPipelineStep(
          imgId,
          PipelineStep(
            id: 'step-2',
            label: 'Rotate 90°',
            outputPath: '/tmp/step2.jpg',
            width: 1000,
            height: 1000,
            sizeBytes: 480000,
            timestamp: DateTime.now(),
          ),
        );

        controller.resetImageOperations(imgId);

        final resetImg = controller.currentImage!;
        expect(resetImg.canUndo, isFalse);
        expect(resetImg.stepCount, equals(0));
        expect(resetImg.displayPath, equals('/tmp/original.jpg'));
      },
    );
  });
}
