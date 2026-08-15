import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/privacy_region.dart';

class PrivacySelectionOverlay extends StatefulWidget {
  final double imageWidth;
  final double imageHeight;
  final List<PrivacyRegion> regions;
  final String? activeRegionId;
  final bool isDrawingMode;
  final ValueChanged<List<PrivacyRegion>> onRegionsChanged;
  final ValueChanged<String?> onActiveRegionSelected;

  const PrivacySelectionOverlay({
    super.key,
    required this.imageWidth,
    required this.imageHeight,
    required this.regions,
    required this.activeRegionId,
    required this.isDrawingMode,
    required this.onRegionsChanged,
    required this.onActiveRegionSelected,
  });

  @override
  State<PrivacySelectionOverlay> createState() =>
      _PrivacySelectionOverlayState();
}

class _PrivacySelectionOverlayState extends State<PrivacySelectionOverlay> {
  Offset? _startNormalized;
  Offset? _currentNormalized;
  bool _isDragging = false;
  final _uuid = const Uuid();

  Offset _screenToNormalized(Offset screenPoint, Rect displayRect) {
    if (displayRect.width == 0 || displayRect.height == 0) return Offset.zero;

    final normX = ((screenPoint.dx - displayRect.left) / displayRect.width)
        .clamp(0.0, 1.0);
    final normY = ((screenPoint.dy - displayRect.top) / displayRect.height)
        .clamp(0.0, 1.0);

    return Offset(normX, normY);
  }

  Rect _calculateDisplayRect(Size containerSize) {
    if (widget.imageWidth <= 0 || widget.imageHeight <= 0) {
      return Rect.fromLTWH(0, 0, containerSize.width, containerSize.height);
    }

    final scale = min(
      containerSize.width / widget.imageWidth,
      containerSize.height / widget.imageHeight,
    );

    final fittedW = widget.imageWidth * scale;
    final fittedH = widget.imageHeight * scale;
    final dx = (containerSize.width - fittedW) / 2;
    final dy = (containerSize.height - fittedH) / 2;

    return Rect.fromLTWH(dx, dy, fittedW, fittedH);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerSize = Size(constraints.maxWidth, constraints.maxHeight);
        final displayRect = _calculateDisplayRect(containerSize);

        // Draft rectangle while drawing
        Rect? draftScreenRect;
        if (_isDragging &&
            _startNormalized != null &&
            _currentNormalized != null) {
          final normRect = Rect.fromPoints(
            _startNormalized!,
            _currentNormalized!,
          );
          draftScreenRect = Rect.fromLTRB(
            displayRect.left + (normRect.left * displayRect.width),
            displayRect.top + (normRect.top * displayRect.height),
            displayRect.left + (normRect.right * displayRect.width),
            displayRect.top + (normRect.bottom * displayRect.height),
          );
        }

        return GestureDetector(
          behavior: widget.isDrawingMode
              ? HitTestBehavior.opaque
              : HitTestBehavior.translucent,
          onPanStart: widget.isDrawingMode
              ? (details) {
                  final pt = details.localPosition;
                  if (displayRect.contains(pt)) {
                    setState(() {
                      _isDragging = true;
                      _startNormalized = _screenToNormalized(pt, displayRect);
                      _currentNormalized = _startNormalized;
                    });
                  }
                }
              : null,
          onPanUpdate: widget.isDrawingMode
              ? (details) {
                  if (_isDragging) {
                    setState(() {
                      _currentNormalized = _screenToNormalized(
                        details.localPosition,
                        displayRect,
                      );
                    });
                  }
                }
              : null,
          onPanEnd: widget.isDrawingMode
              ? (details) {
                  if (_isDragging &&
                      _startNormalized != null &&
                      _currentNormalized != null) {
                    final normRect = Rect.fromPoints(
                      _startNormalized!,
                      _currentNormalized!,
                    );

                    // Only add if region has valid size (>0.02 normalized)
                    if (normRect.width > 0.02 && normRect.height > 0.02) {
                      final newRegion = PrivacyRegion(
                        id: _uuid.v4(),
                        normalizedRect: normRect,
                      );
                      final updated = List<PrivacyRegion>.from(widget.regions)
                        ..add(newRegion);
                      widget.onRegionsChanged(updated);
                      widget.onActiveRegionSelected(newRegion.id);
                    }
                  }
                  setState(() {
                    _isDragging = false;
                    _startNormalized = null;
                    _currentNormalized = null;
                  });
                }
              : null,
          child: Stack(
            children: [
              // Render existing regions
              ...widget.regions.map((region) {
                final isSelected = region.id == widget.activeRegionId;
                final r = region.normalizedRect;

                final left = displayRect.left + (r.left * displayRect.width);
                final top = displayRect.top + (r.top * displayRect.height);
                final width = r.width * displayRect.width;
                final height = r.height * displayRect.height;

                return Positioned(
                  left: left,
                  top: top,
                  width: width,
                  height: height,
                  child: GestureDetector(
                    onTap: () => widget.onActiveRegionSelected(region.id),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : Colors.amber.withValues(alpha: 0.2),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.amber.shade700,
                          width: isSelected ? 2.0 : 1.2,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (isSelected)
                            Positioned(
                              right: -10,
                              top: -10,
                              child: GestureDetector(
                                onTap: () {
                                  final updated = widget.regions
                                      .where((item) => item.id != region.id)
                                      .toList();
                                  widget.onRegionsChanged(updated);
                                  widget.onActiveRegionSelected(
                                    updated.isNotEmpty ? updated.last.id : null,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // Draft rectangle while drawing
              if (draftScreenRect != null)
                Positioned(
                  left: draftScreenRect.left,
                  top: draftScreenRect.top,
                  width: draftScreenRect.width,
                  height: draftScreenRect.height,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      border: Border.all(color: AppColors.primary, width: 2.0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
